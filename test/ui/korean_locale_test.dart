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

/// [text] as the Korean strings store it, with word joiners between syllables.
String ko(String text) =>
    text.replaceAllMapped(RegExp('(?<=[가-힣])(?=[가-힣])'), (_) => '\u2060');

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

  // Flutter breaks Korean text between any two syllables, splitting words
  // like "사라집니/다". A word joiner (U+2060) between syllables keeps words
  // whole so lines break only at spaces.
  test('Korean strings join syllables so words do not split', () {
    final json =
        jsonDecode(File('lib/l10n/app_ko.arb').readAsStringSync())
            as Map<String, dynamic>;
    final bare = RegExp('[\\uac00-\\ud7a3]{2}');
    for (final entry in json.entries) {
      if (entry.key.startsWith('@')) continue;
      expect(
        bare.hasMatch(entry.value as String),
        isFalse,
        reason: '${entry.key} has syllables without a word joiner',
      );
    }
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

      expect(find.text(ko('게임 시작')), findsOneWidget);
      expect(find.text(ko('설정')), findsOneWidget);
      expect(find.text('Start Game'), findsNothing);
    });
  });
}
