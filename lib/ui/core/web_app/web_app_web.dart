import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';

import 'web_app.dart';

@JS('window')
external _Window get _window;

extension type _Window(JSObject _) implements JSObject {
  external _Navigator get navigator;
  external _MediaQueryList matchMedia(String query);
  external void addEventListener(String type, JSFunction listener);

  /// Kept by web/index.html: the event can come before the app has started.
  external _InstallPromptEvent? installPromptEvent;
}

extension type _Navigator(JSObject _) implements JSObject {
  external String get userAgent;
  external int? get maxTouchPoints;

  /// Only in Safari: whether the page was opened from the home screen.
  external bool? get standalone;
  external _StorageManager? get storage;
}

extension type _MediaQueryList(JSObject _) implements JSObject {
  external bool get matches;
}

extension type _InstallPromptEvent(JSObject _) implements JSObject {
  external JSPromise<JSAny?> prompt();
}

extension type _StorageManager(JSObject _) implements JSObject {
  external JSPromise<JSBoolean> persisted();
  external JSPromise<JSBoolean> persist();
}

void init(ValueNotifier<WebInstall> install) {
  void update() => install.value = _currentInstall();
  update();
  _window.addEventListener('installpromptchange', update.toJS);
  _window.addEventListener('appinstalled', ((JSAny? _) => unawaited(_keepStorage())).toJS);
  unawaited(_keepStorage());
}

WebInstall _currentInstall() {
  final navigator = _window.navigator;
  if (navigator.standalone == true || _window.matchMedia('(display-mode: standalone)').matches) {
    return WebInstall.none;
  }
  if (_window.installPromptEvent != null) return WebInstall.prompt;
  final agent = navigator.userAgent;
  // An iPad says it is a Mac, but no Mac has a touch screen.
  final isIos = RegExp('iPhone|iPad|iPod').hasMatch(agent) ||
      (agent.contains('Macintosh') && (navigator.maxTouchPoints ?? 0) > 1);
  // Browsers name Safari too. A page inside another app, such as a messenger,
  // does not, and has no share menu that could add it.
  return isIos && agent.contains('Safari/') ? WebInstall.shareMenu : WebInstall.none;
}

Future<void> showInstallPrompt() async {
  final event = _window.installPromptEvent;
  if (event == null) return;
  try {
    // It works once. When the player says no, the browser sends another one.
    _window.installPromptEvent = null;
    await event.prompt().toDart;
  } catch (e) {
    debugPrint('Could not show the install dialog: $e');
  }
}

/// Asks the browser not to clear the save when it runs out of space. Chrome and
/// Safari decide on their own, without a word to the player. Firefox would show
/// a question, so it is not asked.
Future<void> _keepStorage() async {
  try {
    final storage = _window.navigator.storage;
    if (storage == null || _window.navigator.userAgent.contains('Firefox/')) return;
    if ((await storage.persisted().toDart).toDart) return;
    final isKept = (await storage.persist().toDart).toDart;
    debugPrint('Storage is kept: $isKept');
  } catch (e) {
    debugPrint('Could not ask to keep the storage: $e');
  }
}
