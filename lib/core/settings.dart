import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme/app_theme.dart';

/// Overridden in `main()` after the instance is awaited, so every consumer can
/// read preferences synchronously instead of threading a FutureProvider through
/// the widget tree.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

const _kLyricScale = 'lyric_scale';
const _kLanguageCode = 'preferred_language_code';

/// Lyric text size, persisted.
///
/// Worth persisting rather than defaulting each launch: someone who needs
/// larger text needs it every single time, and re-setting it at the start of
/// every service would be a daily annoyance.
class LyricScaleController extends Notifier<double> {
  @override
  double build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs.getDouble(_kLyricScale) ?? AppTheme.defaultLyricScale;
  }

  Future<void> set(double value) async {
    state = value;
    await ref.read(sharedPreferencesProvider).setDouble(_kLyricScale, value);
  }

  Future<void> increase() => _step(1);
  Future<void> decrease() => _step(-1);

  Future<void> _step(int direction) {
    const steps = AppTheme.lyricScaleSteps;
    final current = steps.indexOf(state);
    // An unrecognised stored value (e.g. from a future build with a different
    // ladder) falls back to the default rather than throwing on index -1.
    final base = current == -1 ? steps.indexOf(AppTheme.defaultLyricScale) : current;
    final next = (base + direction).clamp(0, steps.length - 1);
    return set(steps[next]);
  }

  bool get canIncrease => state < AppTheme.lyricScaleSteps.last;
  bool get canDecrease => state > AppTheme.lyricScaleSteps.first;
}

final lyricScaleProvider = NotifierProvider<LyricScaleController, double>(
  LyricScaleController.new,
);

/// The language the user last read lyrics in.
///
/// Stored as a BCP-47 code rather than a language id so the preference survives
/// a database reseed, where ids change but codes do not.
class PreferredLanguageController extends Notifier<String?> {
  @override
  String? build() =>
      ref.read(sharedPreferencesProvider).getString(_kLanguageCode);

  Future<void> set(String code) async {
    state = code;
    await ref.read(sharedPreferencesProvider).setString(_kLanguageCode, code);
  }
}

final preferredLanguageProvider =
    NotifierProvider<PreferredLanguageController, String?>(
  PreferredLanguageController.new,
);
