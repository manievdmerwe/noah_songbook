import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/app_router.dart';
import '../../core/settings.dart';
import '../../data/models/view_models.dart';
import '../../shared/widgets/empty_state.dart';
import '../catalog_providers.dart';
import '../jump/global_jump_sheet.dart';
import 'audio_panel.dart';
import 'lyrics_view.dart';
import 'score_view.dart';

enum _Tab { lyrics, score, audio }

/// A single song: lyrics in a chosen language, the scanned score, and
/// accompaniment per voice part.
class SongDetailScreen extends ConsumerStatefulWidget {
  const SongDetailScreen({required this.songId, this.songbookId, super.key});

  final String songId;

  /// The book the user arrived from. Sets the displayed number and is excluded
  /// from the "also in" list. Null for a deep link straight to a song.
  final String? songbookId;

  @override
  ConsumerState<SongDetailScreen> createState() => _SongDetailScreenState();
}

class _SongDetailScreenState extends ConsumerState<SongDetailScreen> {
  _Tab _tab = _Tab.lyrics;
  String? _languageId;

  @override
  void initState() {
    super.initState();
    // Recorded for "recently viewed" and cross-book navigation history.
    Future.microtask(
      () => ref
          .read(catalogRepositoryProvider)
          .markViewed(widget.songId, songbookId: widget.songbookId),
    );
  }

  /// Chooses the language to open in: the user's remembered preference when this
  /// song has it, otherwise the first available. Falling back matters because
  /// not every song is translated into every language.
  String? _resolveLanguage(SongDetail detail) {
    if (detail.languages.isEmpty) return null;

    final existing = _languageId;
    if (existing != null &&
        detail.languages.any((l) => l.id == existing)) {
      return existing;
    }

    final preferredCode = ref.read(preferredLanguageProvider);
    if (preferredCode != null) {
      for (final language in detail.languages) {
        if (language.code == preferredCode) return language.id;
      }
    }
    return detail.languages.first.id;
  }

