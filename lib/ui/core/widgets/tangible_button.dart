import 'package:material_ui/material_ui.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';

class TangibleButton extends StatefulWidget {
  const TangibleButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isSecondary = false,
    this.height = 56,
    this.icon,
    this.fontSize,
    this.color,
    this.lipColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 12),
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isSecondary;
  final double height;

  /// Optional leading icon.
  final IconData? icon;

  /// Overrides the label size.
  final double? fontSize;

  /// Overrides the fill and lip colors of a primary button.
  final Color? color;
  final Color? lipColor;

  /// Room around the label, e.g. to keep it clear of a badge.
  final EdgeInsets padding;

  @override
  State<TangibleButton> createState() => _TangibleButtonState();
}

class _TangibleButtonState extends State<TangibleButton> {
  bool _isPressed = false;

  Widget _label(Color color, double size) {
    final text = Text(
      widget.text,
      style: TextStyle(
        fontFamily: AppColors.font,
        color: color,
        fontSize: widget.fontSize ?? size,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
      ),
    );
    if (widget.icon == null) return text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(widget.icon, color: color, size: (widget.fontSize ?? size) + 2),
        const SizedBox(width: 8),
        Flexible(child: text),
      ],
    );
  }

  /// Chunky, pill-shaped "jelly" button.
  @override
  Widget build(BuildContext context) {
    final isInteractive = widget.onPressed != null;
    final pressed = _isPressed && isInteractive;
    const double lip = 4.0;

    final Color fill = widget.isSecondary
        ? AppColors.card
        : (isInteractive ? widget.color ?? AppColors.accent : const Color(0xFFBFD9B2));
    final Color lipColor = widget.isSecondary
        ? AppColors.borderStrong
        : (isInteractive ? widget.lipColor ?? AppColors.accentDark : const Color(0xFFA3C095));
    final Color textColor =
        widget.isSecondary ? AppColors.headingWhite : AppColors.onAccent;

    return GestureDetector(
      onTapDown: (_) {
        if (isInteractive) setState(() => _isPressed = true);
      },
      onTapUp: (_) {
        if (isInteractive) {
          setState(() => _isPressed = false);
          widget.onPressed!();
        }
      },
      onTapCancel: () {
        if (isInteractive) setState(() => _isPressed = false);
      },
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: Stack(
          children: [
            // Lip / 3D base.
            Positioned.fill(
              top: lip,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: lipColor,
                  borderRadius: BorderRadius.circular(widget.height / 2),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF8A6A48).withValues(alpha: 0.18),
                      offset: const Offset(0, 4),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 80),
              left: 0,
              right: 0,
              top: pressed ? lip : 0,
              bottom: pressed ? 0 : lip,
              child: Container(
                alignment: Alignment.center,
                padding: widget.padding,
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: BorderRadius.circular(widget.height / 2),
                  border: widget.isSecondary
                      ? Border.all(color: AppColors.borderStrong, width: 1.5)
                      : null,
                  gradient: widget.isSecondary || !isInteractive
                      ? null
                      : LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color.lerp(fill, Colors.white, 0.18)!,
                            fill,
                          ],
                        ),
                ),
                child: _label(textColor, 20),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
