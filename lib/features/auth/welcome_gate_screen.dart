import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/router/app_router.dart';

/// The first thing the app shows: "do you want to sign in, or just browse?"
///
/// This exists because the requirement is explicit that the app asks on open
/// whether to use unauthenticated access, and that answering "no" lands the
/// user directly on the default hymnal. Guest is presented first and most
/// prominently — most people opening this in a service just want the words.
class WelcomeGateScreen extends ConsumerWidget {
  const WelcomeGateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(
                    Icons.menu_book_rounded,
                    size: 76,
                    color: scheme.primary,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'NOAH SongBook',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Hymnals and community songbooks, on your phone.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 44),

                  FilledButton.icon(
                    onPressed: () {
                      ref.read(sessionModeProvider.notifier).continueAsGuest();
                      context.go(Routes.hymnal);
                    },
                    icon: const Icon(Icons.menu_book_outlined),
                    label: const Text('Continue without signing in'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Opens the standard hymnal straight away.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),

                  const SizedBox(height: 28),
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text('or'),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 28),

                  OutlinedButton.icon(
                    onPressed: () => context.go(Routes.login),
                    icon: const Icon(Icons.login),
                    label: const Text('Sign in'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Signing in adds your community songbooks, choir books, '
                    'events and offline downloads.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
