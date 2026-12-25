import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Keeps the screens, drawn for a phone, in shape in a wide browser window
/// (#156). Pages stay [pageWidth] wide in the middle; the board uses the space
/// for larger tubes.
///
/// Up to [pageWidth] nothing differs from a phone, and the margins grow from
/// zero there, so nothing jumps while a window is resized. The Android app is
/// left as it is, on tablets too.
abstract final class WideScreen {
  /// Widest a page gets. Wider than any phone held upright.
  static const double pageWidth = 560;
  static const double dialogWidth = 440;

  @visibleForTesting
  static bool enabled = kIsWeb;

  static bool isWide(double width) => enabled && width > pageWidth;

  /// What a page adds to its own padding on the left and on the right. Lists
  /// add it inside, so the mouse wheel works beside them as well.
  static double margin(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return isWide(width) ? math.max(0, (width - pageWidth) / 2) : 0;
  }

  /// [theme] with dialogs, sheets and messages that do not fill the window.
  static ThemeData theme(BuildContext context, ThemeData theme) {
    if (!isWide(MediaQuery.sizeOf(context).width)) return theme;
    return theme.copyWith(
      dialogTheme: theme.dialogTheme.copyWith(
        constraints: const BoxConstraints(minWidth: 280, maxWidth: dialogWidth),
      ),
      bottomSheetTheme: theme.bottomSheetTheme.copyWith(
        constraints: const BoxConstraints(maxWidth: pageWidth),
      ),
      snackBarTheme: theme.snackBarTheme.copyWith(
        behavior: SnackBarBehavior.floating,
        width: dialogWidth,
      ),
    );
  }
}
