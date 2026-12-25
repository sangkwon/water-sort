import 'dart:ui' as ui;

/// Pictures of things that look the same frame after frame, kept as images so
/// they are painted once instead of on every frame (#151).
class SpriteCache {
  /// With [enabled] off everything is painted anew each time, which is how
  /// tests get the picture the images have to match.
  SpriteCache({this.enabled = true});

  final bool enabled;

  /// Frames an image may go unused before it is dropped.
  static const int _maxIdleFrames = 180;

  final Map<Object, _Sprite> _sprites = {};
  final ui.Paint _paint = ui.Paint()..filterQuality = ui.FilterQuality.low;
  double _scale = 1.0;
  int _frame = 0;

  int get length => _sprites.length;

  /// Call at the start of each frame with the image pixels per logical pixel.
  void beginFrame(double scale) {
    if (scale != _scale) {
      clear();
      _scale = scale;
    }
    _frame++;
    if (_frame % 60 == 0) {
      _sprites.removeWhere((_, sprite) {
        if (_frame - sprite.lastUsed <= _maxIdleFrames) return false;
        sprite.image.dispose();
        return true;
      });
    }
  }

  /// Draws what [paint] paints inside [bounds]. [key] must name everything the
  /// look depends on: [paint] is only called when no image has that key.
  void draw(
    ui.Canvas canvas,
    Object key,
    ui.Rect bounds,
    void Function(ui.Canvas canvas) paint, {
    double opacity = 1.0,
  }) {
    if (!enabled) {
      if (opacity < 1.0) {
        canvas.saveLayer(bounds, ui.Paint()..color = ui.Color.fromRGBO(0, 0, 0, opacity));
      }
      paint(canvas);
      if (opacity < 1.0) canvas.restore();
      return;
    }
    final sprite = _sprites[key] ??= _record(bounds, paint);
    sprite.lastUsed = _frame;
    _paint.color = ui.Color.fromRGBO(0, 0, 0, opacity);
    canvas.drawImageRect(sprite.image, sprite.source, sprite.target, _paint);
  }

  _Sprite _record(ui.Rect bounds, void Function(ui.Canvas canvas) paint) {
    final int width = (bounds.width * _scale).ceil();
    final int height = (bounds.height * _scale).ceil();
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder)
      ..scale(_scale)
      ..translate(-bounds.left, -bounds.top);
    paint(canvas);
    final picture = recorder.endRecording();
    final image = picture.toImageSync(width, height);
    picture.dispose();
    return _Sprite(
      image,
      ui.Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      ui.Rect.fromLTWH(bounds.left, bounds.top, width / _scale, height / _scale),
    );
  }

  void clear() {
    for (final sprite in _sprites.values) {
      sprite.image.dispose();
    }
    _sprites.clear();
  }
}

class _Sprite {
  _Sprite(this.image, this.source, this.target);

  final ui.Image image;
  final ui.Rect source;
  final ui.Rect target;
  int lastUsed = 0;
}
