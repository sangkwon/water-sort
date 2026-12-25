import 'package:flutter/foundation.dart';

import 'web_app_stub.dart' if (dart.library.js_interop) 'web_app_web.dart' as platform;

/// How the game can be put on the home screen from here (#169).
enum WebInstall {
  /// Not on the web, installed already, or a browser that offers no way.
  none,

  /// The browser shows its own dialog when asked: Chrome, Edge and Samsung
  /// Internet.
  prompt,

  /// iPhone and iPad: only the player can do it, in the share menu.
  shareMenu,
}

/// The web version as an app of its own, and the storage it has.
abstract final class WebApp {
  /// On the web the save is in this browser only, and can be lost with it.
  @visibleForTesting
  static bool? debugIsWeb;
  static bool get isWeb => debugIsWeb ?? kIsWeb;

  /// Changes while the game runs: browsers offer the dialog some time after the
  /// page has loaded, and take it back once the game is installed.
  static final ValueNotifier<WebInstall> install = ValueNotifier(WebInstall.none);

  /// Call once at the start. Does nothing outside the web.
  static void init() => platform.init(install);

  /// Opens the browser's dialog, for [WebInstall.prompt].
  static Future<void> showInstallPrompt() => platform.showInstallPrompt();
}
