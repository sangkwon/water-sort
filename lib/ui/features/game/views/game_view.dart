import 'dart:async';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flame/game.dart';
import 'package:flame_audio/flame_audio.dart';

import 'package:watersort/ui/core/wide_screen.dart';
import 'package:watersort/domain/models/daily_puzzle.dart';
import 'package:watersort/domain/models/extra_tube_charges.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
import 'package:watersort/ui/core/widgets/tangible_button.dart';
import 'package:watersort/ui/features/daily/daily_widgets.dart';
import 'package:watersort/ui/features/game/view_models/game_view_model.dart';
import 'package:watersort/ui/providers.dart';
import 'package:watersort/ui/features/game/views/water_sort_game.dart';

class GameView extends ConsumerStatefulWidget {
  const GameView({
    super.key,
    required this.levelNumber,
    this.isRandom = false,
    this.randomDifficulty = 'Easy',
    this.randomColorCount,
    this.randomCapacity,
    this.randomSeed,
    this.randomIce = false,
    this.randomCover = false,
    this.randomHiddenWater = false,
    this.dailyDate,
  });

  /// Opens the daily puzzle of [dateKey] (YYYYMMDD, #76).
  const GameView.daily({super.key, required int dateKey})
      : levelNumber = 0,
        isRandom = false,
        randomDifficulty = 'Easy',
        randomColorCount = null,
        randomCapacity = null,
        randomSeed = null,
        randomIce = false,
        randomCover = false,
        randomHiddenWater = false,
        dailyDate = dateKey;

  final int levelNumber;
  final bool isRandom;
  final String randomDifficulty;
  final int? randomColorCount;
  final int? randomCapacity;
  final int? randomSeed;

  /// Special rules of the random puzzle (#143, #146).
  final bool randomIce;
  final bool randomCover;
  final bool randomHiddenWater;

  /// YYYYMMDD of the daily puzzle to open, or null.
  final int? dailyDate;

  /// The game "Continue" should open: the unfinished game saved last
  /// (a selected level or a random puzzle), or [currentLevel] if none (#36).
  static GameView continueFrom(
    Map<dynamic, dynamic>? saved, {
    required int currentLevel,
  }) {
    if (saved != null && saved['tubes'] is List) {
      if (saved['isRandomMode'] == true && saved['randomDifficulty'] is String) {
        return GameView(
          levelNumber: saved['levelNumber'] as int? ?? 0,
          isRandom: true,
          randomDifficulty: saved['randomDifficulty'] as String,
          randomColorCount: saved['randomColorCount'] as int?,
          randomCapacity: saved['randomCapacity'] as int?,
          randomSeed: saved['randomSeed'] as int?,
          randomIce: saved['randomIce'] == true,
          randomCover: saved['randomCover'] == true,
          randomHiddenWater: saved['randomHiddenWater'] == true,
        );
      }
      final level = saved['levelNumber'];
      if (saved['isRandomMode'] == false && level is int && level >= 1) {
        return GameView(levelNumber: level);
      }
    }
    return GameView(levelNumber: currentLevel);
  }

  @override
  ConsumerState<GameView> createState() => _GameViewState();
}

class _GameViewState extends ConsumerState<GameView> {
  WaterSortGame? _game;
  Timer? _chargeTicker;

