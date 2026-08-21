// ignore_for_file: avoid_print
//
// This is a command-line tool, not app code: printing IS its user interface.

import 'dart:io';

import 'package:noah_songbook/data/import/lyric_import.dart';
import 'package:supabase/supabase.dart';

import 'cli.dart';

/// Imports real hymn lyrics from a spreadsheet into Supabase.
///
///     dart run tools/import_songs.dart --file lyrics.csv
///     dart run tools/import_songs.dart --file lyrics.csv --apply
///
/// **It reports without writing unless you pass `--apply`.** The words a
/// congregation sings from are not something to overwrite by accident, and a
/// dry run costs nothing.
///
/// Credentials come from the environment or the command line:
///
///     SUPABASE_URL, SUPABASE_ANON_KEY, IMPORTER_EMAIL, IMPORTER_PASSWORD
///     --url= --key= --email= --password=
///
/// It signs in as a real user and relies on RLS, rather than using a
/// `service_role` key. Importing the standard hymnal means writing canonical
/// songs (`church_id is null`), which only a `system_user` may do — so use the
/// system administrator account. A `super_user` can import their own church's
/// songs.
Future<void> main(List<String> arguments) async {
  final args = CliArgs.parse(arguments);
  if (args.help) {
    print(_usage);
    return;
  }

  final path = args.value('file');
  if (path == null) {
    fail('--file is required. $_usage');
  }
  final file = File(path);
  if (!file.existsSync()) fail('no such file: $path');

  // ---------------------------------------------------------------------------
  // 1. Read and validate the sheet. Nothing touches the network until it is
  //    clean, so a typo costs a second rather than a half-written hymnal.
  // ---------------------------------------------------------------------------
  print('Reading $path');
  final plan = LyricImporter.parse(
    file.readAsStringSync(),
    delimiter: args.value('delimiter'),
  );

  _printIssues(plan.issues);
  if (plan.hasErrors) {
    fail('${plan.errors.length} error(s) in the sheet — nothing was written');
  }
  if (plan.songs.isEmpty) fail('the sheet described no songs');

  print('  ${plan.songs.length} song(s), ${plan.lineCount} lyric line(s), '
      'languages: ${plan.languages.join(', ')}');

  // ---------------------------------------------------------------------------
  // 2. Sign in.
  // ---------------------------------------------------------------------------
  final session = await connect(args);
  final client = session.client;

  // ---------------------------------------------------------------------------
  // 3. Resolve languages and songs by name, so the sheet can speak in codes
  //    and titles rather than uuids.
  // ---------------------------------------------------------------------------
  final languageRows = await client.from('language').select('id, code');
  final languageIds = {
    for (final row in languageRows)
      (row['code'] as String).toLowerCase(): row['id'] as String,
  };

  final unknownLanguages = plan.languages
      .where((code) => !languageIds.containsKey(code))
      .toList()
    ..sort();
  if (unknownLanguages.isNotEmpty) {
    fail('unknown language code(s): ${unknownLanguages.join(', ')}. '
        'Known: ${(languageIds.keys.toList()..sort()).join(', ')}. '
        'Add the language to public.language first.');
  }

  final songRows = await client
      .from('song')
      .select('id, title, canonical_number, church_id')
      .isFilter('deleted_at', null);

  final byNumber = <int, List<Map<String, dynamic>>>{};
  final byTitle = <String, List<Map<String, dynamic>>>{};
  for (final row in songRows) {
    final number = row['canonical_number'] as int?;
    if (number != null) (byNumber[number] ??= []).add(row);
    (byTitle[fold(row['title'] as String)] ??= []).add(row);
  }

  final resolved = <SongSource, String>{};
  final missing = <SongSource>[];
  final ambiguous = <String>[];

  for (final song in plan.songs) {
    var candidates = song.canonicalNumber != null
        ? (byNumber[song.canonicalNumber] ?? const [])
        : const <Map<String, dynamic>>[];
    if (candidates.isEmpty && song.title != null) {
      candidates = byTitle[fold(song.title!)] ?? const [];
    }

    if (candidates.isEmpty) {
      missing.add(song);
      continue;
    }
    if (candidates.length > 1) {
      // Two churches may legitimately have a hymn of the same name, and
      // canonical songs share the namespace with church-specific ones. Picking
      // one silently would write a congregation's words onto another's song.
      final canonical =
          candidates.where((c) => c['church_id'] == null).toList();
      if (canonical.length == 1) {
        resolved[song] = canonical.single['id'] as String;
        continue;
      }
      ambiguous.add(
        '${song.label} matches ${candidates.length} songs: '
        '${candidates.map((c) => '${c['title']} (church ${c['church_id'] ?? 'canonical'})').join('; ')}',
      );
      continue;
    }
    resolved[song] = candidates.single['id'] as String;
  }

  if (ambiguous.isNotEmpty) {
    print('');
    print('Ambiguous songs:');
    for (final message in ambiguous) {
      print('  $message');
    }
    fail('${ambiguous.length} song(s) matched more than one row. Add a '
        'number column so each row names exactly one song.');
  }

  if (missing.isNotEmpty && !args.flag('create-missing')) {
    print('');
    print('Not found in the database:');
    for (final song in missing) {
      print('  ${song.label}');
    }
    fail('${missing.length} song(s) not found. Pass --create-missing to '
        'create them, or correct the titles/numbers in the sheet.');
  }

  // ---------------------------------------------------------------------------
  // 4. Work out what would change, per song.
  // ---------------------------------------------------------------------------
  final apply = args.flag('apply');
  print('');
  print(apply ? 'Applying changes:' : 'Dry run — nothing will be written:');

  var inserted = 0, updated = 0, unchanged = 0, removed = 0, created = 0;

  for (final song in plan.songs) {
    var songId = resolved[song];

    if (songId == null) {
      // --create-missing: a song with no church is canonical, which only a
      // system_user may create; RLS enforces that, so it is not re-checked here.
      final payload = <String, dynamic>{
        'title': song.title ?? 'Untitled',
        'canonical_number': song.canonicalNumber,
        'church_id': args.value('church'),
        'key_signature': song.keySignature,
        'tempo_bpm': song.tempoBpm,
        'time_signature': song.timeSignature,
        'category': song.category,
        'genre': song.genre,
      }..removeWhere((_, v) => v == null);

      if (apply) {
        final row =
            await client.from('song').insert(payload).select('id').single();
        songId = row['id'] as String;
      }
      created++;
      print('  + create ${song.label}');
      if (!apply) {
        // Without an id there is nothing to diff against; the lines would all
        // be inserts.
        print('      ${song.lineCount} lyric line(s) would follow');
        continue;
      }
    } else if (song.keySignature != null ||
        song.tempoBpm != null ||
        song.timeSignature != null ||
        song.category != null ||
        song.genre != null) {
      final payload = <String, dynamic>{
        'key_signature': song.keySignature,
        'tempo_bpm': song.tempoBpm,
        'time_signature': song.timeSignature,
        'category': song.category,
        'genre': song.genre,
      }..removeWhere((_, v) => v == null);
      if (apply && payload.isNotEmpty) {
        await client.from('song').update(payload).eq('id', songId);
      }
    }

    final existing = await client
        .from('lyric_line')
        .select('id, language_id, stanza_number, line_number, line_text, '
            'is_refrain, deleted_at')
        .eq('song_id', songId!);

    // Only languages the sheet mentions are touched. Importing an Afrikaans
    // sheet must not wipe the English words.
    final touched = {for (final c in song.languages) languageIds[c]!};

    final existingByPosition = <String, Map<String, dynamic>>{};
    for (final row in existing) {
      final languageId = row['language_id'] as String;
      if (!touched.contains(languageId)) continue;
      existingByPosition[
              '$languageId|${row['stanza_number']}|${row['line_number']}'] =
          row;
    }

    final rows = <Map<String, dynamic>>[];
    final keptPositions = <String>{};
    var songInserted = 0, songUpdated = 0, songUnchanged = 0;

    for (final entry in song.lyrics.entries) {
      final languageId = languageIds[entry.key]!;
      for (final line in entry.value) {
        final position =
            '$languageId|${line.stanzaNumber}|${line.lineNumber}';
        keptPositions.add(position);
        final current = existingByPosition[position];

        if (current != null &&
            current['line_text'] == line.text &&
            current['is_refrain'] == line.isRefrain &&
            current['deleted_at'] == null) {
          songUnchanged++;
          continue;
        }

        current == null ? songInserted++ : songUpdated++;
        rows.add({
          'song_id': songId,
          'language_id': languageId,
          'stanza_number': line.stanzaNumber,
          'line_number': line.lineNumber,
          'line_text': line.text,
          'is_refrain': line.isRefrain,
          // Explicitly clears a previous soft delete, so re-importing a line
          // that was removed brings it back rather than leaving a tombstone.
          'deleted_at': null,
        });
      }
    }

    final strays = existingByPosition.entries
        .where((e) =>
            !keptPositions.contains(e.key) && e.value['deleted_at'] == null)
        .map((e) => e.value['id'] as String)
        .toList();

    if (apply) {
      if (rows.isNotEmpty) {
        await client.from('lyric_line').upsert(
              rows,
              onConflict: 'song_id,language_id,stanza_number,line_number',
            );
      }
      if (strays.isNotEmpty) {
        // Soft delete, so offline devices learn the line is gone. A hard delete
        // is invisible to a delta pull.
        await client
            .from('lyric_line')
            .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
            .inFilter('id', strays);
      }
    }

    inserted += songInserted;
    updated += songUpdated;
    unchanged += songUnchanged;
    removed += strays.length;

    final parts = [
      if (songInserted > 0) '$songInserted new',
      if (songUpdated > 0) '$songUpdated changed',
      if (songUnchanged > 0) '$songUnchanged unchanged',
      if (strays.isNotEmpty) '${strays.length} removed',
    ];
    print('  ${song.label}: ${song.lineCount} line(s) across '
        '${song.languages.join('/')}'
        '${parts.isEmpty ? '' : ' — ${parts.join(', ')}'}');

    await _placeInBooks(client, song, songId, apply: apply);
  }

  print('');
  print('${apply ? 'Wrote' : 'Would write'}: $inserted new, $updated changed, '
      '$removed removed, $unchanged already correct'
      '${created > 0 ? ', $created song(s) created' : ''}');
  if (!apply) {
    print('Re-run with --apply to write it.');
  }

  await client.dispose();
}

