import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/user_progress.dart';
import 'package:watersort/ui/features/level_select/views/level_select_view.dart';

import '../helpers/app_harness.dart';
import '../helpers/test_hive.dart';
import 'layout_overflow_test.dart' show loadRealFonts, sizes;

void main() {
  late TestHive hive;

  setUpAll(loadRealFonts);
  setUp(() async {
    hive = await TestHive.open();
    final repo = hive.repository();
    var progress = const UserProgress();
    for (var level = 1; level <= 5; level++) {
      progress = progress.completeLevel(level);
    }
    await repo.saveProgress(progress);
    await repo.saveLevelStars(1, 3);
    await repo.saveLevelStars(2, 2);
    await repo.saveLevelStars(3, 1);
    await repo.saveLevelStars(4, 3);
    // Level 5 was cleared before stars were saved.
  });
  tearDown(() => hive.dispose());

  Future<void> open(WidgetTester tester, double width, double textScale) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 900);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(buildTestApp(hive: hive.service, child: const LevelSelectView()));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Finder iconsOf(int level, String kind, IconData icon) =>
      find.descendant(of: find.byKey(Key('level_${level}_$kind')), matching: find.byIcon(icon));

  testWidgets('three-star levels look different from the other cleared ones', (tester) async {
    await open(tester, 384, 1);
    for (final level in [1, 4, 5]) {
      expect(iconsOf(level, 'perfect', Icons.star_rounded), findsNWidgets(3));
    }
    for (final (level, stars) in [(2, 2), (3, 1)]) {
      expect(iconsOf(level, 'improvable', Icons.star_rounded), findsNWidgets(stars));
      expect(iconsOf(level, 'improvable', Icons.star_outline_rounded), findsNWidgets(3 - stars));
    }
    // The current and the locked levels have no stars.
    expect(find.byIcon(Icons.star_rounded), findsNWidgets(3 * 3 + 2 + 1));
    expect(find.byIcon(Icons.star_outline_rounded), findsNWidgets(1 + 2));
  });

  for (final (width, scale) in sizes) {
    testWidgets('level tiles fit at ${width}dp, font x$scale', (tester) async {
      await open(tester, width, scale);
      expect(tester.takeException(), isNull);
    });
  }
}
