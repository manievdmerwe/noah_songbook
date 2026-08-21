import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_profile.dart';

/// Authentication and role resolution.
///
/// The app is usable without signing in at all — a guest reads the standard
/// hymnal — so every method here tolerates the absence of a session and
/// resolves to [AppProfile.guest] rather than throwing.
class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  Session? get currentSession => _client.auth.currentSession;
  User? get currentUser => _client.auth.currentUser;
  bool get isSignedIn => currentSession != null;

  /// Emits on sign-in, sign-out and token refresh.
  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Registers a new account.
  ///
  /// [churchId] and [communityId] are passed as user metadata so the
  /// `handle_new_user` trigger can populate the profile immediately. They are
  /// optional: an account with neither still works, it just sees only public
  /// songbooks until an administrator assigns it.
  Future<void> signUp({
    required String email,
    required String password,
    String? displayName,
    String? churchId,
    String? communityId,
  }) async {
    await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {
        if (displayName != null && displayName.trim().isNotEmpty)
          'display_name': displayName.trim(),
        // Null-aware map entries: omitted entirely when the value is null, so
        // an unassigned account does not send explicit nulls to the trigger.
        'church_id': ?churchId,
        'community_id': ?communityId,
      },
    );
  }

  Future<void> signOut() => _client.auth.signOut();

  Future<void> sendPasswordReset(String email) =>
      _client.auth.resetPasswordForEmail(email.trim());

  /// Resolves the caller's profile, and therefore their role.
  ///
  /// Returns [AppProfile.guest] when there is no session. If the row is missing
  /// — which happens when the `auth.users` trigger could not be created,
  /// something recent Supabase projects sometimes refuse — it is created here
  /// and re-read. That fallback is why the app does not depend on the trigger.
  Future<AppProfile> loadProfile() async {
    final user = currentUser;
    if (user == null) return AppProfile.guest;

    final existing = await _selectProfile(user.id);
    if (existing != null) return existing;

    await _createProfile(user);
    final created = await _selectProfile(user.id);

    // Still absent means RLS refused the insert. Degrade to the least
    // privileged signed-in role rather than blocking sign-in entirely.
    return created ??
        AppProfile(id: user.id, role: AppRole.authenticatedUser);
  }

  Future<AppProfile?> _selectProfile(String userId) async {
    final row = await _client
        .from('profile')
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (row == null) return null;
    return AppProfile.fromJson(row);
  }

  Future<void> _createProfile(User user) async {
    try {
      // Only id and display_name are sent. Deliberately never role, church_id
      // or community_id: app_guard_profile_update rejects a client changing
      // those, and it should — otherwise a user could self-promote.
      await _client.from('profile').upsert({
        'id': user.id,
        'display_name':
            user.userMetadata?['display_name'] as String? ?? user.email,
      });
    } on PostgrestException {
      // Swallowed: loadProfile's null-check already handles the failure, and a
      // missing profile must not prevent an otherwise valid sign-in.
    }
  }

  Future<void> updatePreferredLanguage(String languageId) async {
    final user = currentUser;
    if (user == null) return;
    await _client
        .from('profile')
        .update({'preferred_language_id': languageId})
        .eq('id', user.id);
  }

  Future<void> updateDisplayName(String displayName) async {
    final user = currentUser;
    if (user == null) return;
    await _client
        .from('profile')
        .update({'display_name': displayName.trim()})
        .eq('id', user.id);
  }
}
