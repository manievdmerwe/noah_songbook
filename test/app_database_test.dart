// drift exports an `isNull` expression builder that collides with the matcher
// of the same name; the matcher is what this file wants.
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noah_songbook/data/local/app_database.dart';

/// Exercises the hand-written SQL in [AppDatabase] against a real SQLite engine.
///
/// The fixture mirrors the shape of `supabase/04_seed.sql` — most importantly
/// that Amazing Grace is #1 in the hymnal and #7 in the choir book, which is the
/// case a per-song number could not express and which "search by number" has to
/// resolve per book.
void main() {
  late AppDatabase db;

  final now = DateTime.utc(2026, 8, 20, 10, 37);

  // ids kept short and legible; only their distinctness matters
  const hymnal = 'book-hymnal';
  const choir = 'book-choir';
  const gone = 'book-deleted';
  const amazing = 'song-amazing';
  const abide = 'song-abide';
  const silent = 'song-silent';
  const en = 'lang-en';
  const af = 'lang-af';

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());

    Future<void> ins<T extends Table, D>(TableInfo<T, D> t, Insertable<D> row) =>
        db.into(t).insert(row);

    await ins(db.languages,
        Language(id: en, code: 'en', name: 'English', nativeName: 'English', sortOrder: 1));
    await ins(db.languages,
        Language(id: af, code: 'af', name: 'Afrikaans', nativeName: 'Afrikaans', sortOrder: 2));

    await ins(db.voiceParts,
        VoicePart(id: 'vp-full', code: 'full', name: 'Full accompaniment', sortOrder: 1));
    await ins(db.voiceParts,
        VoicePart(id: 'vp-sop', code: 'soprano', name: 'Soprano', sortOrder: 2));
    await ins(db.voiceParts,
        VoicePart(id: 'vp-alto', code: 'alto', name: 'Alto', sortOrder: 3));

    await ins(db.songbookTypes,
        SongbookType(id: 'st-hymnal', code: 'hymnal', name: 'Hymnal'));
    await ins(db.songbookTypes,
        SongbookType(id: 'st-choir', code: 'community_choir', name: 'Community choir book'));

    Song song(String id, String title, int number, {String? score}) => Song(
          id: id,
          canonicalNumber: number,
          title: title,
          titleNormalized: title.toLowerCase(),
          keySignature: 'G',
          tempoBpm: 72,
          timeSignature: '3/4',
          scorePdfUrl: score,
          updatedAt: now,
        );

    await ins(db.songs, song(amazing, 'Amazing Grace', 1, score: 'scores/amazing-grace.pdf'));
    await ins(db.songs, song(abide, 'Abide With Me', 2));
    await ins(db.songs, song(silent, 'Silent Night', 10));

    Songbook book(
      String id,
      String name, {
      required bool isDefault,
      required String typeId,
      DateTime? deletedAt,
    }) =>
        Songbook(
          id: id,
          churchId: 'church-1',
          songbookTypeId: typeId,
          friendlyName: name,
          isPublic: isDefault,
          isDefaultHymnal: isDefault,
          updatedAt: now,
          deletedAt: deletedAt,
        );

    await ins(db.songbooks,
        book(hymnal, 'NOAH Standard Hymnal', isDefault: true, typeId: 'st-hymnal'));
    await ins(db.songbooks,
        book(choir, 'Bethlehem Choir Book', isDefault: false, typeId: 'st-choir'));
    // A withdrawn book: soft-deleted rows arrive through delta sync and must be
    // filtered out of every read, not just hidden on one screen.
    await ins(
      db.songbooks,
      book(gone, 'Withdrawn Book',
          isDefault: false, typeId: 'st-choir', deletedAt: now),
    );

    Future<void> place(String book, String song, int number, int position) => ins(
          db.songbookSongs,
          SongbookSong(
            songbookId: book,
            songId: song,
            numberInBook: number,
            numberInBookText: '$number',
            position: position,
            updatedAt: now,
          ),
        );

    await place(hymnal, amazing, 1, 0);
    await place(hymnal, abide, 2, 1);
    await place(hymnal, silent, 10, 2);
    // The same hymn, a different number in a different book.
    await place(choir, amazing, 7, 0);
    await place(choir, abide, 12, 1);
    await place(gone, silent, 3, 0);

    Future<void> line(
      String song,
      String lang,
      int stanza,
      int number,
      String text, {
      bool refrain = false,
    }) =>
        ins(
          db.lyricLines,
          LyricLine(
            id: '$song-$lang-$stanza-$number',
            songId: song,
            languageId: lang,
            stanzaNumber: stanza,
            lineNumber: number,
            lineText: text,
            isRefrain: refrain,
            updatedAt: now,
          ),
        );

    await line(amazing, en, 1, 1, 'Amazing grace, how sweet the sound');
    await line(amazing, en, 1, 2, 'That saved a wretch like me');
    await line(amazing, en, 2, 1, 'Through many dangers, toils and snares');
    // stanza 0 + is_refrain marks the chorus; it must not sort above stanza 1
    await line(amazing, en, 0, 1, 'Praise God, praise God', refrain: true);
    await line(amazing, af, 1, 1, 'Genade onbeskryflik groot');
    await line(silent, en, 1, 1, 'Silent night, holy night');

    await ins(
      db.songVoices,
      SongVoice(
        id: 'sv-full',
        songId: amazing,
        voicePartId: 'vp-full',
        mp3Url: 'audio/amazing-grace/full.mp3',
        isDefault: true,
        updatedAt: now,
      ),
    );
    await ins(
      db.songVoices,
      SongVoice(
        id: 'sv-sop',
        songId: amazing,
        voicePartId: 'vp-sop',
        mp3Url: 'audio/amazing-grace/soprano.mp3',
        isDefault: false,
        updatedAt: now,
      ),
    );
    // Recorded voice part with no file yet: the row exists, the audio does not.
    await ins(
      db.songVoices,
      SongVoice(
        id: 'sv-alto',
        songId: amazing,
        voicePartId: 'vp-alto',
        isDefault: false,
        updatedAt: now,
      ),
    );

    await ins(
      db.events,
      Event(
        id: 'ev-sunday',
        churchId: 'church-1',
        name: 'Sunday Service',
        eventType: 'standard',
        recurrenceRule: 'FREQ=WEEKLY;BYDAY=SU',
        updatedAt: now,
      ),
    );
    await ins(
      db.events,
      Event(
        id: 'ev-apostle',
        churchId: 'church-1',
        name: 'Apostle Service',
        eventType: 'special',
        startsAt: DateTime.utc(2026, 9, 6, 9),
        location: 'Pretoria',
        updatedAt: now,
      ),
    );
    await ins(db.eventSongbooks,
        EventSongbook(eventId: 'ev-apostle', songbookId: choir, position: 0, updatedAt: now));
    await ins(db.eventSongbooks,
        EventSongbook(eventId: 'ev-apostle', songbookId: hymnal, position: 1, updatedAt: now));
  });

  tearDown(() => db.close());

  group('songbook list', () {
    test('counts songs, hides withdrawn books, and puts the hymnal first', () async {
      final books = await db.watchSongbooks().first;

      expect(books.map((b) => b.friendlyName),
          ['NOAH Standard Hymnal', 'Bethlehem Choir Book']);
      expect(books.first.isDefaultHymnal, isTrue);
      expect(books.first.songCount, 3);
      expect(books.last.songCount, 2);
      // Joined from songbook_type, which the sync mirrors separately.
      expect(books.first.typeCode, 'hymnal');
    });

    test('a withdrawn song stops being counted', () async {
      // Songs are removed by soft delete, so this is how a withdrawn hymn
      // arrives on an already-synced device. The count must agree with the list
      // the user then sees, or the hymnal advertises a song that is not there.
      await (db.update(db.songs)..where((t) => t.id.equals(silent)))
          .write(SongsCompanion(deletedAt: Value(now)));

      final listed = await db.watchSongbookSongs(hymnal).first;
      final counted = (await db.watchSongbooks().first)
          .firstWhere((b) => b.id == hymnal)
          .songCount;

      expect(listed.length, 2);
      expect(counted, listed.length);
    });

    test('defaultHymnal finds the guest landing book', () async {
      final book = await db.defaultHymnal();
      expect(book?.id, hymnal);
    });
  });

  group('song list', () {
    test('orders by number in THIS book', () async {
      final songs = await db.watchSongbookSongs(hymnal).first;
      expect(songs.map((s) => s.numberInBook), [1, 2, 10]);

      final choirSongs = await db.watchSongbookSongs(choir).first;
      expect(choirSongs.map((s) => s.numberInBook), [7, 12]);
    });

    test('a typed number prefix-matches the number in this book', () async {
      final hits = await db.watchSongbookSongs(hymnal, query: '1').first;
      // 1 and 10 both start with "1"; 2 does not.
      expect(hits.map((s) => s.numberInBook), [1, 10]);
    });

    test('anything else substring-matches the title, case-insensitively', () async {
      final hits = await db.watchSongbookSongs(hymnal, query: 'GRACE').first;
      expect(hits.single.title, 'Amazing Grace');
    });

    test('flags which songs have a score and a recording', () async {
      final songs = await db.watchSongbookSongs(hymnal).first;
      final byTitle = {for (final s in songs) s.title: s};

      expect(byTitle['Amazing Grace']!.hasScore, isTrue);
      expect(byTitle['Amazing Grace']!.hasAudio, isTrue);
      expect(byTitle['Abide With Me']!.hasScore, isFalse);
      expect(byTitle['Abide With Me']!.hasAudio, isFalse);
    });
  });

  group('cross-songbook search', () {
    test('labels each hit with the book it came from, hymnal first', () async {
      final hits = await db.searchAllSongbooks('amazing');

      expect(hits.length, 2);
      expect(hits.first.songbookName, 'NOAH Standard Hymnal');
      expect(hits.first.numberInBook, 1);
      expect(hits.last.songbookName, 'Bethlehem Choir Book');
      expect(hits.last.numberInBook, 7);
    });

    test('a number resolves per book, not per song', () async {
      final hits = await db.searchAllSongbooks('7');
      expect(hits.single.songbookName, 'Bethlehem Choir Book');
      expect(hits.single.title, 'Amazing Grace');
    });

    test('an empty query returns nothing rather than everything', () async {
      expect(await db.searchAllSongbooks('   '), isEmpty);
    });

    test('withdrawn books never appear', () async {
      final hits = await db.searchAllSongbooks('silent');
      expect(hits.map((h) => h.songbookName), ['NOAH Standard Hymnal']);
    });
  });

  group('song detail', () {
    test('takes its number from the book it was opened in', () async {
      final fromHymnal = await db.songDetail(amazing, songbookId: hymnal);
      expect(fromHymnal!.numberInBook, 1);

      final fromChoir = await db.songDetail(amazing, songbookId: choir);
      expect(fromChoir!.numberInBook, 7);
    });

    test('"also in" excludes the current book and carries the other number',
        () async {
      final detail = await db.songDetail(amazing, songbookId: hymnal);
      expect(detail!.alsoIn.map((b) => b.friendlyName), ['Bethlehem Choir Book']);
      expect(detail.alsoIn.single.numberInBook, 7);
    });

    test('opened with no book context, every book is listed', () async {
      final detail = await db.songDetail(amazing);
      expect(detail!.numberInBook, isNull);
      expect(detail.alsoIn.length, 2);
    });

    test('offers only languages the song actually has lyrics in', () async {
      final amazingDetail = await db.songDetail(amazing);
      expect(amazingDetail!.languages.map((l) => l.code), ['en', 'af']);

      // The fixture for the "no lyrics in this language" path.
      final silentDetail = await db.songDetail(silent);
      expect(silentDetail!.languages.map((l) => l.code), ['en']);
    });

    test('orders voices by part and picks the flagged default', () async {
      final detail = await db.songDetail(amazing);
      expect(detail!.voices.map((v) => v.voicePartCode),
          ['full', 'soprano', 'alto']);
      expect(detail.defaultVoice?.voicePartCode, 'full');
      // The alto row exists but has no file.
      expect(detail.voices.last.isAvailable, isFalse);
      expect(detail.musicalSummary, 'G · 72 bpm · 3/4');
    });

    test('a song that is not there resolves to null, not an exception', () async {
      expect(await db.songDetail('no-such-song'), isNull);
    });
  });

  group('lyrics', () {
    test('renders stanzas in order with the refrain last', () async {
      final stanzas = await db.watchStanzas(amazing, en).first;

      expect(stanzas.map((s) => s.stanzaNumber), [1, 2, 0]);
      expect(stanzas.first.lines.length, 2);
      expect(stanzas.last.isRefrain, isTrue);
      expect(stanzas.last.lines.single, 'Praise God, praise God');
    });

    test('switching language switches the text', () async {
      final afrikaans = await db.watchStanzas(amazing, af).first;
      expect(afrikaans.single.lines.single, 'Genade onbeskryflik groot');
    });
  });

  group('events', () {
    test('dated events come first, undated recurring ones last', () async {
      final list = await db.watchEvents().first;
      expect(list.map((e) => e.name), ['Apostle Service', 'Sunday Service']);
      expect(list.first.location, 'Pretoria');
      expect(list.last.recurrenceRule, 'FREQ=WEEKLY;BYDAY=SU');
    });

    test('attached songbooks come back in their configured order', () async {
      final books = await db.songbooksForEvent('ev-apostle');
      expect(books.map((b) => b.friendlyName),
          ['Bethlehem Choir Book', 'NOAH Standard Hymnal']);
    });
  });

  group('favourites and recents', () {
    test('toggling is idempotent in both directions', () async {
      expect(await db.isFavourite(amazing), isFalse);
      await db.toggleFavourite(amazing);
      expect(await db.watchFavouriteIds().first, {amazing});
      await db.toggleFavourite(amazing);
      expect(await db.watchFavouriteIds().first, isEmpty);
    });

    test('recently viewed keeps the book context and its number', () async {
      await db.recordRecentlyViewed(amazing, songbookId: choir);
      final recents = await db.recentlyViewed();

      expect(recents.single.title, 'Amazing Grace');
      expect(recents.single.songbookName, 'Bethlehem Choir Book');
      expect(recents.single.numberInBook, 7);
    });

    test('a song viewed with no book context still resolves', () async {
      await db.recordRecentlyViewed(silent);
      final recents = await db.recentlyViewed();
      // coalesced to empty strings rather than crashing on a null read
      expect(recents.single.songbookId, '');
      expect(recents.single.songbookName, '');
      expect(recents.single.numberInBook, isNull);
    });
  });

  group('offline media', () {
    test('collects every score and recording in a book, without duplicates',
        () async {
      final paths = await db.mediaPathsForSongbook(hymnal);

      expect(
        paths..sort(),
        [
          'audio/amazing-grace/full.mp3',
          'audio/amazing-grace/soprano.mp3',
          'scores/amazing-grace.pdf',
        ],
      );
      // The alto row has a null mp3_url and must not appear as a download.
      expect(paths.where((p) => p.contains('alto')), isEmpty);
    });

    test('remembering, finding and forgetting a downloaded file', () async {
      await db.rememberMedia('audio/x.mp3', '/tmp/x.mp3', sizeBytes: 2048);

      expect((await db.cachedMedia('audio/x.mp3'))?.localPath, '/tmp/x.mp3');
      expect((await db.allCachedMedia()).single.sizeBytes, 2048);

      await db.forgetMedia('audio/x.mp3');
      expect(await db.cachedMedia('audio/x.mp3'), isNull);
    });
  });

  group('sync cursor', () {
    test('keeps the server timestamp exactly, to the microsecond', () async {
      // Drift stores DateTime as whole seconds. Holding the cursor as a DateTime
      // therefore truncated it, and `updated_at > cursor` then re-matched every
      // row written in that same second — so every sync re-pulled the entire
      // catalogue and the delta never converged.
      const fromServer = '2026-08-20T10:37:28.123456+00:00';
      await db.setLastSyncedAt('song', fromServer);

      expect(await db.lastSyncedAt('song'), fromServer);
    });
  });

  group('sign-out', () {
    test('clears synced content but keeps this device\'s own state', () async {
      await db.toggleFavourite(amazing);
      await db.recordRecentlyViewed(amazing, songbookId: hymnal);
      await db.rememberMedia('audio/x.mp3', '/tmp/x.mp3');
      await db.setLastSyncedAt('song', now.toIso8601String());

      await db.clearSyncedData();

      // One user's private choir books must not linger for the next person.
      expect(await db.watchSongbooks().first, isEmpty);
      expect(await db.watchEvents().first, isEmpty);
      expect(await db.songDetail(amazing), isNull);
      expect(await db.lastSyncedAt('song'), isNull);

      // Downloads and favourites are this device's, not the account's.
      expect(await db.watchFavouriteIds().first, {amazing});
      expect((await db.allCachedMedia()).length, 1);
    });
  });
}
