import 'dart:async';

import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import 'package:watersort/domain/models/daily_puzzle.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';

/// Shared pieces of the daily puzzle UI (#76).
class DailyText {
  DailyText._();

  static String difficultyLabel(AppLocalizations l10n, String value) {
    switch (value) {
      case 'Easy':
        return l10n.diffEasy;
      case 'Medium':
        return l10n.diffMedium;
      case 'Hard':
        return l10n.diffHard;
      case 'Super Hard':
        return l10n.diffExpert;
      case 'Super Duper Hard':
        return l10n.diffExtreme;
      default:
        return value;
    }
  }

  /// "Sunday · Expert".
  static String dayAndDifficulty(BuildContext context, DailyPuzzle puzzle) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final weekday = intl.DateFormat.EEEE(locale).format(puzzle.date);
    return '$weekday · ${difficultyLabel(l10n, puzzle.difficulty)}';
  }

  /// Time left until local midnight as H:MM:SS.
  static String untilMidnight(DateTime now) {
    final midnight = DateTime(now.year, now.month, now.day + 1);
    final left = midnight.difference(now);
    final h = left.inHours;
    final m = left.inMinutes % 60;
    final s = left.inSeconds % 60;
    return '$h:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  /// The text "Copy Result" puts on the clipboard.
  static String shareText(BuildContext context, DailySummary summary) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final record = summary.todayRecord;
    final stars = '⭐' * (record?.stars ?? 0);
    return l10n.dailyShareText(
      intl.DateFormat.Md(locale).format(summary.puzzle.date),
      stars,
      record?.moves ?? 0,
      summary.streak,
    );
  }
}

/// "Next puzzle in 6:12:30", ticking every second. Empty once the day of
/// [dateKey] is over, because the next puzzle is already open.
class DailyCountdown extends StatefulWidget {
  const DailyCountdown({super.key, required this.dateKey, this.style});

  /// The puzzle the player just finished.
  final int dateKey;

  final TextStyle? style;

  @override
  State<DailyCountdown> createState() => _DailyCountdownState();
}

class _DailyCountdownState extends State<DailyCountdown> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DailyPuzzle.clock();
    if (DailyPuzzle.keyOf(now) != widget.dateKey) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return Text(
      l10n.dailyNextIn(DailyText.untilMidnight(now)),
      key: const Key('daily_countdown'),
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: widget.style ??
          TextStyle(
            fontFamily: AppColors.font,
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.subtext,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
    );
  }
}

/// Monday-to-Sunday row: solved days ticked, missed days dotted.
class DailyWeekRow extends StatelessWidget {
  const DailyWeekRow({super.key, required this.summary});

  final DailySummary summary;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final today = summary.puzzle.dateKey;
    final narrow = intl.DateFormat('EEEEE', locale);
    return Row(
      key: const Key('daily_week_row'),
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final key in summary.weekKeys)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  narrow.format(DailyPuzzle.dateOf(key)),
                  style: TextStyle(
                    fontFamily: AppColors.font,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: key == today ? AppColors.headingWhite : AppColors.subtext,
                  ),
                ),
                const SizedBox(height: 4),
                _dayDot(key, today),
              ],
            ),
          ),
      ],
    );
  }

  Widget _dayDot(int key, int today) {
    final solved = summary.solvedKeys.contains(key);
    const size = 24.0;
    if (solved) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
        child: Icon(Icons.check_rounded, size: 16, color: AppColors.onAccent),
      );
    }
    final isFuture = key > today;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: key == today ? AppColors.accent : AppColors.border,
          width: key == today ? 2 : 1,
        ),
      ),
      child: isFuture || key == today
          ? null
          : Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(color: AppColors.subtext, shape: BoxShape.circle),
            ),
    );
  }
}

/// "🔥 5-day streak".
class DailyStreakLabel extends StatelessWidget {
  const DailyStreakLabel({super.key, required this.count, this.fontSize = 16});

  final int count;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('🔥', style: TextStyle(fontSize: fontSize)),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            l10n.dailyStreak(count),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppColors.font,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
              color: AppColors.headingWhite,
            ),
          ),
        ),
      ],
    );
  }
}

/// The home entry to today's puzzle (#76).
class DailyPuzzleCard extends StatelessWidget {
  const DailyPuzzleCard({super.key, required this.summary, required this.onTap});

  final DailySummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final record = summary.todayRecord;
    final String action = summary.hasSavedGame
        ? l10n.dailyContinue
        : (record != null ? l10n.dailyReplay : l10n.dailyPlay);

    final String streakLine;
    if (record != null) {
      streakLine = l10n.dailyStreak(summary.streak);
    } else if (summary.streak > 0) {
      streakLine = l10n.dailyStreakNext(summary.streak + 1);
    } else {
      streakLine = l10n.dailyStreakStart;
    }

    final title = TextStyle(
      fontFamily: AppColors.font,
      fontSize: 17,
      fontWeight: FontWeight.w700,
      color: AppColors.headingWhite,
    );
    final sub = TextStyle(
      fontFamily: AppColors.font,
      fontSize: 13,
      fontWeight: FontWeight.w500,
      color: AppColors.subtext,
    );

    return GestureDetector(
      key: const Key('home_daily_card'),
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderStrong, width: 1.5),
        ),
        child: Row(
          children: [
            Icon(
              record != null ? Icons.check_circle_rounded : Icons.calendar_today_rounded,
              size: 30,
              color: record != null ? AppColors.accent : const Color(0xFFF08A24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Shrinks instead of cutting off the date (#81).
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l10n.dailyDateTitle(summary.puzzle.date),
                      maxLines: 1,
                      style: title,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    record != null
                        ? '${'⭐' * record.stars} ${l10n.dailyDoneSummary(record.moves)}'
                        : DailyText.dayAndDifficulty(context, summary.puzzle),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: sub,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '🔥 $streakLine',
                    key: const Key('home_daily_streak'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: sub.copyWith(color: AppColors.headingWhite),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: record != null && !summary.hasSavedGame ? AppColors.card : AppColors.accent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                action,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: AppColors.font,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: record != null && !summary.hasSavedGame
                      ? AppColors.headingWhite
                      : AppColors.onAccent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
