import 'dart:async';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flame/game.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:watersort/domain/models/extra_tube_charges.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
import 'package:watersort/ui/core/widgets/snowfall_overlay.dart';
import 'package:watersort/ui/core/widgets/tangible_button.dart';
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
  });

  final int levelNumber;
  final bool isRandom;
  final String randomDifficulty;
  final int? randomColorCount;
  final int? randomCapacity;
  final int? randomSeed;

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
  final GlobalKey<TooltipState> _solvabilityTooltipKey = GlobalKey<TooltipState>();
  String? _solvabilityTooltipMessage;
  Timer? _chargeTicker;

  @override
  void initState() {
    super.initState();
    // Add-tube charges refill over time; keep the counter/countdown fresh.
    _chargeTicker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) ref.read(gameViewModelProvider.notifier).refreshExtraTubeCharges();
    });
    Future.microtask(() {
      if (widget.isRandom) {
        ref
            .read(gameViewModelProvider.notifier)
            .loadRandomLevel(
              widget.randomDifficulty,
              colorCount: widget.randomColorCount,
              capacity: widget.randomCapacity,
              seed: widget.randomSeed,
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
    if (state.isComplete || state.isTimeOut || state.level == null) return;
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
    final cafe = AppColors.isLight;
    final color = cafe
        ? (enabled ? Colors.white : AppColors.subtext)
        : (enabled ? AppColors.accent : AppColors.subtext.withValues(alpha: 0.35));
    final wait = state.extraTubeCharges < ExtraTubeCharges.max ? state.nextExtraTubeIn : null;

    return GestureDetector(
      onTap: _onAddTubePressed,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: cafe
            ? const EdgeInsets.symmetric(horizontal: 9, vertical: 4)
            : const EdgeInsets.all(4.0),
        decoration: cafe
            ? BoxDecoration(
                color: enabled ? AppColors.accent : AppColors.border,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: enabled ? AppColors.accentDark : AppColors.borderStrong,
                    offset: const Offset(0, 3),
                  ),
                ],
              )
            : null,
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
                            color: cafe ? color : AppColors.accent,
                            emptyColor: cafe
                                ? color.withValues(alpha: enabled ? 0.35 : 0.3)
                                : AppColors.subtext.withValues(alpha: 0.35),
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
                        color: cafe ? color : AppColors.subtext,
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
    _solvabilityTooltipMessage ??= l10n.levelSolvable;

    ref.watch(
      gameViewModelProvider.select(
        (s) => (
          s.level,
          s.isLoading,
          s.error,
          s.isComplete,
          s.isTimeOut,
          s.moveCount,
          s.selectedTubeIndex,
          s.isSolving,
          s.isHintHelperEnabled,
          s.isCheckButtonEnabled,
          s.hintFromIndex,
          s.hintToIndex,
          s.customBackgroundImagePath,
          s.isHolidayModeEnabled,
          s.moveHistory.length,
          s.extraTubeCharges,
          s.nextExtraTubeIn,
          s.extraTubesAdded,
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
              prev?.hintFromIndex != next.hintFromIndex ||
              prev?.hintToIndex != next.hintToIndex ||
              prev?.isComplete != next.isComplete ||
              prev?.isBlurSolvedTubesEnabled != next.isBlurSolvedTubesEnabled ||
              prev?.isInstantPouringEnabled != next.isInstantPouringEnabled ||
              prev?.isSoundEffectsEnabled != next.isSoundEffectsEnabled ||
              prev?.tubeSize != next.tubeSize ||
              prev?.customBackgroundImagePath != next.customBackgroundImagePath ||
              prev?.isHolidayModeEnabled != next.isHolidayModeEnabled)) {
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
      if (next.isTimeOut && !(prev?.isTimeOut ?? false)) {
        _showTimeOutDialog();
      }
      if (next.isStuck && !(prev?.isStuck ?? false) && !next.isComplete && !next.isTimeOut) {
        // Let the pour that caused it finish so the board reads clearly first.
        _waitForPoursToFinish().then((_) {
          if (!mounted) return;
          final current = ref.read(gameViewModelProvider);
          if (!current.isStuck || current.isComplete || current.isTimeOut) return;
          _showStuckDialog();
        });
      }
    });

    final bgPath = effectiveBackgroundPath(
      state.customBackgroundImagePath,
      state.isHolidayModeEnabled,
    );
    final bgImage = resolveBackgroundImage(bgPath);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Container(
        decoration: bgImage != null
            ? BoxDecoration(
                image: DecorationImage(
                  image: bgImage,
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.black.withValues(alpha: 0.3),
                    BlendMode.darken,
                  ),
                ),
              )
            : null,
        child: Stack(
          children: [
            if (state.isHolidayModeEnabled) const SnowfallOverlay(),
            SafeArea(
              child: Column(
                children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.themed(const Color(0xFF1E1E24)).withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.themed(const Color(0xFF2E2E3A)),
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
                        child: _HudTimerPill(levelNumber: widget.levelNumber),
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
          ],
        ),
      ),
    );
  }

  Widget _buildBottomBar(GameViewModelState state) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: AppColors.themed(const Color(0xFF1E1E24)).withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.themed(const Color(0xFF2E2E3A)),
            width: 1.2,
          ),
        ),
        // Bigger text (cafe theme's 1.15x on top of the device font size),
        // more move digits or the hint/check button can make the row wider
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
            _buildAddTubeButton(state),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.moves,
                  style: TextStyle(
                    fontFamily: AppColors.font,
                    fontSize: 13,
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
                    fontWeight: FontWeight.w900,
                    color: AppColors.headingWhite,
                  ),
                ),
              ],
            ),
            if (state.isHintHelperEnabled)
              if (state.isCheckButtonEnabled)
                Tooltip(
                  key: _solvabilityTooltipKey,
                  message: _solvabilityTooltipMessage ?? l10n.levelSolvable,
                  triggerMode: TooltipTriggerMode.manual,
                  preferBelow: false,
                  verticalOffset: 16,
                  showDuration: const Duration(seconds: 2),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  textStyle: TextStyle(
                    color: AppColors.headingWhite,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.themed(const Color(0xFF2A2A38)),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.themed(const Color(0xFF3E3E4E)),
                      width: 1,
                    ),
                  ),
                  child: GestureDetector(
                    onTap: state.isSolving
                        ? null
                        : () async {
                            final isSolvable = await ref
                                .read(gameViewModelProvider.notifier)
                                .checkSolvability();
                            if (!mounted) return;
                            setState(() {
                              _solvabilityTooltipMessage = isSolvable
                                  ? l10n.levelSolvable
                                  : l10n.levelNotSolvable;
                            });
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted) {
                                _solvabilityTooltipKey.currentState
                                    ?.ensureTooltipVisible();
                              }
                            });
                          },
                    behavior: HitTestBehavior.opaque,
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (state.isSolving)
                            const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF00E676),
                              ),
                            )
                          else
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 18,
                              color: Color(0xFF00E676),
                            ),
                          const SizedBox(width: 6),
                          Text(
                            l10n.check,
                            style: TextStyle(
                              fontFamily: AppColors.font,
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF00E676),
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                GestureDetector(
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
                                content: Text(
                                  l10n.noSolutionPossible,
                                ),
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
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFFFFB300),
                            ),
                          )
                        else
                          const Icon(
                            Icons.lightbulb_rounded,
                            size: 18,
                            color: Color(0xFFFFB300),
                          ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.hint,
                          style: TextStyle(
                            fontFamily: AppColors.font,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFFFB300),
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
              ),
            ),
          ),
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
    final state = ref.read(gameViewModelProvider);
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: AppColors.themed(const Color(0xFF181818)),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.themed(const Color(0xFF222222)), width: 1.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  final filledStars = state.level?.calculateStars(state.moveCount) ?? 1;
                  final isFilled = index < filledStars;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      Icons.star_rounded,
                      color: isFilled
                          ? AppColors.accent
                          : AppColors.themed(const Color(0xFF333333)),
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
                  const SizedBox(height: 12),
                  TangibleButton(
                    text: l10n.buyMeACoffeeWithEmoji,
                    isSecondary: true,
                    height: 50,
                    onPressed: () async {
                      final Uri url = Uri.parse('https://ko-fi.com/sidhant947');
                      try {
                        if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
                          await launchUrl(url, mode: LaunchMode.platformDefault);
                        }
                      } catch (_) {
                        try {
                          await launchUrl(url, mode: LaunchMode.platformDefault);
                        } catch (_) {}
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTimeOutDialog() {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        backgroundColor: AppColors.themed(const Color(0xFF181818)),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.themed(const Color(0xFF222222)), width: 1.0),
        ),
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
                  Icons.timer_off_rounded,
                  color: Colors.red,
                  size: 56,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.timesUp,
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
                l10n.timesUpDesc,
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
                    text: l10n.tryAgain,
                    height: 50,
                    onPressed: () {
                      Navigator.pop(context);
                      ref.read(gameViewModelProvider.notifier).resetLevel();
                    },
                  ),
                  const SizedBox(height: 12),
                  TangibleButton(
                    text: l10n.home,
                    isSecondary: true,
                    height: 50,
                    onPressed: () {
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
    );
  }

  bool _isStuckDialogOpen = false;

  void _showStuckDialog() {
    if (_isStuckDialogOpen) return;
    _isStuckDialogOpen = true;
    final l10n = AppLocalizations.of(context)!;
    HapticFeedback.mediumImpact();

    showDialog(
      context: context,
      // Tapping outside closes it so the player can look at the board;
      // the toolbar's undo/restart stay available.
      barrierDismissible: true,
      builder: (dialogContext) => Dialog(
        backgroundColor: AppColors.themed(const Color(0xFF181818)),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.themed(const Color(0xFF222222)), width: 1.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.orange.withValues(alpha: 0.3),
                    width: 1.0,
                  ),
                ),
                child: const Icon(
                  Icons.block_rounded,
                  color: Colors.orange,
                  size: 56,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.noMovesLeft,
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
                l10n.noMovesLeftDesc,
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
                    text: l10n.undo,
                    height: 50,
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      ref.read(gameViewModelProvider.notifier).undoMove();
                    },
                  ),
                  if (ref.read(gameViewModelProvider).canAddTube) ...[
                    const SizedBox(height: 12),
                    TangibleButton(
                      text: '${l10n.addEmptyTube} (${ref.read(gameViewModelProvider).extraTubeCharges})',
                      isSecondary: true,
                      height: 50,
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        ref.read(gameViewModelProvider.notifier).addEmptyTube();
                      },
                    ),
                  ],
                  const SizedBox(height: 12),
                  TangibleButton(
                    text: l10n.restart,
                    isSecondary: true,
                    height: 50,
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      ref.read(gameViewModelProvider.notifier).resetLevel();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).whenComplete(() => _isStuckDialogOpen = false);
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
        backgroundColor: AppColors.themed(const Color(0xFF181818)),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.themed(const Color(0xFF222222)), width: 1.0),
        ),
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
                      // State may have changed while the dialog was open
                      // (e.g. timer ran out); fall back to the usual notice.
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
    );
  }

  void _showRestartConfirmationDialog() {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) => Dialog(
        backgroundColor: AppColors.themed(const Color(0xFF181818)),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: AppColors.themed(const Color(0xFF222222)), width: 1.0),
        ),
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
    );
  }
}

