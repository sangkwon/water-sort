import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/hidden_water.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/domain/use_cases/level_generator.dart';

const r = Color(0xFFFF0000);
const g = Color(0xFF00FF00);
const b = Color(0xFF0000FF);

void main() {
  test('applies from level 13 on, to levels ending in 3 or 8', () {
    final levels = [for (int n = 1; n <= 40; n++) if (HiddenWater.appliesTo(n)) n];
    expect(levels, [13, 18, 23, 28, 33, 38]);
  });

  test('hides 1 cell up to level 28 and 2 from level 33, none in an empty tube', () {
    const tubes = [Tube(colors: [r, g, b, r]), Tube(colors: [])];
    for (final n in [13, 18, 23, 28]) {
      expect(HiddenWater.initial(n, tubes), [1, 0], reason: 'level $n');
    }
    for (final n in [33, 38, 103]) {
      expect(HiddenWater.initial(n, tubes), [2, 0], reason: 'level $n');
    }
    expect(HiddenWater.initial(14, tubes), [0, 0]);
  });

  test('random puzzles hide 1 cell up to 9 colours and 2 above (#143)', () {
    const tubes = [Tube(colors: [r, g, b, r]), Tube(colors: [])];
    expect([for (final c in [3, 6, 9, 12, 16]) HiddenWater.initialRandom(c, tubes).first], [1, 1, 1, 2, 2]);
    expect(HiddenWater.initialRandom(16, tubes).last, 0);
  });

  test('a run that reaches the top is shown whole', () {
    const tubes = [
      Tube(colors: [r, g, g, g]), // run reaches into the hidden half
      Tube(colors: [r, g, g, b]), // same colour pair, but still covered
      Tube(colors: [r, g]),
      Tube(colors: [r, r]),
    ];
    expect(HiddenWater.reveal(tubes, [2, 2, 2, 2]), [1, 2, 1, 0]);
  });

  test('unusable saved counts hide nothing', () {
    const tubes = [Tube(colors: [r, g, b, r]), Tube(colors: [])];
    expect(HiddenWater.fromSaved([2, 0], tubes), [2, 0]);
    for (final raw in [null, 'x', [2], [2, -1], [2, 'x']]) {
      expect(HiddenWater.fromSaved(raw, tubes), [0, 0], reason: '$raw');
    }
  });

  test('every generated hidden level up to 200 hides water in 4-cell tubes', () {
    for (int n = 13; n <= 200; n++) {
      if (!HiddenWater.appliesTo(n)) continue;
      final tubes = LevelGenerator().generate(n).tubes;
      expect(tubes.first.capacity, 4, reason: 'level $n');
      final hidden = HiddenWater.initial(n, tubes);
      final cells = n < 33 ? 1 : 2;
      expect(hidden.any((c) => c == cells), isTrue, reason: 'level $n');
      expect(hidden.every((c) => c <= cells), isTrue, reason: 'level $n');
    }
  });
}
