import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/providers.dart';
import '../data/local/app_database.dart';
import '../data/models/view_models.dart';

/// Providers shared by the songbook, song list and song detail screens.

/// Every songbook this device may see, with song counts.
final songbookListProvider = StreamProvider<List<SongbookSummary>>(
  (ref) => ref.watch(catalogRepositoryProvider).watchSongbooks(),
);

/// The book a guest lands on.
final defaultHymnalProvider = FutureProvider<Songbook?>(
  (ref) async {
    // Wait for the first sync so a cold start on a fresh install does not show
    // "no hymnal" for the second before data arrives.
    await ref.watch(syncControllerProvider.future);
    return ref.watch(catalogRepositoryProvider).defaultHymnal();
  },
);

final songbookProvider = FutureProvider.family<Songbook?, String>(
  (ref, id) => ref.watch(catalogRepositoryProvider).songbook(id),
);

/// A songbook id plus the current search text.
///
/// A record is used as the family key because records have structural equality,
/// so two identical requests share one subscription instead of resubscribing on
/// every rebuild.
typedef SongListRequest = ({String songbookId, String query});

final songbookSongsProvider =
    StreamProvider.family<List<SongListItem>, SongListRequest>(
  (ref, request) => ref.watch(catalogRepositoryProvider).watchSongbookSongs(
        request.songbookId,
        query: request.query,
      ),
);

/// A song plus the book it was opened from, which sets its number and excludes
/// that book from the "also in" list.
typedef SongDetailRequest = ({String songId, String? songbookId});

final songDetailProvider =
    FutureProvider.family<SongDetail?, SongDetailRequest>(
  (ref, request) => ref.watch(catalogRepositoryProvider).songDetail(
        request.songId,
        songbookId: request.songbookId,
      ),
);

typedef StanzaRequest = ({String songId, String languageId});

final stanzasProvider =
    StreamProvider.family<List<LyricStanza>, StanzaRequest>(
  (ref, request) => ref.watch(catalogRepositoryProvider).watchStanzas(
        request.songId,
        request.languageId,
      ),
);

/// Cross-songbook search, backing the jump sheet.
final globalSearchProvider =
    FutureProvider.family<List<GlobalSongHit>, String>((ref, query) async {
  if (query.trim().isEmpty) return const [];
  return ref.watch(catalogRepositoryProvider).searchEverywhere(query);
});

final recentlyViewedProvider = FutureProvider<List<GlobalSongHit>>(
  (ref) => ref.watch(catalogRepositoryProvider).recentlyViewed(),
);

// ---------------------------------------------------------------------------
// Events
// ---------------------------------------------------------------------------

final eventListProvider = StreamProvider<List<Event>>(
  (ref) => ref.watch(appDatabaseProvider).watchEvents(),
);

final eventSongbooksProvider =
    FutureProvider.family<List<SongbookRef>, String>(
  (ref, eventId) => ref.watch(appDatabaseProvider).songbooksForEvent(eventId),
);

final favouriteIdsProvider = StreamProvider<Set<String>>(
  (ref) => ref.watch(catalogRepositoryProvider).watchFavouriteIds(),
);

/// Resolves a Storage object path to a local file or a signed URL.
final mediaSourceProvider =
    FutureProvider.family<MediaSource?, String?>((ref, objectPath) async {
  return ref.watch(catalogRepositoryProvider).resolveMedia(objectPath);
});
