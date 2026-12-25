import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The game's name drawn as letters filled with colored water.
///
/// Fredoka has no Korean letters, so the four of "워터 소트" are drawn here as
/// round strokes. Any other name uses Fredoka with the same look.
class WaterLogo extends StatelessWidget {
  const WaterLogo({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final painter = _WaterLogoPainter(text.toUpperCase());
    return Semantics(
      label: text,
      header: true,
      // Narrow screens shrink the logo instead of cutting it.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: RepaintBoundary(
          child: CustomPaint(size: painter.logoSize, painter: painter),
        ),
      ),
    );
  }
}

/// One letter, drawn from its own top left corner.
abstract class _Letter {
  double get width;

  /// Draws the letter's shape, [grow] wider on every side.
  void draw(Canvas canvas, Paint paint, {double grow = 0});
}

/// A Korean letter made of round strokes on a 100 x 100 square.
class _StrokeLetter extends _Letter {
  _StrokeLetter(this.path, this.size);

  static const double _thickness = 15;

  final Path path;
  final double size;

  @override
  double get width => size;

  @override
  void draw(Canvas canvas, Paint paint, {double grow = 0}) {
    final scale = size / 100;
    canvas.save();
    canvas.scale(scale);
    canvas.drawPath(
      path,
      Paint()
        ..color = paint.color
        ..blendMode = paint.blendMode
        ..style = PaintingStyle.stroke
        ..strokeWidth = _thickness + 2 * grow / scale
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  static Path _lines(List<List<double>> lines) {
    final path = Path();
    for (final line in lines) {
      path.moveTo(line[0], line[1]);
      for (var i = 2; i < line.length; i += 2) {
        path.lineTo(line[i], line[i + 1]);
      }
    }
    return path;
  }

  static final Map<String, Path> paths = {
    '워': _lines([
      [8, 58, 60, 58],
      [34, 58, 34, 89],
      [64, 80, 87, 80],
      [87, 11, 87, 91],
    ])..addOval(Rect.fromCircle(center: const Offset(34, 24), radius: 16)),
    '터': _lines([
      [47, 16, 11, 16, 11, 83, 49, 83],
      [11, 49, 41, 49],
      [70, 49, 89, 49],
      [89, 11, 89, 91],
    ]),
    '소': _lines([
      [50, 60, 50, 86],
      [10, 86, 90, 86],
    ])
      ..moveTo(50, 13)
      ..quadraticBezierTo(46, 36, 19, 50)
      ..moveTo(50, 13)
      ..quadraticBezierTo(54, 36, 81, 50),
    '트': _lines([
      [79, 11, 21, 11, 21, 59, 79, 59],
      [21, 35, 74, 35],
      [10, 87, 90, 87],
    ]),
  };
}

class _FontLetter extends _Letter {
  _FontLetter(this.char, this.fontSize) {
    final painter = _painter(Paint());
    width = painter.width;
    painter.dispose();
  }

  final String char;
  final double fontSize;

  @override
  late final double width;

  TextPainter _painter(Paint paint) => TextPainter(
        text: TextSpan(
          text: char,
          style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: fontSize,
            height: 1,
            fontWeight: FontWeight.w700,
            foreground: paint,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  @override
  void draw(Canvas canvas, Paint paint, {double grow = 0}) {
    void drawWith(Paint paint) {
      final painter = _painter(paint);
      painter.paint(canvas, Offset.zero);
      painter.dispose();
    }

    if (grow > 0) {
      drawWith(
        Paint()
            ..color = paint.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 * grow
          ..strokeJoin = StrokeJoin.round,
      );
    }
    drawWith(paint);
  }
}

/// Where a letter stands in the logo, how it leans, and its water's color.
class _PlacedLetter {
  const _PlacedLetter(this.letter, this.offset, this.height, this.tilt, this.color);

  final _Letter letter;
  final Offset offset;
  final double height;
  final double tilt;
  final Color color;
}

class _WaterLogoPainter extends CustomPainter {
  _WaterLogoPainter(this.text) {
    _layOut();
  }

  final String text;
  late final Size logoSize;
  final List<_PlacedLetter> _letters = [];

  static const _colors = [
    Color(0xFF4BA3E3),
    Color(0xFFFF7D5C),
    Color(0xFF62B95B),
    Color(0xFFFFB031),
  ];
  static const _outline = Color(0xFF6B4423);
  static const double _outlineWidth = 4;
  static const double _depth = 5;
  static const double _pad = 8;

  void _layOut() {
    final isKorean = text.characters
        .every((c) => c == ' ' || _StrokeLetter.paths.containsKey(c));
    // Four Korean letters fit one line; longer names take a line per word.
    final lines = isKorean ? [text.replaceAll(' ', '')] : text.split(' ');
    final height = isKorean ? 78.0 : 64.0;
    final gap = isKorean ? 10.0 : 3.0;
    final lineStep = height;

    final rows = [
      for (final line in lines)
        [
          for (final c in line.characters)
            isKorean
                ? _StrokeLetter(_StrokeLetter.paths[c]!, height)
                : _FontLetter(c, height),
        ],
    ];
    double rowWidth(List<_Letter> row) =>
        row.fold(0.0, (sum, l) => sum + l.width) + gap * (row.length - 1);
    final width = rows.map(rowWidth).reduce(math.max);

    var index = 0;
    for (var r = 0; r < rows.length; r++) {
      var x = _pad + (width - rowWidth(rows[r])) / 2;
      for (final letter in rows[r]) {
        final odd = index.isOdd;
        _letters.add(_PlacedLetter(
          letter,
          Offset(x, _pad + r * lineStep + (odd ? 3 : 0)),
          height,
          odd ? 0.035 : -0.035,
          _colors[index % _colors.length],
        ));
        x += letter.width + gap;
        index++;
      }
    }
    logoSize = Size(
      width + 2 * _pad,
      height + lineStep * (rows.length - 1) + 2 * _pad + _depth,
    );
  }

  void _at(Canvas canvas, _PlacedLetter p, VoidCallback draw) {
    final center = Offset(p.letter.width / 2, p.height / 2);
    canvas.save();
    canvas.translate(p.offset.dx + center.dx, p.offset.dy + center.dy);
    canvas.rotate(p.tilt);
    canvas.translate(-center.dx, -center.dy);
    draw();
    canvas.restore();
  }

  /// The water: pale above a wavy surface, full color below it.
  void _drawWater(Canvas canvas, _PlacedLetter p) {
    final w = p.letter.width, h = p.height;
    final bounds = Rect.fromLTWH(-10, -10, w + 20, h + 20);
    canvas.saveLayer(bounds, Paint());
    p.letter.draw(canvas, Paint()..color = Color.lerp(p.color, Colors.white, 0.62)!);

    final surface = h * 0.36;
    final water = Path()..moveTo(-10, surface);
    for (var x = -10.0; x <= w + 10; x += 2) {
      water.lineTo(x, surface + math.sin(x / w * math.pi * 2) * h * 0.035);
    }
    water
      ..lineTo(w + 10, h + 10)
      ..lineTo(-10, h + 10)
      ..close();
    canvas.drawPath(
      water,
      Paint()
        ..blendMode = BlendMode.srcATop
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.color, Color.lerp(p.color, Colors.black, 0.12)!],
        ).createShader(Rect.fromLTRB(0, surface, w, h)),
    );

    // Light along the top left edge: the letter without a copy of itself
    // moved down and right.
    canvas.saveLayer(bounds, Paint()..blendMode = BlendMode.srcATop);
    p.letter.draw(canvas, Paint()..color = const Color(0x99FFFFFF));
    canvas.translate(1.6, 2.2);
    p.letter.draw(canvas, Paint()..blendMode = BlendMode.dstOut);
    canvas.restore();
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _letters) {
      canvas.save();
      canvas.translate(0, _depth);
      _at(canvas, p, () {
        p.letter.draw(canvas, Paint()..color = const Color(0xFF4E3018),
            grow: _outlineWidth);
      });
      canvas.restore();
    }
    for (final p in _letters) {
      _at(canvas, p, () {
        p.letter.draw(canvas, Paint()..color = _outline, grow: _outlineWidth);
      });
    }
    for (final p in _letters) {
      _at(canvas, p, () => _drawWater(canvas, p));
    }
  }

  @override
  bool shouldRepaint(_WaterLogoPainter oldDelegate) => oldDelegate.text != text;
}
