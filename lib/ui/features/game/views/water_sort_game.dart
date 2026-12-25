import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/events.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/ui/core/wide_screen.dart';
import 'package:watersort/ui/features/game/views/sprite_cache.dart';
import 'package:watersort/domain/models/extra_tube_charges.dart';
import 'package:watersort/domain/models/long_tube.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/ui/features/game/view_models/game_view_model.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
import 'package:watersort/ui/features/game/views/tube_layout.dart';

class WaterSortGame extends FlameGame with TapCallbacks, ScaleCallbacks {
  WaterSortGame({
    required GameViewModelState initialState,
    required this.onTubeTap,
  })  : _state = initialState,
        _lastSeenPour = initialState.lastPour;

  GameViewModelState _state;
  final SpriteCache _sprites = SpriteCache();
  final Function(int) onTubeTap;

  static final Path _unitStarPath = _buildUnitStarPath();
  static final Paint _ripplePaint = Paint()..style = PaintingStyle.stroke;
  static final Paint _rippleGlowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);
  static final Paint _particlePaint = Paint()..style = PaintingStyle.fill;

  static Path _buildUnitStarPath() {
    final path = Path();
    const double rOuter = 1.0;
    const double rInner = 0.4;
    for (int step = 0; step < 5; step++) {
      final double outerAngle = -math.pi / 2 + step * (math.pi * 2 / 5);
      final double innerAngle = -math.pi / 2 + (step + 0.5) * (math.pi * 2 / 5);
      if (step == 0) {
        path.moveTo(math.cos(outerAngle) * rOuter, math.sin(outerAngle) * rOuter);
      } else {
        path.lineTo(math.cos(outerAngle) * rOuter, math.sin(outerAngle) * rOuter);
      }
      path.lineTo(math.cos(innerAngle) * rInner, math.sin(innerAngle) * rInner);
    }
    path.close();
    return path;
  }

  double _zoom = 1.0;
  final Vector2 _pan = Vector2.zero();
  double _startZoom = 1.0;

  double get zoom => _zoom;
  Vector2 get pan => _pan;

  final List<TubeComponent> _tubes = [];
  List<TubeComponent> get tubes => _tubes;
  final List<ActivePourAnimation> _activePours = [];
  PourEvent? _lastSeenPour;

  /// True while any pour animation is still playing.
  bool get hasActivePours => _activePours.isNotEmpty;

  void _clearActivePours() {
    for (final pour in _activePours) {
      pour.detach();
    }
    _activePours.clear();
  }

  final List<GameParticle> _particles = [];
  final List<TapRipple> _ripples = [];
  AudioPool? _pourPool;
  AudioPool? _tubeCompletePool;
  AudioPool? _errorPool;
  bool _isRemoved = false;
  BlockedTapEvent? _lastSeenBlockedTap;

  void updateState(GameViewModelState newState) {
    final bool levelChanged = _state.level?.levelNumber != newState.level?.levelNumber ||
        _state.randomSeed != newState.randomSeed ||
        _tubes.length != (newState.level?.tubes.length ?? 0);
    final bool needRelayout = levelChanged;
    final bool isUndo = newState.moveHistory.length < _state.moveHistory.length;

    final PourEvent? newPour = identical(newState.lastPour, _lastSeenPour) ? null : newState.lastPour;
    _lastSeenPour = newState.lastPour;
    final BlockedTapEvent? newBlockedTap =
        identical(newState.lastBlockedTap, _lastSeenBlockedTap) ? null : newState.lastBlockedTap;
    _lastSeenBlockedTap = newState.lastBlockedTap;

    _state = newState;
    if (levelChanged || isUndo) {
      _clearActivePours();
    }
    if (needRelayout) {
      _layoutTubes();
    }
    if (newPour != null && !levelChanged && !isUndo && !_state.isInstantPouringEnabled) {
      _startPourAnimation(newPour);
    }
    _syncTubes(isUndo: isUndo, levelChanged: levelChanged);
    if (newBlockedTap != null && !levelChanged) {
      _rejectTap(newBlockedTap.tubeIndex);
    }
    if (levelChanged) {
      _zoom = 1.0;
      _pan.setZero();
      for (final t in _tubes) {
        t.sloshDisplacement = 0.0;
        t.sloshVelocity = 0.0;
      }
    }

    if (_state.isInstantPouringEnabled && _activePours.isNotEmpty) {
      _clearActivePours();
    }
  }

  void _syncTubes({bool isUndo = false, bool levelChanged = false}) {
    final level = _state.level;
    if (level == null) return;

    final pourTargets = _state.pourTargetIndices;
    for (int i = 0; i < _tubes.length; i++) {
      if (i < level.tubes.length) {
        final newTube = level.tubes[i];
        final oldTube = _tubes[i].tube;
        final wasCompleted = _tubes[i].isCompleted;
        _tubes[i].isCompleted = level.isCompleted(i);

        // A tube still receiving liquid celebrates when its last pour lands
        // (see update()), not when the move is committed.
        if (!levelChanged && !isUndo && _tubes[i].isCompleted && !wasCompleted &&
            _tubes[i].incomingPours.isEmpty) {
          _celebrateTube(_tubes[i]);
        }

        if (isUndo && newTube != oldTube && !_state.isInstantPouringEnabled) {
          _tubes[i].sloshVelocity += 14.0;
        }

        _tubes[i].tube = newTube;
        _tubes[i].setHiddenCount(_state.hiddenCountOf(i), animate: !levelChanged && !isUndo);
        final pour = _state.lastPour;
        _tubes[i].setFrozen(
          level.isFrozen(i),
          animate: !levelChanged && !isUndo,
          meltAfter: pour != null && pour.toIndex < _tubes.length ? _tubes[pour.toIndex] : null,
        );
        _tubes[i].setCover(
          level.isCovered(i) ? level.covers[i] : null,
          animate: !levelChanged && !isUndo,
          liftAfter: pour != null && pour.toIndex < _tubes.length ? _tubes[pour.toIndex] : null,
        );
        _tubes[i].onlyColor = level.onlyColors[i];
        _tubes[i].isSelected = _state.selectedTubeIndex == i;
        _tubes[i].isSuperHardModeEnabled = _state.isSuperHardModeEnabled;
        _tubes[i].isInstantPouringEnabled = _state.isInstantPouringEnabled;
        _tubes[i].isPourTarget = pourTargets.contains(i);
      }
    }
  }

  void _startPourAnimation(PourEvent pour) {
    if (pour.fromIndex >= _tubes.length || pour.toIndex >= _tubes.length) return;
    if (pour.count <= 0) return;

    _activePours.add(
      ActivePourAnimation(
        fromComponent: _tubes[pour.fromIndex],
        toComponent: _tubes[pour.toIndex],
        color: pour.color,
        pourCount: pour.count,
        duration: _state.isSoundEffectsEnabled ? 0.65 : 0.2,
      ),
    );
    if (_state.isSoundEffectsEnabled) {
      _pourPool?.start().then((_) {}, onError: (_) {});
    }
  }

  /// Error feedback for a refused tap: a short beep and a sideways shake.
  void _rejectTap(int index) {
    if (index < 0 || index >= _tubes.length) return;
    _tubes[index].shake();
    if (_state.isSoundEffectsEnabled) {
      _errorPool?.start(volume: 0.7).then((_) {}, onError: (_) {});
    }
  }

  void _celebrateTube(TubeComponent comp) {
    if (_state.isInstantPouringEnabled) return;
    if (!comp.isCompleted) return;
    _spawnVictoryBurst(comp, comp.tube.topColor ?? const Color(0xFF00FFCC));
    if (_state.isSoundEffectsEnabled) {
      _tubeCompletePool?.start().then((_) {}, onError: (_) {});
    }
  }

  static const List<Color> _holidayBurstColors = [
    Color(0xFFFFD166),
    Color(0xFFE53935),
    Color(0xFF43A047),
    Color(0xFFFFFFFF),
  ];

  void _spawnVictoryBurst(TubeComponent tubeComp, Color color) {
    final random = math.Random();
    final center = tubeComp.position + tubeComp.size / 2;

    for (int i = 0; i < 35; i++) {
      final double speed = 80.0 + random.nextDouble() * 220.0;
      final double angle = -math.pi / 2 + (random.nextDouble() - 0.5) * math.pi * 1.5;
      final double maxLife = 0.6 + random.nextDouble() * 0.6;
      final particleColor = _state.isHolidayModeEnabled && i.isEven
          ? _holidayBurstColors[i % _holidayBurstColors.length]
          : color;

      _particles.add(
        GameParticle(
          position: center.clone(),
          velocity: Vector2(math.cos(angle) * speed, math.sin(angle) * speed),
          color: particleColor,
          size: 4.0 + random.nextDouble() * 4.0,
          life: 0.0,
          maxLife: maxLife,
          angle: random.nextDouble() * math.pi * 2,
          spinSpeed: (random.nextDouble() - 0.5) * 8.0,
          isStar: random.nextBool(),
        ),
      );
    }
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    // Not awaited: Flame shows the board only once onLoad is done, and on the
    // web the sounds have to be downloaded first (#153).
    unawaited(_loadSound('pouring.mp3', (pool) => _pourPool = pool));
    unawaited(_loadSound('tube_complete.mp3', (pool) => _tubeCompletePool = pool));
    unawaited(_loadSound('error_beep.mp3', (pool) => _errorPool = pool));
  }

  /// Makes the players of a sound. Tests put in their own.
  @visibleForTesting
  static Future<AudioPool> Function(String file) createPool = _createPool;

  static Future<AudioPool> _createPool(String file) => FlameAudio.createPool(file, maxPlayers: 2);

  /// Hands over the sound [file] once it is ready. Until then, and if it cannot
  /// be loaded, the game goes without it.
  Future<void> _loadSound(String file, void Function(AudioPool pool) onReady) async {
    try {
      final pool = await createPool(file);
      if (_isRemoved) {
        await pool.dispose();
      } else {
        onReady(pool);
      }
    } catch (_) {}
  }

  @override
  void onRemove() {
    _isRemoved = true;
    _pourPool?.dispose();
    _tubeCompletePool?.dispose();
    _errorPool?.dispose();
    _sprites.clear();
    super.onRemove();
  }

  @override
  Color backgroundColor() {
    if (_state.isHolidayModeEnabled) {
      return Colors.transparent;
    }
    return AppColors.bg;
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    _layoutTubes();
  }

  void _layoutTubes() {
    final level = _state.level;
    if (level == null) return;

    final double containerWidth = size.x;
    final double containerHeight = size.y;
    if (containerWidth <= 0 || containerHeight <= 0) return;

    final int tubeCount = level.tubes.length;
    if (tubeCount == 0) return;

    // The long tube takes a place in every row (#149).
    final int longIndex = level.tubes.indexWhere(LongTube.isLong);
    final bool hasLong = longIndex >= 0;
    final layout = computeTubeLayout(
      width: containerWidth,
      height: containerHeight,
      tubeCount: hasLong ? tubeCount - 1 + LongTube.rows : tubeCount,
      capacity: level.tubes.first.capacity,
      colorCount: level.colorCount,
      extraTubes: _state.extraTubesAdded,
      reservedSlots: ExtraTubeCharges.perLevelLimit,
      wide: WideScreen.isWide(containerWidth),
      rowCount: hasLong ? LongTube.rows : null,
    );
    final bestRowCounts = layout.rowCounts;
    final bestTubeWidth = layout.tubeWidth;
    final bestTubeHeight = layout.tubeHeight;
    final bestSpacingX = layout.spacingX;
    final bestSpacingY = layout.spacingY;
    final bestStartY = layout.startY;

    if (_tubes.length != tubeCount) {
      removeAll(_tubes);
      _tubes.clear();

      for (int i = 0; i < tubeCount; i++) {
        final comp = TubeComponent(
          index: i,
          tube: level.tubes[i],
          isSelected: _state.selectedTubeIndex == i,
          sprites: _sprites,
        )
          ..isSuperHardModeEnabled = _state.isSuperHardModeEnabled
          ..isInstantPouringEnabled = _state.isInstantPouringEnabled
          ..isPourTarget = _state.pourTargetIndices.contains(i)
          ..onlyColor = level.onlyColors[i]
          ..isCompleted = level.isCompleted(i)
          ..setHiddenCount(_state.hiddenCountOf(i), animate: false)
          ..setFrozen(level.isFrozen(i), animate: false)
          ..setCover(level.isCovered(i) ? level.covers[i] : null, animate: false);
        _tubes.add(comp);
        add(comp);
      }
    }

    // Rows are left-aligned in a centred grid, so a tube added to the last
    // row moves nothing else (#32).
    final double gridStartX = layout.startX(containerWidth);

    final double overhang = hasLong ? layout.longTubeOverhang : 0.0;
    int currentTube = 0;
    _shelfRects.clear();
    _ringRects.clear();
    for (int r = 0; r < bestRowCounts.length; r++) {
      final countInRow = bestRowCounts[r];
      // Shelves span the whole grid, under free slots too, and reach under a
      // tube added to the right of it.
      final double rowWidth = layout.rowWidth(math.max(layout.columns, countInRow));
      final double rowStartX = gridStartX;
      final double py = bestStartY + r * (bestTubeHeight + bestSpacingY);
      final double shelfPad = math.max(14.0, bestSpacingX);
      final double shelfTop = py + bestTubeHeight - 3.0;
      _shelfRects.add(Rect.fromLTRB(
        math.max(4.0, rowStartX - overhang - shelfPad),
        shelfTop,
        math.min(containerWidth - 4.0, rowStartX + rowWidth + shelfPad),
        shelfTop + (bestSpacingY - 4.0).clamp(5.0, 10.0),
      ));

      for (int c = hasLong ? 1 : 0; c < countInRow; c++) {
        if (currentTube == longIndex) currentTube++;
        if (currentTube >= tubeCount) break;
        final double px = rowStartX + c * (bestTubeWidth + bestSpacingX);
        _tubes[currentTube].size = Vector2(bestTubeWidth, bestTubeHeight);
        _tubes[currentTube].originalPosition = Vector2(px, py);
        _tubes[currentTube].position = _tubes[currentTube].originalPosition;
        _tubes[currentTube].angle = 0;
        _tubes[currentTube].rowPitch = 0;
        currentTube++;
      }
    }

    if (hasLong) {
      final rect = layout.longTube(containerWidth);
      _tubes[longIndex]
        ..size = Vector2(rect.width, rect.height)
        ..originalPosition = Vector2(rect.left, rect.top)
        ..position = Vector2(rect.left, rect.top)
        ..angle = 0
        ..rowPitch = layout.rowPitch;
      // Every shelf but the one it stands on holds it with a ring.
      for (final shelf in _shelfRects.take(_shelfRects.length - 1)) {
        _ringRects.add(Rect.fromLTWH(rect.left - 5, shelf.top, rect.width + 10, shelf.height + 3));
      }
    }
  }

  @override
  void onScaleStart(ScaleStartEvent event) {
    super.onScaleStart(event);
    _startZoom = _zoom;
  }

  @override
  void onScaleUpdate(ScaleUpdateEvent event) {
    super.onScaleUpdate(event);
    if (event.pointerCount >= 2) {
      _zoom = (_startZoom * event.scale).clamp(1.0, 2.5);
      _pan.add(event.focalPointDelta);
      final maxPanX = (size.x * (_zoom - 1.0)) / 2;
      final maxPanY = (size.y * (_zoom - 1.0)) / 2;
      _pan.x = _pan.x.clamp(-maxPanX, maxPanX);
      _pan.y = _pan.y.clamp(-maxPanY, maxPanY);
    }
  }

  @override
  void onScaleEnd(ScaleEndEvent event) {
    super.onScaleEnd(event);
    if (_zoom <= 1.0) {
      _pan.setZero();
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    Vector2 tapPos = event.localPosition;
    if (_zoom != 1.0 || _pan.x != 0 || _pan.y != 0) {
      final center = size / 2;
      tapPos = (tapPos - center - _pan) / _zoom + center;
    }

    TubeComponent? tappedTube;

    for (final tube in _tubes) {
      if (tube.containsPoint(tapPos)) {
        tappedTube = tube;
        break;
      }
    }

    if (tappedTube == null) {
      double minDistance = double.infinity;
      const double maxTouchMargin = 24.0;

      for (final tube in _tubes) {
        final Rect expandedBounds = tube.toRect().inflate(maxTouchMargin);
        if (expandedBounds.contains(tapPos.toOffset())) {
          // To the edge, not the centre: that of the long tube is far away.
          final Rect rect = tube.toRect();
          final double dist = Vector2(
            math.max(0.0, math.max(rect.left - tapPos.x, tapPos.x - rect.right)),
            math.max(0.0, math.max(rect.top - tapPos.y, tapPos.y - rect.bottom)),
          ).length;
          if (dist < minDistance) {
            minDistance = dist;
            tappedTube = tube;
          }
        }
      }
    }

    if (tappedTube != null) {
      final center = tappedTube.position + tappedTube.size / 2;
      if (!_state.isInstantPouringEnabled) {
        _ripples.add(
          TapRipple(
            position: center,
            radius: 5.0,
            maxRadius: tappedTube.size.x * 1.3,
            life: 0.0,
            maxLife: 0.3,
            color: const Color(0xFF00FFCC),
          ),
        );
      }
      onTubeTap(tappedTube.index);
    }
  }

  @override
  void update(double dt) {
    final double safeDt = dt.clamp(0.0, 0.033);
    super.update(safeDt);

    for (int i = 0; i < _activePours.length;) {
      final pour = _activePours[i];
      if (pour.update(safeDt)) {
        pour.detach();
        _activePours.removeAt(i);
        if (pour.toComponent.incomingPours.isEmpty) {
          _celebrateTube(pour.toComponent);
        }
      } else {
        i++;
      }
    }

    for (int i = _particles.length - 1; i >= 0; i--) {
      final p = _particles[i];
      p.life += safeDt;
      if (p.life >= p.maxLife) {
        _particles.removeAt(i);
      } else {
        p.position += p.velocity * safeDt;
        p.velocity.y += 280.0 * safeDt;
        p.angle += p.spinSpeed * safeDt;
      }
    }

    for (int i = _ripples.length - 1; i >= 0; i--) {
      final r = _ripples[i];
      r.life += safeDt;
      if (r.life >= r.maxLife) {
        _ripples.removeAt(i);
      } else {
        r.radius = 5.0 + (r.maxRadius - 5.0) * (r.life / r.maxLife).clamp(0.0, 1.0);
      }
    }
  }

  /// Wooden shelf under each row of tubes.
  final List<Rect> _shelfRects = [];
  static final Paint _shelfShadowPaint = Paint()
    ..color = const Color(0x33704A28)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);

  void _renderShelves(Canvas canvas) {
    for (final rect in _shelfRects) {
      final plank = RRect.fromRectAndRadius(rect, const Radius.circular(4.0));
      canvas.drawRRect(plank.shift(const Offset(0, 4)), _shelfShadowPaint);
      canvas.drawRRect(
        plank,
        Paint()
          ..shader = ui.Gradient.linear(
            rect.topCenter,
            rect.bottomCenter,
            const [Color(0xFFE2BC8C), AppColors.wood, AppColors.woodDark],
            const [0.0, 0.35, 1.0],
          ),
      );
      // Light top edge of the plank.
      canvas.drawLine(
        Offset(rect.left + 3, rect.top + 1.2),
        Offset(rect.right - 3, rect.top + 1.2),
        Paint()
          ..color = const Color(0x88FFF3DC)
          ..strokeWidth = 1.4,
      );
    }
  }

  /// Wooden rings on the upper shelves, around the front of the long tube (#149).
  final List<Rect> _ringRects = [];

  void _renderRings(Canvas canvas) {
    for (final rect in _ringRects) {
      final double sag = math.min(5.0, rect.height * 0.4) * 2;
      final double middle = rect.center.dx;
      final Path band = Path()
        ..moveTo(rect.left, rect.top)
        ..quadraticBezierTo(middle, rect.top + sag, rect.right, rect.top)
        ..lineTo(rect.right, rect.bottom)
        ..quadraticBezierTo(middle, rect.bottom + sag, rect.left, rect.bottom)
        ..close();
      canvas.drawPath(band.shift(const Offset(0, 3)), _shelfShadowPaint);
      canvas.drawPath(
        band,
        Paint()
          ..shader = ui.Gradient.linear(
            rect.centerLeft,
            rect.centerRight,
            const [Color(0xFFA06F42), Color(0xFFEBC99C), AppColors.wood, Color(0xFF9A693C)],
            const [0.0, 0.28, 0.65, 1.0],
          ),
      );
      canvas.drawPath(
        band,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0xFF8A5B32),
      );
      // Light top edge, as on the planks.
      canvas.drawPath(
        Path()
          ..moveTo(rect.left + 2, rect.top + 1.4)
          ..quadraticBezierTo(middle, rect.top + sag + 1.4, rect.right - 2, rect.top + 1.4),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = const Color(0xAAFFF3DC),
      );
    }
  }

  /// Image pixels per logical pixel. Zooming goes in steps, so a pinch does not
  /// repaint every image on every frame.
  double get _spriteScale {
    final context = buildContext;
    final double pixelRatio =
        context == null ? 1.0 : MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;
    return pixelRatio * (_zoom * 2).ceil() / 2;
  }

  @override
  void render(Canvas canvas) {
    _sprites.beginFrame(_spriteScale);
    canvas.save();
    if (_zoom != 1.0 || _pan.x != 0 || _pan.y != 0) {
      final center = size / 2;
      canvas.translate(center.x + _pan.x, center.y + _pan.y);
      canvas.scale(_zoom);
      canvas.translate(-center.x, -center.y);
    }
    _renderShelves(canvas);
    super.render(canvas);
    _renderRings(canvas);

    for (final r in _ripples) {
      final double progress = (r.life / r.maxLife).clamp(0.0, 1.0);
      final double opacity = 1.0 - progress;

      _ripplePaint
        ..color = r.color.withValues(alpha: opacity * 0.4)
        ..strokeWidth = 2.4 - (1.2 * progress);
      canvas.drawCircle(Offset(r.position.x, r.position.y), r.radius, _ripplePaint);

      _rippleGlowPaint
        ..color = r.color.withValues(alpha: opacity * 0.2)
        ..strokeWidth = r.radius * 0.15;
      canvas.drawCircle(Offset(r.position.x, r.position.y), r.radius, _rippleGlowPaint);
    }

    for (final p in _particles) {
      final double progress = (p.life / p.maxLife).clamp(0.0, 1.0);
      final double opacity = 1.0 - progress;

      canvas.save();
      canvas.translate(p.position.x, p.position.y);
      canvas.rotate(p.angle);

      _particlePaint.color = p.color.withValues(alpha: opacity);

      if (p.isStar) {
        canvas.scale(p.size);
        canvas.drawPath(_unitStarPath, _particlePaint);
      } else {
        canvas.drawRect(
          Rect.fromCenter(center: Offset.zero, width: p.size * 1.5, height: p.size * 0.6),
          _particlePaint,
        );
      }

      canvas.restore();
    }
    canvas.restore();
  }
}

