import 'package:flutter_test/flutter_test.dart';
import 'package:watersort/data/repositories/progress_repository.dart';

import '../helpers/test_hive.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestHive hive;
  late ProgressRepository repo;

  setUp(() async {
    hive = await TestHive.open();
    repo = hive.repository();
  });

  tearDown(() => hive.dispose());

  test('first clear records its stars', () async {
    await repo.saveLevelStars(1, 2);
    expect(repo.getAllLevelStars()[1], 2);
  });

  test('replaying with fewer stars keeps the best record', () async {
    await repo.saveLevelStars(1, 3);
    await repo.saveLevelStars(1, 1);
    expect(repo.getAllLevelStars()[1], 3);
  });

  test('replaying with more stars raises the record', () async {
    await repo.saveLevelStars(1, 1);
    await repo.saveLevelStars(1, 3);
    expect(repo.getAllLevelStars()[1], 3);
  });

  test('levels keep separate records', () async {
    await repo.saveLevelStars(1, 3);
    await repo.saveLevelStars(2, 1);
    expect(repo.getAllLevelStars()[1], 3);
    expect(repo.getAllLevelStars()[2], 1);
  });
}
