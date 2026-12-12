import 'package:flame/game.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/data/services/hive_service.dart';
import 'package:watersort/domain/use_cases/level_generator.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/features/game/view_models/game_view_model.dart';
import 'package:watersort/ui/features/game/views/game_view.dart';
import 'package:watersort/ui/features/game/views/water_sort_game.dart';
import 'package:watersort/ui/providers.dart';

/// Wraps [child] in the providers and localization the app screens expect.
Widget buildTestApp({
  required HiveService hive,
  required Widget child,
  LevelGenerator? levelGenerator,
}) {
  return ProviderScope(
    overrides: [
      hiveServiceProvider.overrideWithValue(hive),
      if (levelGenerator != null) levelGeneratorProvider.overrideWithValue(levelGenerator),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

final gameWidgetFinder = find.byWidgetPredicate((w) => w is GameWidget<WaterSortGame>);

WaterSortGame gameOf(WidgetTester tester) =>
    tester.widget<GameWidget<WaterSortGame>>(gameWidgetFinder).game!;

GameViewModelState gameState(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(GameView))).read(gameViewModelProvider);

/// Taps tube [index] on the Flame board, like a finger would.
Future<void> tapTube(WidgetTester tester, int index) async {
  final tube = gameOf(tester).tubes[index];
  final origin = tester.getTopLeft(gameWidgetFinder);
  final center = tube.position + tube.size / 2;
  final gesture = await tester.startGesture(origin + Offset(center.x, center.y));
  await tester.pump(const Duration(milliseconds: 150));
  await gesture.up();
  await tester.pump();
}

/// Pumps until the Flame game has finished loading. Its asset loading uses real
/// async work, which the fake clock of a widget test doesn't advance.
Future<void> waitForGame(WidgetTester tester) async {
  for (var i = 0; i < 50; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (gameWidgetFinder.evaluate().isNotEmpty && gameOf(tester).isLoaded) {
      // Let GameWidget swap its loading placeholder for the live game.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      return;
    }
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
  }
  final g = gameOf(tester);
  fail('Flame game did not load: mounted=${g.isMounted} loading=${g.isLoading} attached=${g.isAttached}');
}

Future<void> pour(WidgetTester tester, int from, int to) async {
  await tapTube(tester, from);
  await tapTube(tester, to);
}
