import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../shared/widgets/empty_state.dart';
import '../catalog_providers.dart';

/// The scanned score, including the notation, rendered as a zoomable PDF.
///
/// pdfrx is used because it renders on Android, iOS and web from one codebase;
/// the common alternatives are mobile-only.
class ScoreView extends ConsumerWidget {
  const ScoreView({required this.scorePdfUrl, super.key});

  /// Storage object path. Null when this song has no scanned score.
  final String? scorePdfUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (scorePdfUrl == null || scorePdfUrl!.isEmpty) {
      return const EmptyState(
        icon: Icons.picture_as_pdf_outlined,
        title: 'No score available',
        message: 'A scanned score has not been uploaded for this song yet.',
      );
    }

    final media = ref.watch(mediaSourceProvider(scorePdfUrl));

    return media.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ErrorState(
        error: error,
        onRetry: () => ref.invalidate(mediaSourceProvider(scorePdfUrl)),
      ),
      data: (source) {
        if (source == null) {
          // The row points at an object that is missing, or the signed URL could
          // not be minted. Presented as unavailable rather than as an error,
          // because a partially populated catalogue is a normal early state.
          return EmptyState(
            icon: Icons.cloud_off_outlined,
            title: 'Score not available offline',
            message: 'Connect to the internet, or download this songbook for '
                'offline use.',
            action: FilledButton.tonalIcon(
              onPressed: () => ref.invalidate(mediaSourceProvider(scorePdfUrl)),
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          );
        }

        final params = PdfViewerParams(
          sizeDelegateProvider:
              const PdfViewerSizeDelegateProviderLegacy(maxScale: 8),
          // Fit the page width on open: a score is read as a whole page, not
          // scrolled horizontally.
          calculateInitialPageNumber: (document, controller) => 1,
          loadingBannerBuilder: (context, bytesDownloaded, totalBytes) =>
              Center(
            child: CircularProgressIndicator(
              value: totalBytes == null || totalBytes == 0
                  ? null
                  : bytesDownloaded / totalBytes,
            ),
          ),
        );

        // A downloaded copy is handed over as a file path so it keeps working
        // with no signal; anything else streams from a signed URL.
        return source.isLocal
            ? PdfViewer.file(source.localPath!, params: params)
            : PdfViewer.uri(Uri.parse(source.url!), params: params);
      },
    );
  }
}
