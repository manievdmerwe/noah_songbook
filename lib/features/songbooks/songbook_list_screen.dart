import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/app_router.dart';
import '../../data/models/app_profile.dart';
import '../../data/models/view_models.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/empty_state.dart';
import '../catalog_providers.dart';
import '../jump/global_jump_sheet.dart';
import 'share_songbook_sheet.dart';

/// Where a signed-in user lands: the songbooks applicable to their access.
class SongbookListScreen extends ConsumerWidget {
  const SongbookListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songbooksAsync = ref.watch(songbookListProvider);
    final profile = ref.watch(currentProfileProvider).value ?? AppProfile.guest;
    final syncState = ref.watch(syncControllerProvider);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Songbooks'),
        actions: [
          IconButton(
            tooltip: 'Find any song',
            icon: const Icon(Icons.search),
            onPressed: () => showGlobalJumpSheet(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(syncControllerProvider.notifier).refresh(),
        child: songbooksAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ErrorState(
            error: error,
            onRetry: () => ref.invalidate(songbookListProvider),
          ),
          data: (songbooks) {
            if (songbooks.isEmpty) {
              return _emptyList(context, ref, profile, syncState.isLoading);
            }
            return ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: songbooks.length,
              separatorBuilder: (_, _) => const Divider(indent: 16),
              itemBuilder: (context, index) => _SongbookTile(
                songbook: songbooks[index],
                canShare: profile.role.canShareSongbooks,
              ),
            );
          },
        ),
      ),
    );
  }

  /// An empty songbook list has three very different causes, and the user can
  /// only act on the right one if the app distinguishes them.
  Widget _emptyList(
    BuildContext context,
    WidgetRef ref,
    AppProfile profile,
    bool syncing,
  ) {
    if (syncing) {
      return const Center(child: CircularProgressIndicator());
    }

    if (profile.awaitingAssignment) {
      return const EmptyState(
        icon: Icons.how_to_reg_outlined,
        title: 'Waiting to be added to your community',
        message:
            'Your account is active but has not been assigned to a community '
            'yet. Ask an administrator to add you, and your community '
            'songbooks will appear here.',
      );
    }

    return EmptyState(
      icon: Icons.library_books_outlined,
      title: 'No songbooks yet',
      message: 'Pull down to refresh, or check your connection.',
      action: FilledButton.tonalIcon(
        onPressed: () => ref.read(syncControllerProvider.notifier).refresh(),
        icon: const Icon(Icons.refresh),
        label: const Text('Refresh'),
      ),
    );
  }
}

class _SongbookTile extends StatelessWidget {
  const _SongbookTile({required this.songbook, required this.canShare});

  final SongbookSummary songbook;
  final bool canShare;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: songbook.isDefaultHymnal
            ? scheme.primaryContainer
            : scheme.surfaceContainerHighest,
        child: Icon(
          songbook.isDefaultHymnal
              ? Icons.menu_book_rounded
              : Icons.groups_outlined,
          color: songbook.isDefaultHymnal
              ? scheme.onPrimaryContainer
              : scheme.onSurfaceVariant,
        ),
      ),
      title: Text(
        songbook.friendlyName,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (songbook.description != null)
            Text(
              songbook.description!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            children: [
              _Tag(
                label: '${songbook.songCount} '
                    '${songbook.songCount == 1 ? 'song' : 'songs'}',
              ),
              if (songbook.typeName != null) _Tag(label: songbook.typeName!),
              if (songbook.isPublic) const _Tag(label: 'Public'),
            ],
          ),
        ],
      ),
      trailing: canShare
          ? IconButton(
              tooltip: 'Share this songbook',
              icon: const Icon(Icons.share_outlined),
              onPressed: () => showShareSongbookSheet(
                context,
                songbookId: songbook.id,
                songbookName: songbook.friendlyName,
              ),
            )
          : const Icon(Icons.chevron_right),
      onTap: () => context.go(Routes.songbook(songbook.id)),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}
