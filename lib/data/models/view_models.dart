// ============================================================================
// View models: the shapes the UI actually wants, assembled by joining several
// mirrored tables.
//
// Single-table entities deliberately have NO hand-written model — drift already
// generates immutable data classes for those (Song, Songbook, LyricLine, ...)
// and duplicating them would just be two things to keep in step. Only the
// composite shapes live here.
// ============================================================================

/// Where a piece of media should be read from.
///
/// The distinction is load-bearing: a downloaded file must be handed to the
/// player as a file path (it has to keep working with no signal), while a
/// streamed one needs a short-lived signed URL because the bucket is private.
/// Returning a tagged value keeps that decision in the repository instead of
/// spreading `if (offline)` checks through the widgets.
class MediaSource {
  const MediaSource.local(String path)
      : localPath = path,
        url = null;

  const MediaSource.remote(String signedUrl)
      : localPath = null,
        url = signedUrl;

  final String? localPath;
  final String? url;

  bool get isLocal => localPath != null;

  /// The value to hand to a player or PDF viewer.
  String get value => localPath ?? url!;
}

/// A songbook as shown in the songbook list, with its song count resolved.
class SongbookSummary {
  const SongbookSummary({
    required this.id,
    required this.friendlyName,
    required this.songCount,
    required this.isPublic,
    required this.isDefaultHymnal,
    this.description,
    this.typeCode,
    this.typeName,
    this.ownerCommunityId,
  });

  final String id;
  final String friendlyName;
  final int songCount;
  final bool isPublic;
  final bool isDefaultHymnal;
  final String? description;
  final String? typeCode;
  final String? typeName;
  final String? ownerCommunityId;
}

/// One row in a songbook's song list.
class SongListItem {
  const SongListItem({
    required this.songId,
    required this.songbookId,
    required this.title,
    this.numberInBook,
    this.hasScore = false,
    this.hasAudio = false,
  });

  final String songId;
  final String songbookId;
  final String title;

  /// The number as printed in this songbook — not the song's canonical number.
  final int? numberInBook;

  final bool hasScore;
  final bool hasAudio;
}

/// A search hit from the cross-songbook jump sheet, which must say WHICH book
/// each result came from.
class GlobalSongHit {
  const GlobalSongHit({
    required this.songId,
    required this.songbookId,
    required this.songbookName,
    required this.title,
    this.numberInBook,
  });

  final String songId;
  final String songbookId;
  final String songbookName;
  final String title;
  final int? numberInBook;
}

/// A stanza (or the refrain) in one language, lines already ordered.
class LyricStanza {
  const LyricStanza({
    required this.stanzaNumber,
    required this.isRefrain,
    required this.lines,
  });

  final int stanzaNumber;
  final bool isRefrain;
  final List<String> lines;
}

/// A language a given song actually has lyrics in. The dropdown is built from
/// this rather than from the full language list, so it never offers a language
/// that would render an empty screen.
class LyricLanguage {
  const LyricLanguage({
    required this.id,
    required this.code,
    required this.name,
    this.nativeName,
  });

  final String id;
  final String code;
  final String name;
  final String? nativeName;

  String get label => nativeName?.isNotEmpty == true ? nativeName! : name;
}

/// One selectable recording for a song.
class VoiceOption {
  const VoiceOption({
    required this.id,
    required this.voicePartCode,
    required this.voicePartName,
    required this.isDefault,
    this.mp3Url,
    this.durationMs,
  });

  final String id;
  final String voicePartCode;
  final String voicePartName;
  final bool isDefault;

  /// Storage object path. Null means "not recorded yet" — the UI shows that
  /// state rather than erroring.
  final String? mp3Url;

  final int? durationMs;

  bool get isAvailable => mp3Url != null && mp3Url!.isNotEmpty;
}

/// A songbook that also contains the current song, powering the "also in"
/// chips that let a user hop between books without losing their place.
class SongbookRef {
  const SongbookRef({
    required this.songbookId,
    required this.friendlyName,
    this.numberInBook,
  });

  final String songbookId;
  final String friendlyName;
  final int? numberInBook;
}

/// Everything the song detail screen needs, for one song in one songbook.
class SongDetail {
  const SongDetail({
    required this.songId,
    required this.title,
    required this.languages,
    required this.voices,
    required this.alsoIn,
    this.songbookId,
    this.numberInBook,
    this.canonicalNumber,
    this.keySignature,
    this.tempoBpm,
    this.timeSignature,
    this.scorePdfUrl,
    this.genre,
    this.category,
  });

  final String songId;
  final String title;

  /// Languages this song has lyrics in, ordered.
  final List<LyricLanguage> languages;
  final List<VoiceOption> voices;

  /// Other songbooks containing this song, excluding the current one.
  final List<SongbookRef> alsoIn;

  final String? songbookId;
  final int? numberInBook;
  final int? canonicalNumber;
  final String? keySignature;
  final int? tempoBpm;
  final String? timeSignature;
  final String? scorePdfUrl;
  final String? genre;
  final String? category;

  bool get hasScore => scorePdfUrl != null && scorePdfUrl!.isNotEmpty;
  bool get hasAnyRecording => voices.any((v) => v.isAvailable);

  /// The track that plays by default: the flagged one, else the first
  /// available. This is what a community with no organist sends to the PA.
  VoiceOption? get defaultVoice {
    final available = voices.where((v) => v.isAvailable).toList();
    if (available.isEmpty) return null;
    return available.firstWhere(
      (v) => v.isDefault,
      orElse: () => available.first,
    );
  }

  /// "G · 72 bpm · 3/4" — shown so every community practises to the same
  /// timing, which is the point of the shared reference recording.
  String? get musicalSummary {
    final parts = <String>[
      if (keySignature != null && keySignature!.isNotEmpty) keySignature!,
      if (tempoBpm != null) '$tempoBpm bpm',
      if (timeSignature != null && timeSignature!.isNotEmpty) timeSignature!,
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }
}
