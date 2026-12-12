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

const almostStuckLevel = GameLevel(levelNumber: 1, optimalMoves: 3, tubes: [
  Tube(colors: [g, r], capacity: 2),
  Tube(colors: [g, b], capacity: 2),
  Tube(colors: [r], capacity: 2),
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
    expect(find.text('LEVEL 1'), findsOneWidget);
    expect(find.text('UNDO'), findsOneWidget);
    expect(find.text('MOVES'), findsOneWidget);
    expect(find.byIcon(Icons.add_box_outlined), findsOneWidget);
    expect(gameState(tester).canUndo, isFalse);
  });

  testWidgets('tapping two tubes pours, and UNDO reverts it', (tester) async {
    await openLevel(tester, easyLevel);

    await pour(tester, 0, 2);
    expect(gameState(tester).moveCount, 1);
    expect(gameState(tester).level!.tubes[2].colors, [g, g]);
    expect(gameState(tester).canUndo, isTrue);
    await settle(tester);

    await tester.tap(find.text('UNDO'));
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
    expect(find.text('LEVEL COMPLETE!'), findsOneWidget);
  });

  testWidgets('add tube asks first; NO keeps the board as is', (tester) async {
    await openLevel(tester, easyLevel);
    await tester.tap(find.byIcon(Icons.add_box_outlined));
    await settle(tester);
    expect(find.text('ADD EMPTY TUBE?'), findsOneWidget);

    await tester.tap(find.text('NO'));
    await settle(tester);
    expect(find.text('ADD EMPTY TUBE?'), findsNothing);
    expect(gameOf(tester).tubes, hasLength(3));
    expect(gameState(tester).canAddTube, isTrue);
  });

  testWidgets('add tube: YES adds one tube, then the button is disabled', (tester) async {
    await openLevel(tester, easyLevel);
    await tester.tap(find.byIcon(Icons.add_box_outlined));
    await settle(tester);
    await tester.tap(find.text('YES'));
    await settle(tester);
    expect(gameOf(tester).tubes, hasLength(4));
    expect(gameState(tester).canAddTube, isFalse);

    // Per-level limit: a second tap only explains why.
    await tester.tap(find.byIcon(Icons.add_box_outlined));
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(gameOf(tester).tubes, hasLength(4));
    await settle(tester);
  });

  testWidgets('getting stuck shows the no-moves dialog', (tester) async {
    await openLevel(tester, almostStuckLevel);
    await pour(tester, 0, 2);
    expect(gameState(tester).isStuck, isTrue);
    await settle(tester);
    expect(find.text('NO MOVES LEFT'), findsOneWidget);

    await tester.tap(find.text('UNDO').last);
    await settle(tester);
    expect(find.text('NO MOVES LEFT'), findsNothing);
    expect(gameState(tester).isStuck, isFalse);
  });
}
