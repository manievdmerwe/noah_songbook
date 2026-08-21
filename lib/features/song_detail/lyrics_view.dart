import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/view_models.dart';
import '../../shared/widgets/empty_state.dart';
import '../catalog_providers.dart';

/// The lyrics, in the selected language.
///
/// Text is large and generously spaced by default, and the user can scale it
/// further, because this gets read from a phone at arm's length in a dim hall.
class LyricsView extends ConsumerWidget {
  const LyricsView({
    required this.songId,
    required this.languageId,
    required this.languageLabel,
    super.key,
  });

  final String songId;

  /// Null when this song has no lyrics at all, in any language.
  final String? languageId;

  final String languageLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = languageId;
    if (id == null) {
      return const EmptyState(
        icon: Icons.translate_outlined,
        title: 'No lyrics yet',
        message:
            'This song has no lyrics loaded. The score or a recording may still '
            'be available.',
      );
    }

    final scale = ref.watch(lyricScaleProvider);
    final stanzas =
        ref.watch(stanzasProvider((songId: songId, languageId: id)));

    return stanzas.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ErrorState(error: error),
      data: (items) {
        if (items.isEmpty) {
          // Reachable when a language is selected that this song lacks — the
          // seed data includes exactly that case on purpose.
          return EmptyState(
            icon: Icons.translate_outlined,
            title: 'Not available in $languageLabel',
            message: 'Try another language from the dropdown above.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 48),
          itemCount: items.length,
          itemBuilder: (context, index) =>
              _StanzaBlock(stanza: items[index], scale: scale),
        );
      },
    );
  }
}

class _StanzaBlock extends StatelessWidget {
  const _StanzaBlock({required this.stanza, required this.scale});

  final LyricStanza stanza;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final isRefrain = stanza.isRefrain;

    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isRefrain ? 'REFRAIN' : 'VERSE ${stanza.stanzaNumber}',
            style: AppTheme.stanzaLabel(context),
          ),
          const SizedBox(height: 8),
          // Refrains are indented and styled differently so a singer can find
          // the chorus at a glance instead of re-reading to locate it.
          Padding(
            padding: EdgeInsets.only(left: isRefrain ? 16 : 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: stanza.lines
                  .map(
                    (line) => Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        line,
                        style: isRefrain
                            ? AppTheme.refrainLine(context, scale)
                            : AppTheme.lyricLine(context, scale),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
