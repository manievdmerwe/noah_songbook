import 'package:supabase_flutter/supabase_flutter.dart';

import '../local/app_database.dart';
import '../remote/catalog_api.dart';

/// Outcome of a sync attempt, so the UI can distinguish "up to date" from
/// "offline, showing cached data" — two states that look identical otherwise.
class SyncResult {
  const SyncResult({
    required this.rowsWritten,
    required this.succeeded,
    this.error,
    this.skippedTables = const [],
  });

  final int rowsWritten;
  final bool succeeded;
  final Object? error;

  /// Tables the caller's role may not read at all, and which were therefore
  /// passed over. Not an error: a guest has no grant on `event`, by design.
  final List<String> skippedTables;

  bool get failed => !succeeded;
}

/// Pulls the catalogue from Supabase into the local SQLite mirror.
///
/// Strategy: delta by `updated_at`. Each mirrored table keeps its own
/// high-water mark in `sync_states`, so an interrupted sync resumes rather than
/// restarting, and a table that never changes costs one empty request.
///
/// Deletions arrive as rows with `deleted_at` set — which is exactly why the
/// backend soft-deletes. A hard `DELETE` is invisible to a delta pull, and an
/// offline client would keep showing a withdrawn song indefinitely.
class SyncRepository {
  SyncRepository(this._db, this._api);

  final AppDatabase _db;
  final CatalogApi _api;

  static const int _pageSize = 1000;

  /// Ordered so referenced rows land before the rows that point at them.
  /// Nothing enforces foreign keys locally, but a song list assembled
  /// mid-sync looks less odd this way.
  List<_SyncStep> get _steps => [
        _SyncStep('language', _upsertLanguages),
        _SyncStep('voice_part', _upsertVoiceParts),
        _SyncStep('songbook_type', _upsertSongbookTypes),
        _SyncStep('song', _upsertSongs),
        _SyncStep('songbook', _upsertSongbooks),
        _SyncStep('songbook_song', _upsertSongbookSongs),
        _SyncStep('lyric_line', _upsertLyricLines),
        _SyncStep('song_voice', _upsertSongVoices),
        _SyncStep('event', _upsertEvents),
        _SyncStep('event_songbook', _upsertEventSongbooks),
      ];

  /// Syncs every table. [force] discards the high-water marks and re-pulls
  /// everything, which is what to do after a role change — a promoted user can
  /// suddenly see books that a delta pull would never mention, because their
  /// `updated_at` has not moved.
  Future<SyncResult> syncAll({bool force = false}) async {
    var written = 0;
    final skipped = <String>[];
    Object? failure;

    for (final step in _steps) {
      try {
        written += await _syncTable(step, force: force);
      } catch (error) {
        // A table this role has no grant on is skipped, not failed — and
        // crucially, the tables AFTER it still sync. A guest cannot read
        // `event` at all, so aborting there would have made every table
        // following it unreachable for guests purely because of list order.
        if (_isNotPermitted(error)) {
          skipped.add(step.table);
          continue;
        }
        // Anything else — offline, a table that does not exist, a malformed row
        // — stops the run: the remaining requests would almost certainly fail
        // the same way. Cached data stays valid and readable, so this is
        // reported rather than thrown.
        failure = error;
        break;
      }
    }

    return SyncResult(
      rowsWritten: written,
      succeeded: failure == null,
      error: failure,
      skippedTables: skipped,
    );
  }

  /// Whether [error] means "your role may not read this table", as opposed to a
  /// table that is missing or a network that is down.
  ///
  /// Deliberately narrow: PostgREST reports an unapplied schema as `PGRST205`,
  /// which must stay a real failure rather than being silently skipped.
  static bool _isNotPermitted(Object error) {
    if (error is! PostgrestException) return false;
    // 42501 is Postgres' insufficient_privilege. PostgREST surfaces a missing
    // grant as HTTP 401/403, and reports the status in `code` when there is no
    // SQL state to report.
    return error.code == '42501' ||
        error.code == '401' ||
        error.code == '403' ||
        error.message.toLowerCase().contains('permission denied');
  }

