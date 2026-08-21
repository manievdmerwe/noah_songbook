import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../data/repositories/download_repository.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/empty_state.dart';
import '../catalog_providers.dart';

/// How much media this device is holding.
///
/// Read through a provider so a finished download can invalidate it and the
/// figure updates without the screen tracking totals itself.
final _cacheStatsProvider = FutureProvider<({int count, int bytes})>((ref) async {
  final downloads = ref.watch(downloadRepositoryProvider);
  return (count: await downloads.cachedCount(), bytes: await downloads.cachedBytes());
});

/// Downloads scores and recordings for offline use, songbook by songbook.
///
/// This is what makes a whole service possible with no connectivity: lyrics
/// already live in the local mirror after a sync, and this brings the media down
/// alongside them.
class OfflineManagerScreen extends ConsumerStatefulWidget {
  const OfflineManagerScreen({super.key});

  @override
  ConsumerState<OfflineManagerScreen> createState() =>
      _OfflineManagerScreenState();
}

class _OfflineManagerScreenState extends ConsumerState<OfflineManagerScreen> {
  /// In-flight downloads, keyed by songbook id.
  final _progress = <String, DownloadProgress>{};
  final _subscriptions = <String, StreamSubscription<DownloadProgress>>{};

  @override
  void dispose() {
    for (final sub in _subscriptions.values) {
      sub.cancel();
    }
    super.dispose();
  }

  void _download(String songbookId, String songbookName) {
    if (_subscriptions.containsKey(songbookId)) return;

    final stream =
        ref.read(downloadRepositoryProvider).downloadSongbook(songbookId);

    setState(() {
      _progress[songbookId] =
          const DownloadProgress(total: 0, completed: 0, failed: 0);
    });

    _subscriptions[songbookId] = stream.listen(
      (progress) {
        if (!mounted) return;
        setState(() => _progress[songbookId] = progress);

        if (progress.finished) {
          _finish(songbookId);
          ref.invalidate(_cacheStatsProvider);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                progress.failed == 0
                    ? '$songbookName is available offline.'
                    : '$songbookName downloaded, '
                        '${progress.failed} file(s) unavailable.',
              ),
            ),
          );
        }
      },
      // One failed file is already counted by the repository, so reaching here
      // means the batch itself broke — most likely the connection dropped.
      onError: (Object error) {
        if (!mounted) return;
        _finish(songbookId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Download stopped. $error')),
        );
      },
    );
  }

  void _finish(String songbookId) {
    _subscriptions.remove(songbookId)?.cancel();
    if (mounted) setState(() => _progress.remove(songbookId));
  }

  Future<void> _clearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove downloads?'),
        content: const Text(
          'Every downloaded score and recording will be deleted from this '
          'device. Lyrics stay available. You can download again later.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await ref.read(downloadRepositoryProvider).clearAll();
    if (!mounted) return;
    ref.invalidate(_cacheStatsProvider);
    // A cached file that no longer exists must stop being offered as one.
    ref.invalidate(mediaSourceProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Downloads removed.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final downloads = ref.watch(downloadRepositoryProvider);

    if (!downloads.isSupported) {
      return Scaffold(
        drawer: const AppDrawer(),
        appBar: AppBar(title: const Text('Offline downloads')),
        body: const EmptyState(
          icon: Icons.cloud_outlined,
          title: 'Not available in the browser',
          message: 'Scores and recordings stream instead. Install the Android '
              'or iPhone app to keep them on the device for use without a '
              'signal.',
        ),
      );
    }

    final songbooks = ref.watch(songbookListProvider);
    final stats = ref.watch(_cacheStatsProvider);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Offline downloads'),
        actions: [
          if ((stats.value?.count ?? 0) > 0)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Remove all downloads',
              onPressed: _busy ? null : _clearAll,
            ),
        ],
      ),
      body: songbooks.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ErrorState(
          error: error,
          onRetry: () => ref.invalidate(songbookListProvider),
        ),
        data: (books) {
          if (books.isEmpty) {
            return const EmptyState(
              icon: Icons.library_books_outlined,
              title: 'No songbooks yet',
              message: 'Songbooks appear here once they have synced to this '
                  'device.',
            );
          }

          return ListView(
            children: [
              _StorageCard(stats: stats),
              const Divider(),
              ...books.map(
                (book) => _SongbookDownloadTile(
                  name: book.friendlyName,
                  songCount: book.songCount,
                  progress: _progress[book.id],
                  onDownload: () => _download(book.id, book.friendlyName),
                ),
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  /// True while anything is downloading — clearing the cache mid-download would
  /// delete files the running batch has just written.
  bool get _busy => _progress.isNotEmpty;
}

class _StorageCard extends StatelessWidget {
  const _StorageCard({required this.stats});

  final AsyncValue<({int count, int bytes})> stats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final value = stats.value;

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.sd_storage_outlined, color: scheme.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value == null
                        ? 'Checking downloads…'
                        : '${value.count} file(s) on this device',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value == null
                        ? ''
                        : '${_formatBytes(value.bytes)} used · lyrics are '
                            'always available offline',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }
}

class _SongbookDownloadTile extends StatelessWidget {
  const _SongbookDownloadTile({
    required this.name,
    required this.songCount,
    required this.progress,
    required this.onDownload,
  });

  final String name;
  final int songCount;
  final DownloadProgress? progress;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final running = progress != null;

    return ListTile(
      leading: const Icon(Icons.menu_book_outlined),
      title: Text(name),
      subtitle: running
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  // A total of zero means the file list is still being worked
                  // out, where an indeterminate bar is the honest display.
                  value: progress!.total == 0 ? null : progress!.fraction,
                ),
                const SizedBox(height: 6),
                Text(
                  progress!.total == 0
                      ? 'Preparing…'
                      : '${progress!.completed + progress!.failed} of '
                          '${progress!.total}',
                ),
              ],
            )
          : Text('$songCount songs'),
      trailing: running
          ? null
          : IconButton(
              icon: const Icon(Icons.download_outlined),
              tooltip: 'Download for offline use',
              onPressed: onDownload,
            ),
      onTap: running ? null : onDownload,
    );
  }
}
