import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
import 'package:watersort/ui/core/wide_screen.dart';
import 'package:watersort/ui/features/game/view_models/game_view_model.dart';
import 'package:watersort/ui/features/game/views/bottle_painter.dart';

/// Three stars, the first [stars] of them filled.
class StarRow extends StatelessWidget {
  const StarRow(this.stars, {super.key, required this.size, this.color = AppColors.accent});

  final int stars;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < 3; i++)
          Icon(
            i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: i < stars ? color : AppColors.borderStrong,
          ),
      ],
    );
  }
}

/// Opens the star guide (#177), its tail [bottom] above the bottom of the
/// screen. A tap anywhere closes it, and does not reach the board.
Future<void> showStarGuide(
  BuildContext context, {
  required GameViewModelState state,
  required double bottom,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.transparent,
    useSafeArea: false,
    builder: (dialogContext) {
      final screen = MediaQuery.sizeOf(dialogContext);
      // Lines up with the bottom bar.
      final side = 16 + WideScreen.margin(dialogContext);
      final top = MediaQuery.paddingOf(dialogContext).top + 8;
      return Stack(
        children: [
          Positioned(
            left: side,
            bottom: bottom,
            width: math.min(320, screen.width - side * 2),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: math.max(0, screen.height - bottom - top)),
              child: GestureDetector(
                onTap: () => Navigator.pop(dialogContext),
                child: StarGuide(state: state),
              ),
            ),
          ),
        ],
      );
    },
  );
}

/// The moves that earn each number of stars on this board, with the hints and
/// tubes used so far, and what hints and tubes cost.
class StarGuide extends StatelessWidget {
  const StarGuide({super.key, required this.state});

  final GameViewModelState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Material(
      color: AppColors.card,
      elevation: 6,
      shadowColor: AppColors.headingWhite.withValues(alpha: 0.5),
      shape: const _BubbleBorder(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14 + _BubbleBorder.tail),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(l10n.starGuideTitle, style: _text(16, AppColors.headingWhite)),
            ),
            for (final stars in [3, 2, 1]) _buildStars(stars, l10n),
            const Divider(height: 17, thickness: 1, color: AppColors.border),
            _buildRule(_hintIcon, l10n.starGuideFewHints, l10n.starGuideOneLess),
            _buildRule(_hintIcon, l10n.starGuideManyHints, l10n.starGuideTwoLess),
            _buildRule(
              CustomPaint(size: const Size(7, 15), painter: BottlePainter(AppColors.headingWhite)),
              l10n.starGuideTube,
              l10n.starGuideOneOnly,
            ),
          ],
        ),
      ),
    );
  }

  static const _hintIcon = Icon(Icons.lightbulb_rounded, size: 17, color: Color(0xFFFFB300));

  static TextStyle _text(double size, Color color) => TextStyle(
        fontFamily: AppColors.font,
        fontSize: size,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: color,
      );

  int? _limit(int stars) => state.level!.moveLimitForStars(
        stars,
        hintsUsed: state.hintsUsed,
        extraTubesAdded: state.extraTubesAdded,
      );

  Widget _buildStars(int stars, AppLocalizations l10n) {
    final limit = _limit(stars);
    final isLost = stars > 1 && limit == null;
    final isNow = state.earnedStars == stars;
    final String moves;
    if (limit != null) {
      moves = l10n.starGuideUpTo(limit);
    } else if (isLost) {
      moves = state.extraTubesAdded > 0 ? l10n.starGuideLostToTube : l10n.starGuideLostToHint;
    } else {
      // Not "from 87 moves": next to "up to 86" it reads as one move apart (#179).
      moves = _limit(2) == null ? l10n.starGuideAnyMoves : l10n.starGuideMore;
    }
    return Container(
      key: Key('star_guide_$stars'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: isNow ? AppColors.accent.withValues(alpha: 0.15) : null,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          StarRow(stars, size: 18, color: isLost ? AppColors.borderStrong : AppColors.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(moves, style: _text(14, isLost ? AppColors.subtext : AppColors.headingWhite)),
          ),
          if (isNow) Text(l10n.starGuideNow, style: _text(12, AppColors.accentDark)),
        ],
      ),
    );
  }

  Widget _buildRule(Widget icon, String cause, String effect) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 18, child: Center(child: icon)),
          const SizedBox(width: 8),
          Expanded(child: Text(cause, style: _text(13, AppColors.subtext))),
          const SizedBox(width: 8),
          Text(effect, style: _text(13, AppColors.headingWhite)),
        ],
      ),
    );
  }
}

/// A rounded box whose tail points down at the moves in the bottom bar.
class _BubbleBorder extends ShapeBorder {
  const _BubbleBorder();

  static const double tail = 9;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final box = Rect.fromLTRB(rect.left, rect.top, rect.right, rect.bottom - tail);
    const x = 42.0;
    return Path.combine(
      PathOperation.union,
      Path()..addRRect(RRect.fromRectAndRadius(box, const Radius.circular(18))),
      Path()
        ..moveTo(rect.left + x - 9, box.bottom - 1)
        ..lineTo(rect.left + x, rect.bottom - 1)
        ..lineTo(rect.left + x + 9, box.bottom - 1)
        ..close(),
    );
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => getOuterPath(rect);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    canvas.drawPath(
      getOuterPath(rect),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = AppColors.borderStrong,
    );
  }

  @override
  ShapeBorder scale(double t) => this;
}
