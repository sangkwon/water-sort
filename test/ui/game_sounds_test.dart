import 'dart:async';

import 'package:flame_audio/flame_audio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/ui/features/game/views/game_view.dart';
import 'package:watersort/ui/features/game/views/water_sort_game.dart';

import '../helpers/app_harness.dart';
import '../helpers/fake_audio.dart';
import '../helpers/fixed_level_generator.dart';
import '../helpers/test_hive.dart';

const _r = Color(0xFFFF0000);
const _g = Color(0xFF00FF00);
const _level = GameLevel(levelNumber: 1, optimalMoves: 3, tubes: [
  Tube(colors: [_r, _r, _g, _g]),
  Tube(colors: [_g, _g, _r, _r]),
  Tube(colors: []),
]);

class _FakePool extends Fake implements AudioPool {
  int starts = 0;
  int disposals = 0;

  @override
  Future<StopFunction> start({double volume = 1.0}) async {
    starts++;
    return () async {};
  }

  @override
  Future<void> dispose() async => disposals++;
}

/// On the web the sounds are downloaded when the first game opens (#153). The
/// board must not wait for them.
void main() {
  late TestHive hive;
  late Map<String, Completer<AudioPool>> sounds;

  setUpAll(initAudioOutsideFakeAsync);
  setUp(installFakeAudio);
  setUp(() async => hive = await TestHive.open());
  tearDown(() async => hive.dispose());
  setUp(() {
    sounds = {};
    final original = WaterSortGame.createPool;
    WaterSortGame.createPool = (file) => (sounds[file] = Completer()).future;
    addTearDown(() => WaterSortGame.createPool = original);
  });

  Future<void> openGame(WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp(
      hive: hive.service,
      levelGenerator: FixedLevelGenerator(_level),
      child: const GameView(levelNumber: 1),
    ));
    await waitForGame(tester);
  }

  testWidgets('the board is there and playable before any sound', (tester) async {
    await openGame(tester);
    expect(sounds.keys, unorderedEquals(['pouring.mp3', 'tube_complete.mp3', 'error_beep.mp3']));
    expect(gameOf(tester).tubes, hasLength(3));

    await pour(tester, 0, 2);
    expect(gameState(tester).moveCount, 1);
  });

  testWidgets('a sound plays once it is ready, even if another one failed', (tester) async {
    await openGame(tester);
    final pool = _FakePool();
    sounds['tube_complete.mp3']!.completeError(StateError('no network'));
    sounds['pouring.mp3']!.complete(pool);
    await tester.pump();

    await pour(tester, 0, 2);
    await tester.pump();
    expect(pool.starts, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sounds are disposed with the game, late ones too', (tester) async {
    await openGame(tester);
    final early = _FakePool();
    final late = _FakePool();
    sounds['pouring.mp3']!.complete(early);
    await tester.pump();

    await tester.pumpWidget(const SizedBox());
    expect(early.disposals, 1);
    sounds['error_beep.mp3']!.complete(late);
    await tester.pump();
    expect(late.disposals, 1);
  });
}
