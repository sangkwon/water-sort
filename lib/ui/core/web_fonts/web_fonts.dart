import 'package:flutter/foundation.dart';

import 'web_fonts_stub.dart' if (dart.library.js_interop) 'web_fonts_web.dart' as platform;

/// The web has no system fonts to fall back on: a character Fredoka lacks is a
/// box until Flutter has downloaded a font for it. So the web version brings
/// small fonts of its own, holding only the characters the app uses (#153).
/// They are in web/fonts, which keeps them out of the Android app.
abstract final class WebFonts {
  static const String korean = 'WaterSortKorean';
  static const String emoji = 'WaterSortEmoji';

  /// Files in web/fonts by font family. web/index.html fetches them early.
  static const Map<String, List<String>> files = {
    korean: ['NotoSansKR-400.ttf', 'NotoSansKR-700.ttf'],
    emoji: ['NotoColorEmoji.ttf'],
  };

  /// For `fontFamilyFallback`. Null outside the web: the system fonts do it.
  static const List<String>? fallback = kIsWeb ? [korean, emoji] : null;

  /// Loads the fonts on the web, and does nothing elsewhere. It never fails and
  /// never takes long: without them the app still starts, and Flutter goes back
  /// to downloading its own.
  static Future<void> load() => platform.loadWebFonts(files);
}
