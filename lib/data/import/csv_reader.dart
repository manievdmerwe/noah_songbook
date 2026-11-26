/// A small RFC 4180 CSV reader.
///
/// Hand-written rather than taken from a package for two reasons that both come
/// from the files people actually produce: Excel in a locale where the decimal
/// separator is a comma exports **semicolon**-delimited files, which is the
/// default on a South African Windows install; and it writes a UTF-8 BOM that
/// would otherwise become part of the first column's name. Both are handled
/// here, so a spreadsheet saved as "CSV" works without the user having to know
/// which dialect they saved.
library;

/// One parsed row, keyed by normalised column name.
class CsvRecord {
  const CsvRecord({required this.lineNumber, required this.values});

  /// 1-based line in the source file, so diagnostics can point at it. Counts
  /// physical lines, so a quoted field containing newlines advances it.
  final int lineNumber;

  /// Raw cell values, keyed by normalised column name.
  final Map<String, String> values;

  /// The trimmed value of the first column matching any of [names].
  ///
  /// Aliases are accepted because a spreadsheet column may reasonably be called
  /// "verse" or "stanza", "lyric" or "text".
  String? get(List<String> names) {
    for (final name in names) {
      final value = values[normaliseColumn(name)];
      if (value != null && value.trim().isNotEmpty) return value.trim();
    }
    return null;
  }

  bool has(List<String> names) => get(names) != null;
}

class CsvDocument {
  const CsvDocument({
    required this.columns,
    required this.rows,
    required this.delimiter,
    this.unnamedColumnsWithData = const [],
  });

  /// Normalised column names, in file order.
  final List<String> columns;
  final List<CsvRecord> rows;
  final String delimiter;

  /// 1-based positions of columns whose header is blank but which hold values.
  ///
  /// A blank header drops its whole column, which is right for the trailing
  /// delimiters a spreadsheet leaves behind but is silent data loss when the
  /// column has content — a header cell knocked back to a space takes the
  /// column with it and the file still parses. Reported so a caller can refuse
  /// rather than import a sheet it only partly understood.
  final List<int> unnamedColumnsWithData;

  bool hasColumn(List<String> names) =>
      names.any((n) => columns.contains(normaliseColumn(n)));
}

/// Lower-cases and collapses separators, so `Stanza No`, `stanza_no` and
/// `STANZA-NO` are one column.
String normaliseColumn(String raw) => raw
    .trim()
    .toLowerCase()
    .replaceAll(RegExp(r'[\s\-]+'), '_')
    .replaceAll(RegExp(r'[^a-z0-9_]'), '');

class CsvFormatException implements Exception {
  const CsvFormatException(this.message);
  final String message;
  @override
  String toString() => 'CsvFormatException: $message';
}

class CsvReader {
  const CsvReader._();

  /// Delimiters tried, in order of how likely they are to be the real one.
  static const _candidates = [',', ';', '\t', '|'];

  static CsvDocument parse(String input, {String? delimiter}) {
    final text = _stripBom(input);
    if (text.trim().isEmpty) {
      throw const CsvFormatException('the file is empty');
    }

    final sep = delimiter ?? detectDelimiter(text);
    final records = _split(text, sep);
    if (records.isEmpty) {
      throw const CsvFormatException('the file has no rows');
    }

    final columns =
        records.first.fields.map(normaliseColumn).toList(growable: false);
    if (columns.every((c) => c.isEmpty)) {
      throw const CsvFormatException('the first row must be a header row');
    }

    final rows = <CsvRecord>[];
    final unnamedWithData = <int>{};
    for (final record in records.skip(1)) {
      // A trailing newline, or a blank line in the middle, is not a row.
      if (record.fields.every((f) => f.trim().isEmpty)) continue;

      final values = <String, String>{};
      for (var i = 0; i < columns.length; i++) {
        final column = columns[i];
        if (column.isEmpty) {
          // Note it rather than fix it: an unnamed column cannot be addressed
          // by alias, so the only honest options are to drop it or to refuse
          // the file, and that judgement belongs to the caller.
          if (i < record.fields.length && record.fields[i].trim().isNotEmpty) {
            unnamedWithData.add(i + 1);
          }
          continue;
        }
        values[column] = i < record.fields.length ? record.fields[i] : '';
      }
      rows.add(CsvRecord(lineNumber: record.lineNumber, values: values));
    }

    return CsvDocument(
      columns: columns,
      rows: rows,
      delimiter: sep,
      unnamedColumnsWithData: unnamedWithData.toList()..sort(),
    );
  }

  /// Picks the delimiter that splits the header into the most fields.
  ///
  /// Only the header is considered: a lyric line legitimately contains commas
  /// ("Amazing grace, how sweet the sound"), so counting over the whole file
  /// would let the body outvote the header and mis-split a semicolon file.
  static String detectDelimiter(String text) {
    final header = _firstLogicalLine(_stripBom(text));
    var best = ',';
    var bestCount = 0;
    for (final candidate in _candidates) {
      final count = _countOutsideQuotes(header, candidate);
      if (count > bestCount) {
        best = candidate;
        bestCount = count;
      }
    }
    return best;
  }

  static String _stripBom(String input) =>
      input.startsWith('﻿') ? input.substring(1) : input;

  static String _firstLogicalLine(String text) {
    final end = text.indexOf('\n');
    final line = end == -1 ? text : text.substring(0, end);
    return line.endsWith('\r') ? line.substring(0, line.length - 1) : line;
  }

  static int _countOutsideQuotes(String line, String delimiter) {
    var count = 0;
    var inQuotes = false;
    for (var i = 0; i < line.length; i++) {
      final char = line[i];
      if (char == '"') {
        inQuotes = !inQuotes;
      } else if (!inQuotes && char == delimiter) {
        count++;
      }
    }
    return count;
  }

  static List<_Record> _split(String text, String delimiter) {
    final records = <_Record>[];
    final field = StringBuffer();
    var fields = <String>[];
    var inQuotes = false;
    var line = 1;
    var recordStart = 1;

    void endField() {
      fields.add(field.toString());
      field.clear();
    }

    void endRecord() {
      endField();
      records.add(_Record(lineNumber: recordStart, fields: fields));
      fields = <String>[];
    }

    for (var i = 0; i < text.length; i++) {
      final char = text[i];

      if (inQuotes) {
        if (char == '"') {
          // A doubled quote is a literal quote; a single one closes the field.
          if (i + 1 < text.length && text[i + 1] == '"') {
            field.write('"');
            i++;
          } else {
            inQuotes = false;
          }
        } else {
          if (char == '\n') line++;
          field.write(char);
        }
        continue;
      }

      if (char == '"' && field.isEmpty) {
        inQuotes = true;
      } else if (char == delimiter) {
        endField();
      } else if (char == '\r') {
        // Swallowed; the \n that follows ends the record.
      } else if (char == '\n') {
        endRecord();
        line++;
        recordStart = line;
      } else {
        field.write(char);
      }
    }

    if (inQuotes) {
      throw const CsvFormatException(
        'a quoted field is never closed — check for a stray " character',
      );
    }
    // Anything after the last newline is a final record.
    if (field.isNotEmpty || fields.isNotEmpty) endRecord();

    return records;
  }
}

class _Record {
  const _Record({required this.lineNumber, required this.fields});
  final int lineNumber;
  final List<String> fields;
}