  Future<int> _syncTable(_SyncStep step, {required bool force}) async {
    final since = force ? null : await _db.lastSyncedAt(step.table);

    var offset = 0;
    var written = 0;
    // Tracked as a pair: compared as a DateTime, stored as the server's own
    // string. Storing anything reformatted loses precision and stalls the delta.
    DateTime? newestAt;
    String? newestRaw;

    while (true) {
      final rows = await _api.fetchDelta(
        step.table,
        since: since,
        offset: offset,
        limit: _pageSize,
      );
      if (rows.isEmpty) break;

      await step.upsert(rows);
      written += rows.length;

      for (final row in rows) {
        final raw = row['updated_at'];
        if (raw is! String) continue;
        final updated = _dateTime(raw);
        if (updated == null) continue;
        if (newestAt == null || updated.isAfter(newestAt)) {
          newestAt = updated;
          newestRaw = raw;
        }
      }

      offset += rows.length;
      if (rows.length < _pageSize) break;
    }

    // Only advance the mark once every page landed, so a mid-sync failure
    // replays from the previous mark instead of skipping rows.
    if (newestRaw != null) {
      await _db.setLastSyncedAt(step.table, newestRaw);
    }
    return written;
  }

  /// Drops the mirror and its marks. Called on sign-out so one user's private
  /// choir books cannot linger on a shared device for the next person.
  Future<void> reset() => _db.clearSyncedData();

  // =========================================================================
  // JSON -> drift row mapping
  // =========================================================================

  Future<void> _upsertLanguages(List<Map<String, dynamic>> rows) {
    final values = rows
        .map(
          (r) => Language(
            id: r['id'] as String,
            code: r['code'] as String,
            name: r['name'] as String,
            nativeName: r['native_name'] as String?,
            sortOrder: _int(r['sort_order']) ?? 100,
          ),
        )
        .toList();
    return _db.batch((b) => b.insertAllOnConflictUpdate(_db.languages, values));
  }

  Future<void> _upsertVoiceParts(List<Map<String, dynamic>> rows) {
    final values = rows
        .map(
          (r) => VoicePart(
            id: r['id'] as String,
            code: r['code'] as String,
            name: r['name'] as String,
            sortOrder: _int(r['sort_order']) ?? 100,
          ),
        )
        .toList();
    return _db
        .batch((b) => b.insertAllOnConflictUpdate(_db.voiceParts, values));
  }

  Future<void> _upsertSongbookTypes(List<Map<String, dynamic>> rows) {
    final values = rows
        .map(
          (r) => SongbookType(
            id: r['id'] as String,
            code: r['code'] as String,
            name: r['name'] as String,
          ),
        )
        .toList();
    return _db
        .batch((b) => b.insertAllOnConflictUpdate(_db.songbookTypes, values));
  }

  Future<void> _upsertSongs(List<Map<String, dynamic>> rows) {
    final values = rows.map((r) {
      final title = r['title'] as String;
      return Song(
        id: r['id'] as String,
        churchId: r['church_id'] as String?,
        canonicalNumber: _int(r['canonical_number']),
        userAssignedNumber: r['user_assigned_number'] as String?,
        title: title,
        // Pre-computed so search never lower-cases a column at query time.
        titleNormalized: title.toLowerCase(),
        genre: r['genre'] as String?,
        category: r['category'] as String?,
        keySignature: r['key_signature'] as String?,
        tempoBpm: _int(r['tempo_bpm']),
        timeSignature: r['time_signature'] as String?,
        scorePdfUrl: r['score_pdf_url'] as String?,
        updatedAt: _dateTimeOrNow(r['updated_at']),
        deletedAt: _dateTime(r['deleted_at']),
      );
    }).toList();
    return _db.batch((b) => b.insertAllOnConflictUpdate(_db.songs, values));
  }

  Future<void> _upsertSongbooks(List<Map<String, dynamic>> rows) {
    final values = rows
        .map(
          (r) => Songbook(
            id: r['id'] as String,
            churchId: r['church_id'] as String?,
            songbookTypeId: r['songbook_type_id'] as String,
            ownerCommunityId: r['owner_community_id'] as String?,
            friendlyName: r['friendly_name'] as String,
            description: r['description'] as String?,
            coverUrl: r['cover_url'] as String?,
            isPublic: _bool(r['is_public']),
            isDefaultHymnal: _bool(r['is_default_hymnal']),
            updatedAt: _dateTimeOrNow(r['updated_at']),
            deletedAt: _dateTime(r['deleted_at']),
          ),
        )
        .toList();
    return _db.batch((b) => b.insertAllOnConflictUpdate(_db.songbooks, values));
  }

