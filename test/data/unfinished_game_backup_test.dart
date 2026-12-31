import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:watersort/data/repositories/progress_repository.dart';
import 'package:watersort/domain/models/extra_tube_charges.dart';
import 'package:watersort/domain/use_cases/level_generator.dart';
import 'package:watersort/ui/features/game/view_models/game_view_model.dart';
import 'package:watersort/ui/features/home/view_models/home_view_model.dart';

import '../helpers/test_hive.dart';

/// A backup holds the unfinished games and the extra tubes too (#169).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestHive hive;
  late ProgressRepository repo;
  late HomeViewModel vm;

  Future<void> openEmpty() async {
    hive = await TestHive.open();
    repo = hive.repository();
    vm = HomeViewModel(progressRepository: repo);
    await vm.loadProgress();
  }

  setUp(openEmpty);
  tearDown(() async {
    vm.dispose();
    await hive.dispose();
  });

  Future<void> moveToNewPhone() async {
    vm.dispose();
    await hive.dispose();
    await openEmpty();
  }

  GameViewModel newGame() =>
      GameViewModel(levelGenerator: LevelGenerator(), progressRepository: repo);

  /// Makes the first pour the board allows.
  void pourOnce(GameViewModel game) {
    final count = game.state.level!.tubes.length;
    for (var from = 0; from < count; from++) {
      for (var to = 0; to < count; to++) {
        if (from != to && game.isValidPour(from, to)) {
          game.selectTube(from);
          game.selectTube(to);
          return;
        }
      }
    }
    fail('No pour is possible');
  }

  List<List<int>> board(GameViewModel game) => [
        for (final tube in game.state.level!.tubes) [for (final c in tube.colors) c.toARGB32()],
      ];

  Map<String, dynamic> profileIn(Map<String, dynamic> backup) =>
      (backup['profiles'] as List).single as Map<String, dynamic>;

  Future<Map<String, dynamic>> backup() async =>
      jsonDecode(await vm.exportBackupJson()) as Map<String, dynamic>;

  test('an unfinished level goes on where it was left on a new phone', () async {
    final game = newGame();
    addTearDown(game.dispose);
    await game.loadLevel(27);
    pourOnce(game);
    expect(game.state.moveCount, 1);
    final left = board(game);
    final json = await vm.exportBackupJson();

    await moveToNewPhone();
    expect(await vm.importBackupJson(json), isTrue);
    expect(vm.state.continueTarget!.isSaved, isTrue);
    expect(vm.state.continueTarget!.level, 27);

    final restored = newGame();
    addTearDown(restored.dispose);
    await restored.loadLevel(27);
    expect(restored.state.error, isNull);
    expect(board(restored), left);
    expect(restored.state.moveCount, 1);
    expect(restored.state.level!.iceTubes, game.state.level!.iceTubes);
    expect(restored.state.level!.covers, game.state.level!.covers);
    restored.undoMove();
    expect(restored.state.moveHistory, isEmpty);
  });

  test('extra tubes keep their number and their recharge time', () async {
    final now = DateTime.fromMillisecondsSinceEpoch(DateTime.now().millisecondsSinceEpoch);
    final charges = ExtraTubeCharges(charges: 2, anchor: now);
    await repo.saveExtraTubeCharges(charges);
    final json = await vm.exportBackupJson();

    await moveToNewPhone();
    expect(repo.getExtraTubeCharges(now).isFull, isTrue);
    expect(await vm.importBackupJson(json), isTrue);
    expect(repo.getExtraTubeCharges(now), charges);
  });

  test('restoring a backup without a game removes the later one', () async {
    final json = await vm.exportBackupJson();
    final game = newGame();
    addTearDown(game.dispose);
    await game.loadLevel(3);
    pourOnce(game);
    await repo.saveExtraTubeCharges(ExtraTubeCharges(charges: 0, anchor: DateTime.now()));

    expect(await vm.importBackupJson(json), isTrue);
    expect(vm.savedGame(), isNull);
    expect(repo.getExtraTubeCharges(DateTime.now()).isFull, isTrue);
  });

  test('a file from before #169 is restored and leaves the game alone', () async {
    final old = await backup();
    profileIn(old)
      ..remove('saved_level_state')
      ..remove('extra_tubes')
      ..['progress'] = {'currentLevel': 8, 'highestLevelCompleted': 7, 'totalMoves': 70};
    final game = newGame();
    addTearDown(game.dispose);
    await game.loadLevel(3);
    pourOnce(game);
    final now = DateTime.now();
    await repo.saveExtraTubeCharges(ExtraTubeCharges(charges: 1, anchor: now));

    expect(await vm.importBackupJson(jsonEncode(old)), isTrue);
    expect(vm.state.progress!.highestLevelCompleted, 7);
    expect(vm.savedGame()!['levelNumber'], 3);
    expect(repo.getExtraTubeCharges(now).charges, 1);
  });

  test('a file with daily puzzle data is restored without it (#183)', () async {
    final game = newGame();
    addTearDown(game.dispose);
    await game.loadLevel(3);
    pourOnce(game);
    final old = await backup();
    expect(profileIn(old).keys, isNot(contains(startsWith('daily'))));
    profileIn(old)
      ..['progress'] = {'currentLevel': 8, 'highestLevelCompleted': 7, 'totalMoves': 70}
      ..['daily_records'] = {
        '20261220': {'moves': 12, 'stars': 3, 'completedAtMs': 1797750000000},
      }
      ..['daily_state'] = {
        ...profileIn(old)['saved_level_state'] as Map<String, dynamic>,
        'isRandomMode': true,
        'dailyDate': 20261221,
      };
    final id = vm.state.activeProfile!.id;
    // Left on this device by an earlier version.
    final settings = Hive.box<dynamic>('game_settings');
    await settings.put('${id}_daily_records', {20261201: 'kept'});

    expect(await vm.importBackupJson(jsonEncode(old)), isTrue);
    expect(vm.state.progress!.highestLevelCompleted, 7);
    expect(vm.savedGame()!['levelNumber'], 3);
    expect(vm.state.continueTarget!.isRandom, isFalse);
    expect(settings.get('${id}_daily_records'), {20261201: 'kept'});
    expect(settings.containsKey('${id}_daily_state'), isFalse);
  });

  final damages = <String, void Function(Map<String, dynamic> game)>{
    'no tubes': (g) => g.remove('tubes'),
    'a colour that is not a number': (g) =>
        (((g['tubes'] as List).first as Map)['colors'] as List).add('red'),
    'no move count': (g) => g.remove('moveCount'),
    'a history that is not a list': (g) => g['moveHistory'] = 1,
  };
  damages.forEach((name, damage) {
    test('a game with $name is left out, the rest is restored', () async {
      final game = newGame();
      addTearDown(game.dispose);
      await game.loadLevel(3);
      pourOnce(game);
      final data = await backup();
      final profile = profileIn(data);
      profile['progress'] = {'currentLevel': 3, 'highestLevelCompleted': 2, 'totalMoves': 9};
      damage(profile['saved_level_state'] as Map<String, dynamic>);

      expect(await vm.importBackupJson(jsonEncode(data)), isTrue);
      expect(vm.state.progress!.highestLevelCompleted, 2);
      expect(vm.savedGame(), isNull);
      expect(vm.state.continueTarget!.level, 3);
    });
  });
}
