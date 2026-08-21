import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/env.dart';
import 'core/router/app_router.dart';
import 'core/settings.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // A build with no credentials is a configuration mistake, not an outage. It
  // gets its own screen so the difference is obvious at a glance.
  if (!Env.isConfigured) {
    runApp(
      const _StartupFailureApp(
        title: 'Not configured',
        message: 'This build has no Supabase URL or anon key. Pass them with '
            '--dart-define=SUPABASE_URL=... and '
            '--dart-define=SUPABASE_ANON_KEY=...',
      ),
    );
    return;
  }

  try {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      // `publishableKey` is the current name for what the dashboard still calls
      // the anon key; a legacy anon key is accepted here unchanged.
      publishableKey: Env.supabaseAnonKey,
      // PKCE is the flow to use in a public client: the app holds no secret, so
      // an authorisation code alone must not be redeemable.
      authOptions: const FlutterAuthClientOptions(authFlowType: AuthFlowType.pkce),
    );
  } catch (error) {
    runApp(
      _StartupFailureApp(
        title: 'Could not reach the backend',
        message: 'Supabase failed to start up. Check the URL and key, and the '
            'device connection.\n\n$error',
      ),
    );
    return;
  }

  // Awaited here so every consumer can read preferences synchronously rather
  // than threading a FutureProvider through the widget tree.
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const NoahSongBookApp(),
    ),
  );
}

class NoahSongBookApp extends ConsumerWidget {
  const NoahSongBookApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'NOAH SongBook',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      // Follows the device. A hall is often dim, and a phone already set to dark
      // should not blind the row behind.
      themeMode: ThemeMode.system,
      routerConfig: ref.watch(routerProvider),
    );
  }
}

/// Shown when the app cannot start at all. Deliberately dependency-free — it has
/// to render even though nothing has been initialised.
class _StartupFailureApp extends StatelessWidget {
  const _StartupFailureApp({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NOAH SongBook',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.settings_outlined, size: 64),
                    const SizedBox(height: 20),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    Text(message, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
