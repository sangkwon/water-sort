#!/usr/bin/env python3
"""Builds the small fonts in web/fonts (#153).

Fredoka has no Korean letters and no emoji. On the web, Flutter downloads them
only once they are on screen and shows boxes until then. These fonts hold just
the characters the app uses, so they are ready before the first screen.

Run it again when test/ui/web_fonts_test.dart says a character is missing:

  pip install fonttools
  python3 tool/build_web_fonts.py NotoSansKR[wght].ttf NotoColorEmoji-Regular.ttf

Both source fonts are at https://github.com/google/fonts, in ofl/notosanskr and
ofl/notocoloremoji.
"""
import glob
import json
import os
import re
import sys

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'web', 'fonts')

# Not in the app's own files: Flutter's Korean labels (license page, text
# selection menu, tooltips) and the names of days and months.
FLUTTER_KOREAN = (
    '가각간개검결계고공과그금기꺼끝난날남났내널넣년뉴늘니다단닫달당대더도동되됨두뒤드라래려력로료른를린림마막메면모목못바백번'
    '범벗보복분붙사삭상새색선세소속수숨스습시식아않알약어얼업없었여연열오왼요원월웹위유으을음이인일입자작잘장저전접정제종중지'
    '짜째쪽찾채첫체초취치침캔캘크타탐택탭텍토트팝페펼표하한항행형화확환효후히힘'
)


def translated_characters():
    text = FLUTTER_KOREAN
    for path in glob.glob(os.path.join(ROOT, 'lib', 'l10n', '*.arb')):
        with open(path, encoding='utf-8') as file:
            text += ''.join(v for k, v in json.load(file).items() if not k.startswith('@'))
    return {ord(c) for c in text}


def code_characters():
    """What the Dart files hold: emoji are written there, not translated."""
    text = ''
    for path in glob.glob(os.path.join(ROOT, 'lib', '**', '*.dart'), recursive=True):
        with open(path, encoding='utf-8') as file:
            text += re.sub(r'//.*', '', file.read())
    return {ord(c) for c in text}


def write_subset(font, characters, name):
    options = subset.Options()
    options.layout_features = ['ccmp', 'kern', 'liga', 'locl', 'mark', 'mkmk']
    options.hinting = False
    options.name_IDs = [0, 1, 2, 3, 4, 6, 13, 14]
    subsetter = subset.Subsetter(options)
    subsetter.populate(unicodes=characters)
    subsetter.subset(font)
    path = os.path.join(OUT, name)
    font.save(path)
    print(f'{name}: {len(font.getBestCmap())} characters, {os.path.getsize(path)} bytes')


def main():
    korean_source, emoji_source = sys.argv[1:3]
    os.makedirs(OUT, exist_ok=True)

    fredoka = set(TTFont(os.path.join(ROOT, 'assets', 'fonts', 'Fredoka-400.ttf')).getBestCmap())
    translated = {c for c in translated_characters() if c > 0x20} - fredoka
    emoji = (translated | code_characters()) & set(TTFont(emoji_source).getBestCmap()) - fredoka
    korean = translated - emoji

    for weight in (400, 700):
        font = instancer.instantiateVariableFont(
            TTFont(korean_source), {'wght': weight}, updateFontNames=True)
        write_subset(font, korean, f'NotoSansKR-{weight}.ttf')
    font = TTFont(emoji_source)
    if 'SVG ' in font:
        del font['SVG ']  # A second copy of the emoji. Flutter draws the COLR one.
    write_subset(font, emoji, 'NotoColorEmoji.ttf')


main()
