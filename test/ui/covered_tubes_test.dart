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

/// Tube 2 is covered. Pouring 0 -> 1 completes red and takes the cloth off.
const level = GameLevel(
  levelNumber: 22,
  optimalMoves: 9,
  covers: {2: r},
  tubes: [
    Tube(colors: [g, r]),
    Tube(colors: [r, r, r]),
    Tube(colors: [b, g, b, g]),
    Tube(colors: [g, b, b]),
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

  bool covered([GameViewModel? model]) => (model ?? vm).state.level!.isCovered(2);

  test('a covered tube refuses taps and pours', () async {
    await vm.loadLevel(22);
    vm.selectTube(2);
    expect(vm.state.selectedTubeIndex, isNull);
    expect(vm.state.lastBlockedTap!.tubeIndex, 2);
    expect(vm.isValidPour(2, 4), isFalse);

    // The held tube stays held.
    vm.selectTube(0);
    final before = vm.state.lastBlockedTap!.id;
    vm.selectTube(2);
    expect(vm.state.selectedTubeIndex, 0);
    expect(vm.state.lastBlockedTap!.id, greaterThan(before));
    expect(vm.state.moveCount, 0);
  });

  test('uncovers when the colour is completed, covers again on undo', () async {
    await vm.loadLevel(22);
    expect(covered(), isTrue);
    pour(0, 1);
    expect(covered(), isFalse);
    pour(2, 0);
    expect(vm.state.moveCount, 2);
    vm.undoMove();
    expect(covered(), isFalse);
    vm.undoMove();
    expect(covered(), isTrue);
    expect(vm.state.level!.tubes, level.tubes);
  });

  test('a restart starts covered', () async {
    await vm.loadLevel(22);
    pour(0, 1);
    vm.resetLevel();
    await settle();
    expect(vm.state.moveCount, 0);
    expect(covered(), isTrue);
  });

  test('an added empty tube changes nothing about the cloth', () async {
    await vm.loadLevel(22);
    vm.addEmptyTube();
    expect(vm.state.level!.tubes, hasLength(6));
    expect(covered(), isTrue);
    pour(0, 1);
    expect(covered(), isFalse);
    vm.undoMove();
    expect(covered(), isTrue);
  });

  test('continuing keeps the cloth, on or off', () async {
    await vm.loadLevel(22);
    pour(3, 4);
    await settle();
    final still = newViewModel();
    await still.loadLevel(22);
    expect(still.state.moveCount, 1);
    expect(covered(still), isTrue);

    pour(0, 1);
    await settle();
    final opened = newViewModel();
    await opened.loadLevel(22);
    expect(covered(opened), isFalse);
    opened.undoMove();
    expect(covered(opened), isTrue);
  });

  test('a save from before #139 opens without a cloth', () async {
    await vm.loadLevel(22);
    pour(3, 4);
    await settle();
    final saved = Map<dynamic, dynamic>.from(repo.getSavedLevelState()!);
    expect(saved.remove('covers'), [{'tube': 2, 'color': r.toARGB32()}]);
    await repo.saveActiveLevelState(saved);

    final reopened = newViewModel();
    await reopened.loadLevel(22);
    expect(reopened.state.error, isNull);
    expect(reopened.state.moveCount, 1);
    expect(covered(reopened), isFalse);
  });

  test('pour targets and hints leave a covered tube out', () async {
    await repo.setHintHelperEnabled(true);
    await repo.setPourTargetHintEnabled(true);
    await vm.loadLevel(22);
    pour(0, 4); // red on its own: tube 0 is now [g]
    vm.selectTube(3);
    expect(vm.state.pourTargetIndices, isEmpty);
    vm.selectTube(3);

    expect(await vm.showHint(), isTrue);
    expect(vm.state.selectedTubeIndex, isNot(2));
  });

  group('on the board', () {
    setUpAll(initAudioOutsideFakeAsync);
    setUp(installFakeAudio);

    testWidgets('the cloth lifts only after the completing pour has landed', (tester) async {
      tester.view.physicalSize = const Size(1600, 3200);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(buildTestApp(
        hive: hive.service,
        levelGenerator: FixedLevelGenerator(level),
        child: const GameView(levelNumber: 22),
      ));
      await waitForGame(tester);
      final game = gameOf(tester);
      final tube = game.tubes[2];
      expect(tube.coverAmount, 1);
      expect(game.tubes[0].coverAmount, 0);

      await tapTube(tester, 0);
      await tapTube(tester, 1);
      var frames = 0;
      while (game.hasActivePours && frames++ < 100) {
        expect(tube.coverAmount, 1, reason: 'the red water is still pouring');
        await tester.pump(const Duration(milliseconds: 30));
      }
      expect(frames, greaterThan(3));
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 30));
      }
      expect(tube.coverAmount, 0);
    });
  });
}
