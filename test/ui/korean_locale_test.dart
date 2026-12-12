import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/main.dart';
import 'package:watersort/ui/providers.dart';

import '../helpers/test_hive.dart';

Set<String> arbKeys(String lang) {
  final json =
      jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync())
          as Map<String, dynamic>;
  return json.keys.where((k) => !k.startsWith('@')).toSet();
}

void main() {
  test('Korean is a supported locale', () {
    expect(
      AppLocalizations.supportedLocales.map((l) => l.languageCode),
      contains('ko'),
    );
  });

  test('Korean translation has every English key', () {
    expect(arbKeys('ko'), arbKeys('en'));
  });

  group('app in Korean', () {
    late TestHive hive;

    setUp(() async {
      hive = await TestHive.open();
      await hive.repository().setHolidayGreetingShown();
    });
    tearDown(() async => hive.dispose());

    testWidgets('saved locale ko shows Korean home screen', (tester) async {
      await hive.repository().setLocale('ko');
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [hiveServiceProvider.overrideWithValue(hive.service)],
          child: const WaterSortApp(),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('게임 시작'), findsOneWidget);
      expect(find.text('설정'), findsOneWidget);
      expect(find.text('Start Game'), findsNothing);
    });
  });
}
