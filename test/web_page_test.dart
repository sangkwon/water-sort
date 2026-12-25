import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// tool/build_web.sh serves every build from a folder of its own, which is gone
/// after the next deploy (#155). What an installed app holds on to must not
/// point there.
void main() {
  test('an installed app stays the same app at the root', () {
    final manifest = jsonDecode(File('web/manifest.json').readAsStringSync()) as Map<String, dynamic>;
    expect(manifest['id'], '/');
    expect(manifest['start_url'], '/');
    expect(manifest['scope'], '/');
    for (final icon in (manifest['icons'] as List).cast<Map<String, dynamic>>()) {
      final src = icon['src'] as String;
      expect(src, startsWith('/icons/'));
      expect(File('web$src').existsSync(), isTrue, reason: src);
    }
  });

  test('the page finds the manifest and icons at the root', () {
    final page = File('web/index.html').readAsStringSync();
    expect(page, contains('<link rel="manifest" href="/manifest.json">'));
    expect(page, contains('href="/icons/Icon-192.png"'));
    expect(page, contains('href="/favicon.png"'));
  });
}