  @override
  Widget build(BuildContext context) {
    final request =
        (songId: widget.songId, songbookId: widget.songbookId);
    final detailAsync = ref.watch(songDetailProvider(request));
    final favourites = ref.watch(favouriteIdsProvider).value ?? const <String>{};

    return detailAsync.when(
      loading: () => const _Shell(child: Center(child: CircularProgressIndicator())),
      error: (error, _) => _Shell(child: ErrorState(error: error)),
      data: (detail) {
        if (detail == null) {
          return const _Shell(
            child: EmptyState(
              icon: Icons.search_off,
              title: 'Song not found',
              message:
                  'This song is not in your local copy. It may have been removed, '
                  'or you may not have access to it.',
            ),
          );
        }

        final languageId = _resolveLanguage(detail);
        final currentLanguage = detail.languages
            .where((l) => l.id == languageId)
            .firstOrNull;
        final isFavourite = favourites.contains(detail.songId);

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(detail.title, style: const TextStyle(fontSize: 18)),
                if (detail.numberInBook != null)
                  Text(
                    'No. ${detail.numberInBook}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: isFavourite ? 'Remove favourite' : 'Add favourite',
                icon: Icon(isFavourite ? Icons.star : Icons.star_border),
                onPressed: () => ref
                    .read(catalogRepositoryProvider)
                    .toggleFavourite(detail.songId),
              ),
              IconButton(
                tooltip: 'Find a song in any songbook',
                icon: const Icon(Icons.travel_explore),
                onPressed: () => showGlobalJumpSheet(context),
              ),
            ],
          ),
          body: Column(
            children: [
              _Toolbar(
                detail: detail,
                tab: _tab,
                languageId: languageId,
                onTabChanged: (t) => setState(() => _tab = t),
                onLanguageChanged: (id) {
                  setState(() => _languageId = id);
                  final code = detail.languages
                      .where((l) => l.id == id)
                      .firstOrNull
                      ?.code;
                  if (code != null) {
                    // Remembered so the next song opens in the same language.
                    ref.read(preferredLanguageProvider.notifier).set(code);
                  }
                },
              ),
              if (detail.alsoIn.isNotEmpty) _AlsoIn(detail: detail),
              const Divider(height: 1),
              Expanded(
                child: switch (_tab) {
                  _Tab.lyrics => LyricsView(
                      songId: detail.songId,
                      languageId: languageId,
                      languageLabel: currentLanguage?.label ?? 'this language',
                    ),
                  _Tab.score => ScoreView(scorePdfUrl: detail.scorePdfUrl),
                  _Tab.audio => AudioPanel(
                      voices: detail.voices,
                      musicalSummary: detail.musicalSummary,
                    ),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Shell extends StatelessWidget {
  const _Shell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: const Text('Song')), body: child);
}

class _Toolbar extends ConsumerWidget {
  const _Toolbar({
    required this.detail,
    required this.tab,
    required this.languageId,
    required this.onTabChanged,
    required this.onLanguageChanged,
  });

  final SongDetail detail;
  final _Tab tab;
  final String? languageId;
  final ValueChanged<_Tab> onTabChanged;
  final ValueChanged<String> onLanguageChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scaleController = ref.read(lyricScaleProvider.notifier);
    ref.watch(lyricScaleProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        children: [
          SegmentedButton<_Tab>(
            segments: [
              const ButtonSegment(
                value: _Tab.lyrics,
                icon: Icon(Icons.lyrics_outlined),
                label: Text('Lyrics'),
              ),
              ButtonSegment(
                value: _Tab.score,
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: const Text('Score'),
                // Disabled rather than hidden, so the layout does not jump
                // between songs with and without a score.
                enabled: detail.hasScore,
              ),
              ButtonSegment(
                value: _Tab.audio,
                icon: const Icon(Icons.volume_up_outlined),
                label: const Text('Audio'),
                enabled: detail.hasAnyRecording,
              ),
            ],
            selected: {tab},
            showSelectedIcon: false,
            onSelectionChanged: (s) => onTabChanged(s.first),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (detail.languages.isNotEmpty)
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: languageId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Language',
                      isDense: true,
                    ),
                    items: detail.languages
                        .map(
                          (l) => DropdownMenuItem(
                            value: l.id,
                            child: Text(l.label),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) onLanguageChanged(v);
                    },
                  ),
                )
              else
                const Expanded(child: Text('No lyrics loaded')),
              if (tab == _Tab.lyrics) ...[
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Smaller text',
                  icon: const Icon(Icons.text_decrease),
                  onPressed: scaleController.canDecrease
                      ? scaleController.decrease
                      : null,
                ),
                IconButton(
                  tooltip: 'Larger text',
                  icon: const Icon(Icons.text_increase),
                  onPressed: scaleController.canIncrease
                      ? scaleController.increase
                      : null,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// The other songbooks containing this song.
///
/// This is the second half of easy cross-songbook navigation: tapping a chip
/// switches which book you are reading the song in, keeping your place on the
/// song itself, so moving a song between a hymnal and a choir book is one tap
/// rather than a trip back through two lists.
class _AlsoIn extends StatelessWidget {
  const _AlsoIn({required this.detail});

  final SongDetail detail;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(
                'Also in:',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ),
            ...detail.alsoIn.map(
              (ref_) => Padding(
                padding: const EdgeInsets.only(right: 8, bottom: 8),
                child: ActionChip(
                  avatar: const Icon(Icons.menu_book_outlined, size: 16),
                  label: Text(
                    ref_.numberInBook == null
                        ? ref_.friendlyName
                        : '${ref_.friendlyName} · ${ref_.numberInBook}',
                  ),
                  // Replaced rather than pushed: switching which book you read
                  // the song in is a lateral move, so back should still return
                  // to the list you came from, not to the previous book's copy
                  // of the same song.
                  onPressed: () => context.pushReplacement(
                    Routes.songInSongbook(ref_.songbookId, detail.songId),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