class TubeComponent extends PositionComponent {
  TubeComponent({
    required this.index,
    required this.tube,
    required this.isSelected,
    required this.sprites,
    int? bubbleSeed,
  }) : bubbleSeed = bubbleSeed ?? math.Random().nextInt(1000000);

  final SpriteCache sprites;
  final int index;
  Tube tube;
  bool isSelected;
  bool isSuperHardModeEnabled = false;
  bool isInstantPouringEnabled = false;

  /// The selected tube can pour here (#78): drawn as a soft, steady glow.
  bool isPourTarget = false;

  /// Finished and capped, by [GameLevel.isCompleted].
  bool isCompleted = false;

  /// Distance between the shelves for the long tube (#149), 0 for others.
  double rowPitch = 0.0;

  /// Height in the tube at which [level] cells of water end. The long tube has
  /// as many cells to a shelf as an ordinary tube, with a ring between them.
  double levelY(double level) {
    if (rowPitch <= 0) return size.y - level * (size.y - 12) / tube.capacity;
    const int perRow = LongTube.cellsPerRow;
    const int below = LongTube.capacity - perRow;
    if (level <= below) return size.y - level * rowPitch / perRow;
    final double top = size.y - below / perRow * rowPitch;
    return top - (level - below) * (top - 12) / perRow;
  }

