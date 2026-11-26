// ignore_for_file: avoid_print
//
// This is a command-line tool, not app code: printing IS its user interface.

import 'dart:io';

import 'package:supabase/supabase.dart';

import 'cli.dart';

/// Uploads scanned scores and voice recordings into the `song-media` bucket and
/// points the database at them.
///
///     dart run tools/upload_media.dart --dir media
///     dart run tools/upload_media.dart --dir media --apply
///
/// **It reports without uploading unless you pass `--apply`.**
///
/// Files are matched to songs by the number at the start of the filename, or of
/// the containing folder:
///
///     media/scores/1.pdf                 -> song #1's score
///     media/scores/001 Amazing Grace.pdf -> song #1's score
///     media/audio/1-full.mp3             -> song #1, "full" voice
///     media/audio/1 soprano.mp3          -> song #1, soprano
///     media/audio/001/tenor.mp3          -> song #1, tenor
///
/// An mp3 with no voice in its name is taken as `full` — the accompaniment a
/// community with no organist plays over the PA, which is the whole reason the
/// recordings exist.
///
/// Object paths follow what `04_seed.sql` already recorded: `scores/<slug>.pdf`
/// and `audio/<slug>/<voice>.mp3`. Where a song already names its object, that
/// name is kept, so re-uploading never orphans a path a client has cached.
Future<void> main(List<String> arguments) async {
  final args = CliArgs.parse(arguments);
  if (args.help) {
    print(_usage);
    return;
  }

  if (args.flag('orphans')) {
    await _reportOrphans(args);
    return;
  }

  final dirPath = args.value('dir');
  if (dirPath == null) fail('--dir is required. $_usage');
  final root = Directory(dirPath);
  if (!root.existsSync()) {
    // Naming the resolved path matters on Windows, where a leading separator
    // means the root of the current drive rather than "here": `--dir \media`
    // looks relative but is not, and the bare name gives no hint of that.
    fail('no such directory: $dirPath (looked in ${root.absolute.path})'
        '${_bucketConfusionHint(dirPath)}');
  }

  // ---------------------------------------------------------------------------
  // 1. Find and interpret the files. Nothing touches the network yet.
  // ---------------------------------------------------------------------------
  final found = <_LocalFile>[];
  final ignored = <String>[];

  for (final entity in root.listSync(recursive: true)) {
    if (entity is! File) continue;
    final name = entity.uri.pathSegments.last;
    final extension = name.contains('.')
        ? name.substring(name.lastIndexOf('.') + 1).toLowerCase()
        : '';
    if (extension != 'pdf' && extension != 'mp3') {
      ignored.add(name);
      continue;
    }

    final stem = name.substring(0, name.length - extension.length - 1);
    final parent = entity.parent.uri.pathSegments
        .where((s) => s.isNotEmpty)
        .lastOrNull ??
        '';

    // The number may be on the file or on its folder, so `001/tenor.mp3` works
    // as well as `001-tenor.mp3`.
    var number = _leadingNumber(stem);
    var remainder = number == null ? stem : _afterNumber(stem);
    if (number == null) {
      number = _leadingNumber(parent);
      remainder = stem;
    }

    if (number == null) {
      found.add(_LocalFile.unmatched(entity, name, 'no song number in the '
          'filename or its folder'));
      continue;
    }

    final voice = extension == 'mp3'
        ? (remainder.isEmpty ? 'full' : _foldVoice(remainder))
        : null;

    found.add(_LocalFile(
      file: entity,
      displayName: name,
      songNumber: number,
      isScore: extension == 'pdf',
      voiceCode: voice,
      sizeBytes: entity.lengthSync(),
    ));
  }

  if (found.isEmpty) {
    fail('found no .pdf or .mp3 files under $dirPath'
        '${ignored.isEmpty ? '' : ' (${ignored.length} other file(s) ignored)'}');
  }
  print('Found ${found.where((f) => f.isUsable).length} media file(s) under '
      '$dirPath'
      '${ignored.isEmpty ? '' : ', ignoring ${ignored.length} non-media file(s)'}');

  // ---------------------------------------------------------------------------
  // 2. Sign in and resolve songs and voice parts.
  // ---------------------------------------------------------------------------
  final session = await connect(args);
  final client = session.client;

  final voiceRows = await client.from('voice_part').select('id, code');
  final voicePartIds = {
    for (final row in voiceRows)
      (row['code'] as String).toLowerCase(): row['id'] as String,
  };

  final songRows = await client
      .from('song')
      .select('id, title, canonical_number, score_pdf_url')
      .isFilter('deleted_at', null);
  final songsByNumber = <int, Map<String, dynamic>>{};
  final duplicateNumbers = <int>{};
  for (final row in songRows) {
    final number = row['canonical_number'] as int?;
    if (number == null) continue;
    if (songsByNumber.containsKey(number)) duplicateNumbers.add(number);
    songsByNumber[number] = row;
  }
  if (duplicateNumbers.isNotEmpty) {
    fail('more than one song shares canonical_number '
        '${duplicateNumbers.join(', ')} — a file named after that number is '
        'ambiguous. Fix the numbering first.');
  }

  final existingVoices = await client
      .from('song_voice')
      .select('id, song_id, voice_part_id, mp3_url, is_default')
      .isFilter('deleted_at', null);
  final voiceByKey = {
    for (final row in existingVoices)
      '${row['song_id']}|${row['voice_part_id']}': row,
  };

  // ---------------------------------------------------------------------------
  // 3. Work out every upload, validating before anything is sent.
  // ---------------------------------------------------------------------------
  final planned = <_Upload>[];
  final problems = <String>[];

  for (final local in found) {
    if (!local.isUsable) {
      problems.add('${local.displayName}: ${local.problem}');
      continue;
    }

    final song = songsByNumber[local.songNumber];
    if (song == null) {
      problems.add('${local.displayName}: no song with canonical_number '
          '${local.songNumber}');
      continue;
    }
    if (local.sizeBytes > _maxBytes) {
      problems.add('${local.displayName}: '
          '${_mb(local.sizeBytes)} exceeds the bucket limit of ${_mb(_maxBytes)}');
      continue;
    }

    final slug = slugify(song['title'] as String);

    if (local.isScore) {
      final existing = song['score_pdf_url'] as String?;
      planned.add(_Upload(
        local: local,
        songId: song['id'] as String,
        songLabel: '#${local.songNumber} ${song['title']}',
        // Keep the path the row already names, so a device that cached this
        // object under the old name still finds it.
        objectPath: (existing != null && existing.isNotEmpty)
            ? existing
            : 'scores/$slug.pdf',
        contentType: 'application/pdf',
      ));
      continue;
    }

    final voicePartId = voicePartIds[local.voiceCode];
    if (voicePartId == null) {
      problems.add('${local.displayName}: "${local.voiceCode}" is not a voice '
          'part. Known: ${(voicePartIds.keys.toList()..sort()).join(', ')}');
      continue;
    }

    final existingVoice = voiceByKey['${song['id']}|$voicePartId'];
    final existingUrl = existingVoice?['mp3_url'] as String?;
    planned.add(_Upload(
      local: local,
      songId: song['id'] as String,
      songLabel: '#${local.songNumber} ${song['title']}',
      objectPath: (existingUrl != null && existingUrl.isNotEmpty)
          ? existingUrl
          : 'audio/$slug/${local.voiceCode}.mp3',
      contentType: 'audio/mpeg',
      voicePartId: voicePartId,
      voiceCode: local.voiceCode,
      existingVoiceRow: existingVoice,
    ));
  }

  // Two local files aiming at one object would silently overwrite each other.
  final byTarget = <String, List<_Upload>>{};
  for (final upload in planned) {
    (byTarget[upload.objectPath] ??= []).add(upload);
  }
  for (final entry in byTarget.entries) {
    if (entry.value.length > 1) {
      problems.add('${entry.value.map((u) => u.local.displayName).join(' and ')} '
          'both map to ${entry.key}');
    }
  }

  if (problems.isNotEmpty) {
    print('');
    print('Problems:');
    for (final problem in problems) {
      print('  $problem');
    }
    if (planned.isEmpty || !args.flag('skip-problems')) {
      fail('${problems.length} problem(s). Fix them, or pass --skip-problems to '
          'upload the rest.');
    }
  }

  // ---------------------------------------------------------------------------
  // 4. Upload.
  // ---------------------------------------------------------------------------
  final storage = client.storage.from(_bucket);
  final force = args.flag('force');
  final remoteSizes = await _remoteSizes(storage, planned);

  print('');
  print(args.apply ? 'Uploading:' : 'Dry run — nothing will be uploaded:');

  var uploaded = 0, skipped = 0, rowsTouched = 0;

  for (final upload in planned) {
    final remoteSize = remoteSizes[upload.objectPath];
    final alreadyThere = remoteSize == upload.local.sizeBytes;

    if (alreadyThere && !force) {
      skipped++;
      print('  = ${upload.songLabel}: ${upload.objectPath} already uploaded '
          '(${_mb(upload.local.sizeBytes)})');
    } else {
      if (args.apply) {
        await storage.uploadBinary(
          upload.objectPath,
          upload.local.file.readAsBytesSync(),
          fileOptions: FileOptions(
            contentType: upload.contentType,
            // Re-uploading a corrected scan must replace the old one.
            upsert: true,
          ),
        );
      }
      uploaded++;
      print('  ${args.apply ? '^' : '+'} ${upload.songLabel}: '
          '${upload.local.displayName} -> ${upload.objectPath} '
          '(${_mb(upload.local.sizeBytes)})');
    }

    // The row has to point at the object, or the app will never ask for it.
    final needsRow = upload.voicePartId != null
        ? upload.existingVoiceRow == null ||
            upload.existingVoiceRow!['mp3_url'] != upload.objectPath
        : true;

    if (upload.voicePartId == null) {
      final current = songsByNumber[upload.local.songNumber]!['score_pdf_url'];
      if (current != upload.objectPath) {
        if (args.apply) {
          await client
              .from('song')
              .update({'score_pdf_url': upload.objectPath})
              .eq('id', upload.songId);
        }
        rowsTouched++;
        print('      song.score_pdf_url -> ${upload.objectPath}');
      }
    } else if (needsRow) {
      if (args.apply) {
        await client.from('song_voice').upsert({
          'song_id': upload.songId,
          'voice_part_id': upload.voicePartId,
          'mp3_url': upload.objectPath,
          // `full` is the track that plays when a phone is connected to the PA.
          'is_default': upload.voiceCode == _defaultVoice,
          'deleted_at': null,
        }, onConflict: 'song_id,voice_part_id');
      }
      rowsTouched++;
      print('      song_voice(${upload.voiceCode}) -> ${upload.objectPath}');
    }
  }

  print('');
  print('${args.apply ? 'Uploaded' : 'Would upload'}: $uploaded file(s), '
      '$skipped already present, $rowsTouched database row(s) '
      '${args.apply ? 'updated' : 'to update'}');
  if (!args.apply) print('Re-run with --apply to upload.');

  await client.dispose();
}

