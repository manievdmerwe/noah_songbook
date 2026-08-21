import '../local/app_database.dart';
import '../models/view_models.dart';
import '../remote/catalog_api.dart';

/// The catalogue, read offline-first.
///
/// Every list and lyric read comes from the local SQLite mirror, so screens
/// render instantly and keep working with no signal. Only two things reach the
/// network: [SyncRepository] filling the mirror, and resolving a signed URL for
/// media that has not been downloaded.
class CatalogRepository {
  CatalogRepository(this._db, this._api);

  final AppDatabase _db;
  final CatalogApi _api;

  // -------------------------------------------------------------------------
  // Songbooks
  // -------------------------------------------------------------------------

  /// Songbooks this device is allowed to see.
  ///
  /// No role filtering happens here. RLS already decided what could be synced,
  /// so anything in the mirror is by definition readable — re-checking would
  /// create a second set of rules to keep in step with the first.
  Stream<List<SongbookSummary>> watchSongbooks() => _db.watchSongbooks();

  /// The book a guest lands on, per the requirements.
  Future<Songbook?> defaultHymnal() => _db.defaultHymnal();

  Future<Songbook?> songbook(String id) => _db.songbookById(id);

  // -------------------------------------------------------------------------
  // Song lists and search
  // -------------------------------------------------------------------------

  /// Songs in a book, filtered live. A numeric [query] prefix-matches the
  /// number as printed in this book; anything else matches the title.
  Stream<List<SongListItem>> watchSongbookSongs(
    String songbookId, {
    String query = '',
  }) =>
      _db.watchSongbookSongs(songbookId, query: query);

  /// Search every accessible book at once, each hit labelled with its book.
  /// Backs the cross-songbook jump sheet.
  Future<List<GlobalSongHit>> searchEverywhere(String query) =>
      _db.searchAllSongbooks(query);

  // -------------------------------------------------------------------------
  // Song detail
  // -------------------------------------------------------------------------

  Future<SongDetail?> songDetail(String songId, {String? songbookId}) =>
      _db.songDetail(songId, songbookId: songbookId);

  Stream<List<LyricStanza>> watchStanzas(String songId, String languageId) =>
      _db.watchStanzas(songId, languageId);

  /// Records a view, powering "recently viewed" and resume-where-you-left-off.
  Future<void> markViewed(String songId, {String? songbookId}) =>
      _db.recordRecentlyViewed(songId, songbookId: songbookId);

  Future<List<GlobalSongHit>> recentlyViewed({int limit = 20}) =>
      _db.recentlyViewed(limit: limit);

  // -------------------------------------------------------------------------
  // Favourites
  // -------------------------------------------------------------------------

  Stream<Set<String>> watchFavouriteIds() => _db.watchFavouriteIds();

  Future<void> toggleFavourite(String songId) => _db.toggleFavourite(songId);

  // -------------------------------------------------------------------------
  // Media
  // -------------------------------------------------------------------------

  /// Resolves a Storage object path to something playable or renderable.
  ///
  /// Prefers a previously downloaded copy, so a community that pre-downloaded a
  /// songbook can run the whole service with no connectivity. Falls back to a
  /// signed URL. Returns null when the object was never recorded or the signed
  /// URL cannot be minted, which the UI presents as "not available" rather than
  /// as an error.
  Future<MediaSource?> resolveMedia(String? objectPath) async {
    if (objectPath == null || objectPath.isEmpty) return null;

    final cached = await _db.cachedMedia(objectPath);
    if (cached != null) return MediaSource.local(cached.localPath);

    final url = await _api.signedMediaUrl(objectPath);
    return url == null ? null : MediaSource.remote(url);
  }

  /// Whether this object is already available offline.
  Future<bool> isDownloaded(String objectPath) async =>
      await _db.cachedMedia(objectPath) != null;
}