  /// The one colour this tube takes (#140), shown by a name tag around its neck;
  /// null when it takes any.
  Color? onlyColor;

  Vector2 originalPosition = Vector2.zero();
  double time = 0.0;
  final int bubbleSeed;

  /// Pours (already committed to [tube]) whose animation is still playing.
  final List<ActivePourAnimation> outgoingPours = [];
  final List<ActivePourAnimation> incomingPours = [];

  /// Liquid level (in units) to draw: the committed level, plus liquid that has
  /// not yet left, minus liquid that has not yet arrived.
  double get displayLevel {
    double level = tube.colors.length.toDouble();
    for (final p in outgoingPours) {
      level += p.remaining;
    }
    for (final p in incomingPours) {
      level -= p.remaining;
    }
    return level.clamp(0.0, tube.capacity.toDouble());
  }

  /// Colors bottom-to-top including liquid that is still pouring out.
  /// Newer outgoing pours were taken from lower in the stack.
  List<Color> get displayColors {
    if (outgoingPours.isEmpty) return tube.colors;
    final colors = List<Color>.from(tube.colors);
    for (final p in outgoingPours.reversed) {
      colors.addAll(List.filled(p.pourCount, p.color));
    }
    return colors;
  }

  /// Lowest cells that show `?` (#137).
  int _hiddenCount = 0;

  /// Cells from [_hiddenCount] up to here were just revealed: they still show
  /// `?` until the water above has poured out, then fade to their colour.
  int _revealTop = 0;
  double _revealProgress = 1.0;
  static const double _revealDuration = 0.25;

  int get hiddenCount => _hiddenCount;

  void setHiddenCount(int count, {required bool animate}) {
    if (count < _hiddenCount && animate && !isInstantPouringEnabled) {
      if (_revealProgress >= 1.0) _revealTop = _hiddenCount;
      _revealProgress = 0.0;
    } else if (count != _hiddenCount || !animate) {
      _revealProgress = 1.0;
    }
    _hiddenCount = count;
  }

  /// How much of cell [index] is covered by `?`: 1 hidden, 0 its own colour.
  double hiddenAmount(int index) {
    if (index < _hiddenCount) return 1.0;
    return index < _revealTop ? 1.0 - _revealProgress : 0.0;
  }

  void _updateReveal(double dt) {
    if (_revealProgress >= 1.0) return;
    // A second pour takes the revealed cells themselves, so don't wait then.
    final waiting = outgoingPours.length == 1 && displayLevel > _revealTop + 0.05;
    if (isInstantPouringEnabled) {
      _revealProgress = 1.0;
    } else if (!waiting) {
      _revealProgress = math.min(1.0, _revealProgress + dt / _revealDuration);
    }
  }

  /// 1 while frozen (#138), 0 without ice; in between while melting.
  double _ice = 0.0;
  bool _frozen = false;

  /// The tube whose completion melts the ice: melting starts once its pours
  /// have landed.
  TubeComponent? _meltAfter;
  static const double _meltDuration = 0.7;

  double get iceAmount => _ice;

  void setFrozen(bool frozen, {required bool animate, TubeComponent? meltAfter}) {
    if (frozen) {
      _ice = 1.0;
    } else if (!animate || isInstantPouringEnabled) {
      _ice = 0.0;
    } else if (_frozen) {
      _meltAfter = meltAfter;
    }
    _frozen = frozen;
  }

