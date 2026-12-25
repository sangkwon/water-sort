import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flame/components.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
import 'package:watersort/ui/features/game/views/sprite_cache.dart';
import 'package:watersort/ui/features/game/views/water_sort_game.dart';

const double _scale = 3.0;
const double _margin = 40.0;

/// What does not move in a tube is drawn from images (#151). The tube must look
/// as it does when everything is painted anew.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final colors = AppColors.waterColors;

  Future<Uint8List> pixels(TubeComponent tube) async {
    tube.sprites.beginFrame(_scale);
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder)
      ..scale(_scale)
      ..translate(_margin, _margin);
    tube.render(canvas);
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      ((tube.size.x + _margin * 2) * _scale).ceil(),
      ((tube.size.y + _margin * 2) * _scale).ceil(),
    );
    final data = await image.toByteData();
    picture.dispose();
    image.dispose();
    return data!.buffer.asUint8List();
  }

  TubeComponent newTube(double width, {required bool images}) => TubeComponent(
        index: 0,
        tube: Tube(colors: [colors[0], colors[1], colors[2]], capacity: 4),
        isSelected: false,
        sprites: SpriteCache(enabled: images),
        bubbleSeed: 7,
      )..size = Vector2(width, width * 4);

  void run(TubeComponent tube, int frames) {
    for (int i = 0; i < frames; i++) {
      tube.update(1 / 60);
    }
  }

  void pour(TubeComponent tube, double width, {required bool out}) {
    final other = newTube(width, images: false);
    ActivePourAnimation(
      fromComponent: out ? tube : other,
      toComponent: out ? other : tube,
      color: colors[2],
      pourCount: 1,
    ).update(0.3);
  }

  final Map<String, void Function(TubeComponent, double)> looks = {
    'filled': (t, _) => run(t, 40),
    'full': (t, _) => t.tube = Tube(colors: colors.sublist(0, 4), capacity: 4),
    'empty': (t, _) => t.tube = const Tube(colors: [], capacity: 4),
    'corked': (t, _) {
      t
        ..tube = Tube(colors: List.filled(4, colors[2]), capacity: 4)
        ..isCompleted = true;
      run(t, 40);
    },
    'cork dropping': (t, _) {
      t
        ..tube = Tube(colors: List.filled(4, colors[2]), capacity: 4)
        ..isCompleted = true;
      run(t, 8);
    },
    'pour target': (t, _) => t.isPourTarget = true,
    'one colour only': (t, _) => t.onlyColor = colors[1],
    'frozen': (t, _) => t.setFrozen(true, animate: false),
    'melting': (t, _) {
      t.setFrozen(true, animate: false);
      t.setFrozen(false, animate: true);
      run(t, 15);
    },
    'covered': (t, _) => t.setCover(colors[3], animate: false),
    'cloth lifting': (t, _) {
      t.setCover(colors[3], animate: false);
      t.setCover(null, animate: true);
      run(t, 20);
    },
    'hidden water': (t, _) => t.setHiddenCount(2, animate: false),
    'lifted, water tilted': (t, _) {
      t.isSelected = true;
      run(t, 8);
      expect(t.sloshDisplacement.abs(), greaterThan(1.0));
    },
    'lifted, water calm': (t, _) {
      t.isSelected = true;
      run(t, 400);
    },
    'pouring out': (t, width) => pour(t, width, out: true),
    'pouring in': (t, width) => pour(t, width, out: false),
    'pouring in, water tilted': (t, width) {
      t.sloshVelocity = 40;
      run(t, 6);
      pour(t, width, out: false);
    },
  };

  for (final width in [38.0, 80.0]) {
    looks.forEach((name, change) {
      testWidgets('$name, $width wide: images look like the tube itself', (tester) async {
        await tester.runAsync(() async {
          final painted = newTube(width, images: false);
          final fromImages = newTube(width, images: true);
          change(painted, width);
          change(fromImages, width);
          expect(fromImages.position, painted.position);

          final expected = await pixels(painted);
          final actual = await pixels(fromImages);
          expect(fromImages.sprites.length, greaterThan(0));
          expect(painted.sprites.length, 0);

          int worst = 0;
          int differing = 0;
          for (int i = 0; i < expected.length; i++) {
            final d = (expected[i] - actual[i]).abs();
            worst = math.max(worst, d);
            if (d > 6) differing++;
          }
          // Images are blended after rounding, which may cost a few steps.
          expect(
            differing / expected.length,
            lessThan(0.001),
            reason: '$differing values differ, worst step $worst',
          );
          fromImages.sprites.clear();
        });
      });
    });
  }

  testWidgets('a changed tube is drawn anew', (tester) async {
    await tester.runAsync(() async {
      final tube = newTube(40, images: true);
      final before = await pixels(tube);
      tube.tube = Tube(colors: colors.sublist(0, 4), capacity: 4);
      expect(await pixels(tube), isNot(before));
    });
  });

  testWidgets('images no longer drawn are dropped', (tester) async {
    await tester.runAsync(() async {
      final tube = newTube(40, images: true);
      await pixels(tube);
      expect(tube.sprites.length, greaterThan(0));
      for (int i = 0; i < 300; i++) {
        tube.sprites.beginFrame(_scale);
      }
      expect(tube.sprites.length, 0);
    });
  });
}