  Future<void> _upsertSongbookSongs(List<Map<String, dynamic>> rows) {
    final values = rows.map((r) {
      final number = _int(r['number_in_book']);
      return SongbookSong(
        songbookId: r['songbook_id'] as String,
        songId: r['song_id'] as String,
        numberInBook: number,
        // Text form so the search box can prefix-match a typed number.
        numberInBookText: number?.toString(),
        position: _int(r['position']),
        updatedAt: _dateTimeOrNow(r['updated_at']),
        deletedAt: _dateTime(r['deleted_at']),
      );
    }).toList();
    return _db
        .batch((b) => b.insertAllOnConflictUpdate(_db.songbookSongs, values));
  }

  Future<void> _upsertLyricLines(List<Map<String, dynamic>> rows) {
    final values = rows
        .map(
          (r) => LyricLine(
            id: r['id'] as String,
            songId: r['song_id'] as String,
            languageId: r['language_id'] as String,
            stanzaNumber: _int(r['stanza_number']) ?? 1,
            lineNumber: _int(r['line_number']) ?? 1,
            lineText: r['line_text'] as String,
            isRefrain: _bool(r['is_refrain']),
            updatedAt: _dateTimeOrNow(r['updated_at']),
            deletedAt: _dateTime(r['deleted_at']),
          ),
        )
        .toList();
    return _db.batch((b) => b.insertAllOnConflictUpdate(_db.lyricLines, values));
  }

  Future<void> _upsertSongVoices(List<Map<String, dynamic>> rows) {
    final values = rows
        .map(
          (r) => SongVoice(
            id: r['id'] as String,
            songId: r['song_id'] as String,
            voicePartId: r['voice_part_id'] as String,
            mp3Url: r['mp3_url'] as String?,
            durationMs: _int(r['duration_ms']),
            isDefault: _bool(r['is_default']),
            updatedAt: _dateTimeOrNow(r['updated_at']),
            deletedAt: _dateTime(r['deleted_at']),
          ),
        )
        .toList();
    return _db.batch((b) => b.insertAllOnConflictUpdate(_db.songVoices, values));
  }

  Future<void> _upsertEvents(List<Map<String, dynamic>> rows) {
    final values = rows
        .map(
          (r) => Event(
            id: r['id'] as String,
            churchId: r['church_id'] as String,
            name: r['name'] as String,
            eventType: r['event_type'] as String? ?? 'standard',
            recurrenceRule: r['recurrence_rule'] as String?,
            startsAt: _dateTime(r['starts_at']),
            endsAt: _dateTime(r['ends_at']),
            location: r['location'] as String?,
            updatedAt: _dateTimeOrNow(r['updated_at']),
            deletedAt: _dateTime(r['deleted_at']),
          ),
        )
        .toList();
    return _db.batch((b) => b.insertAllOnConflictUpdate(_db.events, values));
  }

  Future<void> _upsertEventSongbooks(List<Map<String, dynamic>> rows) {
    final values = rows
        .map(
          (r) => EventSongbook(
            eventId: r['event_id'] as String,
            songbookId: r['songbook_id'] as String,
            position: _int(r['position']),
            updatedAt: _dateTimeOrNow(r['updated_at']),
            deletedAt: _dateTime(r['deleted_at']),
          ),
        )
        .toList();
    return _db
        .batch((b) => b.insertAllOnConflictUpdate(_db.eventSongbooks, values));
  }

  // =========================================================================
  // Coercion helpers. PostgREST returns JSON, so numbers can arrive as int or
  // double and booleans occasionally as strings.
  // =========================================================================

  static int? _int(Object? value) => switch (value) {
        null => null,
        final int v => v,
        final num v => v.toInt(),
        final String v => int.tryParse(v),
        _ => null,
      };

  static bool _bool(Object? value) => switch (value) {
        final bool v => v,
        final String v => v == 'true' || v == 't' || v == '1',
        final num v => v != 0,
        _ => false,
      };

  static DateTime? _dateTime(Object? value) {
    if (value == null) return null;
    if (value is DateTime) return value.toUtc();
    return DateTime.tryParse(value as String)?.toUtc();
  }

  static DateTime _dateTimeOrNow(Object? value) =>
      _dateTime(value) ?? DateTime.now().toUtc();
}

typedef _Upsert = Future<void> Function(List<Map<String, dynamic>> rows);

class _SyncStep {
  const _SyncStep(this.table, this.upsert);

  /// Remote table name; also the key under which the high-water mark is stored.
  final String table;
  final _Upsert upsert;
}