  void _updateIce(double dt) {
    if (_frozen || _ice <= 0.0) return;
    // The rules let the tube be used as soon as the pour is committed, so don't
    // keep the ice on a tube that is already in use.
    final inUse = isSelected || outgoingPours.isNotEmpty || incomingPours.isNotEmpty;
    if (isInstantPouringEnabled) {
      _ice = 0.0;
    } else if (inUse || (_meltAfter?.incomingPours.isEmpty ?? true)) {
      _ice = math.max(0.0, _ice - dt / (inUse ? _meltDuration / 3 : _meltDuration));
    }
  }

  /// 1 while a cloth covers the tube (#139), 0 without; in between while the
  /// cloth is lifted off.
  double _cover = 0.0;
  bool _covered = false;

  /// The colour the cloth shows. Kept while the cloth is lifted off.
  Color _coverColor = Colors.transparent;

  /// The tube whose completion takes the cloth off, as for [_meltAfter].
  TubeComponent? _liftAfter;
  static const double _liftDuration = 0.8;

  double get coverAmount => _cover;

  /// Covers the tube with a cloth showing [color], or takes it off for null.
  void setCover(Color? color, {required bool animate, TubeComponent? liftAfter}) {
    if (color != null) {
      _cover = 1.0;
      _coverColor = color;
    } else if (!animate || isInstantPouringEnabled) {
      _cover = 0.0;
    } else if (_covered) {
      _liftAfter = liftAfter;
    }
    _covered = color != null;
  }

  void _updateCover(double dt) {
    if (_covered || _cover <= 0.0) return;
    // As with ice: a tube already in use can't keep its cloth.
    final inUse = isSelected || outgoingPours.isNotEmpty || incomingPours.isNotEmpty;
    if (isInstantPouringEnabled) {
      _cover = 0.0;
    } else if (inUse || (_liftAfter?.incomingPours.isEmpty ?? true)) {
      _cover = math.max(0.0, _cover - dt / (inUse ? _liftDuration / 3 : _liftDuration));
    }
  }

  bool _wasSelected = false;

  /// 0..1 progress of the "closed lid" shown on a completed tube.
  double _capProgress = 0.0;

  bool get _showsCap =>
      isCompleted && incomingPours.isEmpty && outgoingPours.isEmpty;

  double sloshDisplacement = 0.0;
  double sloshVelocity = 0.0;

  /// Remaining time of the "no" shake played when a tap is refused.
  double _shakeTime = 0.0;
  static const double _shakeDuration = 0.35;

  void shake() => _shakeTime = _shakeDuration;