/// Lists objects in the bucket that no song or recording names, and optionally
/// deletes them.
///
/// This exists because the tool above creates them: correct a path, retry an
/// upload under a better name, or delete a song, and the old object is left
/// behind. Requires `supabase/08_storage_orphans.sql`, without which an orphan is
/// invisible even to a system administrator.
Future<void> _reportOrphans(CliArgs args) async {
  final session = await connect(args);
  final client = session.client;
  if (!session.isSystem) {
    fail('listing the whole bucket is restricted to a system_user — a '
        'super_user is scoped to one church, and an orphan belongs to none.');
  }

  final storage = client.storage.from(_bucket);

  final referenced = <String>{};
  for (final row in await client.from('song').select('score_pdf_url')) {
    final path = row['score_pdf_url'] as String?;
    if (path != null && path.isNotEmpty) referenced.add(path);
  }
  for (final row in await client.from('song_voice').select('mp3_url')) {
    final path = row['mp3_url'] as String?;
    if (path != null && path.isNotEmpty) referenced.add(path);
  }

  // The bucket is two levels deep: scores/<file> and audio/<slug>/<file>.
  final objects = <String, int>{};
  Future<void> walk(String prefix) async {
    final entries = await _listAll(storage, prefix);
    for (final entry in entries) {
      final path = prefix.isEmpty ? entry.name : '$prefix/${entry.name}';
      if (entry.id == null) {
        // A folder rather than an object.
        await walk(path);
      } else {
        objects[path] = (entry.metadata?['size'] as int?) ?? 0;
      }
    }
  }

  await walk('');

  final orphans = objects.keys.where((p) => !referenced.contains(p)).toList()
    ..sort();

  print('');
  print('${objects.length} object(s) in the bucket, '
      '${referenced.length} referenced by the database');

  if (orphans.isEmpty) {
    print('No orphans.');
    await client.dispose();
    return;
  }

  var bytes = 0;
  print('${orphans.length} orphan(s):');
  for (final path in orphans) {
    bytes += objects[path]!;
    print('  $path (${_mb(objects[path]!)})');
  }
  print('${_mb(bytes)} reclaimable');

  if (!args.flag('delete-orphans')) {
    print('Pass --delete-orphans --apply to remove them.');
  } else if (!args.apply) {
    print('Dry run — pass --apply as well to actually delete.');
  } else {
    await storage.remove(orphans);
    print('Deleted ${orphans.length} orphan(s).');
  }

  await client.dispose();
}

