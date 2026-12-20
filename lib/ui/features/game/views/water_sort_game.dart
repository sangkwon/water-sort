import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/events.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/extra_tube_charges.dart';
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
  BlockedTapEvent? _lastSeenBlockedTap;

  void updateState(GameViewModelState newState) {
    final bool levelChanged = _state.level?.levelNumber != newState.level?.levelNumber ||
        _state.randomSeed != newState.randomSeed ||
        _tubes.length != (newState.level?.tubes.length ?? 0);
    final bool needRelayout = levelChanged || _state.tubeSize != newState.tubeSize;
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

        // A tube still receiving liquid celebrates when its last pour lands
        // (see update()), not when the move is committed.
        if (!levelChanged && !isUndo && newTube.isSolved && !oldTube.isSolved && !newTube.isEmpty &&
            _tubes[i].incomingPours.isEmpty) {
          _celebrateTube(_tubes[i]);
        }

        if (isUndo && newTube != oldTube && !_state.isInstantPouringEnabled) {
          _tubes[i].sloshVelocity += 14.0;
        }

        _tubes[i].tube = newTube;
        _tubes[i].isSelected = _state.selectedTubeIndex == i;
        _tubes[i].isSuperHardModeEnabled = _state.isSuperHardModeEnabled;
        _tubes[i].isBlurSolvedTubesEnabled = _state.isBlurSolvedTubesEnabled;
        _tubes[i].isInstantPouringEnabled = _state.isInstantPouringEnabled;
        _tubes[i].isHintSource = _state.hintFromIndex == i;
        _tubes[i].isHintTarget = _state.hintToIndex == i;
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
    if (!comp.tube.isSolved || comp.tube.isEmpty) return;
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
    try {
      _pourPool = await FlameAudio.createPool('pouring.mp3', maxPlayers: 2);
      _tubeCompletePool = await FlameAudio.createPool('tube_complete.mp3', maxPlayers: 2);
      _errorPool = await FlameAudio.createPool('error_beep.mp3', maxPlayers: 2);
    } catch (_) {}
  }

  @override
  void onRemove() {
    _pourPool?.dispose();
    _tubeCompletePool?.dispose();
    _errorPool?.dispose();
    super.onRemove();
  }

  @override
  Color backgroundColor() {
    if (_state.isHolidayModeEnabled ||
        resolveBackgroundImage(_state.customBackgroundImagePath) != null) {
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

    final layout = computeTubeLayout(
      width: containerWidth,
      height: containerHeight,
      tubeCount: tubeCount,
      capacity: level.tubes.first.capacity,
      colorCount: level.colorCount,
      tubeSize: _state.tubeSize,
      isLight: AppColors.isLight,
      extraTubes: _state.extraTubesAdded,
      reservedSlots: ExtraTubeCharges.perLevelLimit,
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
        )
          ..isSuperHardModeEnabled = _state.isSuperHardModeEnabled
          ..isBlurSolvedTubesEnabled = _state.isBlurSolvedTubesEnabled
          ..isInstantPouringEnabled = _state.isInstantPouringEnabled
          ..isHintSource = _state.hintFromIndex == i
          ..isHintTarget = _state.hintToIndex == i
          ..isPourTarget = _state.pourTargetIndices.contains(i);
        _tubes.add(comp);
        add(comp);
      }
    }

    // Rows are left-aligned in a centred grid, so a tube added to the last
    // row lands in its free slot and nothing else moves (#32).
    final double gridWidth =
        layout.columns * bestTubeWidth + (layout.columns - 1) * bestSpacingX;
    final double gridStartX = layout.startX(containerWidth);

    int currentTube = 0;
    _shelfRects.clear();
    for (int r = 0; r < bestRowCounts.length; r++) {
      final countInRow = bestRowCounts[r];
      // Shelves span the whole grid, under free slots too.
      final double rowWidth = gridWidth;
      final double rowStartX = gridStartX;
      final double py = bestStartY + r * (bestTubeHeight + bestSpacingY);
      final double shelfPad = math.max(14.0, bestSpacingX);
      _shelfRects.add(Rect.fromLTWH(
        math.max(4.0, rowStartX - shelfPad),
        py + bestTubeHeight - 3.0,
        math.min(containerWidth - 8.0, rowWidth + shelfPad * 2),
        (bestSpacingY - 4.0).clamp(5.0, 10.0),
      ));

      for (int c = 0; c < countInRow; c++) {
        if (currentTube >= tubeCount) break;
        final double px = rowStartX + c * (bestTubeWidth + bestSpacingX);
        _tubes[currentTube].size = Vector2(bestTubeWidth, bestTubeHeight);
        _tubes[currentTube].originalPosition = Vector2(px, py);
        _tubes[currentTube].position = _tubes[currentTube].originalPosition;
        _tubes[currentTube].angle = 0;
        currentTube++;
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
          final Vector2 center = tube.position + tube.size / 2;
          final double dist = center.distanceTo(tapPos);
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

  /// Wooden shelf under each row of tubes (cafe theme only).
  final List<Rect> _shelfRects = [];
  static final Paint _shelfShadowPaint = Paint()
    ..color = const Color(0x33704A28)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);

  void _renderShelves(Canvas canvas) {
    if (!AppColors.isLight) return;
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

  @override
  void render(Canvas canvas) {
    canvas.save();
    if (_zoom != 1.0 || _pan.x != 0 || _pan.y != 0) {
      final center = size / 2;
      canvas.translate(center.x + _pan.x, center.y + _pan.y);
      canvas.scale(_zoom);
      canvas.translate(-center.x, -center.y);
    }
    _renderShelves(canvas);
    super.render(canvas);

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
  });

  final int index;
  Tube tube;
  bool isSelected;
  bool isSuperHardModeEnabled = false;
  bool isBlurSolvedTubesEnabled = false;
  bool isInstantPouringEnabled = false;
  bool isHintSource = false;
  bool isHintTarget = false;

  /// The selected tube can pour here (#78): drawn as a soft, steady glow.
  bool isPourTarget = false;

  Vector2 originalPosition = Vector2.zero();
  double time = 0.0;
  final int bubbleSeed = math.Random().nextInt(1000000);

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

  bool _wasSelected = false;

  /// 0..1 progress of the "closed lid" shown on a completed tube.
  double _capProgress = 0.0;

  bool get _showsCap =>
      tube.isSolved && !tube.isEmpty && incomingPours.isEmpty && outgoingPours.isEmpty;

  /// 0..1 progress of the "frozen" look (Frost Solved Tubes setting). It
  /// starts only once the liquid has landed and the lid has closed, so the
  /// tube visibly fills first and then freezes.
  double _frostProgress = 0.0;
  static const double _frostDuration = 0.5;

  double sloshDisplacement = 0.0;
  double sloshVelocity = 0.0;

  /// Remaining time of the "no" shake played when a tap is refused.
  double _shakeTime = 0.0;
  static const double _shakeDuration = 0.35;

  void shake() => _shakeTime = _shakeDuration;
  ui.Picture? _frostPicture;
  double _frostW = 0.0;
  double _frostH = 0.0;

  static final Paint _tubeBgPaint = Paint()
    ..color = const Color(0xFF16161C).withValues(alpha: 0.85)
    ..style = PaintingStyle.fill;
  static final Paint _borderPaint = Paint()..style = PaintingStyle.stroke;
  static final Paint _glowPaint = Paint()
    ..style = PaintingStyle.stroke
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0);
  static final Paint _rimPaint = Paint()
    ..color = const Color(0xFF1F1F28)
    ..style = PaintingStyle.fill;
  static final Paint _rimBorderPaint = Paint()..style = PaintingStyle.stroke;

  // Cafe theme glass / cork colours.
  static const Color _cafeGlassBorder = Color(0xFFC4A57F);
  static const Color _cafeSelected = Color(0xFF4E9A35);
  static const Color _cafeCork = Color(0xFFC28A55);
  static const Color _pourTargetColor = Color(0xFF66BB6A);

  @override
  void onRemove() {
    _frostPicture?.dispose();
    _frostPicture = null;
    super.onRemove();
  }

  @override
  void update(double dt) {
    final double clampedDt = dt.clamp(0.0, 0.033);
    super.update(clampedDt);
    time += clampedDt;

    if (_showsCap) {
      _capProgress = isInstantPouringEnabled ? 1.0 : math.min(1.0, _capProgress + clampedDt / 0.35);
    } else {
      _capProgress = 0.0;
    }

    if (isBlurSolvedTubesEnabled && _showsCap) {
      if (isInstantPouringEnabled) {
        _frostProgress = 1.0;
      } else if (_capProgress >= 1.0) {
        _frostProgress = math.min(1.0, _frostProgress + clampedDt / _frostDuration);
      }
    } else {
      _frostProgress = 0.0;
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
    } else if (isHintSource) {
      position.y = originalPosition.y - 14 + 2.5 * math.sin(time * 6.0);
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
    final double borderWidth = AppColors.isLight ? 2.4 : 1.8;
    // Cafe theme draws the tube as a 3D glass cylinder (#53).
    final bool glass3d = AppColors.isLight;
    // Liquid sits inside the glass wall, so the wall thickness shows.
    final double innerInset = glass3d ? 3.6 : borderWidth;

    if (glass3d) _renderShelfShadow(canvas);

    final RRect outerRRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(0, 0, size.x, size.y),
      bottomLeft: Radius.circular(bottomRadius),
      bottomRight: Radius.circular(bottomRadius),
      topLeft: const Radius.circular(topRadius),
      topRight: const Radius.circular(topRadius),
    );
    if (glass3d) {
      // Glass cylinder: edges darker than the middle.
      _tubeBgPaint.shader = ui.Gradient.linear(
        Offset.zero,
        Offset(size.x, 0),
        const [Color(0x99E9DCC8), Color(0x66FFFFFF), Color(0x80FFFFFF), Color(0xA0E2D2BA)],
        const [0.0, 0.3, 0.7, 1.0],
      );
    } else {
      _tubeBgPaint
        ..shader = null
        ..color = AppColors.isLight
            ? const Color(0xFFFFFFFF).withValues(alpha: 0.55)
            : const Color(0xFF16161C).withValues(alpha: 0.85);
    }
    canvas.drawRRect(outerRRect, _tubeBgPaint);

    final RRect innerRRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(innerInset, innerInset, size.x - innerInset * 2, size.y - innerInset * 2),
      bottomLeft: Radius.circular(bottomRadius - innerInset),
      bottomRight: Radius.circular(bottomRadius - innerInset),
      topLeft: Radius.circular(math.max(0.0, topRadius - innerInset)),
      topRight: Radius.circular(math.max(0.0, topRadius - innerInset)),
    );
    canvas.save();
    canvas.clipRRect(innerRRect);

    _renderLiquid(canvas);
    if (_frostProgress <= 0.0) {
      _renderIcons(canvas);
    } else if (_frostProgress < 1.0) {
      // Icons fade out as the tube freezes.
      canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, 1.0 - _frostProgress));
      _renderIcons(canvas);
      canvas.restore();
    }
    _renderBubbles(canvas);
    if (!glass3d) _renderHighlights(canvas);

    if (_frostProgress >= 1.0) {
      _renderIceFrostOverlay(canvas);
    } else if (_frostProgress > 0.0) {
      canvas.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, _frostProgress));
      _renderIceFrostOverlay(canvas);
      canvas.restore();
    }

    canvas.restore();

    if (glass3d) _renderGlass3d(canvas, outerRRect, innerRRect);

    final glowBorderWidth = isSelected || isHintSource || isHintTarget ? 2.8 : borderWidth;
    final Color idleBorder = AppColors.isLight ? _cafeGlassBorder : const Color(0xFF2E2E38);
    if (isSelected && AppColors.isLight) {
      _borderPaint
        ..color = _cafeSelected
        ..strokeWidth = 3.0;
    } else if (isSelected) {
      _borderPaint
        ..color = isInstantPouringEnabled
            ? const Color(0xFF00FFCC)
            : Color.fromARGB(
                255,
                (128 + 127 * math.sin(time * 5.0)).round(),
                255,
                (200 + 55 * math.sin(time * 5.0)).round(),
              )
        ..strokeWidth = glowBorderWidth;
    } else if (isHintSource) {
      _borderPaint
        ..color = const Color(0xFFFFB300)
        ..strokeWidth = glowBorderWidth;
    } else if (isHintTarget) {
      _borderPaint
        ..color = const Color(0xFF4CAF50)
        ..strokeWidth = glowBorderWidth;
    } else if (_capProgress > 0) {
      // Completed tube: tint the outline with its color.
      _borderPaint
        ..color = Color.lerp(idleBorder, tube.colors.first, _capProgress)!
        ..strokeWidth = 2.4;
    } else {
      _borderPaint
        ..color = idleBorder
        ..strokeWidth = glowBorderWidth;
    }

    if (isSelected) {
      _glowPaint
        ..color = (AppColors.isLight ? _cafeSelected : const Color(0xFF00FFCC)).withValues(
            alpha: isInstantPouringEnabled
                ? 0.35
                : 0.35 + 0.15 * math.sin(time * 5.0))
        ..strokeWidth = glowBorderWidth + 4.0;
      canvas.drawRRect(outerRRect, _glowPaint);
    } else if (isHintSource || isHintTarget) {
      final hintColor = isHintSource ? const Color(0xFFFFB300) : const Color(0xFF4CAF50);
      _glowPaint
        ..color = hintColor.withValues(
            alpha: 0.35 + 0.15 * math.sin(time * 5.0))
        ..strokeWidth = glowBorderWidth + 4.0;
      canvas.drawRRect(outerRRect, _glowPaint);
    } else if (isPourTarget) {
      _glowPaint
        ..color = _pourTargetColor.withValues(alpha: AppColors.isLight ? 0.30 : 0.22)
        ..strokeWidth = borderWidth + 4.0;
      canvas.drawRRect(outerRRect, _glowPaint);
      _borderPaint.color = Color.lerp(_borderPaint.color, _pourTargetColor, 0.55)!;
    }

    canvas.drawRRect(outerRRect, _borderPaint);

    if (_capProgress > 0) {
      glass3d ? _renderCork3d(canvas) : _renderCap(canvas);
    } else {
      glass3d ? _renderRim3d(canvas) : _renderRim(canvas);
    }

    _renderHintArrow(canvas);
  }

  /// Closed lid on a completed tube: drops onto the mouth as it completes.
  void _renderCap(Canvas canvas) {
    final double t = Curves.easeOutBack.transform(_capProgress);
    final Color base = AppColors.isLight ? _cafeCork : tube.colors.first;
    final Color dark = Color.lerp(base, const Color(0xFF000000), 0.45)!;
    final Color light = Color.lerp(base, const Color(0xFFFFFFFF), 0.45)!;
    final double alpha = _capProgress.clamp(0.0, 1.0);
    final double drop = (1.0 - t) * -16.0;
    const double capH = 11.0;
    final double plugW = size.x - 6.0;

    canvas.save();
    canvas.translate(0, drop);

    // Plug sitting inside the mouth.
    final plug = RRect.fromRectAndRadius(
      Rect.fromLTWH((size.x - plugW) / 2, 0, plugW, 6.0),
      const Radius.circular(1.5),
    );
    canvas.drawRRect(plug, Paint()..color = dark.withValues(alpha: alpha));

    // Lid on top of the rim.
    final lid = RRect.fromRectAndRadius(
      Rect.fromLTRB(-3.5, -capH + 1.0, size.x + 3.5, 2.5),
      const Radius.circular(4.0),
    );
    canvas.drawRRect(
      lid,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, -capH + 1.0),
          const Offset(0, 2.5),
          [light.withValues(alpha: alpha), base.withValues(alpha: alpha), dark.withValues(alpha: alpha)],
          [0.0, 0.45, 1.0],
        ),
    );
    canvas.drawRRect(
      lid,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = dark.withValues(alpha: alpha),
    );
    // Shine.
    canvas.drawLine(
      Offset(1.0, -capH + 4.0),
      Offset(size.x * 0.45, -capH + 4.0),
      Paint()
        ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.55 * alpha)
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  void _renderRim(Canvas canvas) {
    _rimPaint.color =
        AppColors.isLight ? const Color(0xFFFFFBF3) : const Color(0xFF1F1F28);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(-2, -2.5, size.x + 2, 2.5),
        const Radius.circular(2.5),
      ),
      _rimPaint,
    );

    final rimBorderPaint = _rimBorderPaint
      ..color = isSelected
          ? (AppColors.isLight ? _cafeSelected : const Color(0xFF00FFCC))
          : isHintSource
              ? const Color(0xFFFFB300)
              : isHintTarget
                  ? const Color(0xFF4CAF50)
                  : (AppColors.isLight ? _cafeGlassBorder : const Color(0xFF383845))
      ..strokeWidth = isSelected || isHintSource || isHintTarget
          ? 1.5
          : (AppColors.isLight ? 1.6 : 1.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(-2, -2.5, size.x + 2, 2.5),
        const Radius.circular(2.5),
      ),
      rimBorderPaint,
    );
  }

  void _renderHintArrow(Canvas canvas) {
    if (isHintSource) {
      final pulse = math.sin(time * 6.0);
      final arrowPaint = Paint()
        ..color = const Color(0xFFFFB300)
        ..style = PaintingStyle.fill;
      final arrowPath = Path()
        ..moveTo(size.x / 2, -6.0 + pulse * 2.0)
        ..lineTo(size.x / 2 - 5.5, -14.0 + pulse * 2.0)
        ..lineTo(size.x / 2 + 5.5, -14.0 + pulse * 2.0)
        ..close();
      canvas.drawPath(arrowPath, arrowPaint);
    } else if (isHintTarget) {
      final pulse = math.sin(time * 6.0);
      final arrowPaint = Paint()
        ..color = const Color(0xFF4CAF50)
        ..style = PaintingStyle.fill;
      final arrowPath = Path()
        ..moveTo(size.x / 2, -6.0 - pulse * 2.0)
        ..lineTo(size.x / 2 - 5.5, -14.0 - pulse * 2.0)
        ..lineTo(size.x / 2 + 5.5, -14.0 - pulse * 2.0)
        ..close();
      canvas.drawPath(arrowPath, arrowPaint);
    }
  }

  void _renderLiquid(Canvas canvas) {
    final double segmentHeight = (size.y - 12) / tube.capacity;

    final List<Color> allColors = displayColors;
    final double liquidHeight = displayLevel;

    if (liquidHeight <= 0.0) return;

    final int maxSegmentsToDraw = math.min(liquidHeight.ceil(), allColors.length);
    if (maxSegmentsToDraw <= 0) return;

    final List<Color> visibleColors = allColors.sublist(0, maxSegmentsToDraw);

    for (int i = 0; i < maxSegmentsToDraw; i++) {
      Color color = visibleColors[i];
      if (_frostProgress > 0.0) {
        // Subtle frosted icy tint keeping underlying liquid colors vibrant
        color = Color.alphaBlend(
            const Color(0x38E0F7FA).withValues(alpha: (0x38 / 255) * _frostProgress), color);
      } else if (isSuperHardModeEnabled && visibleColors.isNotEmpty) {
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

      double heightFactor = 1.0;
      if (i >= liquidHeight - 1 && i < liquidHeight) {
        heightFactor = liquidHeight - i;
      }

      if (heightFactor <= 0.0) continue;

      double bottomY = size.y - (i * segmentHeight);
      double topY = bottomY - (segmentHeight * heightFactor);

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
        if (isInstantPouringEnabled || AppColors.isLight) {
          for (double x = size.x; x >= 0; x -= 2) {
            final double t = x / size.x;
            final double targetBaseY = leftY + (rightY - leftY) * t;
            path.lineTo(x, targetBaseY);
          }
        } else {
          final double amplitude = isSelected ? 3.5 : 2.0;
          for (double x = size.x; x >= 0; x -= 2) {
            final double t = x / size.x;
            final double targetBaseY = leftY + (rightY - leftY) * t;
            final double waveY = targetBaseY +
                math.sin((x / size.x * 2.0 * math.pi) + (time * 5.0)) * amplitude +
                math.cos((x / size.x * 4.0 * math.pi) - (time * 2.5)) * (amplitude * 0.4);
            path.lineTo(x, waveY);
          }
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

      if (AppColors.isLight && i == maxSegmentsToDraw - 1) {
        _renderLiquidSurface(canvas, color, leftY, rightY);
      }
    }
  }

  /// Top of the liquid seen from slightly above: an ellipse, tilted with the
  /// slosh, so the liquid reads as a cylinder (Cafe theme).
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

  /// Soft contact shadow on the shelf; stays on the shelf when the tube lifts.
  void _renderShelfShadow(Canvas canvas) {
    final double dx = originalPosition.x - position.x;
    final double dy = originalPosition.y - position.y;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.x / 2 + dx, size.y - 1.0 + dy),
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

  Color get _rimBorderColor => isSelected
      ? _cafeSelected
      : isHintSource
          ? const Color(0xFFFFB300)
          : isHintTarget
              ? const Color(0xFF4CAF50)
              : _cafeGlassBorder;

  /// Mouth of the tube as a flat glass ring seen from above (Cafe theme).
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
        ..strokeWidth = isSelected || isHintSource || isHintTarget ? 1.6 : 1.4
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

  /// Cylindrical cork that drops into a completed tube (Cafe theme).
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
    final double segmentHeight = (size.y - 12) / tube.capacity;

    final List<Color> allColors = displayColors;
    final int totalIcons = math.min(displayLevel.floor(), allColors.length);

    final List<Color> visibleColors = allColors.sublist(0, totalIcons);

    for (int i = 0; i < totalIcons; i++) {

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
      final double bottomY = size.y - (i * segmentHeight);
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
    }
  }

  void _renderBubbles(Canvas canvas) {
    if (tube.colors.isEmpty || isInstantPouringEnabled) return;

    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;

    final double speedMultiplier = isSelected ? 1.8 : 1.0;
    final random = math.Random(bubbleSeed);

    final double totalLiquidHeight = (displayLevel / tube.capacity) * (size.y - 12);

    if (totalLiquidHeight <= 0.0) return;

    for (int i = 0; i < 7; i++) {
      final xRatio = random.nextDouble();
      final yRatio = random.nextDouble();
      final bubbleSize = random.nextDouble() * 2.2 + 1.2;
      final speed = (random.nextInt(2) + 1).toDouble();

      final x = xRatio * size.x + math.sin(time * 2.0 + i) * 1.5;
      double y = size.y - ((yRatio + time * 0.22 * speed * speedMultiplier) % 1.0) * totalLiquidHeight;
      if (y > size.y - totalLiquidHeight && y < size.y) {
        canvas.drawCircle(Offset(x, y), bubbleSize, paint);
      }
    }
  }

  void _renderHighlights(Canvas canvas) {
    final sheenPaint1 = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.white.withValues(alpha: 0.3),
          Colors.white.withValues(alpha: 0.08),
          Colors.white.withValues(alpha: 0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(3.5, 4, 8, size.y - 8));
    canvas.drawRect(Rect.fromLTWH(3.5, 4, 8, size.y - 8), sheenPaint1);

    final sheenPaint2 = Paint()..color = Colors.white.withValues(alpha: 0.08);
    canvas.drawRect(Rect.fromLTWH(size.x - 5.5, 4, 2.5, size.y - 8), sheenPaint2);
  }

  void _renderIceFrostOverlay(Canvas outerCanvas) {
    if (_frostPicture == null || _frostW != size.x || _frostH != size.y) {
      _frostPicture?.dispose();
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      _paintIceFrostOverlay(canvas);
      _frostPicture = recorder.endRecording();
      _frostW = size.x;
      _frostH = size.y;
    }
    outerCanvas.drawPicture(_frostPicture!);
  }

  void _paintIceFrostOverlay(Canvas canvas) {
    // 1. Frosted ice glass depth gradient & specular sheen
    final glassIcePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0x66E0F7FA),
          const Color(0x2280DEEA),
          const Color(0x88B2EBF2),
          const Color(0x44E0F7FA),
        ],
        stops: const [0.0, 0.35, 0.7, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), glassIcePaint);

    // 2. Realistic Procedural Ice Crack Patterns
    final crackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;

    final crackGlowPaint = Paint()
      ..color = const Color(0xFFE0F7FA).withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.0);

    final random = math.Random(bubbleSeed + 101);

    for (int i = 0; i < 4; i++) {
      final startX = random.nextDouble() * (size.x - 12) + 6;
      final startY = random.nextDouble() * (size.y - 20) + 10;
      final Path crackPath = Path()..moveTo(startX, startY);

      double cx = startX;
      double cy = startY;
      int branches = random.nextInt(3) + 3;

      for (int b = 0; b < branches; b++) {
        final angle = (random.nextDouble() * math.pi * 2);
        final len = random.nextDouble() * 12.0 + 8.0;
        cx += math.cos(angle) * len;
        cy += math.sin(angle) * len;
        cx = cx.clamp(4.0, size.x - 4.0);
        cy = cy.clamp(4.0, size.y - 4.0);
        crackPath.lineTo(cx, cy);

        // Sub-branch crack
        if (random.nextBool()) {
          final subAngle = angle + (random.nextBool() ? 0.6 : -0.6);
          final subLen = len * 0.6;
          final subX = (cx + math.cos(subAngle) * subLen).clamp(4.0, size.x - 4.0);
          final subY = (cy + math.sin(subAngle) * subLen).clamp(4.0, size.y - 4.0);
          crackPath.moveTo(cx, cy);
          crackPath.lineTo(subX, subY);
          crackPath.moveTo(cx, cy);
        }
      }

      canvas.drawPath(crackPath, crackGlowPaint);
      canvas.drawPath(crackPath, crackPaint);
    }

    // 3. Corner & Edge Ice Vignette (Frosted Rim Crystallization)
    final vignettePaint = Paint()
      ..shader = RadialGradient(
        center: Alignment.center,
        radius: 0.85,
        colors: [
          Colors.transparent,
          const Color(0x40E0F7FA),
          const Color(0xBA80DEEA),
        ],
        stops: const [0.55, 0.82, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.x, size.y), vignettePaint);

    // 4. Fine Frost Crystal Sparkles (Star/Hexagon Points)
    final sparklePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    final glowSparklePaint = Paint()
      ..color = const Color(0xFF80DEEA).withValues(alpha: 0.6)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);

    for (int i = 0; i < 7; i++) {
      final sx = random.nextDouble() * (size.x - 10) + 5;
      final sy = random.nextDouble() * (size.y - 14) + 7;
      final radius = random.nextDouble() * 1.8 + 1.0;

      canvas.drawCircle(Offset(sx, sy), radius + 1.5, glowSparklePaint);
      canvas.drawCircle(Offset(sx, sy), radius, sparklePaint);

      // Star cross flare
      final Path flarePath = Path()
        ..moveTo(sx - radius * 2.5, sy)
        ..lineTo(sx + radius * 2.5, sy)
        ..moveTo(sx, sy - radius * 2.5)
        ..lineTo(sx, sy + radius * 2.5);
      final flarePaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;
      canvas.drawPath(flarePath, flarePaint);
    }

    // 5. Elegant Frosted Glass Sheen Stripe
    final sheenPath = Path()
      ..moveTo(2, 0)
      ..lineTo(size.x * 0.45, 0)
      ..lineTo(0, size.y * 0.8)
      ..close();
    final sheenPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.45),
          Colors.white.withValues(alpha: 0.05),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.x, size.y));
    canvas.drawPath(sheenPath, sheenPaint);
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
