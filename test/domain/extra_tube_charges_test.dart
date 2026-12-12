import 'package:flutter_test/flutter_test.dart';
import 'package:watersort/domain/models/extra_tube_charges.dart';

void main() {
  final t0 = DateTime(2026, 12, 12, 10);
  const interval = ExtraTubeCharges.interval;

  test('rules: 30 min per charge, max 5, 1 per level', () {
    expect(ExtraTubeCharges.interval, const Duration(minutes: 30));
    expect(ExtraTubeCharges.max, 5);
    expect(ExtraTubeCharges.perLevelLimit, 1);
  });

  test('starts full with no countdown', () {
    final c = ExtraTubeCharges.full(t0);
    expect(c.charges, 5);
    expect(c.isFull, isTrue);
    expect(c.timeToNext(t0), isNull);
    expect(c.refreshed(t0.add(const Duration(days: 1))), c);
  });

  test('spending from full starts the recharge clock', () {
    final spent = ExtraTubeCharges.full(t0).spend(t0)!;
    expect(spent.charges, 4);
    expect(spent.anchor, t0);
    expect(spent.timeToNext(t0), interval);
    expect(spent.timeToNext(t0.add(const Duration(minutes: 10))), const Duration(minutes: 20));
  });

  test('regains one charge per 30 minutes', () {
    final c = ExtraTubeCharges(charges: 1, anchor: t0);
    expect(c.refreshed(t0.add(const Duration(minutes: 29))).charges, 1);
    final after30 = c.refreshed(t0.add(interval));
    expect(after30.charges, 2);
    expect(after30.anchor, t0.add(interval));
    final after75 = c.refreshed(t0.add(const Duration(minutes: 75)));
    expect(after75.charges, 3);
    // Leftover 15 min carries over toward the next charge.
    expect(after75.timeToNext(t0.add(const Duration(minutes: 75))), const Duration(minutes: 15));
  });

  test('never exceeds max', () {
    final c = ExtraTubeCharges(charges: 0, anchor: t0);
    final later = c.refreshed(t0.add(const Duration(hours: 10)));
    expect(later.charges, ExtraTubeCharges.max);
    expect(later.isFull, isTrue);
  });

  test('spending keeps the running clock when not full', () {
    final c = ExtraTubeCharges(charges: 3, anchor: t0);
    final now = t0.add(const Duration(minutes: 10));
    final spent = c.spend(now)!;
    expect(spent.charges, 2);
    expect(spent.anchor, t0);
  });

  test('cannot spend with no charges', () {
    final c = ExtraTubeCharges(charges: 0, anchor: t0);
    expect(c.spend(t0.add(const Duration(minutes: 5))), isNull);
    // ...but can once one has recharged.
    expect(c.spend(t0.add(interval))!.charges, 0);
  });

  test('clock moving backwards restarts the wait instead of locking up', () {
    final c = ExtraTubeCharges(charges: 2, anchor: t0);
    final past = t0.subtract(const Duration(hours: 1));
    final r = c.refreshed(past);
    expect(r.charges, 2);
    expect(r.anchor, past);
  });
}