const _bucket = 'song-media';
const _defaultVoice = 'full';

/// Matches `file_size_limit` in `supabase/05_storage.sql`.
const _maxBytes = 52428800;

class _LocalFile {
  _LocalFile({
    required this.file,
    required this.displayName,
    required this.songNumber,
    required this.isScore,
    required this.sizeBytes,
    this.voiceCode,
  }) : problem = null;

  _LocalFile.unmatched(this.file, this.displayName, this.problem)
      : songNumber = null,
        isScore = false,
        voiceCode = null,
        sizeBytes = 0;

  final File file;
  final String displayName;
  final int? songNumber;
  final bool isScore;
  final String? voiceCode;
  final int sizeBytes;
  final String? problem;

  bool get isUsable => problem == null && songNumber != null;
}

class _Upload {
  _Upload({
    required this.local,
    required this.songId,
    required this.songLabel,
    required this.objectPath,
    required this.contentType,
    this.voicePartId,
    this.voiceCode,
    this.existingVoiceRow,
  });

  final _LocalFile local;
  final String songId;
  final String songLabel;
  final String objectPath;
  final String contentType;

  /// Null for a score; set for a recording.
  final String? voicePartId;
  final String? voiceCode;
  final Map<String, dynamic>? existingVoiceRow;
}

