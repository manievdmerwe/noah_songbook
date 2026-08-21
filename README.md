# NOAH SongBook

A digital hymnal and songbook for church communities: Android, iPhone and web from one
Flutter codebase, with Supabase for data and authentication, and multi-tenanting keyed on
the church.

## Where things are

| Path | What lives there |
|---|---|
| `lib/core` | Config, theme, router, settings, dependency wiring |
| `lib/data/local` | Drift (SQLite) mirror — the read source for every list and lyric screen |
| `lib/data/remote` | Supabase REST + Storage wrapper |
| `lib/data/repositories` | Auth, catalogue, delta sync, offline media downloads |
| `lib/features` | One folder per screen area |
| `supabase/` | Schema, access-control functions, RLS policies, seed, storage — see its README |
| `tools/` | The lyrics importer, run from a trusted machine — see its README |
| `docs/DATA_MODEL.md` | The schema, and where it departs from `Entity Diagram.drawio` |

## Running it

Copy `env.example.json` to **`env.json`** and fill in your project's URL and **anon**
(publishable) key — never `service_role`, which bypasses every RLS policy. `env.json` is
gitignored, so nothing secret is committed.

```powershell
flutter run -d chrome --dart-define-from-file=env.json
flutter run -d emulator-5554 --dart-define-from-file=env.json   # or any device id
```

`flutter devices` lists what is available; `run_web.ps1` is a shortcut for the above.

### Running from an IDE

These credentials are compiled in at **build time**, so pressing Run without that argument
produces a build with no credentials, and the app opens on a "Not configured" screen. That is
deliberate — a misconfigured build is otherwise indistinguishable from an outage — but it means
each IDE needs telling once:

- **Android Studio / IntelliJ** — Run → Edit Configurations → your Flutter configuration →
  *Additional run args*: `--dart-define-from-file=env.json`
- **VS Code** — in `.vscode/launch.json`, add to the configuration:
  `"toolArgs": ["--dart-define-from-file=env.json"]`
- **Command line** — as above.

Do the same for `flutter build apk` / `ipa` / `web`, or the release build will ship
unconfigured.

```powershell
flutter analyze
flutter test
```

## State of play

Complete and compiling: welcome gate, sign-in and registration, the guest hymnal, songbook
and song lists with search by name and by number-in-book, song detail with per-language
lyrics, the scanned score, per-voice MP3 playback, cross-book jump, songbook sharing, event
creation with attached songbooks, and offline downloads.

**The backend is live and verified.** The schema, policies and seed are applied; the four test
accounts exist (`supabase/06_test_users.sql`). Verified against the real project, signed in as
each role: a guest sees exactly the public hymnal and cannot write; a Bethlehem member gains
Sharon's book the moment it is shared and loses it when revoked, and never sees it unshared; a
super_user is confined to their own church; a member cannot promote themselves but can still
edit their own display name; a soft-deleted book replicates as a tombstone while its contents
stop being readable. `flutter test` covers the local SQL against a real SQLite engine, and
`test/live_sync_test.dart` runs the actual sync against the project.

Five defects were found by that exercise and fixed — see `supabase/07_read_policy_fixes.sql`
and `docs/DATA_MODEL.md` §5–6. The one worth knowing about: the delta cursor was stored as a
`DateTime`, which drift truncates to whole seconds, so every sync re-downloaded the entire
catalogue.

Outstanding, in the order it matters:

1. **The real words still have to be loaded.** The seed's lyrics are deliberate placeholders.
   The importer is written and verified — see [tools/README.md](tools/README.md) — so this is now
   a matter of filling in [tools/lyrics_template.csv](tools/lyrics_template.csv) from the printed
   hymnals and running it. It reports without writing unless given `--apply`.
2. **Scores and recordings still have to be uploaded.** The uploader is written and the storage
   policies are now verified with real objects — a guest can fetch the public hymnal's score and
   nothing else — so this too is a matter of running it over your scans and MP3s. Most seeded
   media paths are still dangling, which the app renders as "not available".
3. **The UI has not been walked through by hand.** Every screen compiles, the routes resolve
   and the queries behind them are tested, but nobody has yet tapped through the app on a
   phone.