/// Attaches the song to any songbook the sheet named, with its number in that
/// book. Missing books are reported rather than created: a songbook is a
/// deliberate thing with an owner and a type, not a side effect of an import.
Future<void> _placeInBooks(
  SupabaseClient client,
  SongSource song,
  String songId, {
  required bool apply,
}) async {
  for (final placement in song.placements) {
    final book = await client
        .from('songbook')
        .select('id, friendly_name')
        .eq('friendly_name', placement.bookName)
        .maybeSingle();

    if (book == null) {
      print('      ! songbook "${placement.bookName}" not found — '
          'placement skipped');
      continue;
    }

    if (apply) {
      await client.from('songbook_song').upsert({
        'songbook_id': book['id'],
        'song_id': songId,
        'number_in_book': placement.numberInBook,
        'deleted_at': null,
      }, onConflict: 'songbook_id,song_id');
    }
    print('      in "${placement.bookName}"'
        '${placement.numberInBook == null ? '' : ' as #${placement.numberInBook}'}');
  }
}

void _printIssues(List<ImportIssue> issues) {
  for (final issue in issues) {
    print('  ${issue.isError ? 'ERROR' : 'warning'}: $issue');
  }
}

const _usage = '''
Usage: dart run tools/import_songs.dart --file <sheet.csv> [options]

  --file=PATH         the spreadsheet to import (CSV, any of , ; tab | )
  --apply             actually write; without it, reports and changes nothing
  --create-missing    create songs the sheet names that do not exist yet
  --church=UUID       church for created songs; omit for canonical (hymnal) songs
  --delimiter=CHAR    force the delimiter instead of detecting it
  --url= --key=       Supabase URL and anon key (or SUPABASE_URL/SUPABASE_ANON_KEY)
  --email= --password= account to sign in as (or IMPORTER_EMAIL/IMPORTER_PASSWORD)

Columns (aliases accepted, order and case do not matter):
  song/title | number   which song the row belongs to
  language/lang         BCP-47 code, e.g. en, af, zu
  stanza/verse          a number, or R/refrain/chorus for the chorus
  line                  optional; file order is used when absent
  text/lyric            the words
  refrain               optional true/yes/1
  key, tempo, time, category, genre    optional song metadata
  book, number_in_book                 optional placement in a songbook
''';
