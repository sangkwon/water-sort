import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:watersort/ui/core/web_fonts/web_fonts.dart';

/// The web fonts hold only the characters the app uses (#153). A character that
/// is missing would show as a box on the web while Flutter downloads a font.
void main() {
  const advice = 'Run tool/build_web_fonts.py and commit web/fonts.';

  late final Set<int> fredoka = _characters('assets/fonts/Fredoka-400.ttf');
  late final Set<int> emoji = _characters('web/fonts/NotoColorEmoji.ttf');

  // Keeps Korean words on one line. It is invisible, so it needs no glyph.
  const wordJoiner = 0x2060;

  String missing(Iterable<int> characters, Set<int> covered) => String.fromCharCodes(
        characters.where((c) => c > 0x20 && c != wordJoiner && !covered.contains(c)).toSet(),
      );

  for (final weight in [400, 700]) {
    test('every translated character is in the fonts, weight $weight', () {
      final korean = _characters('web/fonts/NotoSansKR-$weight.ttf');
      expect(korean, contains('한'.runes.single));
      final arbs = Directory('lib/l10n').listSync().whereType<File>().where((f) => f.path.endsWith('.arb'));
      expect(arbs, isNotEmpty);
      for (final arb in arbs) {
        final messages = (jsonDecode(arb.readAsStringSync()) as Map<String, dynamic>)
          ..removeWhere((key, _) => key.startsWith('@'));
        expect(
          missing(messages.values.cast<String>().expand((m) => m.runes), {...fredoka, ...korean, ...emoji}),
          isEmpty,
          reason: '${arb.path}. $advice',
        );
      }
    });
  }

  test('every emoji in the code is in the font', () {
    final comment = RegExp('//.*');
    final used = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .expand((f) => f.readAsStringSync().replaceAll(comment, '').runes)
        .where((c) => c >= 0x1F000 || (c >= 0x2600 && c < 0x2C00));
    expect(used, contains('🔥'.runes.single));
    expect(missing(used, emoji), isEmpty, reason: advice);
  });

  test('the page fetches the same fonts early', () {
    final page = File('web/index.html').readAsStringSync();
    for (final file in WebFonts.files.values.expand((names) => names)) {
      expect(File('web/fonts/$file').existsSync(), isTrue);
      expect(page, contains('<link rel="preload" href="fonts/$file" as="fetch" crossorigin>'));
    }
  });

  test('other platforms keep their system fonts', () {
    expect(WebFonts.fallback, isNull);
  });
}

/// The characters a TrueType font has a glyph for, read from its cmap table.
Set<int> _characters(String path) {
  final data = ByteData.sublistView(File(path).readAsBytesSync());
  final tables = <String, int>{
    for (int i = 0; i < data.getUint16(4); i++)
      String.fromCharCodes([for (int j = 0; j < 4; j++) data.getUint8(12 + i * 16 + j)]):
          data.getUint32(12 + i * 16 + 8),
  };
  final cmap = tables['cmap']!;
  final characters = <int>{};
  for (int i = 0; i < data.getUint16(cmap + 2); i++) {
    final table = cmap + data.getUint32(cmap + 4 + i * 8 + 4);
    switch (data.getUint16(table)) {
      case 4:
        final size = data.getUint16(table + 6); // Twice the number of segments.
        for (int at = 0; at < size; at += 2) {
          final end = data.getUint16(table + 14 + at);
          final start = data.getUint16(table + 16 + size + at);
          final delta = data.getUint16(table + 16 + size * 2 + at);
          final offsetAt = table + 16 + size * 3 + at;
          final offset = data.getUint16(offsetAt);
          for (int c = start; c <= end && c != 0xFFFF; c++) {
            final glyph = offset == 0
                ? (c + delta) & 0xFFFF
                : data.getUint16(offsetAt + offset + (c - start) * 2);
            if (glyph != 0) characters.add(c);
          }
        }
      case 12:
        for (int g = 0; g < data.getUint32(table + 12); g++) {
          final group = table + 16 + g * 12;
          for (int c = data.getUint32(group); c <= data.getUint32(group + 4); c++) {
            characters.add(c);
          }
        }
    }
  }
  return characters;
}
