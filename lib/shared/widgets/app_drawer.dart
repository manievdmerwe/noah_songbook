import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/app_router.dart';
import '../../data/models/app_profile.dart';

/// Primary navigation.
///
/// Entries are role-aware: a guest sees the hymnal and an invitation to sign in,
/// while events and downloads only appear once signed in. That is a usability
/// measure layered on top of RLS, which is the real access control — hiding a
/// button is not security by itself.
class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile =
        ref.watch(currentProfileProvider).value ?? AppProfile.guest;
    final role = profile.role;
    final scheme = Theme.of(context).colorScheme;

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _Header(profile: profile),
            if (role.isSignedIn)
              ListTile(
                leading: const Icon(Icons.library_books_outlined),
                title: const Text('Songbooks'),
                onTap: () => _go(context, Routes.songbooks),
              ),
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: const Text('Standard hymnal'),
              onTap: () => _go(context, Routes.hymnal),
            ),
            if (role.isSignedIn)
              ListTile(
                leading: const Icon(Icons.event_outlined),
                title: const Text('Events'),
                onTap: () => _go(context, Routes.events),
              ),
            if (role.isSignedIn)
              ListTile(
                leading: const Icon(Icons.download_outlined),
                title: const Text('Offline downloads'),
                onTap: () => _go(context, Routes.downloads),
              ),
            const Divider(),
            if (role.isSignedIn)
              ListTile(
                leading: Icon(Icons.logout, color: scheme.error),
                title: Text('Sign out', style: TextStyle(color: scheme.error)),
                onTap: () async {
                  Navigator.of(context).pop();
                  await ref.read(authRepositoryProvider).signOut();
                  // The mirror is wiped so one user's private choir books do
                  // not linger on a shared device for the next person.
                  await ref.read(syncRepositoryProvider).reset();
                  ref.read(sessionModeProvider.notifier).backToGate();
                },
              )
            else
              ListTile(
                leading: const Icon(Icons.login),
                title: const Text('Sign in'),
                subtitle: const Text('See your community songbooks'),
                onTap: () => _go(context, Routes.login),
              ),
          ],
        ),
      ),
    );
  }

  void _go(BuildContext context, String location) {
    Navigator.of(context).pop();
    context.go(location);
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.profile});

  final AppProfile profile;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: scheme.primaryContainer,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NOAH SongBook',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            profile.displayName ?? profile.role.label,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: scheme.onPrimaryContainer),
          ),
          if (profile.isGuest)
            Text(
              'Browsing as guest',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.onPrimaryContainer),
            )
          else
            Text(
              profile.role.label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: scheme.onPrimaryContainer),
            ),
        ],
      ),
    );
  }
}
