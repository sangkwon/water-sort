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

/// Tube 4 takes red only, tube 3 any colour.
const level = GameLevel(
  levelNumber: 26,
  optimalMoves: 9,
  onlyColors: {4: r},
  tubes: [
    Tube(colors: [b, g, r, r]),
    Tube(colors: [r, b, g, g]),
    Tube(colors: [r, b, b, g]),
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

  test('another colour is refused like a completed tube, the held tube stays held', () async {
    await vm.loadLevel(26);
    pour(1, 4); // green
    expect(vm.state.selectedTubeIndex, 1);
    expect(vm.state.lastBlockedTap!.tubeIndex, 4);
    expect(vm.state.moveCount, 0);
    expect(vm.state.level!.tubes, level.tubes);

    final before = vm.state.lastBlockedTap!.id;
    vm.selectTube(4);
    expect(vm.state.lastBlockedTap!.id, greaterThan(before));
    // It is still held: it pours into the other empty tube.
    vm.selectTube(3);
    expect(vm.state.moveCount, 1);
    expect(vm.state.level!.tubes[3].colors, [g, g]);
  });

  test('tapping it empty with nothing held is refused, the other empty tube does nothing', () async {
    await vm.loadLevel(26);
    vm.selectTube(3);
    expect(vm.state.lastBlockedTap, isNull);
    vm.selectTube(4);
    expect(vm.state.selectedTubeIndex, isNull);
    expect(vm.state.lastBlockedTap!.tubeIndex, 4);
  });

  test('takes its colour, then behaves like any tube', () async {
    await vm.loadLevel(26);
    pour(0, 4);
    expect(vm.state.level!.tubes[4].colors, [r, r]);
    expect(vm.state.lastBlockedTap, isNull);
    // With water in it, a tube that can't be poured into is picked up instead.
    pour(1, 4);
    expect(vm.state.selectedTubeIndex, 4);
    expect(vm.state.lastBlockedTap, isNull);
    // Emptied again, it still takes red only.
    vm.selectTube(3);
    expect(vm.state.level!.tubes[4].isEmpty, isTrue);
    expect(vm.isValidPour(1, 4), isFalse);
    expect(vm.isValidPour(3, 4), isTrue);
  });

  test('undo and restart keep the colour', () async {
    await vm.loadLevel(26);
    pour(0, 4);
    vm.undoMove();
    expect(vm.state.level!.tubes, level.tubes);
    expect(vm.state.level!.onlyColors, {4: r});
    pour(0, 4);
    vm.resetLevel();
    await settle();
    expect(vm.state.moveCount, 0);
    expect(vm.state.level!.onlyColors, {4: r});
  });

  test('an added empty tube takes any colour, the rule stays on its tube', () async {
    await vm.loadLevel(26);
    vm.addEmptyTube();
    expect(vm.state.level!.onlyColors, {4: r});
    expect([for (final i in [3, 4, 5]) vm.isValidPour(1, i)], [true, false, true]);
    pour(1, 5);
    await settle();
    final reopened = newViewModel();
    await reopened.loadLevel(26);
    expect(reopened.state.level!.onlyColors, {4: r});
    expect(reopened.state.level!.tubes[5].colors, [g, g]);
  });

  test('continuing keeps the colour, empty or filled', () async {
    await vm.loadLevel(26);
    pour(1, 3);
    await settle();
    final empty = newViewModel();
    await empty.loadLevel(26);
    expect(empty.state.moveCount, 1);
    expect(empty.state.level!.onlyColors, {4: r});

    pour(0, 4);
    await settle();
    final filled = newViewModel();
    await filled.loadLevel(26);
    expect(filled.state.level!.tubes[4].colors, [r, r]);
    expect(filled.state.level!.onlyColors, {4: r});
    filled.undoMove();
    expect(filled.isValidPour(2, 4), isFalse);
    expect(filled.isValidPour(0, 4), isTrue);
  });

  test('a save from before #140 or with a damaged value opens without the rule', () async {
    await vm.loadLevel(26);
    pour(1, 3);
    await settle();
    final saved = Map<dynamic, dynamic>.from(repo.getSavedLevelState()!);
    expect(saved.remove('onlyColors'), [{'tube': 4, 'color': r.toARGB32()}]);
    for (final damaged in [null, 'x', [{'tube': 99, 'color': 1}]]) {
      await repo.saveActiveLevelState({...saved, 'onlyColors': ?damaged});
      final reopened = newViewModel();
      await reopened.loadLevel(26);
      expect(reopened.state.error, isNull);
      expect(reopened.state.moveCount, 1);
      expect(reopened.state.level!.onlyColors, isEmpty);
    }
  });

  test('pour targets and hints follow the rule', () async {
    await repo.setHintHelperEnabled(true);
    await repo.setPourTargetHintEnabled(true);
    await vm.loadLevel(26);
    vm.selectTube(1);
    expect(vm.state.pourTargetIndices, {3});
    vm.selectTube(0);
    expect(vm.state.pourTargetIndices, {3, 4});
    vm.selectTube(0);
    expect(await vm.showHint(), isTrue);
  });

  group('on the board', () {
    setUpAll(initAudioOutsideFakeAsync);
    setUp(installFakeAudio);

    testWidgets('a refused pour shakes the tube, the tag stays through a pour', (tester) async {
      tester.view.physicalSize = const Size(1600, 3200);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(buildTestApp(
        hive: hive.service,
        levelGenerator: FixedLevelGenerator(level),
        child: const GameView(levelNumber: 26),
      ));
      await waitForGame(tester);
      final game = gameOf(tester);
      final tube = game.tubes[4];
      expect([for (final t in game.tubes) t.onlyColor], [null, null, null, null, r]);

      await tapTube(tester, 1);
      await tapTube(tester, 4);
      var moved = false;
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 20));
        moved |= tube.position.x != tube.originalPosition.x;
      }
      expect(moved, isTrue);
      expect(game.hasActivePours, isFalse);
      expect(gameState(tester).selectedTubeIndex, 1);

      await tapTube(tester, 0);
      await tapTube(tester, 4);
      expect(game.hasActivePours, isTrue);
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 30));
      }
      expect(gameState(tester).level!.tubes[4].colors, [r, r]);
      expect(tube.onlyColor, r);
      expect(tester.takeException(), isNull);
    });
  });
}
