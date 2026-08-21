import 'package:flutter_test/flutter_test.dart';
import 'package:noah_songbook/data/models/view_models.dart';

SongDetail _detail({required List<VoiceOption> voices}) => SongDetail(
      songId: 's1',
      title: 'Amazing Grace',
      languages: const [],
      voices: voices,
      alsoIn: const [],
      keySignature: 'G',
      tempoBpm: 72,
      timeSignature: '3/4',
    );

VoiceOption _voice(
  String code, {
  String? mp3Url,
  bool isDefault = false,
}) =>
    VoiceOption(
      id: 'v-$code',
      voicePartCode: code,
      voicePartName: code,
      isDefault: isDefault,
      mp3Url: mp3Url,
    );

void main() {
  group('defaultVoice', () {
    test('prefers the flagged track', () {
      final detail = _detail(
        voices: [
          _voice('soprano', mp3Url: 'audio/s.mp3'),
          _voice('full', mp3Url: 'audio/full.mp3', isDefault: true),
        ],
      );
      // This is the track a community with no organist sends to the PA.
      expect(detail.defaultVoice?.voicePartCode, 'full');
    });

    test('skips tracks that have no recording', () {
      final detail = _detail(
        voices: [
          _voice('full', isDefault: true),
          _voice('tenor', mp3Url: 'audio/t.mp3'),
        ],
      );
      expect(detail.defaultVoice?.voicePartCode, 'tenor');
    });

    test('is null when nothing has been recorded', () {
      final detail = _detail(voices: [_voice('full'), _voice('alto')]);
      expect(detail.defaultVoice, isNull);
      expect(detail.hasAnyRecording, isFalse);
    });
  });

  test('musicalSummary joins the timing metadata every community practises to',
      () {
    expect(_detail(voices: const []).musicalSummary, 'G · 72 bpm · 3/4');
  });

  test('musicalSummary is null when no timing is known', () {
    const bare = SongDetail(
      songId: 's2',
      title: 'Untitled',
      languages: [],
      voices: [],
      alsoIn: [],
    );
    expect(bare.musicalSummary, isNull);
    expect(bare.hasScore, isFalse);
  });
}
