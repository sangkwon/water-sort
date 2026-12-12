import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/use_cases/level_generator.dart';

/// Returns a hand-made level instead of a generated one.
class FixedLevelGenerator extends LevelGenerator {
  FixedLevelGenerator(this.level);

  GameLevel level;

  @override
  GameLevel generate(int levelNumber) => level.copyWith(levelNumber: levelNumber);
}
