import 'package:flutter_test/flutter_test.dart';
import 'package:noah_songbook/core/router/app_router.dart';
import 'package:noah_songbook/data/models/app_profile.dart';

/// The role rules are the only place in the client that encodes the
/// requirements' four access levels, so they are worth pinning down. RLS is the
/// real control; these tests cover the UI's half of the decision.
void main() {
  group('AppRole.fromDb', () {
    test('maps the app_role enum values', () {
      expect(AppRole.fromDb('system_user'), AppRole.systemUser);
      expect(AppRole.fromDb('super_user'), AppRole.superUser);
      expect(AppRole.fromDb('authenticated_user'), AppRole.authenticatedUser);
    });

    test('falls back to the least-privileged signed-in tier', () {
      // A role added to the backend later must not lock existing clients out.
      expect(AppRole.fromDb('future_role'), AppRole.authenticatedUser);
      expect(AppRole.fromDb(null), AppRole.authenticatedUser);
    });
  });

  group('capabilities', () {
    test('only super users and system users share books and manage events', () {
      for (final role in AppRole.values) {
        final privileged =
            role == AppRole.superUser || role == AppRole.systemUser;
        expect(role.canShareSongbooks, privileged, reason: role.name);
        expect(role.canManageEvents, privileged, reason: role.name);
        expect(canManageEvents(role), privileged, reason: role.name);
      }
    });

    test('a guest is not signed in and reaches no signed-in area', () {
      expect(AppRole.guest.isSignedIn, isFalse);
      expect(canAccessEvents(AppRole.guest), isFalse);
      expect(canAccessEvents(AppRole.authenticatedUser), isTrue);
    });
  });

  group('AppProfile', () {
    test('the guest identity carries no church', () {
      expect(AppProfile.guest.isGuest, isTrue);
      expect(AppProfile.guest.churchId, isNull);
    });

    test('a signed-in account with no community is awaiting assignment', () {
      const unassigned = AppProfile(id: 'u1', role: AppRole.authenticatedUser);
      expect(unassigned.awaitingAssignment, isTrue);

      const assigned = AppProfile(
        id: 'u2',
        role: AppRole.authenticatedUser,
        churchId: 'c1',
        communityId: 'm1',
      );
      expect(assigned.awaitingAssignment, isFalse);
    });

    test('a guest is never described as awaiting assignment', () {
      // Guests have no profile row at all, so the prompt to ask an
      // administrator for a community would be nonsense.
      expect(AppProfile.guest.awaitingAssignment, isFalse);
    });
  });
}
