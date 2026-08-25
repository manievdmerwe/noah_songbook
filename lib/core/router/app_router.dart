import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/app_profile.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/welcome_gate_screen.dart';
import '../../features/downloads/offline_manager_screen.dart';
import '../../features/events/event_editor_screen.dart';
import '../../features/events/event_list_screen.dart';
import '../../features/song_detail/song_detail_screen.dart';
import '../../features/songbooks/songbook_list_screen.dart';
import '../../features/songs/default_hymnal_screen.dart';
import '../../features/songs/song_list_screen.dart';
import '../providers.dart';

/// Route paths, centralised so no screen hard-codes a string.
class Routes {
  const Routes._();

  static const gate = '/';
  static const login = '/login';
  static const register = '/register';

  /// The guest landing page: the default hymnal's song list.
  static const hymnal = '/hymnal';

  static const songbooks = '/songbooks';
  static const events = '/events';
  static const newEvent = '/events/new';
  static const downloads = '/downloads';

  static String songbook(String id) => '$songbooks/$id';

  /// A song *within a book*, so the screen can show its number in that book
  /// and offer the other books it appears in.
  static String songInSongbook(String songbookId, String songId) =>
      '$songbooks/$songbookId/songs/$songId';

  /// A song with no book context, for deep links and cross-book jumps.
  static String song(String id) => '/songs/$id';
}

final routerProvider = Provider<GoRouter>((ref) {
  // go_router needs a Listenable to know when to re-evaluate `redirect`.
  // Bumping a counter on the two providers that can change the answer is
  // simpler and cheaper than rebuilding the router itself.
  final refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);
  ref.listen(sessionModeProvider, (_, _) => refresh.value++);
  ref.listen(authStateChangesProvider, (_, _) => refresh.value++);

  return GoRouter(
    initialLocation: Routes.gate,
    refreshListenable: refresh,
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) {
      final mode = ref.read(sessionModeProvider);
      final signedIn = ref.read(authRepositoryProvider).isSignedIn;
      final location = state.matchedLocation;

      final isGateRoute = location == Routes.gate ||
          location == Routes.login ||
          location == Routes.register;

      // Nobody gets past the welcome gate without answering it, which is the
      // "ask whether to use unauthenticated access" requirement.
      if (!signedIn && mode == SessionMode.undecided) {
        return isGateRoute ? null : Routes.gate;
      }

      // Answered. Send the gate itself onward: signed-in users to their
      // songbook list, guests straight to the default hymnal.
      if (location == Routes.gate) {
        return signedIn ? Routes.songbooks : Routes.hymnal;
      }

      // A guest who lands on a signed-in-only area goes back to the gate.
      if (!signedIn && _requiresSignIn(location)) {
        return Routes.gate;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: Routes.gate,
        builder: (context, state) => const WelcomeGateScreen(),
      ),
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: Routes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: Routes.hymnal,
        builder: (context, state) => const DefaultHymnalScreen(),
      ),
      GoRoute(
        path: Routes.songbooks,
        builder: (context, state) => const SongbookListScreen(),
        routes: [
          GoRoute(
            path: ':songbookId',
            builder: (context, state) => SongListScreen(
              songbookId: state.pathParameters['songbookId']!,
            ),
            routes: [
              GoRoute(
                path: 'songs/:songId',
                builder: (context, state) => SongDetailScreen(
                  songId: state.pathParameters['songId']!,
                  songbookId: state.pathParameters['songbookId'],
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/songs/:songId',
        builder: (context, state) => SongDetailScreen(
          songId: state.pathParameters['songId']!,
        ),
      ),
      GoRoute(
        path: Routes.events,
        builder: (context, state) => const EventListScreen(),
      ),
      GoRoute(
        path: Routes.newEvent,
        builder: (context, state) => const EventEditorScreen(),
      ),
      GoRoute(
        path: Routes.downloads,
        builder: (context, state) => const OfflineManagerScreen(),
      ),
    ],
  );
});

/// Whether a guest must sign in before [location] is reachable.
///
/// Songs themselves are open to guests — the default hymnal *is* the guest
/// landing page — so under `/songbooks` only the picker and a book's own list
/// are gated, not the songs inside a book. Without that exception, tapping a
/// song on the hymnal bounced the guest to the gate and straight back to the
/// hymnal, so the tap looked like it did nothing.
bool _requiresSignIn(String location) {
  if (location.startsWith(Routes.songbooks)) {
    return !location.contains('/songs/');
  }
  return location.startsWith(Routes.events) ||
      location.startsWith(Routes.downloads);
}

/// Whether [role] may open a route. Used by screens to hide entry points, in
/// addition to RLS refusing the underlying data — defence in depth, since a
/// hidden button is a usability measure and RLS is the actual control.
bool canAccessEvents(AppRole role) => role.isSignedIn;

bool canManageEvents(AppRole role) => role.canManageEvents;
