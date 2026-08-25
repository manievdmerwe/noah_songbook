import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/view_models.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/empty_state.dart';
import '../catalog_providers.dart';
import '../jump/global_jump_sheet.dart';

/// The songs in one songbook, with the search box the requirements describe:
/// type a number to find a song by number, or type letters to filter by name,
/// and the list updates as you type.
class SongListScreen extends ConsumerStatefulWidget {
  const SongListScreen({
    required this.songbookId,
    this.showDrawer = false,
    super.key,
  });

  final String songbookId;

  /// True when this screen is the app's landing page (the guest hymnal), where
  /// it owns the navigation drawer rather than showing a back button.
  final bool showDrawer;

  @override
  ConsumerState<SongListScreen> createState() => _SongListScreenState();
}

class _SongListScreenState extends ConsumerState<SongListScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 150), () {
      if (mounted) setState(() => _query = value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final songbook = ref.watch(songbookProvider(widget.songbookId));
    final songs = ref.watch(
      songbookSongsProvider((songbookId: widget.songbookId, query: _query)),
    );

    final isNumeric = _query.trim().isNotEmpty &&
        int.tryParse(_query.trim()) != null;

    return Scaffold(
      drawer: widget.showDrawer ? const AppDrawer() : null,
      appBar: AppBar(
        title: Text(songbook.value?.friendlyName ?? 'Songs'),
        actions: [
          IconButton(
            tooltip: 'Find a song in any songbook',
            icon: const Icon(Icons.travel_explore),
            onPressed: () => showGlobalJumpSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _controller,
              onChanged: _onChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Song number or name',
                prefixIcon: Icon(isNumeric ? Icons.numbers : Icons.search),
                // Naming the active mode removes the guesswork about why the
                // list filtered the way it did.
                helperText: _query.trim().isEmpty
                    ? null
                    : isNumeric
                        ? 'Matching song numbers'
                        : 'Matching song names',
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          _onChanged('');
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () =>
                  ref.read(syncControllerProvider.notifier).refresh(),
              child: songs.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => ErrorState(error: error),
                data: (items) {
                  if (items.isEmpty) {
                    return EmptyState(
                      icon: _query.isEmpty
                          ? Icons.library_music_outlined
                          : Icons.search_off,
                      title: _query.isEmpty
                          ? 'No songs in this songbook yet'
                          : 'No matches',
                      message: _query.isEmpty
                          ? 'Songs added to this songbook will appear here.'
                          : 'Nothing matches "$_query" in this songbook. '
                              'Try searching every songbook instead.',
                      action: _query.isEmpty
                          ? null
                          : FilledButton.tonalIcon(
                              onPressed: () => showGlobalJumpSheet(context),
                              icon: const Icon(Icons.travel_explore),
                              label: const Text('Search all songbooks'),
                            ),
                    );
                  }
                  return ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, indent: 68),
                    itemBuilder: (context, index) => _SongTile(
                      item: items[index],
                      songbookId: widget.songbookId,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SongTile extends StatelessWidget {
  const _SongTile({required this.item, required this.songbookId});

  final SongListItem item;
  final String songbookId;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: SizedBox(
        width: 44,
        child: Text(
          item.numberInBook?.toString() ?? '—',
          textAlign: TextAlign.center,
          style: AppTheme.songNumber(context),
        ),
      ),
      title: Text(item.title),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Signalling availability up front avoids opening a song only to find
          // it has no recording or score.
          if (item.hasScore)
            Icon(Icons.picture_as_pdf_outlined,
                size: 18, color: scheme.onSurfaceVariant),
          if (item.hasScore && item.hasAudio) const SizedBox(width: 6),
          if (item.hasAudio)
            Icon(Icons.volume_up_outlined,
                size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right),
        ],
      ),
      // Pushed, not `go`: the guest hymnal lives outside the `/songbooks` route
      // tree, so replacing the stack would leave back pointing at the
      // sign-in-only songbook list instead of the list just tapped from.
      onTap: () => context.push(Routes.songInSongbook(songbookId, item.songId)),
    );
  }
}
