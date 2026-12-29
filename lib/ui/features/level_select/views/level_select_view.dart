import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:watersort/ui/core/wide_screen.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
import 'package:watersort/ui/core/widgets/page_header.dart';
import 'package:watersort/ui/core/widgets/tangible_button.dart';
import 'package:watersort/ui/features/game/views/game_view.dart';
import 'package:watersort/ui/features/home/views/home_view.dart' show CafeLevelBadge;
import 'package:watersort/ui/providers.dart';

class LevelSelectView extends ConsumerStatefulWidget {
  const LevelSelectView({super.key});

  @override
  ConsumerState<LevelSelectView> createState() => _LevelSelectViewState();
}

class _LevelSelectViewState extends ConsumerState<LevelSelectView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(homeViewModelProvider.notifier).loadProgress());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(homeViewModelProvider);
    final highestCompleted = state.progress?.highestLevelCompleted ?? 0;
    final currentLevel = state.progress?.currentLevel ?? 1;

    final int totalLevelsToShow = currentLevel + 10;
    final side = WideScreen.margin(context);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: l10n.levelGame),
            Padding(
              padding: EdgeInsets.fromLTRB(24 + side, 16, 24 + side, 0),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  TangibleButton(
                    key: const Key('level_next_button'),
                    text: highestCompleted == 0 && currentLevel == 1
                        ? l10n.startGame
                        : l10n.nextLevel,
                    icon: Icons.play_arrow_rounded,
                    height: 64,
                    fontSize: 24,
                    onPressed: state.isLoading ? null : () => _openLevel(currentLevel),
                  ),
                  Positioned(
                    right: -8,
                    top: -14,
                    child: IgnorePointer(child: CafeLevelBadge(level: currentLevel)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24 + side, 24, 24 + side, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.selectLevel,
                  style: TextStyle(
                    fontFamily: AppColors.font,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.subtext,
                  ),
                ),
              ),
            ),

            // Grid of levels
            Expanded(
              child: GridView.builder(
                padding: EdgeInsets.fromLTRB(24 + side, 12, 24 + side, 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.0,
                ),
                itemCount: totalLevelsToShow,
                itemBuilder: (context, index) {
                  final levelNumber = index + 1;
                  final isCompleted = levelNumber <= highestCompleted;
                  final isCurrent = levelNumber == currentLevel;
                  final isLocked = levelNumber > currentLevel;

                  return _buildLevelCard(
                    context,
                    levelNumber: levelNumber,
                    isCompleted: isCompleted,
                    isCurrent: isCurrent,
                    isLocked: isLocked,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openLevel(int levelNumber) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GameView(levelNumber: levelNumber),
      ),
    );
    if (!mounted) return;
    // Refresh when returning to update completions
    ref.read(homeViewModelProvider.notifier).loadProgress();
  }

  Widget _buildLevelCard(
    BuildContext context, {
    required int levelNumber,
    required bool isCompleted,
    required bool isCurrent,
    required bool isLocked,
  }) {
    Color cardBg = AppColors.card.withOpacity(0.85);
    Color borderColor = AppColors.surface;
    Widget content;
    bool isClickable = !isLocked;
    bool isPerfect = false;

    if (isCompleted) {
      final state = ref.read(homeViewModelProvider);
      final saved = (state.levelStars[levelNumber] ?? state.levelStars[levelNumber.toString()] ?? 0) as int;
      // Levels cleared before stars were saved have no record.
      final stars = saved > 0 ? saved : 3;
      isPerfect = stars >= 3;
      if (isPerfect) {
        cardBg = AppColors.gold;
        borderColor = AppColors.goldDark;
      } else {
        cardBg = AppColors.card;
        borderColor = AppColors.borderStrong;
      }
      content = _buildCompletedContent(levelNumber, stars);
    } else if (isCurrent) {
      borderColor = AppColors.accent;
      cardBg = AppColors.surface;
      content = Text(
        '$levelNumber',
        style: TextStyle(
          fontFamily: AppColors.font,
          fontSize: 26,
          color: AppColors.accent,
          fontWeight: FontWeight.w900,
        ),
      );
    } else {
      // Locked state
      content = Icon(
        Icons.lock_outline_rounded,
        size: 18,
        color: AppColors.subtext,
      );
    }

    return GestureDetector(
      onTap: isClickable
          ? () => _openLevel(levelNumber)
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: borderColor,
            width: isCurrent || isPerfect ? 1.8 : 1.0,
          ),
          boxShadow: [
            if (isCurrent)
              BoxShadow(
                color: AppColors.accent.withOpacity(0.2),
                blurRadius: 8,
                spreadRadius: 1,
              )
            else if (!isLocked)
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        alignment: Alignment.center,
        child: content,
      ),
    );
  }

  /// Three stars: a gold tile with a dark band of stars. Fewer: a pale tile
  /// where the missing stars are empty outlines (#171).
  Widget _buildCompletedContent(int levelNumber, int stars) {
    final isPerfect = stars >= 3;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$levelNumber',
                style: TextStyle(
                  fontFamily: AppColors.font,
                  fontSize: 21,
                  fontWeight: isPerfect ? FontWeight.w700 : FontWeight.w500,
                  color: isPerfect ? AppColors.headingWhite : AppColors.subtext,
                ),
              ),
            ),
          ),
        ),
        Container(
          key: Key(isPerfect ? 'level_${levelNumber}_perfect' : 'level_${levelNumber}_improvable'),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 3),
          decoration: BoxDecoration(
            color: isPerfect ? AppColors.goldDark : null,
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(8)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              final isEarned = i < stars;
              return Icon(
                isEarned ? Icons.star_rounded : Icons.star_outline_rounded,
                size: 17,
                color: isPerfect
                    ? AppColors.onAccent
                    : isEarned
                        ? AppColors.gold
                        : AppColors.borderStrong,
              );
            }),
          ),
        ),
      ],
    );
  }
}