class _HudTimerPill extends ConsumerStatefulWidget {
  const _HudTimerPill({required this.levelNumber});

  final int levelNumber;

  @override
  ConsumerState<_HudTimerPill> createState() => _HudTimerPillState();
}

class _HudTimerPillState extends ConsumerState<_HudTimerPill> {
  Timer? _hudSwitchTimer;
  bool _showTimerInHud = false;

  @override
  void initState() {
    super.initState();
    _hudSwitchTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted) {
        setState(() {
          _showTimerInHud = !_showTimerInHud;
        });
      }
    });
  }

  @override
  void dispose() {
    _hudSwitchTimer?.cancel();
    super.dispose();
  }

  String _formatTime(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (timeLeft, isRandomMode) = ref.watch(
      gameViewModelProvider.select((s) => (s.timeLeft, s.isRandomMode)),
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: (timeLeft != null && (isRandomMode || _showTimerInHud))
          ? Row(
              key: const ValueKey('timer'),
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: (timeLeft <= 15 ? Colors.redAccent : AppColors.accent)
                        .withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.timer_rounded,
                    size: 14,
                    color: timeLeft <= 15 ? Colors.redAccent : AppColors.accent,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  _formatTime(timeLeft),
                  style: TextStyle(
                    fontFamily: AppColors.font,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: timeLeft <= 15 ? Colors.redAccent : AppColors.headingWhite,
                  ),
                ),
              ],
            )
          : Text(
              key: const ValueKey('level'),
              isRandomMode ? l10n.random : l10n.levelTitle(widget.levelNumber),
              style: TextStyle(
                fontFamily: AppColors.font,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: !isRandomMode && widget.levelNumber % 10 == 0
                    ? (AppColors.isLight ? const Color(0xFFE0533D) : Colors.redAccent)
                    : !isRandomMode && widget.levelNumber % 5 == 0
                        ? (AppColors.isLight ? const Color(0xFFD98200) : Colors.amber)
                        : AppColors.headingWhite,
                letterSpacing: 0.8,
              ),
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
