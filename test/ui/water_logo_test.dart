import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/ui/features/home/views/water_logo.dart';

void main() {
  // The real letters: the test font draws every letter as a full square.
  setUpAll(() async {
    final font = File('assets/fonts/Fredoka-700.ttf').readAsBytesSync();
    await (FontLoader('Fredoka')
          ..addFont(Future.value(ByteData.sublistView(font))))
        .load();
  });

  Future<Rect> pumpLogo(WidgetTester tester, String text, double width) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: SizedBox(width: width, child: WaterLogo(text: text)),
        ),
      ),
    );
    return tester.getRect(
      find.descendant(
        of: find.byType(WaterLogo),
        matching: find.byType(CustomPaint),
      ),
    );
  }

  for (final text in ['워터 소트', 'Water Sort']) {
    testWidgets('$text is read as one name', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpLogo(tester, text, 360);
      expect(find.bySemanticsLabel(text), findsOneWidget);
      handle.dispose();
    });

    testWidgets('$text shrinks to a narrow screen', (tester) async {
      final wide = await pumpLogo(tester, text, 360);
      final narrow = await pumpLogo(tester, text, 160);
      expect(wide.width, lessThanOrEqualTo(360));
      expect(narrow.width, lessThanOrEqualTo(160));
      expect(narrow.height, lessThan(wide.height));
    });

    testWidgets('$text is not cut at its edges', (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: RepaintBoundary(key: key, child: WaterLogo(text: text)),
          ),
        ),
      );
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage();
        final data = (await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        ))!;
        int alpha(int x, int y) => data.getUint8((y * image.width + x) * 4 + 3);
        var painted = 0;
        for (var x = 0; x < image.width; x++) {
          expect(alpha(x, 0), 0, reason: 'top edge at $x');
          expect(alpha(x, image.height - 1), 0, reason: 'bottom edge at $x');
          for (var y = 0; y < image.height; y++) {
            painted += alpha(x, y) > 0 ? 1 : 0;
          }
        }
        for (var y = 0; y < image.height; y++) {
          expect(alpha(0, y), 0, reason: 'left edge at $y');
          expect(alpha(image.width - 1, y), 0, reason: 'right edge at $y');
        }
        expect(painted, greaterThan(0));
        image.dispose();
      });
    });
  }
}
