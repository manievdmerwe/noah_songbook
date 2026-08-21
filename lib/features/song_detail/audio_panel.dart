import 'package:audio_session/audio_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../core/providers.dart';
import '../../data/models/view_models.dart';
import '../../shared/widgets/empty_state.dart';

/// Accompaniment playback, with a voice-part selector.
///
/// This is the feature for communities without an organist: connect the phone
/// to the PA system and play the reference recording. It also lets a single
/// voice part rehearse on its own.
class AudioPanel extends ConsumerStatefulWidget {
  const AudioPanel({
    required this.voices,
    required this.musicalSummary,
    super.key,
  });

  final List<VoiceOption> voices;

  /// e.g. "G · 72 bpm · 3/4" — shown so every community rehearses to the same
  /// key and timing, which is the point of a shared reference recording.
  final String? musicalSummary;

  @override
  ConsumerState<AudioPanel> createState() => _AudioPanelState();
}

class _AudioPanelState extends ConsumerState<AudioPanel> {
  final _player = AudioPlayer();

  VoiceOption? _selected;
  String? _loadedFor;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _configureSession();
    _selected = _pickInitialVoice();
  }

  /// Declares this as music playback, so the OS routes it to the loudspeaker or
  /// a connected PA rather than treating it as a notification sound.
  Future<void> _configureSession() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    } catch (_) {
      // Unsupported on web; playback still works.
    }
  }

  VoiceOption? _pickInitialVoice() {
    final available = widget.voices.where((v) => v.isAvailable).toList();
    if (available.isEmpty) return null;
    return available.firstWhere(
      (v) => v.isDefault,
      orElse: () => available.first,
    );
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _load(VoiceOption voice) async {
    if (_loadedFor == voice.id) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final source =
          await ref.read(catalogRepositoryProvider).resolveMedia(voice.mp3Url);

      if (!mounted) return;
      if (source == null) {
        setState(() {
          _error = 'This recording is not available offline.';
          _loading = false;
        });
        return;
      }

      // A downloaded file is played from disk so it works with no signal.
      if (source.isLocal) {
        await _player.setFilePath(source.localPath!);
      } else {
        await _player.setUrl(source.url!);
      }

      if (!mounted) return;
      setState(() {
        _loadedFor = voice.id;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load this recording. $e';
        _loading = false;
      });
    }
  }

  Future<void> _togglePlay() async {
    final voice = _selected;
    if (voice == null) return;

    if (_loadedFor != voice.id) {
      await _load(voice);
      if (_error != null) return;
    }

    if (_player.playing) {
      await _player.pause();
    } else {
      // Restart from the beginning once a track has run to the end, rather than
      // appearing to do nothing.
      final position = _player.position;
      final duration = _player.duration;
      if (duration != null && position >= duration) {
        await _player.seek(Duration.zero);
      }
      await _player.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final available = widget.voices.where((v) => v.isAvailable).toList();

    if (available.isEmpty) {
      return const EmptyState(
        icon: Icons.music_off_outlined,
        title: 'No recording yet',
        message:
            'No accompaniment has been uploaded for this song. Once it is, you '
            'can play it here through a PA system.',
      );
    }

    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (widget.musicalSummary != null)
          Card(
            child: ListTile(
              leading: const Icon(Icons.music_note_outlined),
              title: Text(widget.musicalSummary!),
              subtitle: const Text('Key, tempo and time signature'),
            ),
          ),
        const SizedBox(height: 12),
        Text('Voice part', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: available
              .map(
                (voice) => ChoiceChip(
                  label: Text(voice.voicePartName),
                  selected: _selected?.id == voice.id,
                  onSelected: _loading
                      ? null
                      : (_) async {
                          // Stop before switching so two parts never overlap.
                          await _player.stop();
                          setState(() {
                            _selected = voice;
                            _loadedFor = null;
                            _error = null;
                          });
                        },
                ),
              )
              .toList(),
        ),
        if (widget.voices.any((v) => !v.isAvailable)) ...[
          const SizedBox(height: 10),
          Text(
            'Not yet recorded: '
            '${widget.voices.where((v) => !v.isAvailable).map((v) => v.voicePartName).join(', ')}',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
        const SizedBox(height: 28),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(_error!, style: TextStyle(color: scheme.error)),
          ),
        _PlayerControls(
          player: _player,
          loading: _loading,
          onTogglePlay: _togglePlay,
        ),
      ],
    );
  }
}

/// Kept separate so the stream rebuilds stay confined to the controls.
class _PlayerControls extends StatelessWidget {
  const _PlayerControls({
    required this.player,
    required this.loading,
    required this.onTogglePlay,
  });

  final AudioPlayer player;
  final bool loading;
  final Future<void> Function() onTogglePlay;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        StreamBuilder<Duration?>(
          stream: player.durationStream,
          builder: (context, durationSnapshot) {
            final duration = durationSnapshot.data ?? Duration.zero;
            return StreamBuilder<Duration>(
              stream: player.positionStream,
              builder: (context, positionSnapshot) {
                final position = positionSnapshot.data ?? Duration.zero;
                final maxMs = duration.inMilliseconds.toDouble();
                final valueMs =
                    position.inMilliseconds.clamp(0, duration.inMilliseconds);

                return Column(
                  children: [
                    Slider(
                      value: maxMs == 0 ? 0 : valueMs.toDouble(),
                      max: maxMs == 0 ? 1 : maxMs,
                      onChanged: maxMs == 0
                          ? null
                          : (v) => player
                              .seek(Duration(milliseconds: v.round())),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_format(position)),
                          Text(_format(duration)),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
        const SizedBox(height: 12),
        StreamBuilder<PlayerState>(
          stream: player.playerStateStream,
          builder: (context, snapshot) {
            final state = snapshot.data;
            final playing = state?.playing ?? false;
            final buffering =
                state?.processingState == ProcessingState.buffering ||
                    state?.processingState == ProcessingState.loading;

            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: 'Back 10 seconds',
                  iconSize: 32,
                  icon: const Icon(Icons.replay_10),
                  onPressed: () {
                    final target = player.position - const Duration(seconds: 10);
                    player.seek(target < Duration.zero ? Duration.zero : target);
                  },
                ),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: loading ? null : () => onTogglePlay(),
                  style: FilledButton.styleFrom(
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(22),
                  ),
                  child: (loading || buffering)
                      ? const SizedBox(
                          height: 30,
                          width: 30,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          playing ? Icons.pause : Icons.play_arrow,
                          size: 30,
                        ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  tooltip: 'Forward 10 seconds',
                  iconSize: 32,
                  icon: const Icon(Icons.forward_10),
                  onPressed: () =>
                      player.seek(player.position + const Duration(seconds: 10)),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Text(
          'Connect your phone to the PA system to play this to the congregation.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }

  static String _format(Duration d) {
    final minutes = d.inMinutes;
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
