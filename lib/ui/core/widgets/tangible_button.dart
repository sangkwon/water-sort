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
  });

  final String text;
  final VoidCallback? onPressed;
  final bool isSecondary;
  final double height;

  /// Optional leading icon (cafe theme shows it; dark packs too).
  final IconData? icon;

  /// Overrides the label size.
  final double? fontSize;

  @override
  State<TangibleButton> createState() => _TangibleButtonState();
}

class _TangibleButtonState extends State<TangibleButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  Widget _label(Color color, double size) {
    final text = Text(
      AppColors.caps(widget.text),
      style: TextStyle(
        fontFamily: AppColors.font,
        color: color,
        fontSize: widget.fontSize ?? size,
        fontWeight: AppColors.isLight ? FontWeight.w600 : FontWeight.w900,
        letterSpacing: AppColors.isLight ? 0.3 : 1.5,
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

  /// Chunky, pill-shaped "jelly" button used by the cafe theme.
  Widget _buildCafe(BuildContext context) {
    final isInteractive = widget.onPressed != null;
    final pressed = _isPressed && isInteractive;
    const double lip = 4.0;

    final Color fill = widget.isSecondary
        ? AppColors.darkCard
        : (isInteractive ? AppColors.accent : const Color(0xFFBFD9B2));
    final Color lipColor = widget.isSecondary
        ? AppColors.borderStrong
        : (isInteractive ? AppColors.accentDark : const Color(0xFFA3C095));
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
                padding: const EdgeInsets.symmetric(horizontal: 12),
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

  @override
  Widget build(BuildContext context) {
    if (AppColors.isLight) return _buildCafe(context);
    final themeColor = widget.isSecondary
        ? const Color(0xFF808080)
        : AppColors.accent;
    final isInteractive = widget.onPressed != null;
    final isActive = (_isHovered || _isPressed) && isInteractive;

    // Asymmetric, semi-transparent background color (off-black)
    final buttonBg = isActive
        ? themeColor
        : const Color(0xFF18181E).withOpacity(0.85);

    final textColor = isActive
        ? const Color(0xFF121212) // Black text when active/hovered
        : Colors.white; // White text normally

    // 3D double-stroke offset at the very bottom (only for active CTA buttons)
    final show3DShadow = !widget.isSecondary && !isActive;

    return MouseRegion(
      onEnter: (_) {
        if (isInteractive) setState(() => _isHovered = true);
      },
      onExit: (_) {
        if (isInteractive) setState(() => _isHovered = false);
      },
      child: GestureDetector(
        onTapDown: (_) {
          if (isInteractive) setState(() => _isPressed = true);
        },
        onTapUp: (_) {
          if (isInteractive) {
            setState(() => _isPressed = false);
            if (widget.onPressed != null) widget.onPressed!();
          }
        },
        onTapCancel: () {
          if (isInteractive) setState(() => _isPressed = false);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeInOut,
          height: widget.height,
          width: double.infinity,
          decoration: BoxDecoration(
            color: buttonBg,
            borderRadius: BorderRadius.circular(8), // border-radius: 8px
            border: Border.all(
              color: themeColor,
              width: 1.0, // 1px solid
            ),
            boxShadow: [
              if (show3DShadow)
                BoxShadow(
                  color: AppColors.accent,
                  offset: const Offset(0, 3.5),
                  blurRadius: 0,
                  spreadRadius: -0.5,
                ),
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                offset: const Offset(0, 4),
                blurRadius: 6,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: _label(textColor, 18),
        ),
      ),
    );
  }
}
