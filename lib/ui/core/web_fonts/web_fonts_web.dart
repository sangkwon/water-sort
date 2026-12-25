import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

@JS('fetch')
external JSPromise<_Response> _fetch(String url);

extension type _Response(JSObject _) implements JSObject {
  external bool get ok;
  external JSPromise<JSArrayBuffer> arrayBuffer();
}

Future<void> loadWebFonts(Map<String, List<String>> files) async {
  await Future.wait([
    for (final MapEntry(key: family, value: names) in files.entries) _loadFamily(family, names),
  ]).timeout(const Duration(seconds: 5), onTimeout: () => const []);
}

Future<void> _loadFamily(String family, List<String> names) async {
  try {
    final loader = FontLoader(family);
    for (final bytes in await Future.wait(names.map(_download))) {
      loader.addFont(Future.value(bytes));
    }
    await loader.load();
  } catch (e) {
    debugPrint('Could not load the font $family: $e');
  }
}

Future<ByteData> _download(String name) async {
  final response = await _fetch('fonts/$name').toDart;
  if (!response.ok) throw StateError('$name is not there');
  return (await response.arrayBuffer().toDart).toDart.asByteData();
}
