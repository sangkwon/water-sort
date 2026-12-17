import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watersort/ui/features/home/views/settings_view.dart';

void main() {
  const base = 'https://sangkwon.github.io/water-sort/privacy-policy/';

  test('Korean opens the Korean section at the top', () {
    expect(privacyPolicyUrl(const Locale('ko')), base);
  });

  test('other locales jump to the English section', () {
    expect(privacyPolicyUrl(const Locale('en')), '$base#english');
    expect(privacyPolicyUrl(const Locale('de')), '$base#english');
  });
}
