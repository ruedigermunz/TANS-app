import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'data/language_pref.dart';
import 'l10n/app_localizations.dart';

export 'data/language_pref.dart' show LanguagePref, languagePref, localeForPref;
export 'l10n/app_localizations.dart';

/// German when the device language is German, otherwise English.
/// A saved language choice overrides the device.
Locale sandLocale([Locale? locale]) {
  if (locale != null) return resolveSandLocale(locale);
  return localeForPref(languagePref.value, [_deviceLocale()]);
}

Locale _deviceLocale() {
  try {
    return WidgetsBinding.instance.platformDispatcher.locale;
  } catch (_) {
    // Unit tests that never start a binding stay on English.
    return const Locale('en');
  }
}

/// Picks German if any preferred locale is German.
Locale sandLocaleList(List<Locale>? locales) => localeForPref(languagePref.value, locales);

/// Localizations for the current device language. Safe outside [BuildContext]
/// (word helpers, widgets, notifications).
AppLocalizations get sandL10n => lookupAppLocalizations(sandLocale());

AppLocalizations l10nOf(BuildContext context) => AppLocalizations.of(context);

String get sandLocaleName => sandLocale().languageCode == 'de' ? 'de_DE' : 'en_US';

/// `1450` → `1,450` (en) or `1.450` (de).
String formatThousands(num n) => NumberFormat.decimalPattern(sandLocaleName).format(n.round());

/// Fixed decimals with the locale separator: `3.1` / `3,1`.
String formatDecimal(num n, {int digits = 1}) =>
    NumberFormat.decimalPatternDigits(locale: sandLocaleName, decimalDigits: digits).format(n);

const _enWeekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const _enMonths = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// `Friday 1 January` / `Freitag, 1. Januar`.
String formatLongDate(DateTime d) {
  if (sandLocale().languageCode == 'de') {
    return DateFormat('EEEE, d. MMMM', 'de_DE').format(d);
  }
  return '${_enWeekdays[d.weekday - 1]} ${d.day} ${_enMonths[d.month - 1]}';
}

String formatWeekday(DateTime d, {bool short = false}) =>
    DateFormat(short ? 'E' : 'EEEE', sandLocaleName).format(d);

String formatMonth(DateTime d) => DateFormat('MMMM', sandLocaleName).format(d);
