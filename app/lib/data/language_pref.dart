import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Follow the iPhone, or lock German or English.
enum LanguagePref { system, de, en }

final languagePref = ValueNotifier<LanguagePref>(LanguagePref.system);

const languagePrefKey = 'languagePref';

/// German when [locale] is German, otherwise English. Used when following
/// the device.
Locale resolveSandLocale(Locale locale) =>
    locale.languageCode == 'de' ? const Locale('de') : const Locale('en');

/// Picks German if any preferred locale is German.
Locale resolveSandLocaleList(List<Locale>? locales) {
  for (final locale in locales ?? const <Locale>[]) {
    if (locale.languageCode == 'de') return const Locale('de');
  }
  return const Locale('en');
}

/// Locale the app should use for [pref] and the device [locales].
Locale localeForPref(LanguagePref pref, List<Locale>? locales) => switch (pref) {
      LanguagePref.de => const Locale('de'),
      LanguagePref.en => const Locale('en'),
      LanguagePref.system => resolveSandLocaleList(locales),
    };

Future<void> loadLanguagePref() async {
  final p = await SharedPreferences.getInstance();
  final saved = p.getString(languagePrefKey);
  languagePref.value = LanguagePref.values.firstWhere(
    (v) => v.name == saved,
    orElse: () => LanguagePref.system,
  );
}

Future<void> saveLanguagePref(LanguagePref pref) async {
  languagePref.value = pref;
  final p = await SharedPreferences.getInstance();
  await p.setString(languagePrefKey, pref.name);
}