  @override
  void initState() {
    super.initState();
    // Add-tube charges refill over time; keep the counter/countdown fresh.
    _chargeTicker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) ref.read(gameViewModelProvider.notifier).refreshExtraTubeCharges();
    });
    Future.microtask(() {
      if (widget.dailyDate != null) {
        ref.read(gameViewModelProvider.notifier).loadDailyPuzzle(widget.dailyDate!);
      } else if (widget.isRandom) {
        ref
            .read(gameViewModelProvider.notifier)
            .loadRandomLevel(
              widget.randomDifficulty,
              colorCount: widget.randomColorCount,
              capacity: widget.randomCapacity,
              seed: widget.randomSeed,
              ice: widget.randomIce,
              cover: widget.randomCover,
              hiddenWater: widget.randomHiddenWater,
            );
      } else {
        ref.read(gameViewModelProvider.notifier).loadLevel(widget.levelNumber);
      }
    });
  }

  @override
  void dispose() {
    _chargeTicker?.cancel();
    super.dispose();
  }

  String _formatWait(AppLocalizations l10n, Duration? wait) {
    final minutes = ((wait ?? Duration.zero).inSeconds / 60).ceil().clamp(1, 60);
    return l10n.minutesShort(minutes);
  }

  void _onAddTubePressed() {
    final notifier = ref.read(gameViewModelProvider.notifier);
    notifier.refreshExtraTubeCharges();
    if (ref.read(gameViewModelProvider).canAddTube) {
      _showAddTubeConfirmationDialog();
    } else {
      _showAddTubeUnavailable();
    }
  }

  void _showAddTubeUnavailable() {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.read(gameViewModelProvider);
    if (state.isComplete || state.level == null) return;
    final message = state.isExtraTubeLimitReached
        ? l10n.extraTubeLimitReached(ExtraTubeCharges.perLevelLimit)
        : l10n.noTubeCharges(_formatWait(l10n, state.nextExtraTubeIn));
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  Widget _buildAddTubeButton(GameViewModelState state) {
    final l10n = AppLocalizations.of(context)!;
    final enabled = state.canAddTube;
    final color = enabled ? Colors.white : AppColors.subtext;
    final wait = state.extraTubeCharges < ExtraTubeCharges.max ? state.nextExtraTubeIn : null;

    return GestureDetector(
      onTap: _onAddTubePressed,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: enabled ? AppColors.accent : AppColors.border,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: enabled ? AppColors.accentDark : AppColors.borderStrong,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        // Compact (issue #29): the recharge countdown sits under the bottle
        // icons instead of beside them, so the button stays narrow.
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add_rounded, size: 16, color: color),
            const SizedBox(width: 2),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // One small bottle per charge slot: filled = available, faded = recharging.
                    for (int i = 0; i < ExtraTubeCharges.max; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1),
                        child: CustomPaint(
                          size: const Size(6, 15),
                          painter: _ChargeBottlePainter(
                            available: i < state.extraTubeCharges,
                            color: color,
                            emptyColor: color.withValues(alpha: enabled ? 0.35 : 0.3),
                          ),
                        ),
                      ),
                  ],
                ),
                if (wait != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Text(
                      _formatWait(l10n, wait),
                      style: TextStyle(
                        fontFamily: AppColors.font,
                        fontSize: 10,
                        height: 1.0,
                        fontWeight: FontWeight.w700,
                        color: color,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _waitForPoursToFinish() async {
    // Upper bound so a dialog is never blocked by a stuck animation.
    for (int i = 0; i < 40; i++) {
      if (!mounted || !(_game?.hasActivePours ?? false)) return;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    ref.watch(
      gameViewModelProvider.select(
        (s) => (
          s.level,
          s.isLoading,
          s.error,
          s.isComplete,
          s.isStuck,
          s.moveCount,
          s.selectedTubeIndex,
          s.isSolving,
          s.isHintHelperEnabled,
          s.isSolvabilityIndicatorEnabled,
          s.moveHistory.length,
          s.extraTubeCharges,
          s.nextExtraTubeIn,
          s.extraTubesAdded,
          s.hintsUsed,
        ),
      ),
    );
    final state = ref.read(gameViewModelProvider);
    if (state.level != null && _game == null) {
      _game = WaterSortGame(
        initialState: state,
        onTubeTap: (index) {
          ref.read(gameViewModelProvider.notifier).selectTube(index);
        },
      );
    }

    ref.listen<GameViewModelState>(gameViewModelProvider, (prev, next) {
      if (_game != null &&
          next.level != null &&
          (!identical(prev?.level, next.level) ||
              prev?.selectedTubeIndex != next.selectedTubeIndex ||
              !identical(prev?.lastPour, next.lastPour) ||
              !identical(prev?.lastBlockedTap, next.lastBlockedTap) ||
              prev?.isComplete != next.isComplete ||
              prev?.isInstantPouringEnabled != next.isInstantPouringEnabled ||
              prev?.isSoundEffectsEnabled != next.isSoundEffectsEnabled)) {
        _game!.updateState(next);
      }
      if (next.isComplete && !(prev?.isComplete ?? false)) {
        if (!next.isInstantPouringEnabled) {
          // The final move is committed instantly; let its pour animation
          // (and any others still in flight) finish before celebrating.
          _waitForPoursToFinish().then((_) => Future.delayed(const Duration(milliseconds: 500))).then((_) {
            if (!mounted) return;
            final currentState = ref.read(gameViewModelProvider);
            if (!currentState.isComplete) return;
            if (currentState.isSoundEffectsEnabled) {
              _playLevelCompleteSound();
            }
            _showCompleteDialog();
          });
        } else {
          _showCompleteDialog();
        }
      }
    });

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 16 + WideScreen.margin(context),
                vertical: 8,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.border,
                    width: 1.2,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: EdgeInsets.all(4.0),
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                          color: AppColors.headingWhite,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: _HudTitle(levelNumber: widget.levelNumber),
                      ),
                    ),
                    GestureDetector(
                      onTap: _showRestartConfirmationDialog,
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: EdgeInsets.all(4.0),
                        child: Icon(
                          Icons.refresh_rounded,
                          size: 20,
                          color: AppColors.headingWhite,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : state.error != null
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.error!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => ref
                                .read(gameViewModelProvider.notifier)
                                .resetLevel(),
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    )
                  : _buildGame(state),
            ),
            _buildBottomBar(state),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(GameViewModelState state) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.symmetric(
                horizontal: 16 + WideScreen.margin(context),
                vertical: 8,
              ),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.border,
            width: 1.2,
          ),
        ),
        // Bigger text (the app's 1.15x on top of the device font size),
        // more move digits or the hint button can make the row wider
        // than the screen. Lay it out at full width as usual, and only when
        // its content is wider than that scale the whole bar down to fit.
        child: LayoutBuilder(
          builder: (context, constraints) => FittedBox(
            fit: BoxFit.scaleDown,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: state.canUndo
                  ? () => ref
                        .read(gameViewModelProvider.notifier)
                        .undoMove()
                  : null,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.undo_rounded,
                      size: 18,
                      color: state.canUndo
                          ? AppColors.accent
                          : AppColors.subtext.withValues(alpha: 0.35),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.undo,
                      style: TextStyle(
                        fontFamily: AppColors.font,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: state.canUndo
                            ? AppColors.accent
                            : AppColors.subtext.withValues(alpha: 0.35),
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // The gaps stay when the row is scaled down to fit.
            const SizedBox(width: 8),
            _buildAddTubeButton(state),
            const SizedBox(width: 8),
            _buildMoves(state, l10n),
            if (state.isHintHelperEnabled) ...[
              const SizedBox(width: 8),
              _buildHintButton(state, l10n),
            ],
          ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The move count, with the stars still within reach and the most moves that
  /// keep them right below it (#172), so the bar gets no wider.
  Widget _buildMoves(GameViewModelState state, AppLocalizations l10n) {
    final stars = state.earnedStars;
    final limit = state.starMoveLimit;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.moves,
              style: TextStyle(
                fontFamily: AppColors.font,
                fontSize: 13,
                height: 1.1,
                fontWeight: FontWeight.w700,
                color: AppColors.subtext,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '${state.moveCount}',
              style: TextStyle(
                fontFamily: AppColors.font,
                fontSize: 18,
                height: 1.1,
                fontWeight: FontWeight.w900,
                color: AppColors.headingWhite,
              ),
            ),
          ],
        ),
        if (state.level != null)
          Stack(
            alignment: Alignment.center,
            children: [
              // Holds the room of the full target: the bar scales to its width,
              // so the board would resize when the limit goes away.
              Visibility(
                visible: false,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: _buildStarTarget(0, l10n.starMoveLimit(state.level!.optimalMoves)),
              ),
              KeyedSubtree(
                key: const Key('star_target'),
                child: _buildStarTarget(stars, limit == null ? null : l10n.starMoveLimit(limit)),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildStarTarget(int stars, String? limit) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < 3; i++)
          Icon(
            i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
            size: 13,
            color: i < stars ? AppColors.accent : AppColors.borderStrong,
          ),
        if (limit != null) ...[
          const SizedBox(width: 3),
          Text(
            limit,
            style: TextStyle(
              fontFamily: AppColors.font,
              fontSize: 12,
              height: 1.0,
              fontWeight: FontWeight.w700,
              color: AppColors.subtext,
            ),
          ),
        ],
      ],
    );
  }

  Color _hintButtonColor(GameViewModelState state) {
    if (!state.isSolvabilityIndicatorEnabled) {
      return const Color(0xFFFFB300);
    }
    if (state.isStuck) {
      return const Color(0xFFDC2626);
    }
    return const Color(0xFF16A34A);
  }

  Widget _buildHintButton(GameViewModelState state, AppLocalizations l10n) {
    final hintColor = _hintButtonColor(state);
    return GestureDetector(
      onTap: state.isSolving
          ? null
          : () async {
              final success = await ref
                  .read(gameViewModelProvider.notifier)
                  .showHint();
              if (!mounted) return;
              if (!success) {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.noSolutionPossible),
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (state.isSolving)
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: hintColor,
                ),
              )
            else
              Icon(
                Icons.lightbulb_rounded,
                size: 18,
                color: hintColor,
              ),
            const SizedBox(width: 6),
            Text(
              l10n.hint,
              style: TextStyle(
                fontFamily: AppColors.font,
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: hintColor,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGame(GameViewModelState state) {
    final level = state.level;
    if (level == null) return const SizedBox.shrink();

    return _game != null
        ? RepaintBoundary(child: GameWidget(game: _game!))
        : const SizedBox.shrink();
  }

  /// Low-latency players (what FlameAudio.play uses) never report completion
  /// on Android, so the player and its per-frame position updater would live
  /// forever. Dispose it once the ~2 s clip is over.
  Future<void> _playLevelCompleteSound() async {
    try {
      final player = await FlameAudio.play('level_complete.mp3');
      Future<void>.delayed(const Duration(seconds: 3), () => player.dispose());
    } catch (_) {}
  }

  void _showCompleteDialog() {
    if (ref.read(gameViewModelProvider).isDailyMode) {
      _showDailyCompleteDialog();
      return;
    }
    final state = ref.read(gameViewModelProvider);
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.surface, width: 1.0),
        ),
        child: SingleChildScrollView(
          child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  final filledStars = state.earnedStars;
                  final isFilled = index < filledStars;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      Icons.star_rounded,
                      color: isFilled
                          ? AppColors.accent
                          : AppColors.border,
                      size: index == 1 ? 54 : 44,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.levelComplete,
                style: TextStyle(
                  fontFamily: AppColors.font,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: AppColors.headingWhite,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                state.isRandomMode
                    ? l10n.levelCompleteRandomDesc(state.randomDifficulty ?? '', state.moveCount)
                    : l10n.levelCompleteDesc(widget.levelNumber, state.moveCount),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppColors.font,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.subtext,
                  height: 1.2,
                ),
              ),
              ..._buildStarReasons(state, l10n),
              const SizedBox(height: 28),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TangibleButton(
                    text: state.isRandomMode ? l10n.playAgain : l10n.nextLevel,
                    height: 50,
                    onPressed: () async {
                      final notifier = ref.read(gameViewModelProvider.notifier);
                      await notifier.completeLevel();
                      if (!mounted) return;
                      if (context.mounted) {
                        Navigator.pop(context);
                        if (state.isRandomMode) {
                          notifier.loadRandomLevel(
                            state.randomDifficulty ?? 'Easy',
                            colorCount: state.randomColorCount,
                            capacity: state.randomCapacity,
                            ice: state.randomIce,
                            cover: state.randomCover,
                            hiddenWater: state.randomHiddenWater,
                          );
                        } else {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  GameView(levelNumber: widget.levelNumber + 1),
                            ),
                          );
                        }
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TangibleButton(
                    text: l10n.home,
                    isSecondary: true,
                    height: 50,
                    onPressed: () async {
                      final notifier = ref.read(gameViewModelProvider.notifier);
                      await notifier.completeLevel();
                      if (!mounted) return;
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  /// Tells on a complete dialog why there are fewer stars (#110, #114).
  List<Widget> _buildStarReasons(GameViewModelState state, AppLocalizations l10n) => [
        if (state.hintsUsed > 0)
          _buildStarReason(
            key: const Key('hints_used_label'),
            icon: Icons.lightbulb_rounded,
            color: const Color(0xFFFFB300),
            text: l10n.hintsUsed(state.hintsUsed),
          ),
        if (state.extraTubesAdded > 0)
          _buildStarReason(
            key: const Key('extra_tube_label'),
            icon: Icons.add_circle_rounded,
            color: const Color(0xFF6CC04A),
            text: l10n.extraTubeUsed,
          ),
      ];

  Widget _buildStarReason({
    required Key key,
    required IconData icon,
    required Color color,
    required String text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        key: key,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppColors.font,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.subtext,
                height: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Complete dialog of the daily puzzle: stars, streak, this week, copy
  /// result and the time until the next puzzle (#76).
  void _showDailyCompleteDialog() {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.read(gameViewModelProvider);
    final filledStars = state.earnedStars;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.surface, width: 1.0),
        ),
        child: SingleChildScrollView(
          child: Padding(
          padding: const EdgeInsets.all(24),
          child: Consumer(
            builder: (context, ref, _) {
              final result = ref.watch(gameViewModelProvider.select((s) => s.dailyResult));
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          Icons.star_rounded,
                          color: index < filledStars
                              ? AppColors.accent
                              : AppColors.border,
                          size: index == 1 ? 54 : 44,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.dailyComplete,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppColors.font,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: AppColors.headingWhite,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    result == null || result.isFirstClear
                        ? l10n.dailyCompleteDesc(state.moveCount)
                        : l10n.dailyReplayDesc(state.moveCount),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppColors.font,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.subtext,
                      height: 1.2,
                    ),
                  ),
                  ..._buildStarReasons(state, l10n),
                  const SizedBox(height: 18),
                  if (result != null) ...[
                    DailyStreakLabel(count: result.summary.streak, fontSize: 20),
                    const SizedBox(height: 2),
                    Text(
                      result.isNewBest
                          ? l10n.dailyNewRecord
                          : l10n.dailyStreakBest(result.summary.bestStreak),
                      key: const Key('daily_best_streak'),
                      style: TextStyle(
                        fontFamily: AppColors.font,
                        fontSize: 14,
                        fontWeight: result.isNewBest ? FontWeight.w700 : FontWeight.w500,
                        color: result.isNewBest ? const Color(0xFFF08A24) : AppColors.subtext,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DailyWeekRow(summary: result.summary),
                  ] else
                    const SizedBox(height: 70),
                  const SizedBox(height: 22),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TangibleButton(
                        key: const Key('daily_copy_result'),
                        text: l10n.dailyCopyResult,
                        isSecondary: true,
                        height: 50,
                        onPressed: result == null
                            ? null
                            : () {
                                Clipboard.setData(
                                  ClipboardData(text: DailyText.shareText(context, result.summary)),
                                );
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.dailyCopied),
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              },
                      ),
                      const SizedBox(height: 12),
                      TangibleButton(
                        text: l10n.home,
                        height: 50,
                        onPressed: () async {
                          final notifier = ref.read(gameViewModelProvider.notifier);
                          await notifier.completeLevel();
                          if (!mounted) return;
                          Navigator.pop(this.context);
                          Navigator.pop(this.context);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  DailyCountdown(dateKey: state.dailyDate!),
                ],
              );
            },
          ),
        ),
        ),
      ),
    );
  }

  // Asks before spending a charge so a stray tap on the toolbar button
  // doesn't add a tube the player didn't want.
  void _showAddTubeConfirmationDialog() {
    final l10n = AppLocalizations.of(context)!;
    final charges = ref.read(gameViewModelProvider).extraTubeCharges;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.surface, width: 1.0),
        ),
        child: SingleChildScrollView(
          child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.3),
                    width: 1.0,
                  ),
                ),
                child: Icon(
                  Icons.add_box_outlined,
                  color: AppColors.accent,
                  size: 56,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.addEmptyTubeConfirmTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppColors.font,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: AppColors.headingWhite,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.addEmptyTubeConfirmDesc(charges),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppColors.font,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.subtext,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 28),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TangibleButton(
                    text: l10n.yes,
                    height: 50,
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      // State may have changed while the dialog was open;
                      // fall back to the usual notice.
                      if (!ref.read(gameViewModelProvider.notifier).addEmptyTube()) {
                        _showAddTubeUnavailable();
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TangibleButton(
                    text: l10n.no,
                    isSecondary: true,
                    height: 50,
                    onPressed: () => Navigator.pop(dialogContext),
                  ),
                ],
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  void _showRestartConfirmationDialog() {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => Dialog(
        backgroundColor: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.surface, width: 1.0),
        ),
        child: SingleChildScrollView(
          child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.red.withValues(alpha: 0.3),
                    width: 1.0,
                  ),
                ),
                child: const Icon(
                  Icons.refresh_rounded,
                  color: Colors.red,
                  size: 56,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.restartLevel,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppColors.font,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: AppColors.headingWhite,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.restartLevelDesc,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppColors.font,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColors.subtext,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 28),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TangibleButton(
                    text: l10n.restart,
                    height: 50,
                    onPressed: () {
                      Navigator.pop(context);
                      ref.read(gameViewModelProvider.notifier).resetLevel();
                    },
                  ),
                  const SizedBox(height: 12),
                  TangibleButton(
                    text: l10n.cancel,
                    isSecondary: true,
                    height: 50,
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}

class _HudTitle extends ConsumerWidget {
  const _HudTitle({required this.levelNumber});

  final int levelNumber;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isRandomMode = ref.watch(gameViewModelProvider.select((s) => s.isRandomMode));
    final dailyDate = ref.watch(gameViewModelProvider.select((s) => s.dailyDate));
    if (dailyDate != null) {
      final puzzle = DailyPuzzle.forKey(dailyDate);
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.dailyDateTitle(puzzle.date),
            key: const Key('daily_hud_title'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppColors.font,
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppColors.headingWhite,
              letterSpacing: 0.8,
            ),
          ),
          Text(
            DailyText.difficultyLabel(l10n, puzzle.difficulty),
            maxLines: 1,
            style: TextStyle(
              fontFamily: AppColors.font,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.subtext,
            ),
          ),
        ],
      );
    }

    return Text(
      isRandomMode ? l10n.random : l10n.levelTitle(levelNumber),
      style: TextStyle(
        fontFamily: AppColors.font,
        fontSize: 16,
        fontWeight: FontWeight.w900,
        color: !isRandomMode && levelNumber % 10 == 0
            ? const Color(0xFFE0533D)
            : !isRandomMode && levelNumber % 5 == 0
                ? const Color(0xFFD98200)
                : AppColors.headingWhite,
        letterSpacing: 0.8,
      ),
    );
  }
}