  static final Paint _tubeBgPaint = Paint()
    ..color = const Color(0xFF16161C).withValues(alpha: 0.85)
    ..style = PaintingStyle.fill;
  static final Paint _borderPaint = Paint()..style = PaintingStyle.stroke;
  static final Paint _glowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);

  // Glass / cork colours.
  static const Color _cafeGlassBorder = Color(0xFFC4A57F);
  static const Color _cafeSelected = Color(0xFF4E9A35);
  static const Color _cafeCork = Color(0xFFC28A55);
  static const Color _pourTargetColor = Color(0xFF66BB6A);

  // Hidden water (#137): a grey-beige no water colour comes close to.
  static const Color _hiddenWater = Color(0xFFCFC4B4);
  static const Color _hiddenMark = Color(0xFF6B5540);

  @override
  void update(double dt) {
    final double clampedDt = dt.clamp(0.0, 0.033);
    super.update(clampedDt);
    time += clampedDt;
    _updateReveal(clampedDt);
    _updateIce(clampedDt);
    _updateCover(clampedDt);

    if (_showsCap) {
      _capProgress = isInstantPouringEnabled ? 1.0 : math.min(1.0, _capProgress + clampedDt / 0.35);
    } else {
      _capProgress = 0.0;
    }

    if (_shakeTime > 0) {
      _shakeTime = math.max(0.0, _shakeTime - clampedDt);
      final double progress = 1.0 - _shakeTime / _shakeDuration;
      position.x = originalPosition.x +
          6.0 * (1.0 - progress) * math.sin(progress * math.pi * 6.0);
    } else if (position.x != originalPosition.x) {
      position.x = originalPosition.x;
    }

    if (isInstantPouringEnabled) {
      sloshVelocity = 0.0;
      sloshDisplacement = 0.0;
      if (isSelected) {
        position.y = originalPosition.y - 18;
      } else {
        position.y = originalPosition.y;
      }
      return;
    }

    if (isSelected != _wasSelected) {
      _wasSelected = isSelected;
      sloshVelocity += isSelected ? 32.0 : -24.0;
    }

    final double springConstant = 120.0;
    final double damping = 4.5;
    final double acceleration = -springConstant * sloshDisplacement - damping * sloshVelocity;
    sloshVelocity += acceleration * clampedDt;
    sloshVelocity = sloshVelocity.clamp(-60.0, 60.0);
    sloshDisplacement += sloshVelocity * clampedDt;
    sloshDisplacement = sloshDisplacement.clamp(-15.0, 15.0);
    if (sloshDisplacement.abs() < 0.01 && sloshVelocity.abs() < 0.01) {
      sloshDisplacement = 0.0;
      sloshVelocity = 0.0;
    }

    if (isSelected) {
      position.y = originalPosition.y - 18 + 3.0 * math.sin(time * 6.0);
    } else if (position.y != originalPosition.y) {
      position.y = originalPosition.y;
    }
  }

  IconData _getIconForColor(Color color) {
    return AppColors.getIconForColor(color);
  }

  @override
  void render(Canvas canvas) {
    final double bottomRadius = size.x / 2;
    const double topRadius = 6.0;
    // The tube is drawn as a 3D glass cylinder (#53).
    // Liquid sits inside the glass wall, so the wall thickness shows.
    const double innerInset = 3.6;

    final double w = size.x;
    final double h = size.y;
    // Room for what sticks out of the tube: rim, cork, glow, ice and cloth.
    final Rect around = Rect.fromLTRB(-20, -24, w + 20, h + 20);
    final (double, double, double) shape = (w, h, rowPitch);

    // Stays on the shelf when the tube lifts.
    canvas.save();
    canvas.translate(originalPosition.x - position.x, originalPosition.y - position.y);
    sprites.draw(
      canvas,
      ('shadow', shape),
      Rect.fromLTRB(-w * 0.075 - 10, h - 15, w * 1.075 + 10, h + 13),
      _renderShelfShadow,
    );
    canvas.restore();
    // Nothing of the tube shows under the cloth, so don't draw it at all.
    if (_cover >= 1.0) {
      sprites.draw(canvas, ('cover', shape, _coverColor), around, _renderCover);
      return;
    }

    final RRect outerRRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(0, 0, w, h),
      bottomLeft: Radius.circular(bottomRadius),
      bottomRight: Radius.circular(bottomRadius),
      topLeft: const Radius.circular(topRadius),
      topRight: const Radius.circular(topRadius),
    );
    sprites.draw(canvas, ('back', shape), around, (c) {
      // Glass cylinder: edges darker than the middle.
      _tubeBgPaint.shader = ui.Gradient.linear(
        Offset.zero,
        Offset(w, 0),
        const [Color(0x99E9DCC8), Color(0x66FFFFFF), Color(0x80FFFFFF), Color(0xA0E2D2BA)],
        const [0.0, 0.3, 0.7, 1.0],
      );
      c.drawRRect(outerRRect, _tubeBgPaint);
    });

    final RRect innerRRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(innerInset, innerInset, w - innerInset * 2, h - innerInset * 2),
      bottomLeft: Radius.circular(bottomRadius - innerInset),
      bottomRight: Radius.circular(bottomRadius - innerInset),
      topLeft: Radius.circular(math.max(0.0, topRadius - innerInset)),
      topRight: Radius.circular(math.max(0.0, topRadius - innerInset)),
    );
    void renderWater(Canvas c) {
      c.save();
      c.clipRRect(innerRRect);
      _renderLiquid(c);
      _renderIcons(c);
      c.restore();
    }

    if (_isWaterStill) {
      if (tube.colors.isNotEmpty) {
        final water = (shape, _colorsKey, _hiddenCount, isSuperHardModeEnabled);
        sprites.draw(canvas, water, around, renderWater);
      }
    } else {
      renderWater(canvas);
    }
    _renderBubbles(canvas, innerRRect);

    // The swelling name tag and the dropping cork change from frame to frame.
    final bool isEdgeStill = (_capProgress <= 0 || _capProgress >= 1) &&
        (onlyColor == null || _shakeTime <= 0);
    final edge = (
      shape,
      isSelected,
      isPourTarget,
      onlyColor,
      _capProgress > 0 ? (tube.colors.first, bubbleSeed) : null,
    );
    void renderGlass(Canvas c) => _renderGlass3d(c, outerRRect, innerRRect);
    void renderEdge(Canvas c) => _renderEdge(c, outerRRect);

    if (isSelected) {
      sprites.draw(canvas, ('glass', shape), around, renderGlass);
      sprites.draw(
        canvas,
        ('glow', shape),
        around,
        (c) {
          _glowPaint
            ..color = _cafeSelected
            ..strokeWidth = 6.8;
          c.drawRRect(outerRRect, _glowPaint);
        },
        opacity: isInstantPouringEnabled ? 0.35 : 0.35 + 0.15 * math.sin(time * 5.0),
      );
      if (isEdgeStill) {
        sprites.draw(canvas, ('edge', edge), around, renderEdge);
      } else {
        renderEdge(canvas);
      }
    } else if (isEdgeStill) {
      sprites.draw(canvas, ('front', edge), around, (c) {
        renderGlass(c);
        renderEdge(c);
      });
    } else {
      sprites.draw(canvas, ('glass', shape), around, renderGlass);
      renderEdge(canvas);
    }

    if (_ice >= 1.0) {
      sprites.draw(canvas, ('ice', shape), around, _renderIce);
    } else if (_ice > 0) {
      _renderIce(canvas);
    }
    if (_cover > 0) _renderCover(canvas);
  }

  /// Nothing moves the water: no pour, no slosh, no `?` fading away.
  bool get _isWaterStill =>
      outgoingPours.isEmpty &&
      incomingPours.isEmpty &&
      sloshDisplacement == 0.0 &&
      _revealProgress >= 1.0;

  List<Color>? _keyedColors;
  String _colorsText = '';

  /// The colours as text, for the image of still water.
  String get _colorsKey {
    if (!identical(_keyedColors, tube.colors)) {
      _keyedColors = tube.colors;
      _colorsText = tube.colors.map((c) => c.toARGB32()).join(',');
    }
    return _colorsText;
  }

  /// Outline, name tag and mouth or cork.
  void _renderEdge(Canvas canvas, RRect outer) {
    const double borderWidth = 2.4;
    _borderPaint
      ..color = isSelected
          ? _cafeSelected
          // Completed tube: tint the outline with its color.
          : _capProgress > 0
              ? Color.lerp(_cafeGlassBorder, tube.colors.first, _capProgress)!
              : _cafeGlassBorder
      ..strokeWidth = isSelected ? 3.0 : borderWidth;
    if (isPourTarget && !isSelected) {
      _glowPaint
        ..color = _pourTargetColor.withValues(alpha: 0.30)
        ..strokeWidth = borderWidth + 4.0;
      canvas.drawRRect(outer, _glowPaint);
      _borderPaint.color = Color.lerp(_borderPaint.color, _pourTargetColor, 0.55)!;
    }
    canvas.drawRRect(outer, _borderPaint);
    if (onlyColor != null) _renderNameTag(canvas, onlyColor!);

    if (_capProgress > 0) {
      _renderCork3d(canvas);
    } else {
      _renderRim3d(canvas);
    }
  }

  // Undyed linen: no water colour comes close to it, so the ribbon and the
  // patch stand out in every colour.
  static const Color _clothLight = Color(0xFFFFF9EC);
  static const Color _clothMid = Color(0xFFE9DAC0);
  static const Color _clothShade = Color(0xFFC3A985);
  static const Color _clothDeep = Color(0xFF8F7350);

  /// Where a ribbon is tied around the tube.
  double get _neckHeight => math.min(size.y * 0.17, 26.0);

  /// Cloth draped over a covered tube (#139): round over the mouth, gathered by
  /// a ribbon at the neck and falling in folds to a wavy hem on the shelf. The
  /// ribbon and the patch show the colour to complete. Lifting raises and
  /// fades it.
  void _renderCover(Canvas canvas) {
    final double w = size.x;
    final double h = size.y;
    final double lift = Curves.easeInCubic.transform(1.0 - _cover);
    final double alpha = (_cover / 0.6).clamp(0.0, 1.0);

    const double top = -11.0;
    const double flare = 4.5;
    final double neck = _neckHeight;
    final double neckIn = w * 0.05;
    final double hem = h + 1.0;
    const double left = -flare;
    final double right = w + flare;
    final double span = right - left;
    final Rect bounds = Rect.fromLTRB(left - 4, top - 4, right + 4, hem + 8);

    canvas.save();
    canvas.translate(w / 2, -lift * h * 0.55);
    canvas.rotate(lift * 0.12);
    canvas.translate(-w / 2, 0);
    if (alpha < 1.0) {
      canvas.saveLayer(bounds, Paint()..color = Colors.white.withValues(alpha: alpha));
    }

    // Skirt: from the neck out to a hem that dips once per fold and, being the
    // front of a round skirt, hangs lowest in the middle.
    const int folds = 5;
    double hemY(double k) => hem - 4.0 + 5.0 * math.sqrt(math.max(0.0, 1 - math.pow(2 * k - 1, 2)));
    final Path skirt = Path()
      ..moveTo(neckIn, neck)
      ..cubicTo(left + 1.0, neck + h * 0.10, left + 1.5, h * 0.55, left, hemY(0));
    for (int i = 0; i < folds; i++) {
      final double k1 = (i + 1) / folds;
      final double km = (i + 0.5) / folds;
      skirt.quadraticBezierTo(left + span * km, hemY(km) + 4.0, left + span * k1, hemY(k1) - 1.0);
    }
    skirt
      ..cubicTo(right - 1.5, h * 0.55, right - 1.0, neck + h * 0.10, w - neckIn, neck)
      ..close();

    // Round body, dark where the cloth turns away at the sides.
    final Paint round = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(left, 0),
        Offset(right, 0),
        const [_clothDeep, _clothShade, _clothMid, _clothLight, _clothMid, _clothShade, _clothDeep],
        const [0.0, 0.10, 0.22, 0.38, 0.64, 0.87, 1.0],
      );
    canvas.drawPath(skirt, round);

    canvas.save();
    canvas.clipPath(skirt);
    // Folds run from the gathered neck to the dips between the hem's waves,
    // each a soft shadow with a lit edge beside it.
    for (int i = 1; i < folds; i++) {
      final double k = i / folds;
      final double x0 = neckIn + (w - neckIn * 2) * (0.12 + 0.76 * k);
      final double x1 = left + span * k;
      final double width = span * 0.085;
      final Path fold = Path()
        ..moveTo(x0, neck)
        ..quadraticBezierTo(x1 - width * 0.4, h * 0.5, x1 - width, hem + 6)
        ..lineTo(x1 + width * 0.35, hem + 6)
        ..quadraticBezierTo(x1 + width * 0.2, h * 0.5, x0 + 0.8, neck)
        ..close();
      canvas.drawPath(
        fold,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(0, neck),
            Offset(0, hem),
            [
              _clothDeep.withValues(alpha: 0.60),
              _clothDeep.withValues(alpha: 0.16),
              _clothDeep.withValues(alpha: 0.42),
            ],
            const [0.0, 0.45, 1.0],
          )
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2),
      );
      canvas.drawPath(
        Path()
          ..moveTo(x0 + 1.4, neck)
          ..quadraticBezierTo(x1 + width * 0.5, h * 0.5, x1 + width * 0.8, hem + 6),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = Colors.white.withValues(alpha: 0.55),
      );
    }
    // Shadow under the ribbon, and the skirt darkening towards the shelf.
    canvas.drawRect(
      Rect.fromLTRB(left, neck, right, hem + 6),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, neck),
          Offset(0, hem + 6),
          [
            _clothDeep.withValues(alpha: 0.55),
            _clothDeep.withValues(alpha: 0.0),
            _clothDeep.withValues(alpha: 0.0),
            _clothDeep.withValues(alpha: 0.35),
          ],
          const [0.0, 0.10, 0.75, 1.0],
        ),
    );
    canvas.restore();

    final Paint edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..strokeJoin = StrokeJoin.round
      ..color = _clothDeep;
    canvas.drawPath(skirt, edge);

    // Hood: the cloth resting on the round mouth, above the ribbon.
    final Path hood = Path()
      ..moveTo(neckIn, neck)
      ..cubicTo(-flare * 0.9, neck * 0.55, -flare * 0.7, top + 2, w * 0.28, top)
      ..quadraticBezierTo(w * 0.5, top - 2.5, w * 0.72, top)
      ..cubicTo(w + flare * 0.7, top + 2, w + flare * 0.9, neck * 0.55, w - neckIn, neck)
      ..close();
    canvas.drawPath(hood, round);
    canvas.save();
    canvas.clipPath(hood);
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(w * 0.38, top + (neck - top) * 0.28),
          span * 0.62,
          [
            Colors.white.withValues(alpha: 0.75),
            Colors.white.withValues(alpha: 0.0),
            _clothDeep.withValues(alpha: 0.38),
          ],
          const [0.0, 0.45, 1.0],
        ),
    );
    for (final double k in const [0.22, 0.42, 0.62, 0.80]) {
      canvas.drawPath(
        Path()
          ..moveTo(w * k, neck)
          ..quadraticBezierTo(w * (0.5 + (k - 0.5) * 1.25), neck * 0.55, w * (0.5 + (k - 0.5) * 1.1), neck * 0.2),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round
          ..color = _clothDeep.withValues(alpha: 0.45),
      );
    }
    canvas.restore();
    canvas.drawPath(hood, edge);

    _renderRibbon(canvas, _coverColor, neck, neckIn - 1.5);
    _renderPatch(canvas, _coverColor, Offset(w / 2, neck + (hem - neck) * 0.52), math.min(w * 0.40, 24.0));

    if (alpha < 1.0) canvas.restore();
    canvas.restore();
  }

  /// Ribbon around the neck of the tube, from [x0] to as far in from the right,
  /// curved like the front of a ring.
  void _renderRibbon(Canvas canvas, Color color, double neck, double x0) {
    final double w = size.x;
    final Color dark = Color.lerp(color, Colors.black, 0.38)!;
    final Color light = Color.lerp(color, Colors.white, 0.40)!;
    final double x1 = w - x0;
    const double thick = 6.0;
    const double sag = 5.0;
    final Path band = Path()
      ..moveTo(x0, neck - thick / 2)
      ..quadraticBezierTo(w / 2, neck - thick / 2 + sag, x1, neck - thick / 2)
      ..lineTo(x1, neck + thick / 2)
      ..quadraticBezierTo(w / 2, neck + thick / 2 + sag, x0, neck + thick / 2)
      ..close();
    canvas.drawPath(
      band,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(x0, 0),
          Offset(x1, 0),
          [dark, light, color, dark],
          const [0.0, 0.32, 0.65, 1.0],
        ),
    );
    canvas.drawPath(
      band,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..strokeJoin = StrokeJoin.round
        ..color = dark,
    );
  }

  /// Round patch in [color] with that colour's usual icon.
  void _renderPatch(Canvas canvas, Color color, Offset center, double radius) {
    final Color dark = Color.lerp(color, Colors.black, 0.38)!;
    canvas.drawCircle(
      center.translate(0, 2.0),
      radius + 1.5,
      Paint()
        ..color = _clothDeep.withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0),
    );
    canvas.drawCircle(center, radius + 1.5, Paint()..color = _clothLight);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          center.translate(-radius * 0.35, -radius * 0.4),
          radius * 1.5,
          [Color.lerp(color, Colors.white, 0.35)!, color, dark],
          const [0.0, 0.5, 1.0],
        ),
    );
    canvas.drawCircle(
      center,
      radius + 1.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = _clothDeep,
    );

    final bool isBlack = AppColors.getIconColorForColor(color).computeLuminance() < 0.5;
    _paintColorIcon(canvas, color, center, radius * 1.35, isBlack ? Colors.black87 : Colors.white);
  }

  /// Name tag around the neck of a tube that takes one colour only (#140): the
  /// ribbon and patch of the cloth (#139) on the bare glass. It stays when the
  /// tube is filled and completed.
  void _renderNameTag(Canvas canvas, Color color) {
    final double neck = _neckHeight;
    final double radius = math.min(size.x * 0.36, 22.0);
    // The patch swells while a wrong colour is refused.
    final double refusal = _shakeTime > 0 ? math.sin(math.pi * (1.0 - _shakeTime / _shakeDuration)) : 0.0;
    _renderRibbon(canvas, color, neck, -2.0);
    _renderPatch(canvas, color, Offset(size.x / 2, neck + radius + 4.0), radius * (1.0 + 0.2 * refusal));
  }

  /// Paints the usual icon of [color] in [tint], centred on [center].
  void _paintColorIcon(Canvas canvas, Color color, Offset center, double fontSize, Color tint) {
    final IconData icon = _getIconForColor(color);
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontSize: fontSize,
          fontFamily: icon.fontFamily ?? 'MaterialIcons',
          color: tint,
        ),
      ),
    )..layout();
    textPainter.paint(canvas, center - Offset(textPainter.width / 2, textPainter.height / 2));
    textPainter.dispose();
  }

  static const Color _iceLight = Color(0xFFF4FCFF);
  static const Color _iceMid = Color(0xFFA9DBF2);
  static const Color _iceDeep = Color(0xFF4F9CC6);

  /// Ice cast around a frozen tube (#138), drawn as a cylinder like the glass:
  /// dark at the edges, clear in the middle so the colours stay readable, with
  /// a frosted plug closing the mouth. Melting sinks and fades it.
  void _renderIce(Canvas canvas) {
    final double w = size.x;
    final double h = size.y;
    final double alpha = Curves.easeOut.transform(_ice);
    final double sunk = (1.0 - _ice) * h * 0.35;
    Color a(Color c, double opacity) => c.withValues(alpha: opacity * alpha);

    const double side = 4.5;
    const double left = -side;
    final double right = w + side;
    final double span = right - left;
    final double ovalH = math.min(12.0, span * 0.26);
    final double plugTop = -10.0 + sunk;
    final double plugBottom = 5.0 + sunk;

    /// Front edge of a level ring around the cylinder: lowest in the middle.
    double front(double x) {
      final double k = ((x - left) / span * 2 - 1).clamp(-1.0, 1.0);
      return ovalH / 2 * math.sqrt(1 - k * k);
    }

    final RRect body = RRect.fromRectAndCorners(
      Rect.fromLTRB(left, plugBottom, right, h + 3.0),
      bottomLeft: Radius.circular(span / 2),
      bottomRight: Radius.circular(span / 2),
    );

    canvas.save();
    canvas.clipRRect(body);
    // Round body: the ice is seen edge-on at the sides, so it is deepest there.
    canvas.drawRRect(
      body,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(left, 0),
          Offset(right, 0),
          [
            a(_iceDeep, 0.85),
            a(_iceMid, 0.62),
            a(_iceLight, 0.34),
            a(_iceLight, 0.12),
            a(_iceMid, 0.24),
            a(_iceMid, 0.62),
            a(_iceDeep, 0.90),
          ],
          const [0.0, 0.09, 0.22, 0.48, 0.74, 0.90, 1.0],
        ),
    );
    // Thicker ice pooled at the round bottom.
    final double bowlY = h + 3.0 - span / 2;
    canvas.drawRect(
      Rect.fromLTRB(left, bowlY, right, h + 3.0),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, bowlY),
          Offset(0, h + 3.0),
          [a(_iceDeep, 0.0), a(_iceDeep, 0.12), a(_iceDeep, 0.6)],
          const [0.0, 0.55, 1.0],
        ),
    );

    // Cracks inside the ice: a dark side and a lit side give them depth.
    final Path cracks = Path()
      ..moveTo(left, h * 0.40)
      ..lineTo(w * 0.12, h * 0.44)
      ..lineTo(w * 0.08, h * 0.51)
      ..lineTo(w * 0.22, h * 0.56)
      ..moveTo(w * 0.12, h * 0.44)
      ..lineTo(w * 0.25, h * 0.41)
      ..moveTo(right, h * 0.65)
      ..lineTo(w * 0.88, h * 0.69)
      ..lineTo(w * 0.93, h * 0.76)
      ..lineTo(w * 0.79, h * 0.81)
      ..moveTo(w * 0.88, h * 0.69)
      ..lineTo(w * 0.76, h * 0.66);
    final Paint crack = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(cracks.shift(const Offset(0.9, 0.9)), crack..color = a(_iceDeep, 0.55));
    canvas.drawPath(cracks, crack..color = a(Colors.white, 0.95));

    // Air bubbles caught in the ice.
    for (final (double x, double y, double r) in [
      (0.90, 0.30, 1.8),
      (0.84, 0.35, 1.1),
      (0.10, 0.70, 1.6),
      (0.17, 0.74, 1.0),
    ]) {
      final Offset c = Offset(w * x, h * y);
      canvas.drawCircle(c, r, Paint()..color = a(_iceDeep, 0.35));
      canvas.drawCircle(c.translate(-r * 0.3, -r * 0.3), r * 0.55, Paint()..color = a(Colors.white, 0.9));
    }

    // Shadow the plug casts on the body.
    canvas.drawRect(
      Rect.fromLTRB(left, plugBottom, right, plugBottom + 20),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, plugBottom),
          Offset(0, plugBottom + 20),
          [a(_iceDeep, 0.55), a(_iceDeep, 0.0)],
        ),
    );
    canvas.restore();

    // Reflections on the outside, softer and wider than the glass ones.
    final double streakW = math.max(3.5, w * 0.10);
    final Rect streak = Rect.fromLTRB(w * 0.02, 22.0 + sunk, w * 0.02 + streakW, h - span * 0.42);
    if (streak.height > streakW) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(streak, Radius.circular(streakW / 2)),
        Paint()
          ..shader = ui.Gradient.linear(
            streak.topCenter,
            streak.bottomCenter,
            [a(Colors.white, 0.95), a(Colors.white, 0.6), a(Colors.white, 0.1)],
            const [0.0, 0.6, 1.0],
          ),
      );
    }
    canvas.drawArc(
      Rect.fromLTRB(left + 3.5, h - span + 6.5, right - 3.5, h - 0.5),
      math.pi * 0.14,
      math.pi * 0.26,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..color = a(Colors.white, 0.8),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..color = a(_iceDeep, 0.85),
    );

    // Icicles, each a small cone lit from the left. They hang from the front
    // of the plug, so the middle ones start lower than the outer ones.
    const icicles = [0.45, 0.95, 0.55, 1.0, 0.65, 0.4];
    final double step = span / icicles.length;
    final double longest = math.min(h * 0.15, 20.0);
    for (int i = 0; i < icicles.length; i++) {
      final double x0 = left + i * step;
      final double x1 = x0 + step;
      final double tip = (x0 + x1) / 2;
      final double y = plugBottom + front(tip);
      final double len = longest * icicles[i];
      final Path cone = Path()
        ..moveTo(x0, plugBottom + front(x0) - 2)
        ..quadraticBezierTo(tip - step * 0.16, y + len * 0.35, tip, y + len)
        ..quadraticBezierTo(tip + step * 0.16, y + len * 0.35, x1, plugBottom + front(x1) - 2)
        ..close();
      canvas.drawPath(
        cone,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(x0, 0),
            Offset(x1, 0),
            [a(_iceMid, 0.95), a(Colors.white, 1.0), a(_iceMid, 0.95), a(_iceDeep, 0.95)],
            const [0.12, 0.38, 0.62, 0.9],
          ),
      );
    }

    // Side of the plug.
    final Path plug = Path()
      ..moveTo(left, plugTop)
      ..lineTo(left, plugBottom)
      ..arcTo(Rect.fromLTRB(left, plugBottom - ovalH / 2, right, plugBottom + ovalH / 2), math.pi, -math.pi, false)
      ..lineTo(right, plugTop)
      ..close();
    canvas.drawPath(
      plug,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(left, 0),
          Offset(right, 0),
          [a(const Color(0xFF8CC6E3), 1.0), a(Colors.white, 1.0), a(const Color(0xFFD5EFFA), 1.0), a(const Color(0xFF6DB0D4), 1.0)],
          const [0.0, 0.28, 0.62, 1.0],
        ),
    );

    final Paint plugEdge = Paint()
      ..strokeWidth = 1.3
      ..color = a(_iceDeep, 0.85);
    canvas.drawLine(Offset(left, plugTop), Offset(left, plugBottom), plugEdge);
    canvas.drawLine(Offset(right, plugTop), Offset(right, plugBottom), plugEdge);

    // Top face, seen from slightly above like the rim and the cork.
    final Rect face = Rect.fromLTRB(left, plugTop - ovalH / 2, right, plugTop + ovalH / 2);
    canvas.drawOval(
      face,
      Paint()
        ..shader = ui.Gradient.linear(
          face.topLeft,
          face.bottomRight,
          [a(const Color(0xFFC4E7F6), 1.0), a(Colors.white, 1.0)],
        ),
    );
    canvas.drawOval(
      face,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = a(_iceDeep, 0.7),
    );
    canvas.drawOval(
      Rect.fromCenter(center: face.center.translate(-span * 0.12, -ovalH * 0.08), width: span * 0.42, height: ovalH * 0.34),
      Paint()..color = a(Colors.white, 0.85),
    );
  }

  void _renderLiquid(Canvas canvas) {
    final List<Color> allColors = displayColors;
    final double liquidHeight = displayLevel;

    if (liquidHeight <= 0.0) return;

    final int maxSegmentsToDraw = math.min(liquidHeight.ceil(), allColors.length);
    if (maxSegmentsToDraw <= 0) return;

    final List<Color> visibleColors = allColors.sublist(0, maxSegmentsToDraw);

    for (int i = 0; i < maxSegmentsToDraw; i++) {
      Color color = visibleColors[i];
      if (isSuperHardModeEnabled && visibleColors.isNotEmpty) {
        final Color topColor = visibleColors.last;
        int firstDifferentIndex = -1;
        for (int j = visibleColors.length - 1; j >= 0; j--) {
          if (visibleColors[j] != topColor) {
            firstDifferentIndex = j;
            break;
          }
        }
        if (i <= firstDifferentIndex) {
          color = const Color(0xFFFFFFFF);
        }
      }

      final double hidden = hiddenAmount(i);
      if (hidden > 0) color = Color.lerp(color, _hiddenWater, hidden)!;

      final double bottomY = levelY(i.toDouble());
      final double topY = levelY(math.min(i + 1.0, liquidHeight));

      final double currentSlosh = (i == maxSegmentsToDraw - 1) ? sloshDisplacement.clamp(-15.0, 15.0) : 0.0;
      final double leftY = topY + currentSlosh;
      final double rightY = topY - currentSlosh;

      final path = Path();
      path.moveTo(0, bottomY);

      if (i == 0) {
        path.lineTo(size.x, bottomY);
      } else {
        path.quadraticBezierTo(size.x / 2, bottomY + 3.5, size.x, bottomY);
      }

      path.lineTo(size.x, rightY);

      if (i == maxSegmentsToDraw - 1) {
        for (double x = size.x; x >= 0; x -= 2) {
          final double t = x / size.x;
          final double targetBaseY = leftY + (rightY - leftY) * t;
          path.lineTo(x, targetBaseY);
        }
      } else {
        path.quadraticBezierTo(size.x / 2, topY + 3.5, 0, topY);
      }

      path.close();

      final Color highlightColor = Color.alphaBlend(Colors.white.withValues(alpha: 0.22), color);
      final Color shadowColor = Color.alphaBlend(Colors.black.withValues(alpha: 0.18), color);

      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [shadowColor, highlightColor, color, shadowColor],
          stops: const [0.0, 0.22, 0.65, 1.0],
        ).createShader(Rect.fromLTRB(0, topY, size.x, bottomY));

      canvas.drawPath(path, paint);

      if (i == maxSegmentsToDraw - 1) {
        _renderLiquidSurface(canvas, color, leftY, rightY);
      }
    }
  }

  /// Top of the liquid seen from slightly above: an ellipse, tilted with the
  /// slosh, so the liquid reads as a cylinder.
  void _renderLiquidSurface(Canvas canvas, Color color, double leftY, double rightY) {
    final double w = size.x;
    final double h = math.min(w * 0.3, 11.0);
    final double cy = (leftY + rightY) / 2;
    canvas.save();
    canvas.translate(w / 2, cy);
    canvas.rotate(math.atan2(rightY - leftY, w));
    final Rect oval = Rect.fromCenter(center: Offset.zero, width: w, height: h);
    final Color top = Color.alphaBlend(Colors.white.withValues(alpha: 0.30), color);
    final Color far = Color.alphaBlend(Colors.black.withValues(alpha: 0.08), color);
    canvas.drawOval(
      oval,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, -h / 2),
          Offset(0, h / 2),
          [far, top],
        ),
    );
    canvas.drawOval(
      oval.deflate(0.6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = Colors.white.withValues(alpha: 0.35),
    );
    canvas.restore();
  }

  /// Soft contact shadow on the shelf.
  void _renderShelfShadow(Canvas canvas) {
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x / 2, size.y - 1.0),
        width: size.x * 1.15,
        height: 7.0,
      ),
      Paint()
        ..color = const Color(0x40704A28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    );
  }

  /// Glass wall, reflections and bottom shine on top of the liquid.
  void _renderGlass3d(Canvas canvas, RRect outer, RRect inner) {
    canvas.save();
    canvas.clipRRect(outer);

    // Inner face of the wall.
    canvas.drawRRect(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = Colors.white.withValues(alpha: 0.55),
    );

    final double w = size.x;
    final double bottomRadius = w / 2;

    // Main highlight streak on the left.
    final double sx = w * 0.17;
    final double sw = math.max(3.0, w * 0.11);
    final Rect streak = Rect.fromLTRB(sx, 9.0, sx + sw, size.y - bottomRadius * 0.75);
    canvas.drawRRect(
      RRect.fromRectAndRadius(streak, Radius.circular(sw / 2)),
      Paint()
        ..shader = ui.Gradient.linear(
          streak.topCenter,
          streak.bottomCenter,
          [
            Colors.white.withValues(alpha: 0.85),
            Colors.white.withValues(alpha: 0.55),
            Colors.white.withValues(alpha: 0.0),
          ],
          const [0.0, 0.7, 1.0],
        ),
    );
    // Small dot under the streak.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(sx, size.y - bottomRadius * 0.62, sw, sw * 1.4),
        Radius.circular(sw / 2),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.45),
    );

    // Thin reflection on the right.
    final Rect right = Rect.fromLTRB(w * 0.78, 12.0, w * 0.78 + 1.8, size.y - bottomRadius);
    canvas.drawRRect(
      RRect.fromRectAndRadius(right, const Radius.circular(1.0)),
      Paint()
        ..shader = ui.Gradient.linear(
          right.topCenter,
          right.bottomCenter,
          [Colors.white.withValues(alpha: 0.6), Colors.white.withValues(alpha: 0.0)],
        ),
    );

    // Shine along the round bottom.
    final Rect bowl = Rect.fromLTWH(w * 0.2, size.y - w * 0.8, w * 0.6, w * 0.65);
    canvas.drawArc(
      bowl,
      math.pi * 0.62,
      math.pi * 0.42,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.55),
    );
    canvas.restore();
  }

  Color get _rimBorderColor => isSelected ? _cafeSelected : _cafeGlassBorder;

  /// Mouth of the tube as a flat glass ring seen from above.
  void _renderRim3d(Canvas canvas) {
    final double w = size.x;
    final Rect lip = Rect.fromCenter(center: Offset(w / 2, 0), width: w + 6.0, height: math.min(10.0, w * 0.3));
    final Rect hole = lip.deflate(3.0);
    canvas.drawOval(lip, Paint()..color = const Color(0xFFFFFBF3));
    // The opening: darker at the back where we look into the tube.
    canvas.drawOval(
      hole,
      Paint()
        ..shader = ui.Gradient.linear(
          hole.topCenter,
          hole.bottomCenter,
          const [Color(0x55A07850), Color(0x15A07850)],
        ),
    );
    canvas.drawOval(
      hole,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = _cafeGlassBorder.withValues(alpha: 0.7),
    );
    canvas.drawOval(
      lip,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 1.6 : 1.4
        ..color = _rimBorderColor,
    );
    // Shine on the front of the lip.
    canvas.drawArc(
      lip.deflate(0.8),
      math.pi * 0.62,
      math.pi * 0.28,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  /// Cylindrical cork that drops into a completed tube.
  void _renderCork3d(Canvas canvas) {
    final double t = Curves.easeOutBack.transform(_capProgress);
    final double alpha = _capProgress.clamp(0.0, 1.0);
    final double drop = (1.0 - t) * -16.0;
    final double w = size.x;
    final double corkW = w + 2.0;
    final double ovalH = math.min(8.0, corkW * 0.26);
    const double top = -14.0;
    const double bottom = 3.0;
    final double left = (w - corkW) / 2;
    final double right = left + corkW;

    const Color base = _cafeCork;
    final Color dark = Color.lerp(base, const Color(0xFF000000), 0.35)!;
    final Color light = Color.lerp(base, const Color(0xFFFFFFFF), 0.35)!;
    Color a(Color c) => c.withValues(alpha: alpha);

    canvas.save();
    canvas.translate(0, drop);

    // Side of the cork.
    final Path side = Path()
      ..moveTo(left, top)
      ..lineTo(left, bottom)
      ..arcTo(Rect.fromLTRB(left, bottom - ovalH / 2, right, bottom + ovalH / 2), math.pi, -math.pi, false)
      ..lineTo(right, top)
      ..close();
    canvas.drawPath(
      side,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(left, 0),
          Offset(right, 0),
          [a(dark), a(light), a(base), a(dark)],
          const [0.0, 0.3, 0.65, 1.0],
        ),
    );
    canvas.drawPath(
      side,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = a(dark),
    );

    // Cork grain.
    final random = math.Random(bubbleSeed + 7);
    final Paint speck = Paint()..color = a(dark.withValues(alpha: 0.45));
    for (int i = 0; i < 6; i++) {
      canvas.drawCircle(
        Offset(left + 2 + random.nextDouble() * (corkW - 4), top + 3 + random.nextDouble() * (bottom - top - 3)),
        0.5 + random.nextDouble() * 0.5,
        speck,
      );
    }

    // Top face.
    final Rect face = Rect.fromLTRB(left, top - ovalH / 2, right, top + ovalH / 2);
    canvas.drawOval(
      face,
      Paint()
        ..shader = ui.Gradient.linear(
          face.topLeft,
          face.bottomRight,
          [a(Color.lerp(light, const Color(0xFFFFFFFF), 0.2)!), a(base)],
        ),
    );
    canvas.drawOval(
      face,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = a(dark),
    );
    canvas.restore();
  }

  void _renderIcons(Canvas canvas) {
    final List<Color> allColors = displayColors;
    final int totalIcons = math.min(displayLevel.floor(), allColors.length);

    final List<Color> visibleColors = allColors.sublist(0, totalIcons);

    for (int i = 0; i < totalIcons; i++) {
      final double bottomY = levelY(i.toDouble());
      final double segmentHeight = bottomY - levelY(i + 1.0);
      final double hidden = hiddenAmount(i);
      if (hidden > 0) {
        _renderHiddenMark(canvas, bottomY - segmentHeight / 2, segmentHeight, hidden);
        // The colour's icon would give the answer away before the fade starts.
        if (hidden > 0.5) continue;
      }

      bool isWhite = false;
      if (isSuperHardModeEnabled && visibleColors.isNotEmpty) {
        final Color topColor = visibleColors.last;
        int firstDifferentIndex = -1;
        for (int j = visibleColors.length - 1; j >= 0; j--) {
          if (visibleColors[j] != topColor) {
            firstDifferentIndex = j;
            break;
          }
        }
        if (i <= firstDifferentIndex) {
          isWhite = true;
        }
      }

      if (isWhite) continue;

      final color = visibleColors[i];
      final double centerY = bottomY - segmentHeight / 2;

      final icon = _getIconForColor(color);
      final codePoint = icon.codePoint;
      final fontFamily = icon.fontFamily ?? 'MaterialIcons';
      final iconColor = AppColors.getIconColorForColor(color);
      final isBlack = iconColor.computeLuminance() < 0.5;

      final maxDiameter = math.min(size.x * 0.85, segmentHeight * 0.85);
      final bgPaint = Paint()
        ..color = (isBlack ? Colors.black : Colors.white).withValues(alpha: 0.18)
        ..style = PaintingStyle.fill;
      
      canvas.drawCircle(Offset(size.x / 2, centerY), maxDiameter / 2, bgPaint);

      final iconSize = maxDiameter * 0.8;
      final textPainter = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: String.fromCharCode(codePoint),
          style: TextStyle(
            fontSize: iconSize,
            fontFamily: fontFamily,
            color: (isBlack ? Colors.black87 : Colors.white).withValues(alpha: 0.85),
          ),
        ),
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          (size.x - textPainter.width) / 2,
          centerY - textPainter.height / 2,
        ),
      );
      textPainter.dispose();
    }
  }

  void _renderHiddenMark(Canvas canvas, double centerY, double segmentHeight, double opacity) {
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: '?',
        style: TextStyle(
          fontFamily: AppColors.font,
          fontSize: math.min(size.x, segmentHeight) * 0.72,
          height: 1.0,
          fontWeight: FontWeight.w700,
          color: _hiddenMark.withValues(alpha: opacity),
        ),
      ),
    )..layout();
    textPainter.paint(
      canvas,
      Offset((size.x - textPainter.width) / 2, centerY - textPainter.height / 2),
    );
    textPainter.dispose();
  }

  void _renderBubbles(Canvas canvas, RRect inner) {
    if (tube.colors.isEmpty || isInstantPouringEnabled || _frozen) return;

    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;

    final double speedMultiplier = isSelected ? 1.8 : 1.0;
    final random = math.Random(bubbleSeed);

    final double totalLiquidHeight = size.y - levelY(displayLevel);

    if (totalLiquidHeight <= 0.0) return;

    for (int i = 0; i < 7; i++) {
      final xRatio = random.nextDouble();
      final yRatio = random.nextDouble();
      final bubbleSize = random.nextDouble() * 2.2 + 1.2;
      final speed = (random.nextInt(2) + 1).toDouble();

      final x = xRatio * size.x + math.sin(time * 2.0 + i) * 1.5;
      double y = size.y - ((yRatio + time * 0.22 * speed * speedMultiplier) % 1.0) * totalLiquidHeight;
      if (y > size.y - totalLiquidHeight && y < size.y) {
        _renderBubble(canvas, Offset(x, y), bubbleSize, inner, paint);
      }
    }
  }

  /// Clips only a bubble that touches the glass: clipping to the round bottom
  /// is what costs most in a frame.
  void _renderBubble(Canvas canvas, Offset center, double radius, RRect inner, Paint paint) {
    final double bowl = inner.blRadiusX;
    final double bowlY = inner.bottom - bowl;
    if (center.dy + radius <= bowlY) {
      final bool isInside =
          center.dx - radius >= inner.left && center.dx + radius <= inner.right;
      if (isInside) {
        canvas.drawCircle(center, radius, paint);
      } else {
        canvas.save();
        canvas.clipRect(inner.outerRect);
        canvas.drawCircle(center, radius, paint);
        canvas.restore();
      }
      return;
    }
    final double distance = (center - Offset(inner.center.dx, bowlY)).distance;
    if (distance + radius <= bowl) {
      canvas.drawCircle(center, radius, paint);
    } else if (distance - radius < bowl || center.dy < bowlY) {
      canvas.save();
      canvas.clipRRect(inner);
      canvas.drawCircle(center, radius, paint);
      canvas.restore();
    }
  }

}

