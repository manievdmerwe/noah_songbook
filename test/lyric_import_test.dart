import 'package:flutter_test/flutter_test.dart';
import 'package:noah_songbook/data/import/lyric_import.dart';

void main() {
  group('a plain sheet', () {
    const csv = '''
title,language,stanza,text
Amazing Grace,en,1,"Amazing grace, how sweet the sound"
Amazing Grace,en,1,That saved a wretch like me
Amazing Grace,en,R,Praise God
Amazing Grace,en,2,"Through many dangers, toils and snares"
Amazing Grace,af,1,Genade onbeskryflik groot
Abide With Me,en,1,Abide with me
''';

    test('groups rows into songs and languages', () {
      final plan = LyricImporter.parse(csv);

      expect(plan.hasErrors, isFalse, reason: plan.errors.join('\n'));
      expect(plan.songs.map((s) => s.title),
          ['Abide With Me', 'Amazing Grace']);
      expect(plan.languages, {'en', 'af'});
      expect(plan.lineCount, 6);
    });

    test('numbers lines within a stanza from file order', () {
      final plan = LyricImporter.parse(csv);
      final amazing = plan.songs.firstWhere((s) => s.title == 'Amazing Grace');
      final english = amazing.lyrics['en']!;

      final stanza1 = english.where((l) => l.stanzaNumber == 1).toList();
      expect(stanza1.map((l) => l.lineNumber), [1, 2]);
      expect(stanza1.first.text, 'Amazing grace, how sweet the sound');

      // A second stanza restarts at line 1 — the position is (stanza, line).
      final stanza2 = english.where((l) => l.stanzaNumber == 2).single;
      expect(stanza2.lineNumber, 1);
    });

    test('"R" in the stanza column becomes stanza 0, flagged as refrain', () {
      final plan = LyricImporter.parse(csv);
      final amazing = plan.songs.firstWhere((s) => s.title == 'Amazing Grace');
      final refrain =
          amazing.lyrics['en']!.where((l) => l.isRefrain).single;

      // docs/DATA_MODEL.md: stanza 0 + is_refrain is the convention the UI
      // relies on to render the chorus after each verse.
      expect(refrain.stanzaNumber, 0);
      expect(refrain.text, 'Praise God');
    });

    test('each language keeps its own stanza numbering', () {
      final plan = LyricImporter.parse(csv);
      final amazing = plan.songs.firstWhere((s) => s.title == 'Amazing Grace');
      expect(amazing.lyrics['af']!.single.stanzaNumber, 1);
      expect(amazing.lyrics['af']!.single.lineNumber, 1);
    });
  });

  group('column flexibility', () {
    test('accepts verse/lyric/song naming', () {
      final plan = LyricImporter.parse(
        'Song,Lang,Verse,Lyric\nAmazing Grace,EN,1,Amazing grace\n',
      );
      expect(plan.hasErrors, isFalse, reason: plan.errors.join('\n'));
      expect(plan.songs.single.title, 'Amazing Grace');
      // Language codes are folded, so EN and en are one language.
      expect(plan.songs.single.lyrics.keys, ['en']);
    });

    test('an explicit line column wins over file order', () {
      final plan = LyricImporter.parse(
        'title,language,stanza,line,text\n'
        'A,en,1,2,second\n'
        'A,en,1,1,first\n',
      );
      final lines = plan.songs.single.lyrics['en']!;
      expect(lines.map((l) => l.lineNumber), [2, 1]);
    });

    test('a refrain column marks the refrain without moving the stanza', () {
      final plan = LyricImporter.parse(
        'title,language,stanza,refrain,text\nA,en,3,yes,Chorus line\n',
      );
      final line = plan.songs.single.lyrics['en']!.single;
      expect(line.isRefrain, isTrue);
      expect(line.stanzaNumber, 3);
    });

    test('reads song metadata and book placement from any row', () {
      final plan = LyricImporter.parse(
        'title,language,stanza,text,key,tempo,time,book,number_in_book\n'
        'Amazing Grace,en,1,Amazing grace,G,72,3/4,NOAH Standard Hymnal,1\n'
        'Amazing Grace,en,1,how sweet,,,,Bethlehem Choir Book,7\n',
      );
      final song = plan.songs.single;

      expect(song.keySignature, 'G');
      expect(song.tempoBpm, 72);
      expect(song.timeSignature, '3/4');
      expect(song.placements.map((p) => p.bookName),
          ['NOAH Standard Hymnal', 'Bethlehem Choir Book']);
      // The same hymn is #1 in the hymnal and #7 in the choir book.
      expect(song.placements.last.numberInBook, 7);
    });

    test('tolerates a spreadsheet writing integers as 1.0', () {
      final plan = LyricImporter.parse(
        'number,title,language,stanza,text\n1.0,A,en,2.0,words\n',
      );
      expect(plan.songs.single.canonicalNumber, 1);
      expect(plan.songs.single.lyrics['en']!.single.stanzaNumber, 2);
    });

    test('identifies songs by number when there is one', () {
      // Two spellings of the title, one number: still one song.
      final plan = LyricImporter.parse(
        'number,title,language,stanza,text\n'
        '1,Amazing Grace,en,1,line one\n'
        '1,amazing grace,en,2,line two\n',
      );
      expect(plan.songs.length, 1);
      expect(plan.songs.single.lyrics['en']!.length, 2);
    });
  });

  group('validation', () {
    test('a missing lyric column is an error naming what was found', () {
      final plan = LyricImporter.parse('title,language,stanza\nA,en,1\n');
      expect(plan.hasErrors, isTrue);
      expect(plan.errors.single.message, contains('no lyric column'));
      expect(plan.errors.single.message, contains('title'));
    });

    test('a missing language column is an error', () {
      final plan = LyricImporter.parse('title,stanza,text\nA,1,words\n');
      expect(plan.errors.single.message, contains('no language column'));
    });

    test('a missing song column is an error', () {
      final plan = LyricImporter.parse('language,stanza,text\nen,1,words\n');
      expect(plan.errors.single.message, contains('no song column'));
    });

    // The failure this guards against was silent: a spreadsheet whose "number"
    // header had been knocked back to a space still had a title column, so it
    // validated, imported, and gave every song a null canonical_number —
    // merging distinct hymns that shared a title and splitting one hymn whose
    // rows named it differently per language.
    test('a blank header over a populated column is an error, not a drop', () {
      final plan = LyricImporter.parse(
        ' ,title,language,stanza,text\n'
        '1,A,en,1,words\n',
      );
      expect(plan.hasErrors, isTrue);
      expect(plan.errors.single.message, contains('column 1'));
      expect(plan.errors.single.message, contains('blank header'));
      expect(plan.errors.single.message, contains('number'));
    });

    test('a blank header over an empty column is ignored', () {
      // Excel leaves a trailing delimiter behind constantly; refusing that
      // would reject half the sheets people actually produce.
      final plan = LyricImporter.parse(
        'number,title,language,stanza,text,\n'
        '1,A,en,1,words,\n',
      );
      expect(plan.hasErrors, isFalse);
      expect(plan.songs.single.canonicalNumber, 1);
    });

    test('two rows claiming the same position is an error, with both rows', () {
      final plan = LyricImporter.parse(
        'title,language,stanza,line,text\n'
        'A,en,1,1,first\n'
        'A,en,1,1,also first\n',
      );
      expect(plan.hasErrors, isTrue);
      final message = plan.errors.single.toString();
      expect(message, contains('duplicate position'));
      expect(message, contains('row 3'));
      expect(message, contains('row 2'));
    });

    test('an unparseable stanza is an error, not a silent default', () {
      final plan = LyricImporter.parse(
        'title,language,stanza,text\nA,en,first verse,words\n',
      );
      expect(plan.hasErrors, isTrue);
      expect(plan.errors.single.message, contains('neither a number nor'));
    });

    test('rows with no song are skipped with a warning', () {
      final plan = LyricImporter.parse(
        'title,language,stanza,text\n,en,1,orphan line\nA,en,1,kept\n',
      );
      expect(plan.hasErrors, isFalse);
      expect(plan.issues.single.message, contains('no song title or number'));
      expect(plan.lineCount, 1);
    });

    test('a metadata-only row contributes metadata, not an empty lyric', () {
      final plan = LyricImporter.parse(
        'title,language,stanza,text,key\n'
        'A,en,1,,G\n'
        'A,en,1,real words,\n',
      );
      expect(plan.hasErrors, isFalse);
      expect(plan.songs.single.keySignature, 'G');
      expect(plan.songs.single.lyrics['en']!.single.text, 'real words');
    });

    test('a song with no lyrics at all is reported', () {
      final plan = LyricImporter.parse(
        'title,language,stanza,text,key\nA,,,,G\n',
      );
      expect(plan.songs.single.lyrics, isEmpty);
      expect(plan.issues.map((i) => i.message).join(' '),
          contains('no lyric lines'));
    });

    test('an empty file is one readable error rather than a crash', () {
      final plan = LyricImporter.parse('');
      expect(plan.hasErrors, isTrue);
      expect(plan.songs, isEmpty);
    });
  });

  test('a semicolon-delimited export works without being told', () {
    final plan = LyricImporter.parse(
      'title;language;stanza;text\n'
      'Amazing Grace;en;1;"Amazing grace, how sweet the sound"\n',
    );
    expect(plan.hasErrors, isFalse, reason: plan.errors.join('\n'));
    expect(plan.songs.single.lyrics['en']!.single.text,
        'Amazing grace, how sweet the sound');
  });
}
