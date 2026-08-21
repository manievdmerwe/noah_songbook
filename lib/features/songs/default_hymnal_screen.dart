import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/app_router.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/empty_state.dart';
import '../catalog_providers.dart';
import 'song_list_screen.dart';

/// The guest landing page.
///
/// The requirement is that answering "no, don't sign me in" opens the app
/// directly on the default hymnal, so this resolves whichever songbook is
/// flagged `is_default_hymnal` and renders its song list in place — no
/// intermediate songbook picker.
class DefaultHymnalScreen extends ConsumerWidget {
  const DefaultHymnalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hymnal = ref.watch(defaultHymnalProvider);

    return hymnal.when(
      loading: () => const _Placeholder(
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => _Placeholder(
        child: ErrorState(
          error: error,
          onRetry: () => ref.invalidate(defaultHymnalProvider),
        ),
      ),
      data: (songbook) {
        if (songbook == null) {
          return _Placeholder(
            child: EmptyState(
              icon: Icons.menu_book_outlined,
              title: 'No hymnal available yet',
              message:
                  'No songbook has been marked as the standard hymnal, or this '
                  'device has not synced yet. Check your connection and try '
                  'again.',
              action: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton.tonalIcon(
                    onPressed: () async {
                      await ref
                          .read(syncControllerProvider.notifier)
                          .refresh();
                      ref.invalidate(defaultHymnalProvider);
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => context.go(Routes.login),
                    child: const Text('Sign in instead'),
                  ),
                ],
              ),
            ),
          );
        }

        // Reuses the same song list as every other songbook, so search,
        // numbering and navigation behave identically for guests.
        return SongListScreen(songbookId: songbook.id, showDrawer: true);
      },
    );
  }
}

/// Keeps the drawer and title available while the hymnal is still resolving, so
/// a guest is never stranded on a bare screen with no way to sign in.
class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: const Text('Standard hymnal')),
      body: child,
    );
  }
}
