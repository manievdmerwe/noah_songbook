// ignore_for_file: avoid_print
//
// Shared plumbing for the command-line tools. These are developer tools run from
// a trusted machine, so printing IS the user interface.

import 'dart:io';

import 'package:supabase/supabase.dart';

/// Tiny `--flag` / `--key=value` parser, so the tools need no extra dependency.
class CliArgs {
  CliArgs(this._values, this._flags);

  final Map<String, String> _values;
  final Set<String> _flags;

  static CliArgs parse(List<String> arguments) {
    final values = <String, String>{};
    final flags = <String>{};
    for (var i = 0; i < arguments.length; i++) {
      final arg = arguments[i];
      if (!arg.startsWith('--')) continue;
      final body = arg.substring(2);
      final split = body.indexOf('=');
      if (split != -1) {
        values[body.substring(0, split)] = body.substring(split + 1);
      } else if (i + 1 < arguments.length &&
          !arguments[i + 1].startsWith('--')) {
        // Support `--file lyrics.csv` as well as `--file=lyrics.csv`.
        values[body] = arguments[++i];
      } else {
        flags.add(body);
      }
    }
    return CliArgs(values, flags);
  }

  String? value(String name) => _values[name];
  bool flag(String name) => _flags.contains(name);
  bool get help => flag('help') || flag('h');
  bool get apply => flag('apply');
}

Never fail(String message) {
  stderr.writeln('\n$message');
  exit(1);
}

/// A signed-in client, plus who it signed in as.
class Session {
  const Session(this.client, this.role, this.email, this.churchId);

  final SupabaseClient client;
  final String role;
  final String email;
  final String? churchId;

  bool get isSystem => role == 'system_user';
}

/// Signs in from `--url/--key/--email/--password` or the matching environment
/// variables, and refuses to continue as a role that cannot write.
///
/// Deliberately a normal account rather than a `service_role` key: these tools
/// should be bound by the same RLS as the app, so a mistake here cannot do
/// anything a system administrator could not do in the app.
Future<Session> connect(CliArgs args) async {
  final url = args.value('url') ?? Platform.environment['SUPABASE_URL'];
  final key = args.value('key') ?? Platform.environment['SUPABASE_ANON_KEY'];
  final email = args.value('email') ?? Platform.environment['IMPORTER_EMAIL'];
  final password =
      args.value('password') ?? Platform.environment['IMPORTER_PASSWORD'];

  if (url == null || key == null) {
    fail('set SUPABASE_URL and SUPABASE_ANON_KEY (or pass --url and --key)');
  }
  if (email == null || password == null) {
    fail('set IMPORTER_EMAIL and IMPORTER_PASSWORD (or pass --email and '
        '--password). Use the system administrator account for the standard '
        'hymnal.');
  }

  final client = SupabaseClient(url, key);
  try {
    await client.auth.signInWithPassword(email: email, password: password);
  } on AuthException catch (e) {
    fail('could not sign in as $email: ${e.message}');
  }

  final profile = await client
      .from('profile')
      .select('role, church_id')
      .eq('id', client.auth.currentUser!.id)
      .maybeSingle();
  final role = profile?['role'] as String? ?? 'unknown';

  print('Signed in as $email ($role)');
  if (role != 'system_user' && role != 'super_user') {
    fail('role "$role" may not write. RLS will refuse every statement; use a '
        'super_user or system_user account.');
  }

  return Session(client, role, email, profile?['church_id'] as String?);
}

/// Case- and space-insensitive form, for comparing titles.
String fold(String value) =>
    value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// `Amazing Grace` -> `amazing-grace`, matching the object naming the seed uses.
String slugify(String value) => value
    .trim()
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
    .replaceAll(RegExp(r'^-+|-+$'), '');
