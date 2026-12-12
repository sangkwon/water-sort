import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:integration_test/integration_test.dart';
import 'package:watersort/data/services/hive_service.dart';
import 'package:watersort/domain/use_cases/level_solver.dart';
import 'package:watersort/main.dart';
import 'package:watersort/ui/providers.dart';

import '../test/helpers/app_harness.dart';

/// Plays level 1 on a real device: real Flame rendering, touch input and
/// animations (sound effects off, see setUp). Saves go to an in-memory store, so the app's own data on
/// the phone is never touched.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late HiveService hive;

  setUp(() async {
    hive = HiveService();
    await hive.init(inMemory: true);
    final repo = ProviderContainer(overrides: [hiveServiceProvider.overrideWithValue(hive)])
        .read(progressRepositoryProvider);
    await repo.setHolidayGreetingShown();
    // Sound off: FlameAudio.play uses low-latency players, which never report
    // completion on Android, so their per-frame position updater keeps running
    // and the binding fails the test once it ends.
    await repo.setSoundEffectsEnabled(false);
  });

  Future<void> idle(WidgetTester tester, [int ms = 1500]) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('play level 1: pour, undo, add a tube, solve', (tester) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [hiveServiceProvider.overrideWithValue(hive)],
      child: const WaterSortApp(),
    ));
    await idle(tester, 1000);

    await tester.tap(find.text('START GAME'));
    await idle(tester, 1000);
    await waitForGame(tester);
    expect(find.text('LEVEL 1'), findsOneWidget);

    final start = gameState(tester).level!.tubes;
    final plan = LevelSolver.solveSync(start)!;
    expect(plan, isNotEmpty);

    // One pour by touch, then undo it.
    await pour(tester, plan.first.fromIndex, plan.first.toIndex);
    expect(gameState(tester).moveCount, 1);
    expect(gameState(tester).level!.tubes, isNot(start));
    await idle(tester);
    await tester.tap(find.text('UNDO'));
    await idle(tester, 500);
    expect(gameState(tester).level!.tubes, start);
    expect(gameState(tester).canUndo, isFalse);

    // Add the one extra tube this level allows.
    await tester.tap(find.byIcon(Icons.add_box_outlined));
    await idle(tester, 800);
    expect(find.text('ADD EMPTY TUBE?'), findsOneWidget);
    await tester.tap(find.text('YES'));
    await idle(tester, 800);
    expect(gameOf(tester).tubes, hasLength(start.length + 1));
    expect(gameState(tester).canAddTube, isFalse);

    // Solve it by touch, pouring without waiting for animations to finish.
    final solution = LevelSolver.solveSync(gameState(tester).level!.tubes)!;
    for (final move in solution) {
      await pour(tester, move.fromIndex, move.toIndex);
      await idle(tester, 150);
    }
    expect(gameState(tester).isComplete, isTrue);

    await idle(tester, 4000);
    expect(find.text('LEVEL COMPLETE!'), findsOneWidget);

    // Take the app down and make sure nothing keeps scheduling frames.
    await tester.pumpWidget(const SizedBox.shrink());
    final end = DateTime.now().add(const Duration(seconds: 15));
    while (SchedulerBinding.instance.transientCallbackCount > 0 && DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
  });
}
