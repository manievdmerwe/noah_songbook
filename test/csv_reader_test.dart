import 'package:flutter_test/flutter_test.dart';
import 'package:noah_songbook/data/import/csv_reader.dart';

void main() {
  group('delimiter detection', () {
    test('comma', () {
      final doc = CsvReader.parse('title,language,text\nA,en,B\n');
      expect(doc.delimiter, ',');
      expect(doc.columns, ['title', 'language', 'text']);
    });

    test('semicolon, which is what Excel writes in a comma-decimal locale', () {
      final doc = CsvReader.parse('title;language;text\nA;en;B\n');
      expect(doc.delimiter, ';');
      expect(doc.rows.single.get(['text']), 'B');
    });

    test('tab', () {
      final doc = CsvReader.parse('title\tlanguage\ttext\nA\ten\tB\n');
      expect(doc.delimiter, '\t');
      expect(doc.columns.length, 3);
    });

    test('a lyric full of commas does not outvote a semicolon header', () {
      // Counting delimiters across the whole file would pick ',' here, and
      // every row would be mangled.
      const csv = 'title;language;text\n'
          'Amazing Grace;en;Amazing grace, how sweet the sound, it saved me\n'
          'Amazing Grace;en;That saved a wretch, poor wretch, like me\n';
      final doc = CsvReader.parse(csv);
      expect(doc.delimiter, ';');
      expect(doc.rows.first.get(['text']),
          'Amazing grace, how sweet the sound, it saved me');
    });
  });

  group('quoting', () {
    test('a quoted field keeps its delimiters', () {
      final doc = CsvReader.parse('title,text\nA,"one, two, three"\n');
      expect(doc.rows.single.get(['text']), 'one, two, three');
    });

    test('a doubled quote is a literal quote', () {
      final doc = CsvReader.parse('title,text\nA,"he said ""grace"""\n');
      expect(doc.rows.single.get(['text']), 'he said "grace"');
    });

    test('a quoted field may span lines, and line numbers keep up', () {
      const csv = 'title,text\n'
          'A,"first\nsecond"\n'
          'B,after\n';
      final doc = CsvReader.parse(csv);

      expect(doc.rows.first.get(['text']), 'first\nsecond');
      expect(doc.rows.first.lineNumber, 2);
      // The embedded newline must be counted, or every later diagnostic points
      // at the wrong row.
      expect(doc.rows.last.lineNumber, 4);
    });

    test('an unclosed quote is reported, not silently swallowed', () {
      expect(
        () => CsvReader.parse('title,text\nA,"never closed\n'),
        throwsA(isA<CsvFormatException>()),
      );
    });
  });

  group('real-world untidiness', () {
    test('a UTF-8 BOM does not become part of the first column name', () {
      final doc = CsvReader.parse('﻿title,language\nA,en\n');
      expect(doc.columns.first, 'title');
      expect(doc.hasColumn(['title']), isTrue);
    });

    test('CRLF line endings', () {
      final doc = CsvReader.parse('title,text\r\nA,B\r\nC,D\r\n');
      expect(doc.rows.length, 2);
      expect(doc.rows.last.get(['text']), 'D');
    });

    test('column names are matched loosely', () {
      final doc = CsvReader.parse('Song Title,Stanza No,LYRIC\nA,1,B\n');
      expect(doc.columns, ['song_title', 'stanza_no', 'lyric']);
      expect(doc.rows.single.get(['Stanza No']), '1');
      expect(doc.rows.single.get(['stanza_no']), '1');
    });

    test('aliases are tried in order and blanks are skipped', () {
      final doc = CsvReader.parse('verse,stanza,text\n,3,B\n');
      // `verse` exists but is empty, so `stanza` answers.
      expect(doc.rows.single.get(['verse', 'stanza']), '3');
    });

    test('blank and trailing lines are not rows', () {
      final doc = CsvReader.parse('title,text\nA,B\n\n\nC,D\n\n');
      expect(doc.rows.length, 2);
    });

    test('a short row is padded rather than throwing', () {
      final doc = CsvReader.parse('title,language,text\nA,en\n');
      expect(doc.rows.single.get(['text']), isNull);
      expect(doc.rows.single.get(['title']), 'A');
    });

    test('an empty file is rejected with a readable message', () {
      expect(() => CsvReader.parse('   \n'),
          throwsA(isA<CsvFormatException>()));
    });
  });
}
