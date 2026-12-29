import 'package:material_ui/material_ui.dart';

/// An empty bottle, like those on the board.
class BottlePainter extends CustomPainter {
  BottlePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = w / 2;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    // Open top, straight sides, round bottom.
    final body = Path()
      ..moveTo(0, 2)
      ..lineTo(0, h - r)
      ..arcToPoint(Offset(w, h - r), radius: Radius.circular(r), clockwise: false)
      ..lineTo(w, 2);
    canvas.drawPath(body, paint);
    // Rim.
    canvas.drawLine(const Offset(-1.5, 1.5), Offset(w + 1.5, 1.5), paint);
  }

  @override
  bool shouldRepaint(BottlePainter old) => old.color != color;
}
