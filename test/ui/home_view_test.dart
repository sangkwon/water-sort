import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/user_progress.dart';
import 'package:watersort/main.dart';
import 'package:watersort/ui/features/game/views/game_view.dart';
import 'package:watersort/ui/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../helpers/app_harness.dart';
import '../helpers/fake_audio.dart';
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

  testWidgets('a new player sees START GAME and the main menu', (tester) async {
    await pumpApp(tester);
    expect(find.text('START GAME'), findsOneWidget);
    expect(find.text('GAME MODES'), findsOneWidget);
    expect(find.text('SETTINGS'), findsOneWidget);
  });

  testWidgets('a returning player sees CONTINUE', (tester) async {
    await hive.repository().saveProgress(const UserProgress(currentLevel: 4));
    await pumpApp(tester);
    expect(find.text('CONTINUE'), findsOneWidget);
    expect(find.text('Level 4'), findsOneWidget);
  });

  testWidgets('Start Game opens level 1', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('START GAME'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(GameView), findsOneWidget);
    await waitForGame(tester);
    expect(find.text('LEVEL 1'), findsOneWidget);
    expect(gameState(tester).level!.levelNumber, 1);
  });
}
