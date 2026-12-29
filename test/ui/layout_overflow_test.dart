import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Key, Scrollable, SizedBox;
import 'package:watersort/domain/models/extra_tube_charges.dart';
import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/main.dart';
import 'package:watersort/ui/features/game/views/game_view.dart';
import 'package:watersort/ui/features/game/views/star_guide.dart';
import 'package:watersort/ui/providers.dart';

import '../helpers/app_harness.dart';
import '../helpers/fake_audio.dart';
import '../helpers/fixed_level_generator.dart';
import '../helpers/test_hive.dart';

const r = Color(0xFFFF0000);
const g = Color(0xFF00FF00);

const level = GameLevel(
  levelNumber: 1,
  optimalMoves: 3,
  tubes: [
    Tube(colors: [r, r, g, g]),
    Tube(colors: [g, g, r, r]),
    Tube(colors: []),
  ],
);

/// Phone widths (logical px) and device font sizes the screens must fit.
/// The cafe theme scales text by another 1.15 on top of these. 320dp only at
/// the default font size: the home screen runs out of height there at x1.3.
const sizes = [
  (320.0, 1.0),
  (360.0, 1.0),
  (360.0, 1.3),
  (384.0, 1.0),
  (384.0, 1.3),
  (411.0, 1.0),
  (411.0, 1.3),
];

/// Tests render text in the square Ahem font by default, which is far wider
/// than real glyphs. Load the app's own fonts (and Material's Roboto/icons from
/// the Flutter SDK) so widths match a phone.
Future<void> loadRealFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = File(f).readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  await load('Fredoka', [
    for (final w in [400, 500, 600, 700]) 'assets/fonts/Fredoka-$w.ttf',
  ]);
  final sdk = File(
    Platform.resolvedExecutable,
  ).parent.parent.parent.parent.path;
  final material = '$sdk/artifacts/material_fonts';
  if (Directory(material).existsSync()) {
    await load('Roboto', [
      for (final w in ['Regular', 'Medium', 'Bold', 'Black'])
        '$material/Roboto-$w.ttf',
    ]);
    await load('MaterialIcons', ['$material/MaterialIcons-Regular.otf']);
  }
}

void main() {
  late TestHive hive;

  setUpAll(loadRealFonts);
  setUpAll(initAudioOutsideFakeAsync);
  setUp(installFakeAudio);
  setUp(() async {
    hive = await TestHive.open();
  });
  tearDown(() async => hive.dispose());

  Future<void> pumpApp(
    WidgetTester tester,
    double width,
    double textScale,
  ) async {
    tester.view.physicalSize = Size(width * 3, width * 3 * 2340 / 1080);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hiveServiceProvider.overrideWithValue(hive.service),
          levelGeneratorProvider.overrideWithValue(FixedLevelGenerator(level)),
        ],
        child: const WaterSortApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> pumpFor(WidgetTester tester, Duration d) async {
    for (var t = Duration.zero; t < d; t += const Duration(milliseconds: 100)) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  for (final lang in ['en', 'ko', 'de']) {
    for (final (width, scale) in [...sizes, (360.0, 2.0)]) {
      testWidgets('the star guide fits at ${width}dp, font x$scale, $lang (#177)', (tester) async {
        await hive.repository().setLocale(lang);
        await pumpApp(tester, width, scale);
        await tester.tap(find.byKey(const Key('home_play_button')));
        await pumpFor(tester, const Duration(milliseconds: 600));
        await waitForGame(tester);
        await tester.tap(find.byKey(const Key('star_target')));
        await pumpFor(tester, const Duration(milliseconds: 400));
        final guide = tester.getRect(find.byType(StarGuide));
        expect(guide.top, greaterThanOrEqualTo(0));
        expect(guide.right, lessThanOrEqualTo(width));
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final (width, scale) in sizes) {
    testWidgets('game bars fit at ${width}dp, font x$scale', (
      tester,
    ) async {
      final repo = hive.repository();
      // Every button, and no charge left.
      await repo.saveExtraTubeCharges(
        ExtraTubeCharges(
          charges: 0,
          anchor: DateTime.now(),
        ),
      );
      await repo.setHintHelperEnabled(true);
      await repo.setSolvabilityIndicatorEnabled(true);
      await pumpApp(tester, width, scale);

      await tester.tap(find.text('Start Game'));
      await pumpFor(tester, const Duration(milliseconds: 600));
      expect(find.byType(GameView), findsOneWidget);
      await waitForGame(tester);
      expect(find.text('Undo'), findsOneWidget);
      expect(find.byTooltip('Hint'), findsOneWidget);
      expect(find.byTooltip('Add Tube'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // A growing move count must still fit.
      for (var i = 0; i < 4; i++) {
        await pour(tester, 0, 2);
        await pumpFor(tester, const Duration(milliseconds: 1500));
        await tester.tap(find.text('Undo'));
        await pumpFor(tester, const Duration(milliseconds: 1500));
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('Settings fits at ${width}dp, font x$scale', (tester) async {
      await pumpApp(tester, width, scale);
      await tester.tap(find.byKey(const Key('home_settings_button')));
      await pumpFor(tester, const Duration(milliseconds: 800));
      expect(tester.takeException(), isNull);
    });
  }

  // Every language, also the smallest phone with large fonts.
  for (final lang in ['en', 'ko', 'de']) {
    for (final (width, scale) in [...sizes, (320.0, 1.3), (360.0, 1.6), (360.0, 2.0)]) {
      testWidgets('home is not scaled down at ${width}dp, font x$scale, $lang (#88)', (tester) async {
        await hive.repository().setLocale(lang);
        await pumpApp(tester, width, scale);
        expect(tester.takeException(), isNull);
        // Home never scrolls (#81).
        expect(find.byType(Scrollable), findsNothing);

        // The menu is drawn at its real size, all of it on screen.
        final menu = find.byKey(const Key('home_menu'));
        final content = find.descendant(of: menu, matching: find.byType(SizedBox)).first;
        expect(tester.getSize(menu), tester.getSize(content));
        final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
        final last = tester.getRect(find.byKey(const Key('home_multiplayer_card')));
        expect(last.bottom, lessThanOrEqualTo(screen.height));

        // Same margin on both sides.
        for (final key in ['home_play_button', 'home_daily_card', 'home_level_card', 'home_random_card', 'home_multiplayer_card']) {
          final rect = tester.getRect(find.byKey(Key(key)));
          expect(rect.left, moreOrLessEquals(20), reason: key);
          expect(screen.width - rect.right, moreOrLessEquals(20), reason: key);
        }
      });

      testWidgets('level and random pages fit at ${width}dp, font x$scale, $lang (#88)', (tester) async {
        await hive.repository().setLocale(lang);
        await pumpApp(tester, width, scale);
        for (final card in ['home_level_card', 'home_random_card']) {
          await tester.tap(find.byKey(Key(card)));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: card);
          await tester.tap(find.byKey(const Key('page_back_button')));
          await tester.pumpAndSettle();
        }
      });
    }
  }

  testWidgets('home shrinks evenly in split screen instead of overflowing (#88)', (tester) async {
    tester.view.physicalSize = const Size(360 * 3, 340 * 3);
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
    expect(tester.takeException(), isNull);
    final rect = tester.getRect(find.byKey(const Key('home_multiplayer_card')));
    expect(rect.bottom, lessThanOrEqualTo(340));
    expect(rect.left, moreOrLessEquals(360 - rect.right));
  });
}
