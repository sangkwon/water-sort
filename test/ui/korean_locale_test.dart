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

  // Flutter breaks Korean text between any two syllables, splitting words
  // like "사라집니/다". In text that wraps (descriptions, dialogs, messages) a
  // word joiner (U+2060) between syllables keeps words whole. One-line labels
  // skip it: it picks up letterSpacing and spreads the syllables apart.
  test('wrapping Korean strings join syllables so words do not split', () {
    final json =
        jsonDecode(File('lib/l10n/app_ko.arb').readAsStringSync())
            as Map<String, dynamic>;
    final bare = RegExp('[\\uac00-\\ud7a3]{2}');
    for (final key in [
      'settingHintHelperDesc',
      'settingSolvabilityIndicatorDesc',
      'settingPourTargetHintDesc',
      'settingIdleHintDesc',
      'restartLevel',
      'restartLevelDesc',
      'randomIceDesc',
      'randomCoverDesc',
      'randomHiddenWaterDesc',
    ]) {
      expect(
        bare.hasMatch(json[key] as String),
        isFalse,
        reason: '$key has syllables without a word joiner',
      );
    }
    for (final key in ['startGame', 'homeSubtitle', 'sectionGameplayRules']) {
      expect(json[key], isNot(contains('\u2060')), reason: key);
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

      expect(find.text('게임 시작'), findsOneWidget);
      expect(find.text('레벨 게임'), findsOneWidget);
      expect(find.text('Start Game'), findsNothing);
    });
  });
}
