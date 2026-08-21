import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noah_songbook/data/local/app_database.dart';
import 'package:noah_songbook/data/remote/catalog_api.dart';
import 'package:noah_songbook/data/repositories/sync_repository.dart';
import 'package:supabase/supabase.dart';

/// Runs the real sync against the real backend, as a guest.
///
/// This is the one seam unit tests cannot cover: [SyncRepository] maps PostgREST
/// JSON into drift rows by column name, so a renamed or retyped column compiles
/// fine and fails only at runtime. Pointing it at the live project is what
/// proves the mapping matches the deployed schema.
///
/// Skipped unless credentials are supplied, so `flutter test` stays offline and
/// deterministic by default:
///
/// ```powershell
/// flutter test test/live_sync_test.dart `
///   --dart-define=SUPABASE_URL=https://YOUR-PROJECT.supabase.co `
///   --dart-define=SUPABASE_ANON_KEY=YOUR-ANON-KEY
/// ```
///
/// Uses `package:supabase` rather than `supabase_flutter`: no platform channels,
/// so it needs no Flutter binding and no session storage.
const _url = String.fromEnvironment('SUPABASE_URL');
const _anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

void main() {
  final configured = _url.isNotEmpty && _anonKey.isNotEmpty;

  group(
    'live guest sync',
    () {
      late AppDatabase db;
      late SupabaseClient client;
      late SyncResult result;

      setUpAll(() async {
        db = AppDatabase(NativeDatabase.memory());
        client = SupabaseClient(_url, _anonKey);
        result = await SyncRepository(db, CatalogApi(client)).syncAll();
      });

      tearDownAll(() async {
        await db.close();
        await client.dispose();
      });

      test('completes without error', () {
        expect(result.error, isNull, reason: 'sync reported: ${result.error}');
        expect(result.succeeded, isTrue);
        expect(result.rowsWritten, greaterThan(0));
      });

      test('a guest pulls exactly the public hymnal', () async {
        final books = await db.watchSongbooks().first;

        // RLS decides this, not the client: the private choir books must never
        // reach a device with no session.
        expect(books.length, 1);
        expect(books.single.friendlyName, 'NOAH Standard Hymnal');
        expect(books.single.isDefaultHymnal, isTrue);
        expect(books.single.isPublic, isTrue);
        expect(books.single.songCount, 10);
      });

      test('the guest landing screen has a book to show', () async {
        expect((await db.defaultHymnal())?.friendlyName, 'NOAH Standard Hymnal');
      });

      test('song rows survive the round trip with their metadata', () async {
        final hymnal = await db.defaultHymnal();
        final songs = await db.watchSongbookSongs(hymnal!.id).first;

        expect(songs.length, 10);
        expect(songs.first.numberInBook, 1);
        expect(songs.first.title, 'Amazing Grace');

        final detail = await db.songDetail(songs.first.songId,
            songbookId: hymnal.id);
        expect(detail!.numberInBook, 1);
        expect(detail.musicalSummary, isNotNull);
        expect(detail.languages, isNotEmpty);
        expect(detail.voices, isNotEmpty);
      });

      test('lyrics arrive in several languages, refrain marked', () async {
        final hymnal = await db.defaultHymnal();
        final songs = await db.watchSongbookSongs(hymnal!.id).first;
        final detail = await db.songDetail(songs.first.songId);

        expect(detail!.languages.length, greaterThanOrEqualTo(2));
        final stanzas =
            await db.watchStanzas(detail.songId, detail.languages.first.id).first;
        expect(stanzas, isNotEmpty);
        expect(stanzas.any((s) => s.isRefrain), isTrue,
            reason: 'the seed gives every hymn a refrain');
      });

      test('searching by number and by name both resolve', () async {
        final hymnal = await db.defaultHymnal();

        final byNumber =
            await db.watchSongbookSongs(hymnal!.id, query: '1').first;
        expect(byNumber.map((s) => s.numberInBook), containsAll([1, 10]));

        final byName =
            await db.watchSongbookSongs(hymnal.id, query: 'amazing').first;
        expect(byName.single.title, 'Amazing Grace');
      });

      test('events are skipped rather than failing the run', () {
        // A guest has no policy granting event rows. Whether that surfaces as
        // zero rows or as a refusal depends on the grants, and either way the
        // rest of the sync must have completed — which the first test asserts.
        expect(result.succeeded, isTrue);
      });

      test('a second sync is a cheap no-op', () async {
        final again = await SyncRepository(db, CatalogApi(client)).syncAll();
        expect(again.succeeded, isTrue);
        // Everything already landed and nothing changed server-side, so the
        // delta cursor should mean no rows are rewritten.
        expect(again.rowsWritten, 0);
      });
    },
    skip: configured
        ? null
        : 'set SUPABASE_URL and SUPABASE_ANON_KEY via --dart-define to run',
  );
}
