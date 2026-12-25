import 'dart:js_interop';

@JS('document.querySelector')
external _Meta? _querySelector(String selectors);

extension type _Meta(JSObject _) implements JSObject {
  external String get content;
}

/// tool/build_web.sh writes it into index.html. Inside the app it would change
/// the app's files, and with them their address, on every deploy: browsers would
/// download the whole game again even when nothing else is new (#155).
String buildVersion() => _querySelector('meta[name="version"]')?.content ?? '';
