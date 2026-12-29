import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/ui/features/game/views/game_view.dart';

import '../helpers/app_harness.dart';
import '../helpers/fake_audio.dart';
import '../helpers/fixed_level_generator.dart';
import '../helpers/test_hive.dart';

const r = Color(0xFFFF0000);
const g = Color(0xFF00FF00);
const b = Color(0xFF0000FF);

const easyLevel = GameLevel(levelNumber: 1, optimalMoves: 3, tubes: [
  Tube(colors: [r, r, g, g]),
  Tube(colors: [g, g, r, r]),
  Tube(colors: []),
]);

/// Solvable, but pouring 3 -> 2 (blue into the empty tube) leaves no move.
const almostStuckLevel = GameLevel(levelNumber: 1, optimalMoves: 3, tubes: [
  Tube(colors: [r, g], capacity: 2),
  Tube(colors: [b, g], capacity: 2),
  Tube(colors: [], capacity: 2),
  Tube(colors: [r, b], capacity: 2),
]);

void main() {
  late TestHive hive;

  setUpAll(initAudioOutsideFakeAsync);
  setUp(installFakeAudio);
  setUp(() async => hive = await TestHive.open());
  tearDown(() async => hive.dispose());

  Future<void> openLevel(WidgetTester tester, GameLevel level) async {
    tester.view.physicalSize = const Size(1600, 3200);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildTestApp(
      hive: hive.service,
      levelGenerator: FixedLevelGenerator(level),
      child: const GameView(levelNumber: 1),
    ));
    await waitForGame(tester);
    expect(gameOf(tester).tubes, hasLength(level.tubes.length));
  }

  /// Lets pour animations and the delayed dialogs run out.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('shows the HUD for a fresh level', (tester) async {
    await openLevel(tester, easyLevel);
    expect(find.text('Level 1'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text('Moves'), findsOneWidget);
    expect(find.byIcon(Icons.add_rounded), findsOneWidget);
    expect(gameState(tester).canUndo, isFalse);
  });

  testWidgets('shows the moves that keep the stars, and drops a star past them (#172)', (tester) async {
    const level = GameLevel(levelNumber: 1, optimalMoves: 2, tubes: [
      Tube(colors: [r, r, g, g]),
      Tube(colors: [g, g, r, r]),
      Tube(colors: []),
    ]);
    final target = find.byKey(const Key('star_target'));
    Finder inTarget(Finder f) => find.descendant(of: target, matching: f);
    int stars() => inTarget(find.byIcon(Icons.star_rounded)).evaluate().length;

    await openLevel(tester, level);
    expect(stars(), 3);
    expect(inTarget(find.text('up to 2')), findsOneWidget);

    for (var i = 0; i < 2; i++) {
      await pour(tester, 0, 2);
      await settle(tester);
      await tester.tap(find.text('Undo'));
      await settle(tester);
    }
    expect(stars(), 3); // 2 moves: still within the limit
    await pour(tester, 0, 2);
    expect(gameState(tester).moveCount, 3);
    expect(stars(), 2);
    expect(inTarget(find.text('up to 3')), findsOneWidget);
    await pour(tester, 1, 0);
    expect(stars(), 1);
    expect(inTarget(find.textContaining('up to')), findsNothing);
    await settle(tester);
  });

  testWidgets('a hint lowers the shown stars at once (#172)', (tester) async {
    await hive.repository().setHintHelperEnabled(true);
    await openLevel(tester, easyLevel);
    await tester.tap(find.byTooltip('Hint'));
    await tester.pump();
    for (var i = 0; i < 40 && gameState(tester).isSolving; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    await tester.pump();
    final target = find.byKey(const Key('star_target'));
    expect(find.descendant(of: target, matching: find.byIcon(Icons.star_rounded)), findsNWidgets(2));
    expect(find.descendant(of: target, matching: find.text('up to 3')), findsOneWidget);
    await settle(tester);
  });

  group('star guide (#177)', () {
    Finder row(int stars, Finder f) =>
        find.descendant(of: find.byKey(Key('star_guide_$stars')), matching: f);

    Future<void> openGuide(WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('star_target')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('How to earn stars'), findsOneWidget);
    }

    testWidgets('shows the moves for each star; a tap closes it and pours nothing', (tester) async {
      await openLevel(tester, easyLevel);
      await openGuide(tester);
      expect(row(3, find.text('up to 3 moves')), findsOneWidget);
      expect(row(3, find.text('now')), findsOneWidget);
      expect(row(2, find.text('up to 4 moves')), findsOneWidget);
      expect(row(1, find.text('from 5 moves')), findsOneWidget);

      await tapTube(tester, 0);
      await settle(tester);
      expect(find.text('How to earn stars'), findsNothing);
      expect(gameState(tester).selectedTubeIndex, isNull);

      // A tap on the bubble itself closes it too.
      await openGuide(tester);
      await tester.tap(find.text('How to earn stars'));
      await settle(tester);
      expect(find.text('How to earn stars'), findsNothing);
    });

    testWidgets('counts the hints used so far', (tester) async {
      await hive.repository().setHintHelperEnabled(true);
      await openLevel(tester, easyLevel);
      await tester.tap(find.byTooltip('Hint'));
      await tester.pump();
      for (var i = 0; i < 40 && gameState(tester).isSolving; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
      }
      expect(gameState(tester).hintsUsed, 1);
      await openGuide(tester);
      expect(row(3, find.text('not with hints used')), findsOneWidget);
      expect(row(2, find.text('up to 3 moves')), findsOneWidget);
      expect(row(2, find.text('now')), findsOneWidget);
      expect(row(1, find.text('from 4 moves')), findsOneWidget);
    });

    testWidgets('an added tube leaves one star', (tester) async {
      await openLevel(tester, easyLevel);
      await tester.tap(find.byIcon(Icons.add_rounded));
      await settle(tester);
      await tester.tap(find.text('Yes'));
      await settle(tester);
      expect(gameState(tester).extraTubesAdded, 1);
      await openGuide(tester);
      expect(row(3, find.text('not with a tube added')), findsOneWidget);
      expect(row(2, find.text('not with a tube added')), findsOneWidget);
      expect(row(1, find.text('any number of moves')), findsOneWidget);
      expect(row(1, find.text('now')), findsOneWidget);
    });
  });

  testWidgets('tapping two tubes pours, and UNDO reverts it', (tester) async {
    await openLevel(tester, easyLevel);

    await pour(tester, 0, 2);
    expect(gameState(tester).moveCount, 1);
    expect(gameState(tester).level!.tubes[2].colors, [g, g]);
    expect(gameState(tester).canUndo, isTrue);
    await settle(tester);

    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(gameState(tester).level!.tubes, easyLevel.tubes);
    expect(gameState(tester).canUndo, isFalse);
    await settle(tester);
  });

  testWidgets('a second pour can start while the first is animating', (tester) async {
    await openLevel(tester, easyLevel);
    await pour(tester, 0, 2);
    expect(gameOf(tester).hasActivePours, isTrue);
    await pour(tester, 1, 0);
    expect(gameState(tester).moveCount, 2);
    expect(gameState(tester).level!.tubes[0].colors, [r, r, r, r]);
    await settle(tester);
    expect(gameOf(tester).hasActivePours, isFalse);
  });

  testWidgets('solving the level shows the complete dialog', (tester) async {
    await openLevel(tester, easyLevel);
    await pour(tester, 0, 2);
    await pour(tester, 1, 0);
    await pour(tester, 1, 2);
    expect(gameState(tester).isComplete, isTrue);
    await settle(tester);
    expect(find.text('Level Complete!'), findsOneWidget);
    expect(find.byKey(const Key('hints_used_label')), findsNothing);
  });

  testWidgets('the complete dialog tells how many hints were used (#110)', (tester) async {
    await hive.repository().setHintHelperEnabled(true);
    await openLevel(tester, easyLevel);
    await tester.tap(find.byTooltip('Hint'));
    await tester.pump();
    for (var i = 0; i < 40 && gameState(tester).isSolving; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    await tester.tap(find.byTooltip('Hint')); // same board: still one hint
    await tester.pump();
    await settle(tester);
    await tapTube(tester, gameState(tester).selectedTubeIndex!); // put it back
    await pour(tester, 0, 2);
    await pour(tester, 1, 0);
    await pour(tester, 1, 2);
    await settle(tester);
    expect(find.text('Level Complete!'), findsOneWidget);
    expect(find.text('1 hint used'), findsOneWidget);
    expect(gameState(tester).earnedStars, 2);
  });

  testWidgets('add tube asks first; NO keeps the board as is', (tester) async {
    await openLevel(tester, easyLevel);
    await tester.tap(find.byIcon(Icons.add_rounded));
    await settle(tester);
    expect(find.text('Add Empty Tube?'), findsOneWidget);

    await tester.tap(find.text('No'));
    await settle(tester);
    expect(find.text('Add Empty Tube?'), findsNothing);
    expect(gameOf(tester).tubes, hasLength(3));
    expect(gameState(tester).canAddTube, isTrue);
  });

  testWidgets('the complete dialog tells that a tube was added (#114)', (tester) async {
    await openLevel(tester, easyLevel);
    await tester.tap(find.byIcon(Icons.add_rounded));
    await settle(tester);
    await tester.tap(find.text('Yes'));
    await settle(tester);
    await pour(tester, 0, 2);
    await pour(tester, 1, 0);
    await pour(tester, 1, 2);
    await settle(tester);
    expect(find.text('Level Complete!'), findsOneWidget);
    expect(find.text('Empty tube added'), findsOneWidget);
    expect(gameState(tester).earnedStars, 1);
  });

  testWidgets('add tube: YES adds one tube, then the button is disabled', (tester) async {
    await openLevel(tester, easyLevel);
    await tester.tap(find.byIcon(Icons.add_rounded));
    await settle(tester);
    await tester.tap(find.text('Yes'));
    await settle(tester);
    expect(gameOf(tester).tubes, hasLength(4));
    expect(gameState(tester).canAddTube, isFalse);

    // Per-level limit: a second tap only explains why.
    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(gameOf(tester).tubes, hasLength(4));
    await settle(tester);
  });

  Color hintColor(WidgetTester tester) =>
      tester.widget<Icon>(find.byIcon(Icons.lightbulb_rounded)).color!;

  testWidgets('Hint Helper off hides Hint button and never shows stuck dialog', (tester) async {
    await openLevel(tester, almostStuckLevel);
    expect(find.byTooltip('Hint'), findsNothing);
    expect(gameState(tester).isStuck, isFalse);

    await pour(tester, 3, 2);
    await settle(tester);
    expect(gameState(tester).isStuck, isFalse);
    expect(find.text("Can't Be Solved"), findsNothing);
  });

  testWidgets('Hint Helper on with Solvability Indicator off keeps Hint color unchanged', (tester) async {
    await hive.repository().setHintHelperEnabled(true);
    await openLevel(tester, almostStuckLevel);

    expect(find.byTooltip('Hint'), findsOneWidget);
    expect(hintColor(tester), const Color(0xFFFFB300));

    await tester.tap(find.byTooltip('Hint'));
    await tester.pump();
    for (var i = 0; i < 40 && gameState(tester).isSolving; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    expect(gameState(tester).selectedTubeIndex, isNotNull);

    await pour(tester, 3, 2);
    await settle(tester);
    expect(gameState(tester).isStuck, isFalse);
    expect(hintColor(tester), const Color(0xFFFFB300));
    expect(find.text("Can't Be Solved"), findsNothing);
  });

  testWidgets('Solvability Indicator colors Hint green when solvable and red when stuck without dialog', (tester) async {
    final repo = hive.repository();
    await repo.setHintHelperEnabled(true);
    await repo.setSolvabilityIndicatorEnabled(true);
    await openLevel(tester, almostStuckLevel);

    expect(gameState(tester).isStuck, isFalse);
    expect(hintColor(tester), const Color(0xFF16A34A));

    await pour(tester, 3, 2);
    expect(gameState(tester).isStuck, isTrue);
    await settle(tester);
    expect(find.text("Can't Be Solved"), findsNothing);
    expect(hintColor(tester), const Color(0xFFDC2626));

    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(gameState(tester).isStuck, isFalse);
    expect(hintColor(tester), const Color(0xFF16A34A));
  });
}
