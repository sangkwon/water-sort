import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/ui/features/home/views/cafe_logo.dart';

import 'layout_overflow_test.dart' show loadRealFonts;

/// Whether something was drawn on the outermost pixels: the picture is cut off.
Future<bool> _touchesEdge(CafeLogoPainter painter) async {
  final width = painter.size.width.ceil();
  final height = painter.size.height.ceil();
  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder), painter.size);
  final image = await recorder.endRecording().toImage(width, height);
  final pixels = (await image.toByteData())!;
  bool drawn(int x, int y) => pixels.getUint8((y * width + x) * 4 + 3) != 0;
  return Iterable.generate(width).any((x) => drawn(x, 0) || drawn(x, height - 1)) ||
      Iterable.generate(height).any((y) => drawn(0, y) || drawn(width - 1, y));
}

void main() {
  setUpAll(() async {
    await loadRealFonts();
    final font = File('assets/fonts/Jua-Logo.ttf').readAsBytesSync();
    await (FontLoader('JuaLogo')..addFont(Future.value(ByteData.sublistView(font)))).load();
  });

  for (final name in ['워터 소트', 'Water Sort']) {
    testWidgets('$name is drawn whole', (tester) async {
      final cut = await tester.runAsync(() => _touchesEdge(CafeLogoPainter(name)));
      expect(cut, isFalse);
    });

    testWidgets('$name shrinks to the width there is and is read aloud', (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(MaterialApp(
        home: Center(child: SizedBox(width: 240, child: CafeLogo(name: name))),
      ));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(CafeLogo)).width, 240);
      expect(find.bySemanticsLabel(name), findsOneWidget);
      semantics.dispose();
    });
  }
}
