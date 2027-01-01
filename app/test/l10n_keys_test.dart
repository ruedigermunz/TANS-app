import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('German and English ARB files declare the same keys', () {
    Set<String> keys(String path) {
      final map = jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
      return map.keys.where((k) => !k.startsWith('@')).toSet();
    }

    final en = keys('lib/l10n/app_en.arb');
    final de = keys('lib/l10n/app_de.arb');
    expect(de.difference(en), isEmpty, reason: 'keys only in app_de.arb');
    expect(en.difference(de), isEmpty, reason: 'keys only in app_en.arb');
    expect(en, isNotEmpty);
  });
}
