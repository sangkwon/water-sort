import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/data/repositories/progress_repository.dart';
import 'package:watersort/domain/models/daily_puzzle.dart';
import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/domain/use_cases/level_generator.dart';
import 'package:watersort/main.dart';
import 'package:watersort/ui/features/game/view_models/game_view_model.dart';
import 'package:watersort/ui/features/game/views/game_view.dart';
import 'package:watersort/ui/providers.dart';

import '../helpers/app_harness.dart';
import '../helpers/fake_audio.dart';
import '../helpers/test_hive.dart';

const r = Color(0xFFFF0000);
const g = Color(0xFF00FF00);

/// 0: [r r g g]  1: [g g r r]  2: []   — solvable in 3 pours.
const easyLevel = GameLevel(
  levelNumber: -1,
  optimalMoves: 3,
  tubes: [
    Tube(colors: [r, r, g, g]),
    Tube(colors: [g, g, r, r]),
    Tube(colors: []),
  ],
);

/// Hands out [easyLevel] for every mode and remembers the random seed asked for.
class _EasyGenerator extends LevelGenerator {
  int? lastSeed;

  @override
  GameLevel generate(int levelNumber) => easyLevel.copyWith(levelNumber: levelNumber);

  @override
  GameLevel generateRandom({required int colorCount, required int seed, int capacity = 4, int iceCount = 0, bool covered = false}) {
    lastSeed = seed;
    return easyLevel;
  }
}

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestHive hive;
  late ProgressRepository repo;
  late _EasyGenerator generator;
  late GameViewModel vm;
  var now = DateTime(2026, 12, 20, 10);

  setUp(() async {
    now = DateTime(2026, 12, 20, 10);
    DailyPuzzle.clock = () => now;
    hive = await TestHive.open();
    repo = hive.repository();
    await repo.setHolidayGreetingShown();
    generator = _EasyGenerator();
    vm = GameViewModel(progressRepository: repo, levelGenerator: generator);
  });

  tearDown(() async {
    vm.dispose();
    await hive.dispose();
    DailyPuzzle.clock = DateTime.now;
  });

  void vmPour(int from, int to) {
    vm.selectTube(from);
    vm.selectTube(to);
  }

  Future<void> solve() async {
    vmPour(0, 2); // g g -> 2
    vmPour(1, 0); // r r -> 0
    vmPour(1, 2); // g g -> 2
    await settle();
  }

  group('view model (#76)', () {
    test('uses the date as the seed and keeps its own save slot', () async {
      await repo.saveActiveLevelState({'levelNumber': 3, 'isRandomMode': false, 'tubes': []});
      await vm.loadDailyPuzzle(20261220);
      expect(generator.lastSeed, 20261220);
      expect(vm.state.isDailyMode, isTrue);
      expect(vm.state.randomDifficulty, 'Super Hard');

      vmPour(0, 2);
      await settle();
      expect(repo.getDailySavedState()!['dailyDate'], 20261220);
      expect(repo.getDailySavedState()!['moveCount'], 1);
      // The Continue slot still holds the level in progress.
      expect(repo.getSavedLevelState()!['levelNumber'], 3);
    });

    test('resumes the daily save of the same day only', () async {
      await vm.loadDailyPuzzle(20261220);
      vmPour(0, 2);
      await settle();

      final again = GameViewModel(progressRepository: repo, levelGenerator: generator);
      await again.loadDailyPuzzle(20261220);
      expect(again.state.moveCount, 1);
      again.dispose();

      final tomorrow = GameViewModel(progressRepository: repo, levelGenerator: generator);
      await tomorrow.loadDailyPuzzle(20261221);
      expect(tomorrow.state.moveCount, 0);
      await settle();
      expect(repo.getDailySavedState(), isNull);
      tomorrow.dispose();
    });

    test('completing records the day, the streak and leaves level stars alone', () async {
      await repo.recordDailyCompletion(20261219, moves: 9, stars: 2);
      await vm.loadDailyPuzzle(20261220);
      await solve();
      expect(vm.state.isComplete, isTrue);
      final result = vm.state.dailyResult!;
      expect(result.isFirstClear, isTrue);
      expect(result.summary.streak, 2);
      expect(result.summary.bestStreak, 2);
      expect(result.isNewBest, isTrue);
      expect(repo.getDailyRecords()[20261220]!.moves, 3);
      expect(repo.getDailyRecords()[20261220]!.stars, 3);
      expect(repo.getDailySavedState(), isNull);
      expect(repo.getAllLevelStars(), isEmpty);
      final progress = await repo.getProgress();
      expect(progress.highestLevelCompleted, 0);
    });

    test('hints lower the recorded stars and survive leaving (#110)', () async {
      await repo.setHintHelperEnabled(true);
      await vm.loadDailyPuzzle(20261220);
      await vm.showHint();
      await settle();
      vm.dispose();
      vm = GameViewModel(progressRepository: repo, levelGenerator: generator);
      await vm.loadDailyPuzzle(20261220);
      expect(vm.state.hintsUsed, 1);
      await solve();
      expect(repo.getDailyRecords()[20261220]!.stars, 2);
    });

    test('an added empty tube records 1 star, also after leaving (#114)', () async {
      await vm.loadDailyPuzzle(20261220);
      expect(vm.addEmptyTube(), isTrue);
      await settle();
      vm.dispose();
      vm = GameViewModel(progressRepository: repo, levelGenerator: generator);
      await vm.loadDailyPuzzle(20261220);
      await solve();
      expect(repo.getDailyRecords()[20261220]!.stars, 1);
    });

    test('a replay keeps the first record', () async {
      await repo.recordDailyCompletion(20261220, moves: 30, stars: 1);
      await vm.loadDailyPuzzle(20261220);
      await solve();
      expect(vm.state.dailyResult!.isFirstClear, isFalse);
      expect(vm.state.dailyResult!.isNewBest, isFalse);
      expect(repo.getDailyRecords()[20261220]!.moves, 30);
    });

    test('finishing after midnight counts for the puzzle date', () async {
      await vm.loadDailyPuzzle(20261220);
      now = DateTime(2026, 12, 21, 0, 5);
      await solve();
      expect(repo.getDailyRecords().keys, [20261220]);
      // On the 21st, yesterday's solve keeps the streak alive.
      expect(repo.getDailySummary().streak, 1);
      expect(repo.getDailySummary().isSolvedToday, isFalse);
      // The complete dialog is about the puzzle that was solved.
      final summary = vm.state.dailyResult!.summary;
      expect(summary.puzzle.dateKey, 20261220);
      expect(summary.todayRecord!.moves, 3);
      expect(summary.streak, 1);
    });

    test('restart starts the same daily puzzle over', () async {
      await vm.loadDailyPuzzle(20261220);
      vmPour(0, 2);
      await settle();
      vm.resetLevel();
      await settle();
      expect(vm.state.isDailyMode, isTrue);
      expect(vm.state.moveCount, 0);
      expect(repo.getDailySavedState(), isNull);
    });
  });

  test('backup export and import keep daily records', () async {
    await repo.recordDailyCompletion(20261220, moves: 12, stars: 3);
    final backup = await hive.service.exportBackup();
    await hive.dispose();

    hive = await TestHive.open();
    repo = hive.repository();
    expect(repo.getDailyRecords(), isEmpty);
    expect(await hive.service.importBackup(backup), isTrue);
    expect(repo.getDailyRecords()[20261220]!.moves, 12);
    vm = GameViewModel(progressRepository: repo, levelGenerator: generator);
  });

  group('screens', () {
    setUpAll(initAudioOutsideFakeAsync);
    setUp(installFakeAudio);

    Future<void> pumpApp(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1600, 3200);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          hiveServiceProvider.overrideWithValue(hive.service),
          levelGeneratorProvider.overrideWithValue(generator),
        ],
        child: const WaterSortApp(),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    Future<void> pumpFor(WidgetTester tester, Duration d) async {
      final end = tester.binding.clock.now().add(d);
      while (tester.binding.clock.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    testWidgets('the home card shows the streak to extend today', (tester) async {
      await tester.runAsync(() async {
        await repo.recordDailyCompletion(20261218, moves: 9, stars: 2);
        await repo.recordDailyCompletion(20261219, moves: 9, stars: 2);
      });
      await pumpApp(tester);
      expect(find.byKey(const Key('home_daily_card')), findsOneWidget);
      expect(find.text('Daily · Dec 20'), findsOneWidget);
      expect(find.text('Sunday · Expert'), findsOneWidget);
      expect(find.text('🔥 Solve today for 3 days'), findsOneWidget);
      expect(find.text('Play'), findsOneWidget);
    });

    testWidgets('the home card moves to the new day on resume', (tester) async {
      await tester.runAsync(() => repo.recordDailyCompletion(20261220, moves: 9, stars: 2));
      await pumpApp(tester);
      expect(find.text('Daily · Dec 20'), findsOneWidget);
      expect(find.text('Play Again'), findsOneWidget);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      now = DateTime(2026, 12, 21, 0, 5);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(find.text('Daily · Dec 21'), findsOneWidget);
      expect(find.text('Monday · Easy'), findsOneWidget);
      expect(find.text('🔥 Solve today for 2 days'), findsOneWidget);
      expect(find.text('Play'), findsOneWidget);
    });

    testWidgets('the home card moves to the new day at midnight', (tester) async {
      now = DateTime(2026, 12, 20, 23, 59, 50);
      await pumpApp(tester);
      expect(find.text('Daily · Dec 20'), findsOneWidget);
      now = DateTime(2026, 12, 21, 0, 0, 1);
      await tester.pump(const Duration(seconds: 11));
      await tester.pump();
      expect(find.text('Daily · Dec 21'), findsOneWidget);
    });

    testWidgets('a game open at midnight stays, and its result keeps its date', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byKey(const Key('home_daily_card')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await waitForGame(tester);

      now = DateTime(2026, 12, 21, 0, 5);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(find.text('Daily · Dec 20'), findsOneWidget);

      for (final (from, to) in [(0, 2), (1, 0), (1, 2)]) {
        await pour(tester, from, to);
        await pumpFor(tester, const Duration(milliseconds: 1500));
      }
      await pumpFor(tester, const Duration(milliseconds: 1500));
      expect(find.text('Daily Puzzle Complete!'), findsOneWidget);
      // The next puzzle is already open.
      expect(find.byKey(const Key('daily_countdown')), findsNothing);

      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      });
      await tester.tap(find.byKey(const Key('daily_copy_result')));
      await tester.pump();
      expect(copied, 'Water Sort Daily 12/20 ⭐⭐⭐ 3 moves 🔥1');

      await tester.tap(find.text('Home'));
      await pumpFor(tester, const Duration(milliseconds: 800));
      expect(find.text('Daily · Dec 21'), findsOneWidget);
    });

    testWidgets('solving from the home card shows the complete dialog', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.byKey(const Key('home_daily_card')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(GameView), findsOneWidget);
      await waitForGame(tester);
      expect(find.text('Daily · Dec 20'), findsOneWidget);

      for (final (from, to) in [(0, 2), (1, 0), (1, 2)]) {
        await pour(tester, from, to);
        await pumpFor(tester, const Duration(milliseconds: 1500));
      }
      await pumpFor(tester, const Duration(milliseconds: 1500));
      expect(find.text('Daily Puzzle Complete!'), findsOneWidget);
      expect(find.text('1-day streak'), findsOneWidget);
      expect(find.text('New record!'), findsOneWidget);
      expect(find.byKey(const Key('daily_week_row')), findsOneWidget);
      expect(find.byKey(const Key('daily_countdown')), findsOneWidget);

      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      });
      await tester.tap(find.byKey(const Key('daily_copy_result')));
      await tester.pump();
      expect(copied, 'Water Sort Daily 12/20 ⭐⭐⭐ 3 moves 🔥1');

      await tester.tap(find.text('Home'));
      await pumpFor(tester, const Duration(milliseconds: 800));
      expect(find.byType(GameView), findsNothing);
      expect(find.text('🔥 1-day streak'), findsOneWidget);
      expect(find.text('Play Again'), findsOneWidget);
    });
  });
}
