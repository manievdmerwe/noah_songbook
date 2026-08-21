/// Build-time configuration.
///
/// Credentials are compiled in from `env.json`, which is gitignored, so nothing
/// secret is committed:
///
/// ```powershell
/// flutter run -d chrome --dart-define-from-file=env.json
/// ```
///
/// These are **build-time** constants, not runtime settings: pressing Run in an
/// IDE without passing the file produces a build with no credentials at all,
/// which is why [isConfigured] exists and why the app says so on screen instead
/// of failing obscurely. Android Studio and VS Code each need the argument added
/// to their run configuration once — see README.md.
///
/// Use the **anon** key only. The `service_role` key bypasses every RLS policy
/// and must never be shipped in a client app — it belongs solely in the
/// importer, run from a trusted machine.
class Env {
  const Env._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');

  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Whether the app has enough configuration to reach a backend.
  ///
  /// When false the app still starts and shows a clear configuration screen
  /// rather than crashing on a null client — which matters because a
  /// misconfigured build is otherwise indistinguishable from an outage.
  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  /// Storage bucket holding scanned scores and recordings. Matches
  /// `supabase/05_storage.sql`.
  static const String mediaBucket = 'song-media';

  /// Lifetime of the signed URLs used to stream or download media.
  /// The bucket is private, so every media fetch needs one.
  static const Duration signedUrlTtl = Duration(hours: 6);
}
