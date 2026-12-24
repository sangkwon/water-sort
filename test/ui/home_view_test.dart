import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/app_license.dart';
import 'package:watersort/domain/models/extra_tube_charges.dart';
import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/domain/models/user_progress.dart';
import 'package:watersort/main.dart';
import 'package:watersort/ui/features/game/views/game_view.dart';
import 'package:watersort/ui/features/home/views/home_view.dart';
import 'package:watersort/ui/features/home/views/settings_view.dart';
import 'package:watersort/ui/features/level_select/views/level_select_view.dart';
import 'package:watersort/ui/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../helpers/app_harness.dart';
import '../helpers/fake_audio.dart';
import '../helpers/fixed_level_generator.dart';
import '../helpers/test_hive.dart';

void main() {
  late TestHive hive;

  setUpAll(initAudioOutsideFakeAsync);
  setUp(installFakeAudio);
  setUp(() async {
    hive = await TestHive.open();
    // The holiday greeting depends on today's date; keep it out of the way.
    await hive.repository().setHolidayGreetingShown();
  });
  tearDown(() async => hive.dispose());

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 3200);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [hiveServiceProvider.overrideWithValue(hive.service)],
      child: const WaterSortApp(),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('home_settings_button')));
    await tester.pumpAndSettle();
  }

  testWidgets('a new player sees every mode on the home screen (#81)', (tester) async {
    await pumpApp(tester);
    expect(find.text('Start Game'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
    expect(find.text('Level Game'), findsOneWidget);
    expect(find.text('Random Puzzle'), findsOneWidget);
    expect(find.text('Multiplayer'), findsOneWidget);
    expect(find.byKey(const Key('home_settings_button')), findsOneWidget);
    // Level and difficulty are picked on their own pages (#88).
    expect(find.text('Select Level'), findsNothing);
    expect(find.text('Easy'), findsNothing);
  });

  testWidgets('a returning player sees Next Level with a level badge', (tester) async {
    await hive.repository().saveProgress(const UserProgress(currentLevel: 4, highestLevelCompleted: 3));
    await pumpApp(tester);
    expect(find.text('Next Level'), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
    expect(
      find.descendant(of: find.byType(CafeLevelBadge), matching: find.text('4')),
      findsOneWidget,
    );
  });

  testWidgets('the settings button opens Settings (#81)', (tester) async {
    await pumpApp(tester);
    await openSettings(tester);
    expect(find.byType(SettingsView), findsOneWidget);
  });

  Future<void> openPage(WidgetTester tester, String card) async {
    await tester.tap(find.byKey(Key(card)));
    await tester.pumpAndSettle();
  }

  testWidgets('Level Game opens Next Level and the level list (#88)', (tester) async {
    await pumpApp(tester);
    await openPage(tester, 'home_level_card');
    expect(find.byType(LevelSelectView), findsOneWidget);
    expect(find.byKey(const Key('level_next_button')), findsOneWidget);
    expect(find.text('Select Level'), findsOneWidget);
  });

  testWidgets('Next Level opens the current level, not a saved random puzzle (#81)', (tester) async {
    final repo = hive.repository();
    await repo.saveProgress(const UserProgress(currentLevel: 6, highestLevelCompleted: 5));
    await repo.saveActiveLevelState({
      'levelNumber': -1,
      'isRandomMode': true,
      'randomDifficulty': 'Hard',
      'randomSeed': 4242,
      'randomColorCount': 2,
      'randomCapacity': 2,
      'moveCount': 3,
      'tubes': [
        {'colors': [0xFFFF0000, 0xFF0000FF], 'capacity': 2},
        {'colors': [0xFF0000FF, 0xFFFF0000], 'capacity': 2},
        {'colors': <int>[], 'capacity': 2},
      ],
      'moveHistory': <Map<String, dynamic>>[],
    });
    await pumpApp(tester);
    await openPage(tester, 'home_level_card');
    await tester.tap(find.byKey(const Key('level_next_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await waitForGame(tester);
    expect(gameState(tester).isRandomMode, isFalse);
    expect(gameState(tester).level!.levelNumber, 6);
  });

  testWidgets('the random choice starts a puzzle and is remembered (#81, #88)', (tester) async {
    final repo = hive.repository();
    await pumpApp(tester);
    await openPage(tester, 'home_random_card');

    await tester.tap(find.byKey(const Key('random_difficulty_Hard')));
    await tester.pump();
    expect(repo.getRandomDifficulty(), 'Hard');
    expect(repo.getRandomCapacity(), 5);
    await tester.tap(find.byKey(const Key('random_capacity_6')));
    await tester.pump();
    expect(repo.getRandomCapacity(), 6);

    await tester.tap(find.byKey(const Key('random_start_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await waitForGame(tester);
    final state = gameState(tester);
    expect(state.isRandomMode, isTrue);
    expect(state.randomDifficulty, 'Hard');
    expect(state.level!.tubes.first.capacity, 6);

    Navigator.of(tester.element(find.byType(GameView))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // A fresh start shows the same choice.
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester);
    await openPage(tester, 'home_random_card');
    final chip = tester.widget<Text>(find.descendant(
      of: find.byKey(const Key('random_capacity_6')),
      matching: find.byType(Text),
    ));
    expect(chip.style!.fontWeight, FontWeight.w700);
  });

  testWidgets('special rules are off at first, remembered and used (#143, #146)', (tester) async {
    final repo = hive.repository();
    await pumpApp(tester);
    await openPage(tester, 'home_random_card');
    expect(repo.isRandomIceEnabled(), isFalse);
    expect(repo.isRandomCoverEnabled(), isFalse);
    expect(repo.isRandomHiddenWaterEnabled(), isFalse);

    for (final key in ['random_ice', 'random_cover', 'random_hidden_water']) {
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.pump();
      await tester.tap(find.byKey(Key(key)));
      await tester.pump();
    }
    expect(repo.isRandomIceEnabled(), isTrue);
    expect(repo.isRandomCoverEnabled(), isTrue);
    expect(repo.isRandomHiddenWaterEnabled(), isTrue);

    await tester.tap(find.byKey(const Key('random_start_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await waitForGame(tester);
    expect(gameState(tester).level!.iceTubes, hasLength(1));
    expect(gameState(tester).level!.covers, hasLength(1));
    expect(gameState(tester).hiddenCounts, contains(1));
  });

  testWidgets('Start Game opens level 1', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Start Game'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(GameView), findsOneWidget);
    await waitForGame(tester);
    expect(find.text('Level 1'), findsOneWidget);
    expect(gameState(tester).level!.levelNumber, 1);
  });

  testWidgets('Reset Extra Tubes in settings refills the charges to the maximum', (tester) async {
    final repo = hive.repository();
    await repo.saveExtraTubeCharges(ExtraTubeCharges(charges: 1, anchor: DateTime.now()));
    await pumpApp(tester);

    await openSettings(tester);
    final item = find.text('Reset Extra Tubes');
    await tester.scrollUntilVisible(item, 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(item);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(repo.getExtraTubeCharges(DateTime.now()).charges, ExtraTubeCharges.max);
    expect(find.text('Extra tubes refilled to 5.'), findsOneWidget);
  });

  Future<void> openResetDialog(WidgetTester tester) async {
    await openSettings(tester);
    final item = find.text('Reset All Progress');
    await tester.scrollUntilVisible(item, 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(item);
    await tester.pumpAndSettle();
    expect(find.text('Reset Progress?'), findsOneWidget);
  }

  testWidgets('Reset in settings clears levels, stars and the saved game (#126)', (tester) async {
    final repo = hive.repository();
    await repo.saveProgress(const UserProgress(currentLevel: 4, highestLevelCompleted: 3));
    await repo.saveLevelStars(3, 2);
    await repo.saveActiveLevelState({'levelNumber': 4, 'tubes': <dynamic>[]});
    await pumpApp(tester);
    await openResetDialog(tester);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Reset'));
    await tester.pumpAndSettle();

    final saved = hive.repository();
    expect((await saved.getProgress()).highestLevelCompleted, 0);
    expect(saved.getAllLevelStars(), isEmpty);
    expect(saved.getSavedLevelState(), isNull);

    // Home shows a new game right away.
    final home = ProviderScope.containerOf(tester.element(find.byType(SettingsView)))
        .read(homeViewModelProvider);
    expect(home.levelStars, isEmpty);
    expect(home.progress!.currentLevel, 1);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Start Game'), findsOneWidget);
  });

  testWidgets('Cancel in the reset dialog keeps everything (#126)', (tester) async {
    final repo = hive.repository();
    await repo.saveProgress(const UserProgress(currentLevel: 4, highestLevelCompleted: 3));
    await repo.saveLevelStars(3, 2);
    await pumpApp(tester);
    await openResetDialog(tester);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel'));
    await tester.pumpAndSettle();

    final saved = hive.repository();
    expect((await saved.getProgress()).highestLevelCompleted, 3);
    expect(saved.getAllLevelStars(), {3: 2});
  });

  testWidgets('Licenses in settings shows the GPL notice', (tester) async {
    await pumpApp(tester);

    await openSettings(tester);
    final item = find.text('Licenses');
    await tester.scrollUntilVisible(item, 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(item);
    await tester.pumpAndSettle();

    expect(find.byType(LicensePage), findsOneWidget);
    final legalese = find.textContaining('Copyright (C) 2026 sidhant947');
    expect(legalese, findsOneWidget);
    final text = tester.widget<Text>(legalese).data!;
    expect(text, contains('Copyright (C) 2026 Commit101 Labs'));
    expect(text, contains('WITHOUT ANY WARRANTY'));
    expect(text, contains(appSourceUrl));
    expect(text, contains(gplLicenseUrl));

    // The license page's AppBar must keep dark status bar icons on the light
    // Cafe theme (a transparent AppBar would otherwise switch them to white).
    final regions = tester.widgetList<AnnotatedRegion<SystemUiOverlayStyle>>(
      find.descendant(
        of: find.byType(AppBar).first,
        matching: find.byWidgetPredicate((w) => w is AnnotatedRegion<SystemUiOverlayStyle>),
      ),
    );
    expect(regions, isNotEmpty);
    expect(regions.first.value.statusBarIconBrightness, Brightness.dark);
  });
  /// An unfinished game as GameViewModel saves it.
  Map<String, dynamic> savedGame({
    required int levelNumber,
    bool isRandom = false,
    int moveCount = 3,
  }) {
    List<Map<String, dynamic>> tubes() => [
          {'colors': [0xFFFF0000, 0xFF0000FF], 'capacity': 2},
          {'colors': [0xFF0000FF, 0xFFFF0000], 'capacity': 2},
          {'colors': <int>[], 'capacity': 2},
        ];
    return {
      'levelNumber': levelNumber,
      'isRandomMode': isRandom,
      'randomDifficulty': isRandom ? 'Hard' : null,
      'randomSeed': isRandom ? 4242 : null,
      'randomColorCount': isRandom ? 2 : null,
      'randomCapacity': isRandom ? 2 : null,
      'moveCount': moveCount,
      'timeLeft': null,
      'optimalMoves': 4,
      'extraTubesAdded': 0,
      'tubes': tubes(),
      'moveHistory': <Map<String, dynamic>>[],
    };
  }

  Future<void> tapContinue(WidgetTester tester) async {
    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(GameView), findsOneWidget);
    await waitForGame(tester);
  }

  testWidgets('Continue resumes an unfinished level chosen in Select Level (#36)', (tester) async {
    final repo = hive.repository();
    await repo.saveProgress(const UserProgress(currentLevel: 6));
    await repo.saveActiveLevelState(savedGame(levelNumber: 2, moveCount: 5));
    await pumpApp(tester);
    await tapContinue(tester);
    final state = gameState(tester);
    expect(state.isRandomMode, isFalse);
    expect(state.level!.levelNumber, 2);
    expect(state.moveCount, 5);
  });

  testWidgets('Continue resumes an unfinished random puzzle (#36)', (tester) async {
    final repo = hive.repository();
    await repo.saveProgress(const UserProgress(currentLevel: 6));
    await repo.saveActiveLevelState(savedGame(levelNumber: -1, isRandom: true, moveCount: 7));
    await pumpApp(tester);
    await tapContinue(tester);
    final state = gameState(tester);
    expect(state.isRandomMode, isTrue);
    expect(state.randomDifficulty, 'Hard');
    expect(state.randomSeed, 4242);
    expect(state.moveCount, 7);
    expect(state.level!.tubes.length, 3);
  });

  testWidgets('Next Level opens the current level when nothing is saved', (tester) async {
    await hive.repository().saveProgress(const UserProgress(currentLevel: 6));
    await pumpApp(tester);
    expect(find.text('Continue'), findsNothing);
    await tester.tap(find.byKey(const Key('home_play_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await waitForGame(tester);
    final state = gameState(tester);
    expect(state.isRandomMode, isFalse);
    expect(state.level!.levelNumber, 6);
    expect(state.moveCount, 0);
  });

  Finder badgeText(String text) =>
      find.descendant(of: find.byType(CafeLevelBadge), matching: find.text(text));

  testWidgets('the badge shows the saved game level, not the highest (#59)', (tester) async {
    final repo = hive.repository();
    await repo.saveProgress(const UserProgress(currentLevel: 6));
    await repo.saveActiveLevelState(savedGame(levelNumber: 2));
    await pumpApp(tester);
    expect(badgeText('2'), findsOneWidget);
    expect(badgeText('6'), findsNothing);
  });

  testWidgets('the badge marks a saved random puzzle (#59)', (tester) async {
    final repo = hive.repository();
    await repo.saveProgress(const UserProgress(currentLevel: 6));
    await repo.saveActiveLevelState(savedGame(levelNumber: -1, isRandom: true));
    await pumpApp(tester);
    expect(badgeText('RANDOM'), findsOneWidget);
    expect(badgeText('6'), findsNothing);
  });

  testWidgets('a saved level 1 game shows Continue (#59)', (tester) async {
    await hive.repository().saveActiveLevelState(savedGame(levelNumber: 1));
    await pumpApp(tester);
    expect(find.text('Continue'), findsOneWidget);
    expect(badgeText('1'), findsOneWidget);
  });

  testWidgets('the badge refreshes after a random puzzle from home (#59)', (tester) async {
    final repo = hive.repository();
    await repo.saveProgress(const UserProgress(currentLevel: 6));
    await repo.saveActiveLevelState(savedGame(levelNumber: 2));
    await pumpApp(tester);
    expect(badgeText('2'), findsOneWidget);

    await openPage(tester, 'home_random_card');
    await tester.tap(find.byKey(const Key('random_start_button')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(GameView), findsOneWidget);
    await waitForGame(tester);

    // The random game is the unfinished one now.
    await repo.saveActiveLevelState(savedGame(levelNumber: -1, isRandom: true));
    Navigator.of(tester.element(find.byType(GameView))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('page_back_button')));
    await tester.pumpAndSettle();
    expect(badgeText('RANDOM'), findsOneWidget);
  });

  group('coming back to home (#93)', () {
    const r = Color(0xFFFF0000);
    const g = Color(0xFF00FF00);
    const level = GameLevel(levelNumber: 1, optimalMoves: 3, tubes: [
      Tube(colors: [r, r, g, g]),
      Tube(colors: [g, g, r, r]),
      Tube(colors: []),
    ]);

    // Fake sound players never finish, which would keep frames coming.
    setUp(() => hive.repository().setSoundEffectsEnabled(false));

    Future<void> run(WidgetTester tester, int ms) async {
      for (var t = 0; t < ms; t += 50) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    Future<void> pumpFixedApp(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1600, 3200);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          hiveServiceProvider.overrideWithValue(hive.service),
          levelGeneratorProvider.overrideWithValue(FixedLevelGenerator(level)),
        ],
        child: const WaterSortApp(),
      ));
      await run(tester, 300);
    }

    /// Solves the open level and goes on with the dialog's Next Level button.
    Future<void> solveAndGoNext(WidgetTester tester) async {
      await waitForGame(tester);
      for (final (from, to) in [(0, 2), (1, 0), (1, 2)]) {
        await pour(tester, from, to);
        await run(tester, 1500);
      }
      await run(tester, 1500);
      expect(find.text('Level Complete!'), findsOneWidget);
      await tester.tap(find.text('Next Level'));
      await run(tester, 800);
      await waitForGame(tester);
    }

    Future<void> leaveGame(WidgetTester tester) async {
      Navigator.of(tester.element(find.byType(GameView))).pop();
      await run(tester, 800);
    }

    testWidgets('a game left after going on to the next level shows Continue', (tester) async {
      await pumpFixedApp(tester);
      await tester.tap(find.byKey(const Key('home_play_button')));
      await run(tester, 800);
      await solveAndGoNext(tester);
      expect(gameState(tester).level!.levelNumber, 2);
      await pour(tester, 0, 2);
      await run(tester, 1500);
      await leaveGame(tester);

      expect(find.text('Continue'), findsOneWidget);
      expect(badgeText('2'), findsOneWidget);

      await tapContinue(tester);
      expect(gameState(tester).level!.levelNumber, 2);
      expect(gameState(tester).moveCount, 1);
    });

    testWidgets('the same through the level list', (tester) async {
      await pumpFixedApp(tester);
      await openPage(tester, 'home_level_card');
      await tester.tap(find.byKey(const Key('level_next_button')));
      await run(tester, 800);
      await solveAndGoNext(tester);
      await pour(tester, 0, 2);
      await run(tester, 1500);
      await leaveGame(tester);
      await tester.tap(find.byKey(const Key('page_back_button')));
      await run(tester, 800);

      expect(find.text('Continue'), findsOneWidget);
      expect(badgeText('2'), findsOneWidget);
    });

    testWidgets('home re-reads the saved game when the app resumes', (tester) async {
      await pumpFixedApp(tester);
      expect(find.text('Continue'), findsNothing);
      await hive.repository().saveActiveLevelState(savedGame(levelNumber: 3));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await run(tester, 100);
      expect(find.text('Continue'), findsOneWidget);
      expect(badgeText('3'), findsOneWidget);
    });
  });

  testWidgets('Solvability Indicator setting only shows while Hint Helper is enabled', (tester) async {
    final repo = hive.repository();
    await pumpApp(tester);

    await openSettings(tester);

    expect(find.text('Hint Helper'), findsOneWidget);
    expect(find.text('Solvability Indicator'), findsNothing);

    await tester.tap(find.text('Hint Helper'));
    await tester.pumpAndSettle();
    expect(repo.isHintHelperEnabled(), isTrue);
    expect(find.text('Solvability Indicator'), findsOneWidget);

    await tester.tap(find.text('Solvability Indicator'));
    await tester.pumpAndSettle();
    expect(repo.isSolvabilityIndicatorEnabled(), isTrue);

    await tester.tap(find.text('Hint Helper'));
    await tester.pumpAndSettle();
    expect(repo.isHintHelperEnabled(), isFalse);
    expect(repo.isSolvabilityIndicatorEnabled(), isFalse);
    expect(find.text('Solvability Indicator'), findsNothing);
  });

  testWidgets('Where to Pour and Auto Hint are separate Hint Helper sub-options (#78)', (tester) async {
    final repo = hive.repository();
    await pumpApp(tester);

    await openSettings(tester);
    expect(find.text('Show Where to Pour'), findsNothing);
    expect(find.text('Auto Hint'), findsNothing);

    await tester.tap(find.text('Hint Helper'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Show Where to Pour'));
    await tester.pumpAndSettle();
    expect(repo.isPourTargetHintEnabled(), isTrue);
    expect(repo.isIdleHintEnabled(), isFalse);

    await tester.ensureVisible(find.text('Auto Hint'));
    await tester.tap(find.text('Auto Hint'));
    await tester.pumpAndSettle();
    expect(repo.isIdleHintEnabled(), isTrue);

    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Show Where to Pour'));
    await tester.pumpAndSettle();
    expect(repo.isPourTargetHintEnabled(), isFalse);
    expect(repo.isIdleHintEnabled(), isTrue);

    await tester.tap(find.text('Hint Helper'));
    await tester.pumpAndSettle();
    expect(repo.isIdleHintEnabled(), isFalse);
    expect(find.text('Auto Hint'), findsNothing);
  });
}
