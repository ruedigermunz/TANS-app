import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:training_os/data/language_pref.dart';
import 'package:training_os/data/whoop_like_mode.dart';
import 'package:training_os/sand_l10n.dart';
import 'package:flutter/widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('toggle overlay restores the original values instantly', () {
    final original = {'2026-01-01': 62.0, '2026-01-02': 71.0};
    final t = WhoopLikeToggle(original);
    expect(t.shown, original);
    t.enable({'2026-01-01': 58.0, '2026-01-02': 74.0});
    expect(t.shown['2026-01-01'], 58.0);
    t.disable();
    expect(t.shown, original);
  });

  test('language preference persists and resolves', () async {
    SharedPreferences.setMockInitialValues({});
    await saveLanguagePref(LanguagePref.de);
    languagePref.value = LanguagePref.system;
    await loadLanguagePref();
    expect(languagePref.value, LanguagePref.de);
    expect(localeForPref(LanguagePref.de, [const Locale('en')]), const Locale('de'));
    expect(localeForPref(LanguagePref.en, [const Locale('de')]), const Locale('en'));
    expect(localeForPref(LanguagePref.system, [const Locale('de', 'DE')]), const Locale('de'));
    expect(localeForPref(LanguagePref.system, [const Locale('fr')]), const Locale('en'));
    expect(sandLocale(), const Locale('de'));
    await saveLanguagePref(LanguagePref.system);
  });
}
