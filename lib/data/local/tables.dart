import 'package:drift/drift.dart';

// ============================================================================
// Local SQLite mirror of the Supabase schema.
//
// This is the read source for EVERY list and lyric screen, so the UI never
// blocks on the network. SyncRepository fills it by pulling rows where
// updated_at > last_sync.
//
// Only the tables the app actually reads are mirrored. The org hierarchy
// (apostleship..member) is not cached: it is needed rarely, and only by
// super_users picking a share target, so those reads go straight to Supabase.
//
// All ids are TEXT because Postgres uuid has no native SQLite equivalent.
// Every mirrored table keeps updatedAt and deletedAt so delta sync works and
// so removals actually propagate to offline clients.
// ============================================================================

/// Mixin for the sync bookkeeping columns every mirrored table carries.
mixin _Synced on Table {
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
}

// ---------------------------------------------------------------------------
// Global lookups
// ---------------------------------------------------------------------------

class Languages extends Table {
  TextColumn get id => text()();
  TextColumn get code => text()();
  TextColumn get name => text()();
  TextColumn get nativeName => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(100))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class VoiceParts extends Table {
  TextColumn get id => text()();
  TextColumn get code => text()();
  TextColumn get name => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(100))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SongbookTypes extends Table {
  TextColumn get id => text()();
  TextColumn get code => text()();
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// Songbooks
// ---------------------------------------------------------------------------

class Songbooks extends Table with _Synced {
  TextColumn get id => text()();
  TextColumn get churchId => text().nullable()();
  TextColumn get songbookTypeId => text()();
  TextColumn get ownerCommunityId => text().nullable()();
  TextColumn get friendlyName => text()();
  TextColumn get description => text().nullable()();
  TextColumn get coverUrl => text().nullable()();
  BoolColumn get isPublic => boolean().withDefault(const Constant(false))();
  BoolColumn get isDefaultHymnal =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Songs extends Table with _Synced {
  TextColumn get id => text()();
  TextColumn get churchId => text().nullable()();
  IntColumn get canonicalNumber => integer().nullable()();
  TextColumn get userAssignedNumber => text().nullable()();
  TextColumn get title => text()();

  /// Lower-cased [title], written on upsert. Search does `LIKE '%q%'` against
  /// this so it never has to lower-case a column at query time.
  ///
  /// Deliberately NOT SQLite FTS5: FTS is unavailable in some WASM builds, and
  /// a hymnal is a few thousand rows, where a scan over an indexed TEXT column
  /// is already instant. Revisit only if the corpus grows by orders of
  /// magnitude.
  TextColumn get titleNormalized => text()();

  TextColumn get genre => text().nullable()();
  TextColumn get category => text().nullable()();
  TextColumn get keySignature => text().nullable()();
  IntColumn get tempoBpm => integer().nullable()();
  TextColumn get timeSignature => text().nullable()();
  TextColumn get scorePdfUrl => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The songbook <-> song join. Carries [numberInBook], which is the number as
/// printed in THIS book — the same song is #1 in the hymnal and #7 in a choir
/// book.
class SongbookSongs extends Table with _Synced {
  TextColumn get songbookId => text()();
  TextColumn get songId => text()();
  IntColumn get numberInBook => integer().nullable()();

  /// [numberInBook] as text, written on upsert. Lets the search box do prefix
  /// matching — typing "1" offers 1, 10, 12, 100 — which integer comparison
  /// cannot express without awkward range arithmetic.
  TextColumn get numberInBookText => text().nullable()();

  IntColumn get position => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {songbookId, songId};
}

class LyricLines extends Table with _Synced {
  TextColumn get id => text()();
  TextColumn get songId => text()();
  TextColumn get languageId => text()();

  /// 0 together with [isRefrain] marks the refrain; see docs/DATA_MODEL.md.
  IntColumn get stanzaNumber => integer()();
  IntColumn get lineNumber => integer()();
  TextColumn get lineText => text()();
  BoolColumn get isRefrain => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SongVoices extends Table with _Synced {
  TextColumn get id => text()();
  TextColumn get songId => text()();
  TextColumn get voicePartId => text()();
  TextColumn get mp3Url => text().nullable()();
  IntColumn get durationMs => integer().nullable()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ---------------------------------------------------------------------------
// Events
// ---------------------------------------------------------------------------

class Events extends Table with _Synced {
  TextColumn get id => text()();
  TextColumn get churchId => text()();
  TextColumn get name => text()();

  /// 'standard' | 'special'
  TextColumn get eventType => text()();
  TextColumn get recurrenceRule => text().nullable()();
  DateTimeColumn get startsAt => dateTime().nullable()();
  DateTimeColumn get endsAt => dateTime().nullable()();
  TextColumn get location => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class EventSongbooks extends Table with _Synced {
  TextColumn get eventId => text()();
  TextColumn get songbookId => text()();
  IntColumn get position => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {eventId, songbookId};
}

// ---------------------------------------------------------------------------
// Local-only tables (never synced upward)
// ---------------------------------------------------------------------------

/// One row per mirrored table, holding the high-water mark for delta sync.
///
/// The key column is `syncKey`. Both obvious names are taken: drift reserves
/// `tableName` for overriding a table's SQL name, and `entityName` is a member
/// of drift's own `TableInfo`, so either produces an invalid override.
class SyncStates extends Table {
  TextColumn get syncKey => text()();

  /// High-water mark as the raw ISO-8601 timestamp the server sent, NOT a
  /// [DateTime].
  ///
  /// Drift stores DateTime as unix *seconds*, which silently truncated the
  /// microseconds off the cursor. `updated_at > cursor` then re-matched every
  /// row written in that same second, so the client re-downloaded the whole
  /// catalogue on every sync and the delta never converged. Keeping the server's
  /// own string preserves full precision and is what PostgREST wants back in the
  /// filter anyway, so nothing is parsed or formatted in between.
  TextColumn get lastSyncedAt => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {syncKey};
}

class Favourites extends Table {
  TextColumn get songId => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {songId};
}

/// Backs "recently viewed", and lets the app reopen where the user left off.
class RecentSongs extends Table {
  TextColumn get songId => text()();
  TextColumn get songbookId => text().nullable()();
  DateTimeColumn get viewedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {songId};
}

/// Maps a Supabase Storage object path to a downloaded file on this device, so
/// scores and recordings keep working with no signal.
class MediaCaches extends Table {
  /// Storage object path, e.g. `audio/amazing-grace/full.mp3`.
  TextColumn get remotePath => text()();
  TextColumn get localPath => text()();
  IntColumn get sizeBytes => integer().nullable()();
  DateTimeColumn get downloadedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {remotePath};
}