/// Every object directly under [prefix], following pagination to the end.
///
/// `list` caps each response at 100 (`SearchOptions.limit` defaults to 100), and
/// says nothing about having truncated. Taking the first page as the whole
/// folder quietly broke both callers once a hymnal outgrew a hundred files: the
/// "already uploaded" check stopped recognising objects and re-sent them, and
/// the orphan report declared a clean bucket while listing none of the objects
/// past the first page.
Future<List<FileObject>> _listAll(StorageFileApi storage, String prefix) async {
  const pageSize = 100;
  final all = <FileObject>[];
  for (var offset = 0;; offset += pageSize) {
    final page = await storage.list(
      path: prefix,
      searchOptions: SearchOptions(limit: pageSize, offset: offset),
    );
    all.addAll(page);
    // A short page is the last page; an empty one ends an exact multiple.
    if (page.length < pageSize) return all;
  }
}

/// Sizes of the objects already in the bucket, for the folders being written to.
///
/// Listing per folder rather than probing each object keeps this to a handful of
/// requests even for a hymnal's worth of files.
Future<Map<String, int>> _remoteSizes(
  StorageFileApi storage,
  List<_Upload> planned,
) async {
  final folders = planned
      .map((u) => u.objectPath.contains('/')
          ? u.objectPath.substring(0, u.objectPath.lastIndexOf('/'))
          : '')
      .toSet();

  final sizes = <String, int>{};
  for (final folder in folders) {
    try {
      for (final object in await _listAll(storage, folder)) {
        final size = object.metadata?['size'];
        if (size is int) {
          sizes[folder.isEmpty ? object.name : '$folder/${object.name}'] = size;
        }
      }
    } on StorageException {
      // A folder that does not exist yet simply has nothing in it.
    }
  }
  return sizes;
}

/// Extra guidance when `--dir` was given the bucket's name.
///
/// `--dir` is the only path this tool takes and the bucket never comes from the
/// command line, so reaching for `song-media` is a natural guess — and the bare
/// "no such directory" gives no clue that the two are different kinds of thing.
String _bucketConfusionHint(String dirPath) {
  final cleaned = dirPath.replaceAll(RegExp(r'^[\\/]+|[\\/]+$'), '');
  if (cleaned.toLowerCase() != _bucket) return '';
  return '\n\n"$_bucket" is the Storage bucket this tool uploads INTO, not the '
      'folder it reads FROM. Pass a local folder holding the scans and '
      'recordings, e.g. --dir media';
}

int? _leadingNumber(String value) {
  final match = RegExp(r'^\s*(\d+)').firstMatch(value);
  return match == null ? null : int.tryParse(match.group(1)!);
}

String _afterNumber(String value) =>
    value.replaceFirst(RegExp(r'^\s*\d+'), '').trim();

/// `-Soprano`, `_soprano`, ` soprano 2` all become `soprano`.
String _foldVoice(String value) {
  final cleaned = value
      .toLowerCase()
      .replaceAll(RegExp(r'^[\s\-_.]+|[\s\-_.]+$'), '')
      .replaceAll(RegExp(r'[\s\-_.]+'), ' ')
      .trim();
  return cleaned.isEmpty ? _defaultVoice : cleaned.split(' ').first;
}

String _mb(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

const _usage = '''
Usage: dart run tools/upload_media.dart --dir <folder> [options]

  --dir=PATH        local folder to scan, recursively, for .pdf and .mp3.
                    The song-media bucket is where they go, not where they
                    come from — this is a folder on your own machine.
  --apply           actually upload; without it, reports and changes nothing
  --force           re-upload even when an object of the same size is present
  --skip-problems   upload the files that are fine and report the rest
  --orphans         instead of uploading, list objects no song points at
  --delete-orphans  with --orphans --apply, remove them (system_user only)
  --url= --key=     Supabase URL and anon key (or SUPABASE_URL/SUPABASE_ANON_KEY)
  --email= --password= account to sign in as (or IMPORTER_EMAIL/IMPORTER_PASSWORD)

Naming: the song's canonical number leads the filename or its folder.
  scores/1.pdf | scores/001 Amazing Grace.pdf   the scanned score
  audio/1-full.mp3 | audio/001/soprano.mp3      a recording of that voice
  An mp3 with no voice named is taken as "full" (the PA accompaniment).
''';
