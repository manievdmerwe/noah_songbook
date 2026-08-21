import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/local/app_database.dart';
import '../data/models/app_profile.dart';
import '../data/remote/catalog_api.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/catalog_repository.dart';
import '../data/repositories/download_repository.dart';
import '../data/repositories/sync_repository.dart';

// ============================================================================
// Dependency wiring.
//
// Written by hand rather than generated: riverpod_generator cannot currently
// co-resolve with Riverpod 3.4 plus the rest of this dependency set, and these
// declarations are short enough that codegen buys little.
// ============================================================================

/// The local SQLite mirror. One instance for the app's lifetime.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final supabaseClientProvider =
    Provider<SupabaseClient>((ref) => Supabase.instance.client);

final catalogApiProvider =
    Provider<CatalogApi>((ref) => CatalogApi(ref.watch(supabaseClientProvider)));

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(supabaseClientProvider)),
);

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(catalogApiProvider),
  ),
);

final syncRepositoryProvider = Provider<SyncRepository>(
  (ref) => SyncRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(catalogApiProvider),
  ),
);

final downloadRepositoryProvider = Provider<DownloadRepository>(
  (ref) => DownloadRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(catalogApiProvider),
  ),
);

// ---------------------------------------------------------------------------
// Session
// ---------------------------------------------------------------------------

/// How the user chose to enter the app.
///
/// [undecided] is what makes the welcome gate appear. The requirement is that
/// the app asks on open whether to continue without signing in, so this is not
/// persisted across launches — only a real session is.
enum SessionMode { undecided, guest, authenticated }

class SessionModeController extends Notifier<SessionMode> {
  @override
  SessionMode build() {
    // A one-time `read`, deliberately not a `watch`. Watching auth here would
    // rebuild this on Supabase's initialSession event — which carries a null
    // session for a guest — and silently throw the user back to the gate they
    // just dismissed.
    final signedIn = ref.read(authRepositoryProvider).isSignedIn;
    return signedIn ? SessionMode.authenticated : SessionMode.undecided;
  }

  void continueAsGuest() => state = SessionMode.guest;

  void markAuthenticated() => state = SessionMode.authenticated;

  void backToGate() => state = SessionMode.undecided;
}

final sessionModeProvider =
    NotifierProvider<SessionModeController, SessionMode>(
  SessionModeController.new,
);

/// Emits on sign-in, sign-out and token refresh.
final authStateChangesProvider = StreamProvider<AuthState>(
  (ref) => ref.watch(authRepositoryProvider).onAuthStateChange,
);

/// The caller's profile, and therefore their role.
///
/// Resolves to [AppProfile.guest] when there is no session, so consumers never
/// have to special-case "not signed in".
final currentProfileProvider = FutureProvider<AppProfile>((ref) async {
  // Re-resolve whenever auth changes, so a sign-out immediately downgrades the
  // role the UI is gating on.
  ref.watch(authStateChangesProvider);
  return ref.watch(authRepositoryProvider).loadProfile();
});

/// The caller's role, defaulting to guest while the profile loads.
///
/// Gating UI on this means a slow profile fetch hides privileged actions rather
/// than briefly showing them — failing closed, which is the safe direction.
final currentRoleProvider = Provider<AppRole>((ref) {
  return ref.watch(currentProfileProvider).value?.role ?? AppRole.guest;
});

// ---------------------------------------------------------------------------
// Sync
// ---------------------------------------------------------------------------

/// Fills the local mirror, and re-fills it whenever the role changes.
class SyncController extends AsyncNotifier<SyncResult?> {
  @override
  Future<SyncResult?> build() async {
    // Rebuild on role change. This is why the initial pull is forced: a user
    // promoted to super_user can suddenly read books whose `updated_at` has not
    // moved, so a delta pull would never mention them. Only a full re-pull
    // reveals them.
    ref.watch(currentRoleProvider);
    return ref.read(syncRepositoryProvider).syncAll(force: true);
  }

  /// Pull-to-refresh. Incremental, because nothing about visibility changed.
  Future<void> refresh() async {
    state = const AsyncLoading();
    final result = await ref.read(syncRepositoryProvider).syncAll();
    state = AsyncData(result);
  }
}

final syncControllerProvider =
    AsyncNotifierProvider<SyncController, SyncResult?>(SyncController.new);
