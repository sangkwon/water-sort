import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/data/repositories/progress_repository.dart';
import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/ui/features/game/view_models/game_view_model.dart';
import 'package:watersort/ui/features/game/views/game_view.dart';

import '../helpers/app_harness.dart';
import '../helpers/fake_audio.dart';
import '../helpers/fixed_level_generator.dart';
import '../helpers/test_hive.dart';

const r = Color(0xFFFF0000);
const g = Color(0xFF00FF00);
const b = Color(0xFF0000FF);

/// Starts with 2 hidden cells in tubes 0 and 1. Pouring 0 -> 2 and 0 -> 3
/// brings the hidden green of tube 0 to the top.
const level = GameLevel(
  levelNumber: 13,
  optimalMoves: 9,
  tubes: [
    Tube(colors: [r, g, b, r]),
    Tube(colors: [g, r, g, b]),
    Tube(colors: []),
    Tube(colors: []),
  ],
);

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestHive hive;
  late ProgressRepository repo;
  late GameViewModel vm;

  GameViewModel newViewModel() {
    final model = GameViewModel(progressRepository: repo, levelGenerator: FixedLevelGenerator(level));
    addTearDown(model.dispose);
    return model;
  }

  setUp(() async {
    hive = await TestHive.open();
    repo = hive.repository();
    vm = newViewModel();
  });
  tearDown(() => hive.dispose());

  void pour(int from, int to) {
    vm.selectTube(from);
    vm.selectTube(to);
  }

  Future<void> revealGreen() async {
    await vm.loadLevel(13);
    expect(vm.state.hiddenCounts, [2, 2, 0, 0]);
    pour(0, 2);
    expect(vm.state.hiddenCounts, [2, 2, 0, 0]);
    pour(0, 3);
    expect(vm.state.hiddenCounts, [1, 2, 0, 0]);
  }

  test('a hidden colour shows once it reaches the top, and stays after undo', () async {
    await revealGreen();
    vm.undoMove();
    vm.undoMove();
    expect(vm.state.level!.tubes, level.tubes);
    expect(vm.state.hiddenCounts, [1, 2, 0, 0]);
  });

  test('stays shown after a restart, also when leaving before the next move', () async {
    await revealGreen();
    vm.addEmptyTube();
    expect(vm.state.hiddenCounts, [1, 2, 0, 0, 0]);
    vm.resetLevel();
    await settle();
    expect(vm.state.level!.tubes, level.tubes);
    expect(vm.state.moveCount, 0);
    expect(vm.state.hiddenCounts, [1, 2, 0, 0]);

    final reopened = newViewModel();
    await reopened.loadLevel(13);
    expect(reopened.state.hiddenCounts, [1, 2, 0, 0]);
    expect(reopened.state.canUndo, isFalse);
  });

  test('continuing keeps hidden and shown cells', () async {
    await revealGreen();
    await settle();
    final reopened = newViewModel();
    await reopened.loadLevel(13);
    expect(reopened.state.hiddenCounts, [1, 2, 0, 0]);
    reopened.undoMove();
    expect(reopened.state.hiddenCounts, [1, 2, 0, 0]);
  });

  test('a save from before #137 opens with every colour shown', () async {
    await revealGreen();
    await settle();
    final saved = Map<dynamic, dynamic>.from(repo.getSavedLevelState()!)..remove('hiddenCounts');
    await repo.saveActiveLevelState(saved);

    final reopened = newViewModel();
    await reopened.loadLevel(13);
    expect(reopened.state.error, isNull);
    expect(reopened.state.moveCount, 2);
    expect(reopened.state.hiddenCounts, [0, 0, 0, 0]);
  });

  test('a restart with nothing revealed still clears the save', () async {
    await vm.loadLevel(13);
    pour(0, 2);
    vm.resetLevel();
    await settle();
    expect(repo.getSavedLevelState(), isNull);
  });

  test('other levels, random games and the daily puzzle hide nothing', () async {
    await vm.loadLevel(14);
    expect(vm.state.hiddenCounts, everyElement(0));
    pour(0, 2);
    await settle();
    expect(repo.getSavedLevelState()!.containsKey('hiddenCounts'), isFalse);
    await vm.loadRandomLevel('Easy', seed: 13);
    expect(vm.state.hiddenCounts, isEmpty);
    await vm.loadDailyPuzzle(20261223);
    expect(vm.state.hiddenCounts, isEmpty);
  });

  group('on the board', () {
    setUpAll(initAudioOutsideFakeAsync);
    setUp(installFakeAudio);

    testWidgets('the ? fades only after the water above has left', (tester) async {
      tester.view.physicalSize = const Size(1600, 3200);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(buildTestApp(
        hive: hive.service,
        levelGenerator: FixedLevelGenerator(level),
        child: const GameView(levelNumber: 13),
      ));
      await waitForGame(tester);
      final tube = gameOf(tester).tubes[0];
      expect([for (int i = 0; i < 4; i++) tube.hiddenAmount(i)], [1, 1, 0, 0]);

      Future<void> run(int frames) async {
        for (var i = 0; i < frames; i++) {
          await tester.pump(const Duration(milliseconds: 30));
        }
      }

      await tapTube(tester, 0);
      await tapTube(tester, 2);
      await run(60);
      expect(tube.hiddenAmount(1), 1);

      await tapTube(tester, 0);
      await tapTube(tester, 3);
      expect(tube.hiddenCount, 1);
      expect(tube.hiddenAmount(1), 1, reason: 'the blue water is still pouring out');
      await run(60);
      expect(tube.hiddenAmount(1), 0);
      expect(tube.hiddenAmount(0), 1);
    });
  });
}
