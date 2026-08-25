import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../data/models/view_models.dart';
import '../catalog_providers.dart';

/// Opens the cross-songbook search sheet.
///
/// This is the answer to "make it easy to move from a song in one songbook to a
/// song in another": rather than walking back up the navigation stack, the user
/// searches every accessible book at once and each result says which book it
/// came from.
Future<void> showGlobalJumpSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _GlobalJumpSheet(),
  );
}

class _GlobalJumpSheet extends ConsumerStatefulWidget {
  const _GlobalJumpSheet();

  @override
  ConsumerState<_GlobalJumpSheet> createState() => _GlobalJumpSheetState();
}

class _GlobalJumpSheetState extends ConsumerState<_GlobalJumpSheet> {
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
    // Debounced so a fast typist does not fire a query per keystroke, while
    // still updating the list "as the user types".
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 180), () {
      if (mounted) setState(() => _query = value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(globalSearchProvider(_query));
    final recents = ref.watch(recentlyViewedProvider);
    final showingRecents = _query.trim().isEmpty;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _controller,
                autofocus: true,
                keyboardType: TextInputType.text,
                onChanged: _onChanged,
                decoration: InputDecoration(
                  hintText: 'Song number or name, any songbook',
                  prefixIcon: const Icon(Icons.search),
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    showingRecents ? 'Recently viewed' : 'Results',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const Spacer(),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Expanded(
              child: showingRecents
                  ? _HitList(
                      controller: scrollController,
                      hits: recents.value ?? const [],
                      emptyMessage: 'Songs you open will appear here.',
                    )
                  : results.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Center(child: Text('$e')),
                      data: (hits) => _HitList(
                        controller: scrollController,
                        hits: hits,
                        emptyMessage: 'No songs match "$_query".',
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _HitList extends StatelessWidget {
  const _HitList({
    required this.controller,
    required this.hits,
    required this.emptyMessage,
  });

  final ScrollController controller;
  final List<GlobalSongHit> hits;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (hits.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            emptyMessage,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      );
    }

    return ListView.separated(
      controller: controller,
      itemCount: hits.length,
      separatorBuilder: (_, _) => const Divider(height: 1, indent: 16),
      itemBuilder: (context, index) {
        final hit = hits[index];
        return ListTile(
          leading: SizedBox(
            width: 44,
            child: Text(
              hit.numberInBook?.toString() ?? '—',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          title: Text(hit.title),
          // Naming the songbook is the whole point: the same song appears in
          // several books under different numbers.
          subtitle: hit.songbookName.isEmpty ? null : Text(hit.songbookName),
          onTap: () {
            Navigator.of(context).pop();
            // Pushed so closing the song returns to wherever the jump started,
            // rather than rebuilding a stack the user never walked.
            if (hit.songbookId.isEmpty) {
              context.push(Routes.song(hit.songId));
            } else {
              context.push(Routes.songInSongbook(hit.songbookId, hit.songId));
            }
          },
        );
      },
    );
  }
}
