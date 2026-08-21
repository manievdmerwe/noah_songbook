import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../models/view_models.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// Opens the local cache. `driftDatabase` picks the right backend per platform:
/// SQLite via FFI on Android/iOS, and WASM + IndexedDB on web.
///
/// Web requires two assets in `web/`: `sqlite3.wasm` and `drift_worker.js`.
/// Both are committed to this repo. Without them the web build throws on first
/// query rather than silently losing data.
QueryExecutor openAppDatabase() => driftDatabase(
      name: 'noah_songbook',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );

@DriftDatabase(
  tables: [
    Languages,
    VoiceParts,
    SongbookTypes,
    Songbooks,
    Songs,
    SongbookSongs,
    LyricLines,
    SongVoices,
    Events,
    EventSongbooks,
    SyncStates,
    Favourites,
    RecentSongs,
    MediaCaches,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? openAppDatabase());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // sync_states.last_synced_at changed from DateTime to text. The
            // cursors are disposable — dropping them costs one full re-pull,
            // which is exactly what the old truncated cursor was doing every
            // time anyway.
            await m.deleteTable(syncStates.actualTableName);
            await m.createTable(syncStates);
          }
        },
      );

  // =========================================================================
  // Songbooks
  // =========================================================================

  /// All cached songbooks with their song counts.
  ///
  /// RLS already decided what this device was allowed to sync, so there is no
  /// permission filtering here — anything present locally is readable.
  Stream<List<SongbookSummary>> watchSongbooks() {
    return customSelect(
      '''
      select sb.id,
             sb.friendly_name,
             sb.description,
             sb.is_public,
             sb.is_default_hymnal,
             sb.owner_community_id,
             st.code as type_code,
             st.name as type_name,
             -- The song itself has to be checked too, not just the join row:
             -- a withdrawn song arrives as a soft delete on `songs`, and this
             -- count must agree with the list watchSongbookSongs then returns.
             (select count(*) from songbook_songs ss
               join songs s on s.id = ss.song_id
               where ss.songbook_id = sb.id
                 and ss.deleted_at is null
                 and s.deleted_at is null) as song_count
      from songbooks sb
      left join songbook_types st on st.id = sb.songbook_type_id
      where sb.deleted_at is null
      order by sb.is_default_hymnal desc, sb.friendly_name collate nocase
      ''',
      readsFrom: {songbooks, songbookSongs, songbookTypes, songs},
    ).watch().map(
          (rows) => rows.map(_songbookSummaryFromRow).toList(growable: false),
        );
  }

  SongbookSummary _songbookSummaryFromRow(QueryRow row) => SongbookSummary(
        id: row.read<String>('id'),
        friendlyName: row.read<String>('friendly_name'),
        songCount: row.read<int>('song_count'),
        isPublic: row.read<bool>('is_public'),
        isDefaultHymnal: row.read<bool>('is_default_hymnal'),
        description: row.readNullable<String>('description'),
        typeCode: row.readNullable<String>('type_code'),
        typeName: row.readNullable<String>('type_name'),
        ownerCommunityId: row.readNullable<String>('owner_community_id'),
      );

  Future<Songbook?> defaultHymnal() {
    return (select(songbooks)
          ..where((t) => t.isDefaultHymnal.equals(true) & t.deletedAt.isNull())
          ..limit(1))
        .getSingleOrNull();
  }

  Future<Songbook?> songbookById(String id) {
    return (select(songbooks)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  // =========================================================================
  // Song lists and search
  // =========================================================================

  /// Songs in one songbook, live-filtered as the user types.
  ///
  /// A numeric query prefix-matches [SongbookSongs.numberInBookText] so typing
  /// "1" offers 1, 10, 12, 100. Anything else substring-matches the normalised
  /// title. That is the whole "enter a number OR a name" requirement.
  Stream<List<SongListItem>> watchSongbookSongs(
    String songbookId, {
    String query = '',
  }) {
    final q = query.trim().toLowerCase();
    final variables = <Variable<Object>>[Variable<String>(songbookId)];

    var filter = '';
    if (q.isNotEmpty) {
      if (_isNumeric(q)) {
        filter = 'and ss.number_in_book_text like ?';
        variables.add(Variable<String>('$q%'));
      } else {
        filter = 'and s.title_normalized like ?';
        variables.add(Variable<String>('%$q%'));
      }
    }

    return customSelect(
      '''
      select ss.song_id,
             ss.songbook_id,
             ss.number_in_book,
             s.title,
             (s.score_pdf_url is not null and s.score_pdf_url <> '') as has_score,
             exists(
               select 1 from song_voices v
               where v.song_id = s.id
                 and v.deleted_at is null
                 and v.mp3_url is not null
                 and v.mp3_url <> ''
             ) as has_audio
      from songbook_songs ss
      join songs s on s.id = ss.song_id
      where ss.songbook_id = ?
        and ss.deleted_at is null
        and s.deleted_at is null
        $filter
      order by ss.number_in_book is null,
               ss.number_in_book,
               s.title collate nocase
      ''',
      variables: variables,
      readsFrom: {songbookSongs, songs, songVoices},
    ).watch().map(
          (rows) => rows
              .map(
                (r) => SongListItem(
                  songId: r.read<String>('song_id'),
                  songbookId: r.read<String>('songbook_id'),
                  title: r.read<String>('title'),
                  numberInBook: r.readNullable<int>('number_in_book'),
                  hasScore: r.read<bool>('has_score'),
                  hasAudio: r.read<bool>('has_audio'),
                ),
              )
              .toList(growable: false),
        );
  }

  /// Search across every cached songbook, labelling each hit with its book.
  ///
  /// This backs the cross-songbook jump sheet, which is how a user gets from a
  /// song in one book to a song in another without walking back up the
  /// navigation stack.
  Future<List<GlobalSongHit>> searchAllSongbooks(
    String query, {
    int limit = 50,
  }) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];

    final variables = <Variable<Object>>[];
    final String filter;
    if (_isNumeric(q)) {
      filter = 'ss.number_in_book_text like ?';
      variables.add(Variable<String>('$q%'));
    } else {
      filter = 's.title_normalized like ?';
      variables.add(Variable<String>('%$q%'));
    }
    variables.add(Variable<int>(limit));

    final rows = await customSelect(
      '''
      select ss.song_id,
             ss.songbook_id,
             ss.number_in_book,
             s.title,
             sb.friendly_name as songbook_name
      from songbook_songs ss
      join songs s on s.id = ss.song_id
      join songbooks sb on sb.id = ss.songbook_id
      where ss.deleted_at is null
        and s.deleted_at is null
        and sb.deleted_at is null
        and $filter
      order by sb.is_default_hymnal desc,
               ss.number_in_book,
               s.title collate nocase
      limit ?
      ''',
      variables: variables,
      readsFrom: {songbookSongs, songs, songbooks},
    ).get();

    return rows
        .map(
          (r) => GlobalSongHit(
            songId: r.read<String>('song_id'),
            songbookId: r.read<String>('songbook_id'),
            songbookName: r.read<String>('songbook_name'),
            title: r.read<String>('title'),
            numberInBook: r.readNullable<int>('number_in_book'),
          ),
        )
        .toList(growable: false);
  }

  static bool _isNumeric(String s) =>
      s.isNotEmpty && RegExp(r'^\d+$').hasMatch(s);

  // =========================================================================
  // Song detail
  // =========================================================================

  /// Assembles everything the song detail screen needs.
  ///
  /// [songbookId] is the book the user navigated in from. It sets
  /// [SongDetail.numberInBook] and is excluded from [SongDetail.alsoIn].
  Future<SongDetail?> songDetail(String songId, {String? songbookId}) async {
    final song = await (select(songs)
          ..where((t) => t.id.equals(songId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (song == null) return null;

    final languages = await _languagesForSong(songId);
    final voices = await _voicesForSong(songId);
    final alsoIn = await _otherSongbooks(songId, excluding: songbookId);

    int? numberInBook;
    if (songbookId != null) {
      final row = await (select(songbookSongs)
            ..where(
              (t) =>
                  t.songId.equals(songId) &
                  t.songbookId.equals(songbookId) &
                  t.deletedAt.isNull(),
            ))
          .getSingleOrNull();
      numberInBook = row?.numberInBook;
    }

    return SongDetail(
      songId: song.id,
      title: song.title,
      languages: languages,
      voices: voices,
      alsoIn: alsoIn,
      songbookId: songbookId,
      numberInBook: numberInBook,
      canonicalNumber: song.canonicalNumber,
      keySignature: song.keySignature,
      tempoBpm: song.tempoBpm,
      timeSignature: song.timeSignature,
      scorePdfUrl: song.scorePdfUrl,
      genre: song.genre,
      category: song.category,
    );
  }

  /// Only languages this song actually has lyrics in, so the dropdown can never
  /// select a language that renders an empty screen.
  Future<List<LyricLanguage>> _languagesForSong(String songId) async {
    final rows = await customSelect(
      '''
      select distinct l.id, l.code, l.name, l.native_name, l.sort_order
      from lyric_lines ll
      join languages l on l.id = ll.language_id
      where ll.song_id = ? and ll.deleted_at is null
      order by l.sort_order, l.name
      ''',
      variables: [Variable<String>(songId)],
      readsFrom: {lyricLines, languages},
    ).get();

    return rows
        .map(
          (r) => LyricLanguage(
            id: r.read<String>('id'),
            code: r.read<String>('code'),
            name: r.read<String>('name'),
            nativeName: r.readNullable<String>('native_name'),
          ),
        )
        .toList(growable: false);
  }

  Future<List<VoiceOption>> _voicesForSong(String songId) async {
    final rows = await customSelect(
      '''
      select sv.id, sv.mp3_url, sv.duration_ms, sv.is_default,
             vp.code as part_code, vp.name as part_name
      from song_voices sv
      join voice_parts vp on vp.id = sv.voice_part_id
      where sv.song_id = ? and sv.deleted_at is null
      order by vp.sort_order, vp.name
      ''',
      variables: [Variable<String>(songId)],
      readsFrom: {songVoices, voiceParts},
    ).get();

    return rows
        .map(
          (r) => VoiceOption(
            id: r.read<String>('id'),
            voicePartCode: r.read<String>('part_code'),
            voicePartName: r.read<String>('part_name'),
            isDefault: r.read<bool>('is_default'),
            mp3Url: r.readNullable<String>('mp3_url'),
            durationMs: r.readNullable<int>('duration_ms'),
          ),
        )
        .toList(growable: false);
  }

  Future<List<SongbookRef>> _otherSongbooks(
    String songId, {
    String? excluding,
  }) async {
    final rows = await customSelect(
      '''
      select ss.songbook_id, ss.number_in_book, sb.friendly_name
      from songbook_songs ss
      join songbooks sb on sb.id = ss.songbook_id
      where ss.song_id = ?
        and ss.deleted_at is null
        and sb.deleted_at is null
        and (? = '' or ss.songbook_id <> ?)
      order by sb.is_default_hymnal desc, sb.friendly_name collate nocase
      ''',
      variables: [
        Variable<String>(songId),
        Variable<String>(excluding ?? ''),
        Variable<String>(excluding ?? ''),
      ],
      readsFrom: {songbookSongs, songbooks},
    ).get();

    return rows
        .map(
          (r) => SongbookRef(
            songbookId: r.read<String>('songbook_id'),
            friendlyName: r.read<String>('friendly_name'),
            numberInBook: r.readNullable<int>('number_in_book'),
          ),
        )
        .toList(growable: false);
  }

  /// Lyrics for one song in one language, grouped into stanzas.
  ///
  /// stanza_number 0 marks the refrain (see docs/DATA_MODEL.md). It is ordered
  /// last here so the UI can decide where to place it, rather than having it
  /// appear above stanza 1 purely because 0 sorts first.
  Stream<List<LyricStanza>> watchStanzas(String songId, String languageId) {
    return customSelect(
      '''
      select stanza_number, line_number, line_text, is_refrain
      from lyric_lines
      where song_id = ? and language_id = ? and deleted_at is null
      order by case when stanza_number = 0 then 1 else 0 end,
               stanza_number,
               line_number
      ''',
      variables: [Variable<String>(songId), Variable<String>(languageId)],
      readsFrom: {lyricLines},
    ).watch().map(_groupStanzas);
  }

  List<LyricStanza> _groupStanzas(List<QueryRow> rows) {
    final grouped = <int, List<QueryRow>>{};
    final order = <int>[];
    for (final row in rows) {
      final stanza = row.read<int>('stanza_number');
      if (!grouped.containsKey(stanza)) {
        grouped[stanza] = [];
        order.add(stanza);
      }
      grouped[stanza]!.add(row);
    }

    return order
        .map(
          (stanza) => LyricStanza(
            stanzaNumber: stanza,
            isRefrain: grouped[stanza]!.first.read<bool>('is_refrain'),
            lines: grouped[stanza]!
                .map((r) => r.read<String>('line_text'))
                .toList(growable: false),
          ),
        )
        .toList(growable: false);
  }

  // =========================================================================
  // Events
  // =========================================================================

  /// Events, soonest first, with undated recurring events last.
  Stream<List<Event>> watchEvents() {
    return customSelect(
      '''
      select * from events
      where deleted_at is null
      order by starts_at is null, starts_at, name collate nocase
      ''',
      readsFrom: {events},
    ).watch().map(
          (rows) => rows
              .map((r) => events.map(r.data))
              .toList(growable: false),
        );
  }

  /// The songbooks attached to an event, in their configured order.
  Future<List<SongbookRef>> songbooksForEvent(String eventId) async {
    final rows = await customSelect(
      '''
      select es.songbook_id, sb.friendly_name
      from event_songbooks es
      join songbooks sb on sb.id = es.songbook_id
      where es.event_id = ?
        and es.deleted_at is null
        and sb.deleted_at is null
      order by es.position, sb.friendly_name collate nocase
      ''',
      variables: [Variable<String>(eventId)],
      readsFrom: {eventSongbooks, songbooks},
    ).get();

    return rows
        .map(
          (r) => SongbookRef(
            songbookId: r.read<String>('songbook_id'),
            friendlyName: r.read<String>('friendly_name'),
          ),
        )
        .toList(growable: false);
  }

  // =========================================================================
  // Favourites and recents
  // =========================================================================

  Stream<Set<String>> watchFavouriteIds() => select(favourites)
      .watch()
      .map((rows) => rows.map((r) => r.songId).toSet());

  Future<bool> isFavourite(String songId) async {
    final row = await (select(favourites)..where((t) => t.songId.equals(songId)))
        .getSingleOrNull();
    return row != null;
  }

  Future<void> toggleFavourite(String songId) async {
    if (await isFavourite(songId)) {
      await (delete(favourites)..where((t) => t.songId.equals(songId))).go();
    } else {
      await into(favourites).insertOnConflictUpdate(
        Favourite(songId: songId, createdAt: DateTime.now()),
      );
    }
  }

  Future<void> recordRecentlyViewed(String songId, {String? songbookId}) {
    return into(recentSongs).insertOnConflictUpdate(
      RecentSong(
        songId: songId,
        songbookId: songbookId,
        viewedAt: DateTime.now(),
      ),
    );
  }

  Future<List<GlobalSongHit>> recentlyViewed({int limit = 20}) async {
    final rows = await customSelect(
      '''
      select r.song_id,
             coalesce(r.songbook_id, '') as songbook_id,
             s.title,
             coalesce(sb.friendly_name, '') as songbook_name,
             ss.number_in_book
      from recent_songs r
      join songs s on s.id = r.song_id
      left join songbooks sb on sb.id = r.songbook_id
      left join songbook_songs ss
             on ss.song_id = r.song_id and ss.songbook_id = r.songbook_id
      where s.deleted_at is null
      order by r.viewed_at desc
      limit ?
      ''',
      variables: [Variable<int>(limit)],
      readsFrom: {recentSongs, songs, songbooks, songbookSongs},
    ).get();

    return rows
        .map(
          (r) => GlobalSongHit(
            songId: r.read<String>('song_id'),
            songbookId: r.read<String>('songbook_id'),
            songbookName: r.read<String>('songbook_name'),
            title: r.read<String>('title'),
            numberInBook: r.readNullable<int>('number_in_book'),
          ),
        )
        .toList(growable: false);
  }

  // =========================================================================
  // Sync bookkeeping
  // =========================================================================

  /// The raw server timestamp this table was last synced to. See
  /// [SyncStates.lastSyncedAt] for why it is a string.
  Future<String?> lastSyncedAt(String table) async {
    final row = await (select(syncStates)
          ..where((t) => t.syncKey.equals(table)))
        .getSingleOrNull();
    return row?.lastSyncedAt;
  }

  Future<void> setLastSyncedAt(String table, String? value) {
    return into(syncStates).insertOnConflictUpdate(
      SyncState(syncKey: table, lastSyncedAt: value),
    );
  }

  /// Clears every synced table but keeps local-only state (favourites,
  /// recents, downloaded media). Used on sign-out, and when switching account,
  /// so one user's private choir books never linger for the next.
  Future<void> clearSyncedData() async {
    await transaction(() async {
      await delete(lyricLines).go();
      await delete(songVoices).go();
      await delete(songbookSongs).go();
      await delete(songs).go();
      await delete(eventSongbooks).go();
      await delete(events).go();
      await delete(songbooks).go();
      await delete(syncStates).go();
    });
  }

  // =========================================================================
  // Media cache
  // =========================================================================

  /// Every Storage object belonging to a songbook — scores and recordings alike.
  /// This is the work list for "download this songbook for offline use".
  Future<List<String>> mediaPathsForSongbook(String songbookId) async {
    final rows = await customSelect(
      '''
      select s.score_pdf_url as path
      from songbook_songs ss
      join songs s on s.id = ss.song_id
      where ss.songbook_id = ?
        and ss.deleted_at is null
        and s.deleted_at is null
        and s.score_pdf_url is not null
        and s.score_pdf_url <> ''
      union
      select sv.mp3_url as path
      from songbook_songs ss
      join song_voices sv on sv.song_id = ss.song_id
      where ss.songbook_id = ?
        and ss.deleted_at is null
        and sv.deleted_at is null
        and sv.mp3_url is not null
        and sv.mp3_url <> ''
      ''',
      variables: [
        Variable<String>(songbookId),
        Variable<String>(songbookId),
      ],
      readsFrom: {songbookSongs, songs, songVoices},
    ).get();

    return rows.map((r) => r.read<String>('path')).toList(growable: false);
  }

  Future<MediaCache?> cachedMedia(String remotePath) {
    return (select(mediaCaches)..where((t) => t.remotePath.equals(remotePath)))
        .getSingleOrNull();
  }

  Future<void> rememberMedia(
    String remotePath,
    String localPath, {
    int? sizeBytes,
  }) {
    return into(mediaCaches).insertOnConflictUpdate(
      MediaCache(
        remotePath: remotePath,
        localPath: localPath,
        sizeBytes: sizeBytes,
        downloadedAt: DateTime.now(),
      ),
    );
  }

  Future<void> forgetMedia(String remotePath) {
    return (delete(mediaCaches)..where((t) => t.remotePath.equals(remotePath)))
        .go();
  }

  Future<List<MediaCache>> allCachedMedia() => select(mediaCaches).get();
}
