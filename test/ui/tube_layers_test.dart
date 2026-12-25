import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
import 'package:watersort/ui/features/game/views/water_sort_game.dart';

/// A tube at rest is drawn from two images (#151). It must look as it does when
/// it is drawn from scratch.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const double scale = 3.0;
  const double margin = 40.0;
  final colors = AppColors.waterColors;

  Future<Uint8List> pixels(TubeComponent tube) async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder)
      ..scale(scale)
      ..translate(margin, margin);
    tube.render(canvas);
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      ((tube.size.x + margin * 2) * scale).ceil(),
      ((tube.size.y + margin * 2) * scale).ceil(),
    );
    final data = await image.toByteData();
    picture.dispose();
    image.dispose();
    return data!.buffer.asUint8List();
  }

  final Map<String, void Function(TubeComponent)> looks = {
    'filled': (_) {},
    'completed with a cork': (t) => t
      ..tube = Tube(colors: List.filled(4, colors[2]), capacity: 4)
      ..isCompleted = true,
    'empty': (t) => t.tube = const Tube(colors: [], capacity: 4),
    'pour target': (t) => t.isPourTarget = true,
    'one colour only': (t) => t.onlyColor = colors[1],
    'frozen': (t) => t.setFrozen(true, animate: false),
    'covered': (t) => t.setCover(colors[3], animate: false),
    'hidden water': (t) => t.setHiddenCount(2, animate: false),
  };

  for (final width in [38.0, 80.0]) {
    looks.forEach((name, change) {
      testWidgets('$name, $width wide: layers look like the tube itself', (tester) async {
        await tester.runAsync(() async {
          final tube = TubeComponent(
            index: 0,
            tube: Tube(colors: [colors[0], colors[1], colors[2]], capacity: 4),
            isSelected: false,
          )..size = Vector2(width, width * 4);
          change(tube);
          for (int i = 0; i < 40; i++) {
            tube.update(1 / 60);
          }

          final expected = await pixels(tube);
          tube.layerScale = scale;
          final actual = await pixels(tube);

          int worst = 0;
          int differing = 0;
          for (int i = 0; i < expected.length; i++) {
            final d = (expected[i] - actual[i]).abs();
            worst = math.max(worst, d);
            if (d > 6) differing++;
          }
          // Two layers are blended after rounding, which may cost a few steps.
          expect(differing / expected.length, lessThan(0.001), reason: 'worst step $worst');
        });
      });
    });
  }

  testWidgets('a changed tube is drawn anew', (tester) async {
    await tester.runAsync(() async {
      final tube = TubeComponent(
        index: 0,
        tube: Tube(colors: [colors[0]], capacity: 4),
        isSelected: false,
      )
        ..size = Vector2(40, 160)
        ..layerScale = scale;
      final before = await pixels(tube);
      tube.tube = Tube(colors: [colors[0], colors[1]], capacity: 4);
      expect(await pixels(tube), isNot(before));
    });
  });
}
