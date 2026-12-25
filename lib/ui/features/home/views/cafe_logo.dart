import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';

/// The app's name as letters filled with water, each with its own colour and
/// level (#158). Korean is one line, other languages one line for each word.
///
/// It is a picture: it does not follow the font size of the device, and it
/// shrinks when there is too little width.
class CafeLogo extends StatelessWidget {
  const CafeLogo({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final painter = CafeLogoPainter(name);
    return Semantics(
      label: name,
      header: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: CustomPaint(size: painter.size, painter: painter),
      ),
    );
  }
}

/// A letter with the place and tilt it is drawn at.
class _Letter {
  _Letter(this.text, {required this.center, required this.tilt, required this.fontSize});

  final TextPainter Function(Paint paint) text;

  /// Middle of the letter on its baseline.
  final Offset center;
  final double tilt;
  final double fontSize;
}

class CafeLogoPainter extends CustomPainter {
  CafeLogoPainter(this.name) {
    // The Korean font holds only the letters of the Korean name.
    _koreanName.hasMatch(name) ? _layOutKorean() : _layOutWords();
  }

  final String name;
  late final Size size;
  final List<_Letter> _letters = [];

  static final _koreanName = RegExp(r'^[워터소트 ]+$');

  static const _outline = Color(0xFF7A5230);
  static const _glass = Color(0xFFFFFDF6);
  static const _water = [
    [Color(0xFF6FB7F2), Color(0xFF3F8FE0)],
    [Color(0xFFFFB45C), Color(0xFFF28A1E)],
    [Color(0xFFF9A3BE), Color(0xFFEC6A95)],
    [Color(0xFF93D573), Color(0xFF5DB03A)],
    [Color(0xFFC3A2EA), Color(0xFF9068CF)],
  ];

  /// How high the water stands, in font sizes above the baseline.
  static const _levels = [0.56, 0.44, 0.52, 0.40, 0.50];

  /// Room for the outline and the tilt around the letters.
  static const _margin = 12.0;

  static TextPainter _paintLetter(String letter, String family, double fontSize, Paint paint) =>
      TextPainter(
        text: TextSpan(
          text: letter,
          style: TextStyle(
            fontFamily: family,
            fontSize: fontSize,
            fontWeight: family == AppColors.font ? FontWeight.w700 : FontWeight.w400,
            foreground: paint,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

  void _layOutKorean() {
    const fontSize = 86.0;
    const drops = [0.0, -4.0, 3.0, -2.0];
    const tilts = [-5.0, 3.0, -3.0, 4.0];
    var x = _margin;
    var i = 0;
    for (final letter in name.characters) {
      if (letter == ' ') {
        x += fontSize * 0.24;
        continue;
      }
      const width = fontSize * 0.98;
      _letters.add(_Letter(
        (paint) => _paintLetter(letter, 'JuaLogo', fontSize, paint),
        center: Offset(x + width / 2, _margin + fontSize * 0.86 + drops[i % 4]),
        tilt: tilts[i % 4],
        fontSize: fontSize,
      ));
      x += width;
      i++;
    }
    size = Size(x + _margin, fontSize + _margin * 2 + 8);
  }

  void _layOutWords() {
    const fontSize = 66.0;
    const lineHeight = fontSize * 0.95;
    final lines = [
      for (final word in name.toUpperCase().split(' '))
        [
          for (final letter in word.characters)
            (letter, _paintLetter(letter, AppColors.font, fontSize, Paint()).width),
        ],
    ];
    double widthOf(List<(String, double)> line) => line.fold(0, (sum, letter) => sum + letter.$2);
    final width = lines.map(widthOf).reduce(math.max);
    var i = 0;
    for (final (row, line) in lines.indexed) {
      var x = _margin + (width - widthOf(line)) / 2;
      for (final (letter, letterWidth) in line) {
        _letters.add(_Letter(
          (paint) => _paintLetter(letter, AppColors.font, fontSize, paint),
          center: Offset(
            x + letterWidth / 2,
            _margin + fontSize * 0.76 + row * lineHeight + (i.isEven ? 2 : -2),
          ),
          tilt: i.isEven ? -3 : 3,
          fontSize: fontSize,
        ));
        x += letterWidth;
        i++;
      }
    }
    size = Size(width + _margin * 2, lines.length * lineHeight + _margin * 2 + 4);
  }

  /// The point a letter is tilted around, and the origin while it is drawn.
  static Offset _middleOf(_Letter letter) => letter.center - Offset(0, letter.fontSize * 0.35);

  void _drawLetter(Canvas canvas, _Letter letter, Paint paint) {
    final text = letter.text(paint);
    final middle = _middleOf(letter);
    canvas
      ..save()
      ..translate(middle.dx, middle.dy)
      ..rotate(letter.tilt * math.pi / 180);
    text.paint(
      canvas,
      Offset(
        -text.width / 2,
        letter.fontSize * 0.35 - text.computeDistanceToActualBaseline(TextBaseline.alphabetic),
      ),
    );
    canvas.restore();
    text.dispose();
  }

  void _drawOutline(Canvas canvas, Color color, double width, double drop) {
    canvas
      ..save()
      ..translate(0, drop);
    for (final letter in _letters) {
      _drawLetter(
        canvas,
        letter,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeJoin = StrokeJoin.round
          ..color = color,
      );
      _drawLetter(canvas, letter, Paint()..color = color);
    }
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = (Offset.zero & size).inflate(_margin);
    // In a layer, so that the shadow is not darker where letters overlap.
    canvas.saveLayer(bounds, Paint()..color = const Color(0x24000000));
    _drawOutline(canvas, AppColors.headingWhite, 15, 8);
    canvas.restore();
    _drawOutline(canvas, _outline, 12, 3);
    _drawOutline(canvas, _outline, 12, 0);

    for (final (i, letter) in _letters.indexed) {
      final reach = letter.fontSize * 0.6;
      final left = letter.center.dx - reach;
      final level = letter.center.dy - letter.fontSize * _levels[i % _levels.length];
      final bottom = letter.center.dy + letter.fontSize * 0.4;
      // The part of the picture under the water surface, moved down by [drop].
      Path below(double drop) => Path()
        ..moveTo(left, level + drop)
        ..relativeQuadraticBezierTo(reach / 2, -letter.fontSize * 0.09, reach, 0)
        ..relativeQuadraticBezierTo(reach / 2, letter.fontSize * 0.09, reach, 0)
        ..lineTo(left + reach * 2, bottom)
        ..lineTo(left, bottom)
        ..close();

      // The water is the letter drawn again and clipped. Blending it onto the
      // letter with srcATop shows no water on Android phones that draw with
      // Impeller on OpenGL ES.
      final middle = _middleOf(letter);
      canvas
        ..save()
        // Only above the water, or it shows as a pale edge around the water.
        ..clipPath(Path.combine(PathOperation.difference, Path()..addRect(bounds), below(1.5)));
      _drawLetter(canvas, letter, Paint()..color = _glass);
      canvas
        ..restore()
        ..save()
        ..clipPath(below(0));
      _drawLetter(
        canvas,
        letter,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _water[i % _water.length],
          ).createShader(
            Rect.fromLTRB(left, level, left + reach * 2, letter.center.dy).shift(-middle),
          ),
      );
      canvas
        ..restore()
        ..save()
        ..clipPath(Path.combine(PathOperation.difference, below(-1.5), below(1.5)));
      _drawLetter(canvas, letter, Paint()..color = const Color(0x8CFFFFFF));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(CafeLogoPainter oldDelegate) => oldDelegate.name != name;
}
