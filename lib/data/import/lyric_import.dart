/// Turns a spreadsheet of lyrics into a validated plan, with no I/O.
///
/// Kept separate from `tools/import_songs.dart` so the parsing and validation —
/// which is where the mistakes will be — can be tested without a database.
///
/// The grain is one row per **line of lyric**, matching `lyric_line` exactly.
/// Column names are matched loosely and by alias, because a spreadsheet built by
/// hand will say "verse" or "lyric" as readily as "stanza" or "text".
library;

import 'csv_reader.dart';

// Accepted column names, most specific first.
const _titleColumns = ['title', 'song', 'song_title', 'hymn', 'hymn_title', 'name'];
const _numberColumns = [
  'number', 'song_number', 'canonical_number', 'hymn_number', 'no'
];
const _languageColumns = ['language', 'lang', 'language_code', 'lang_code'];
const _stanzaColumns = [
  'stanza', 'verse', 'stanza_no', 'verse_no', 'stanza_number', 'verse_number'
];
const _lineColumns = ['line', 'line_no', 'line_number', 'seq', 'order'];
const _textColumns = ['text', 'lyric', 'lyrics', 'line_text', 'words'];
const _refrainColumns = ['refrain', 'is_refrain', 'chorus'];
const _keyColumns = ['key', 'key_signature'];
const _tempoColumns = ['tempo', 'tempo_bpm', 'bpm'];
const _timeColumns = ['time', 'time_signature', 'metre', 'meter'];
const _categoryColumns = ['category'];
const _genreColumns = ['genre'];
const _bookColumns = ['book', 'songbook', 'songbook_name'];
const _bookNumberColumns = ['number_in_book', 'book_number', 'no_in_book'];

/// Words that mean "this block is the refrain" in the stanza column.
const _refrainWords = ['r', 'ref', 'refrain', 'chorus', 'koor', 'kor'];

enum IssueLevel { error, warning }

class ImportIssue {
  const ImportIssue(this.level, this.message, {this.lineNumber});

  final IssueLevel level;
  final String message;
  final int? lineNumber;

  bool get isError => level == IssueLevel.error;

  @override
  String toString() =>
      lineNumber == null ? message : 'row $lineNumber: $message';
}

class LyricLineSource {
  const LyricLineSource({
    required this.stanzaNumber,
    required this.lineNumber,
    required this.text,
    required this.isRefrain,
    required this.sourceRow,
  });

  final int stanzaNumber;
  final int lineNumber;
  final String text;
  final bool isRefrain;

  /// Row in the CSV this came from, for diagnostics.
  final int sourceRow;
}

/// Where a song sits in a songbook, if the sheet says.
class BookPlacement {
  const BookPlacement({required this.bookName, this.numberInBook});

  final String bookName;
  final int? numberInBook;
}

class SongSource {
  SongSource({required this.sourceRow, this.title, this.canonicalNumber});

  final int sourceRow;
  String? title;
  int? canonicalNumber;

  String? keySignature;
  int? tempoBpm;
  String? timeSignature;
  String? category;
  String? genre;

  final List<BookPlacement> placements = [];

  /// Lyric lines by lower-cased language code.
  final Map<String, List<LyricLineSource>> lyrics = {};

  int get lineCount => lyrics.values.fold(0, (sum, l) => sum + l.length);

  List<String> get languages => lyrics.keys.toList(growable: false);

  /// How this song will be looked up in the database.
  String get label => canonicalNumber != null
      ? '#$canonicalNumber ${title ?? ''}'.trim()
      : (title ?? '(untitled)');
}

class ImportPlan {
  const ImportPlan({required this.songs, required this.issues});

  final List<SongSource> songs;
  final List<ImportIssue> issues;

  List<ImportIssue> get errors => issues.where((i) => i.isError).toList();
  bool get hasErrors => errors.isNotEmpty;

