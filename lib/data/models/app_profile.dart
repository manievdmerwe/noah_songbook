/// The four access levels from the requirements.
///
/// [guest] has no database representation — an unauthenticated user simply has
/// no session, and the backend sees them as the Postgres `anon` role. Keeping
/// it in this enum lets the UI treat "not signed in" as just another role when
/// deciding what to show.
enum AppRole {
  guest,
  authenticatedUser,
  superUser,
  systemUser;

  /// Parses the `app_role` enum value stored in `public.profile.role`.
  /// Unknown values fall back to the least-privileged signed-in tier rather
  /// than throwing, so a future backend role can never lock users out.
  static AppRole fromDb(String? value) => switch (value) {
        'system_user' => AppRole.systemUser,
        'super_user' => AppRole.superUser,
        'authenticated_user' => AppRole.authenticatedUser,
        _ => AppRole.authenticatedUser,
      };

  bool get isSignedIn => this != AppRole.guest;

  /// May share songbooks and create events. Per the requirements, this is
  /// restricted to super users and system users.
  bool get canShareSongbooks =>
      this == AppRole.superUser || this == AppRole.systemUser;

  bool get canManageEvents => canShareSongbooks;

  /// May create and edit songs and songbooks.
  bool get canAuthorContent => canShareSongbooks;

  /// Full administrative access across every church.
  bool get isSystemAdmin => this == AppRole.systemUser;

  String get label => switch (this) {
        AppRole.guest => 'Guest',
        AppRole.authenticatedUser => 'Member',
        AppRole.superUser => 'Super User',
        AppRole.systemUser => 'System Administrator',
      };
}

/// A signed-in user's profile, mirroring `public.profile`.
class AppProfile {
  const AppProfile({
    required this.id,
    required this.role,
    this.churchId,
    this.communityId,
    this.memberId,
    this.displayName,
    this.preferredLanguageId,
  });

  /// The guest identity, used when there is no session at all.
  static const AppProfile guest = AppProfile(id: '', role: AppRole.guest);

  final String id;
  final AppRole role;
  final String? churchId;
  final String? communityId;
  final String? memberId;
  final String? displayName;
  final String? preferredLanguageId;

  bool get isGuest => role == AppRole.guest;

  /// True when an account exists but has not yet been assigned a church and
  /// community. Such a user can only see public songbooks, so the UI explains
  /// that rather than showing a puzzlingly empty list.
  bool get awaitingAssignment =>
      !isGuest && (churchId == null || communityId == null);

  factory AppProfile.fromJson(Map<String, dynamic> json) => AppProfile(
        id: json['id'] as String,
        role: AppRole.fromDb(json['role'] as String?),
        churchId: json['church_id'] as String?,
        communityId: json['community_id'] as String?,
        memberId: json['member_id'] as String?,
        displayName: json['display_name'] as String?,
        preferredLanguageId: json['preferred_language_id'] as String?,
      );

  AppProfile copyWith({
    String? displayName,
    String? preferredLanguageId,
  }) =>
      AppProfile(
        id: id,
        role: role,
        churchId: churchId,
        communityId: communityId,
        memberId: memberId,
        displayName: displayName ?? this.displayName,
        preferredLanguageId: preferredLanguageId ?? this.preferredLanguageId,
      );
}