/// A tiny test-tube icon for one add-tube charge.
class _ChargeBottlePainter extends CustomPainter {
  _ChargeBottlePainter({required this.available, required this.color, required this.emptyColor});

  final bool available;
  final Color color;
  final Color emptyColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = w / 2;
    // Open top, straight sides, round bottom.
    final body = Path()
      ..moveTo(0, 2)
      ..lineTo(0, h - r)
      ..arcToPoint(Offset(w, h - r), radius: Radius.circular(r), clockwise: false)
      ..lineTo(w, 2);
    if (available) {
      final fill = Path()
        ..moveTo(0, h * 0.3)
        ..lineTo(0, h - r)
        ..arcToPoint(Offset(w, h - r), radius: Radius.circular(r), clockwise: false)
        ..lineTo(w, h * 0.3)
        ..close();
      canvas.drawPath(fill, Paint()..color = color);
    }
    canvas.drawPath(
      body,
      Paint()
        ..color = available ? color : emptyColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round,
    );
    // Rim.
    canvas.drawLine(
      const Offset(-1, 1.5),
      Offset(w + 1, 1.5),
      Paint()
        ..color = available ? color : emptyColor
        ..strokeWidth = 1.3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_ChargeBottlePainter old) =>
      old.available != available || old.color != color || old.emptyColor != emptyColor;
}