  int get lineCount => songs.fold(0, (sum, s) => sum + s.lineCount);

  Set<String> get languages =>
      songs.expand((s) => s.languages).toSet();
}

class LyricImporter {
  const LyricImporter._();

  /// Parses [csv] into a plan. Never throws for bad *content* — problems come
  /// back as issues so the whole sheet can be reported in one pass instead of
  /// one error per run.
  static ImportPlan parse(String csv, {String? delimiter}) {
    final issues = <ImportIssue>[];

    final CsvDocument doc;
    try {
      doc = CsvReader.parse(csv, delimiter: delimiter);
    } on CsvFormatException catch (e) {
      return ImportPlan(
        songs: const [],
        issues: [ImportIssue(IssueLevel.error, e.message)],
      );
    }

    if (doc.unnamedColumnsWithData.isNotEmpty) {
      // Caught before the column checks below, because this is exactly what
      // makes those checks miss: lose the "number" header and the sheet still
      // has a title, so it validates, imports, and silently gives every song a
      // null canonical_number — merging songs by title instead of by number.
      final many = doc.unnamedColumnsWithData.length > 1;
      issues.add(ImportIssue(
        IssueLevel.error,
        'column${many ? 's' : ''} ${doc.unnamedColumnsWithData.join(', ')} '
        '${many ? 'have blank headers' : 'has a blank header'} but '
        '${many ? 'contain' : 'contains'} data, so '
        '${many ? 'they were' : 'it was'} dropped. Name the header cell'
        '${many ? 's' : ''} — if this is the song number, the column must be '
        'called one of: ${_numberColumns.join(', ')}',
      ));
    }
    if (!doc.hasColumn(_textColumns)) {
      issues.add(ImportIssue(
        IssueLevel.error,
        'no lyric column found. Expected one of: ${_textColumns.join(', ')}. '
        'Found: ${doc.columns.join(', ')}',
      ));
    }
    if (!doc.hasColumn(_titleColumns) && !doc.hasColumn(_numberColumns)) {
      issues.add(const ImportIssue(
        IssueLevel.error,
        'no song column found. Expected a title (or song) column, or a number '
        'column, so each row can be attached to a song',
      ));
    }
    if (!doc.hasColumn(_languageColumns)) {
      issues.add(const ImportIssue(
        IssueLevel.error,
        'no language column found. Every lyric line belongs to a language — '
        'the same hymn exists in several',
      ));
    }
    if (issues.any((i) => i.isError)) {
      return ImportPlan(songs: const [], issues: issues);
    }

    final songs = <String, SongSource>{};
    // Tracks the next implicit line number per song/language/stanza, used when
    // the sheet has no line column: file order is the order of the verse.
    final nextLine = <String, int>{};
    // Detects two rows claiming the same position.
    final seen = <String, int>{};

    for (final row in doc.rows) {
      final text = row.get(_textColumns);
      final language = row.get(_languageColumns)?.toLowerCase();
      final title = row.get(_titleColumns);
      final number = _parseInt(row.get(_numberColumns));

      if (title == null && number == null) {
        issues.add(ImportIssue(IssueLevel.warning,
            'no song title or number — row skipped',
            lineNumber: row.lineNumber));
        continue;
      }

      final songKey = number != null ? 'n:$number' : 't:${_fold(title!)}';
      final song = songs.putIfAbsent(
        songKey,
        () => SongSource(
            sourceRow: row.lineNumber, title: title, canonicalNumber: number),
      );

      // Later rows may carry information the first one lacked.
      song.title ??= title;
      song.canonicalNumber ??= number;
      if (title != null && song.title != null && _fold(song.title!) != _fold(title)) {
        issues.add(ImportIssue(
          IssueLevel.warning,
          'song ${song.label} is also called "$title" here; keeping '
          '"${song.title}"',
          lineNumber: row.lineNumber,
        ));
      }

      song.keySignature ??= row.get(_keyColumns);
      song.tempoBpm ??= _parseInt(row.get(_tempoColumns));
      song.timeSignature ??= row.get(_timeColumns);
      song.category ??= row.get(_categoryColumns);
      song.genre ??= row.get(_genreColumns);

      final bookName = row.get(_bookColumns);
      if (bookName != null &&
          !song.placements.any((p) => p.bookName == bookName)) {
        song.placements.add(BookPlacement(
          bookName: bookName,
          numberInBook: _parseInt(row.get(_bookNumberColumns)),
        ));
      }

      if (language == null) {
        issues.add(ImportIssue(IssueLevel.warning,
            'no language — row skipped', lineNumber: row.lineNumber));
        continue;
      }
      if (text == null) {
        // Not an error: a metadata-only row (title, key, tempo, book) is a
        // reasonable way to describe a song whose words come later.
        continue;
      }

      final rawStanza = row.get(_stanzaColumns);
      final refrainByWord =
          rawStanza != null && _refrainWords.contains(_fold(rawStanza));
      final refrainByColumn = _parseBool(row.get(_refrainColumns));

      final int stanza;
      if (refrainByWord) {
        // The convention from docs/DATA_MODEL.md: stanza 0 marks the refrain.
        stanza = 0;
      } else {
        final parsed = _parseInt(rawStanza);
        if (rawStanza != null && parsed == null) {
          issues.add(ImportIssue(
            IssueLevel.error,
            'stanza "$rawStanza" is neither a number nor a refrain marker '
            '(${_refrainWords.join('/')})',
            lineNumber: row.lineNumber,
          ));
          continue;
        }
        stanza = parsed ?? 1;
      }
      final isRefrain = refrainByWord || refrainByColumn || stanza == 0;

      final counterKey = '$songKey|$language|$stanza';
      final explicitLine = _parseInt(row.get(_lineColumns));
      final lineNo = explicitLine ?? (nextLine[counterKey] ?? 0) + 1;
      nextLine[counterKey] = lineNo;

      final positionKey = '$counterKey|$lineNo';
      final clash = seen[positionKey];
      if (clash != null) {
        issues.add(ImportIssue(
          IssueLevel.error,
          'duplicate position: song ${song.label}, $language, stanza $stanza, '
          'line $lineNo already given on row $clash',
          lineNumber: row.lineNumber,
        ));
        continue;
      }
      seen[positionKey] = row.lineNumber;

      song.lyrics.putIfAbsent(language, () => []).add(LyricLineSource(
            stanzaNumber: stanza,
            lineNumber: lineNo,
            text: text,
            isRefrain: isRefrain,
            sourceRow: row.lineNumber,
          ));
    }

    final ordered = songs.values.toList()
      ..sort((a, b) {
        final an = a.canonicalNumber, bn = b.canonicalNumber;
        if (an != null && bn != null) return an.compareTo(bn);
        if (an != null) return -1;
        if (bn != null) return 1;
        return (a.title ?? '').compareTo(b.title ?? '');
      });

    for (final song in ordered) {
      if (song.lyrics.isEmpty) {
        issues.add(ImportIssue(
          IssueLevel.warning,
          'song ${song.label} has no lyric lines',
          lineNumber: song.sourceRow,
        ));
      }
    }

    return ImportPlan(songs: ordered, issues: issues);
  }

  static int? _parseInt(String? raw) {
    if (raw == null) return null;
    // Spreadsheets happily produce "1.0" for an integer column.
    final cleaned = raw.trim().replaceFirst(RegExp(r'\.0+$'), '');
    return int.tryParse(cleaned);
  }

  static bool _parseBool(String? raw) {
    if (raw == null) return false;
    return const ['true', 'yes', 'y', '1', 'x', 'ja']
        .contains(raw.trim().toLowerCase());
  }

  /// Case- and space-insensitive form, for comparing titles and markers.
  static String _fold(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}
