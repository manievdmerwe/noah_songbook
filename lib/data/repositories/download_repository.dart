import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../local/app_database.dart';
import '../remote/catalog_api.dart';

/// Progress of a songbook download.
class DownloadProgress {
  const DownloadProgress({
    required this.total,
    required this.completed,
    required this.failed,
    this.currentPath,
    this.finished = false,
  });

  final int total;
  final int completed;
  final int failed;
  final String? currentPath;
  final bool finished;

  double get fraction => total == 0 ? 1 : (completed + failed) / total;
}

/// Downloads scores and recordings for offline use.
///
/// This is what lets a community run an entire service with no connectivity:
/// lyrics already live in the local database, and this brings the media down to
/// the device alongside them.
class DownloadRepository {
  DownloadRepository(this._db, this._api, {Dio? dio})
      : _dio = dio ?? Dio();

  final AppDatabase _db;
  final CatalogApi _api;
  final Dio _dio;

  /// Web cannot participate: there is no filesystem to write to, and browser
  /// storage quotas make multi-hundred-megabyte audio caching unreliable. Web
  /// users stream instead, which is why the UI hides this feature there.
  bool get isSupported => !kIsWeb;

  /// Downloads every score and recording in a songbook, reporting progress.
  ///
  /// Individual failures are counted rather than aborting the batch — one
  /// missing recording should not prevent the other forty from being available
  /// on Sunday.
  Stream<DownloadProgress> downloadSongbook(String songbookId) async* {
    if (!isSupported) {
      yield const DownloadProgress(
        total: 0,
        completed: 0,
        failed: 0,
        finished: true,
      );
      return;
    }

    final paths = await _db.mediaPathsForSongbook(songbookId);
    var completed = 0;
    var failed = 0;

    yield DownloadProgress(
      total: paths.length,
      completed: 0,
      failed: 0,
    );

    final directory = await _mediaDirectory();

    for (final path in paths) {
      yield DownloadProgress(
        total: paths.length,
        completed: completed,
        failed: failed,
        currentPath: path,
      );

      try {
        // Already downloaded objects are skipped, so re-running after a dropped
        // connection resumes rather than starting over.
        if (await _db.cachedMedia(path) != null) {
          completed++;
          continue;
        }

        final url = await _api.signedMediaUrl(path);
        if (url == null) {
          failed++;
          continue;
        }

        final file = File('${directory.path}/${_flatten(path)}');
        await _dio.download(url, file.path);

        await _db.rememberMedia(
          path,
          file.path,
          sizeBytes: await file.length(),
        );
        completed++;
      } catch (_) {
        failed++;
      }
    }

    yield DownloadProgress(
      total: paths.length,
      completed: completed,
      failed: failed,
      finished: true,
    );
  }

  /// Total bytes currently held on this device.
  Future<int> cachedBytes() async {
    final all = await _db.allCachedMedia();
    return all.fold<int>(0, (sum, m) => sum + (m.sizeBytes ?? 0));
  }

  Future<int> cachedCount() async => (await _db.allCachedMedia()).length;

  /// Deletes every downloaded file and forgets it.
  Future<void> clearAll() async {
    if (!isSupported) return;
    final all = await _db.allCachedMedia();
    for (final media in all) {
      try {
        final file = File(media.localPath);
        if (file.existsSync()) await file.delete();
      } catch (_) {
        // Already gone; forgetting the row is what matters.
      }
      await _db.forgetMedia(media.remotePath);
    }
  }

  Future<Directory> _mediaDirectory() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}/song_media');
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Flattens `audio/amazing-grace/full.mp3` into a single safe filename, so no
  /// nested directories have to be created and no path separator can escape the
  /// media directory.
  static String _flatten(String objectPath) =>
      objectPath.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
}