class ActivePourAnimation {
  ActivePourAnimation({
    required this.fromComponent,
    required this.toComponent,
    required this.color,
    required this.pourCount,
    this.duration = 0.65,
  }) {
    fromComponent.outgoingPours.add(this);
    toComponent.incomingPours.add(this);
  }

  final TubeComponent fromComponent;
  final TubeComponent toComponent;
  final Color color;
  final int pourCount;
  final double duration;

  double elapsed = 0.0;
  double _easedProgress = 0.0;

  /// Units of liquid not yet transferred.
  double get remaining => pourCount * (1.0 - _easedProgress);

  void detach() {
    fromComponent.outgoingPours.remove(this);
    toComponent.incomingPours.remove(this);
  }

  bool update(double dt) {
    elapsed += dt;
    final progress = (elapsed / duration).clamp(0.0, 1.0);
    _easedProgress = Curves.easeInOutCubic.transform(progress);
    return elapsed >= duration;
  }
}

class GameParticle {
  GameParticle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.size,
    required this.life,
    required this.maxLife,
    required this.angle,
    required this.spinSpeed,
    required this.isStar,
  });

  Vector2 position;
  Vector2 velocity;
  Color color;
  double size;
  double life;
  double maxLife;
  double angle;
  double spinSpeed;
  bool isStar;
}

class TapRipple {
  TapRipple({
    required this.position,
    required this.radius,
    required this.maxRadius,
    required this.life,
    required this.maxLife,
    required this.color,
  });

  Vector2 position;
  double radius;
  double maxRadius;
  double life;
  double maxLife;
  Color color;
}
