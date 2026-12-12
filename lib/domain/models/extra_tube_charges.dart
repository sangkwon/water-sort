import 'package:flutter/foundation.dart';

/// Rechargeable "add an empty tube" charges.
///
/// One charge is regained every [interval], up to [max]. [anchor] is the moment
/// from which the next charge accrues; it is meaningless while full.
@immutable
class ExtraTubeCharges {
  const ExtraTubeCharges({required this.charges, required this.anchor});

  static const int max = 5;
  static const Duration interval = Duration(minutes: 30);

  /// Extra tubes a single level may receive.
  static const int perLevelLimit = 1;

  final int charges;
  final DateTime anchor;

  factory ExtraTubeCharges.full(DateTime now) => ExtraTubeCharges(charges: max, anchor: now);

  bool get isFull => charges >= max;

  /// Applies charges regained up to [now].
  ExtraTubeCharges refreshed(DateTime now) {
    if (isFull) return this;
    final elapsed = now.difference(anchor);
    if (elapsed.isNegative) {
      // Clock moved backwards: restart the wait from now rather than lock up.
      return ExtraTubeCharges(charges: charges, anchor: now);
    }
    final gained = elapsed.inMicroseconds ~/ interval.inMicroseconds;
    if (gained <= 0) return this;
    final total = charges + gained;
    if (total >= max) return ExtraTubeCharges(charges: max, anchor: now);
    return ExtraTubeCharges(charges: total, anchor: anchor.add(interval * gained));
  }

  /// Spends one charge, or returns null when none is available.
  ExtraTubeCharges? spend(DateTime now) {
    final current = refreshed(now);
    if (current.charges <= 0) return null;
    return ExtraTubeCharges(
      charges: current.charges - 1,
      // Leaving the full state starts the recharge clock.
      anchor: current.isFull ? now : current.anchor,
    );
  }

  /// Time until the next charge, or null when full.
  Duration? timeToNext(DateTime now) {
    final current = refreshed(now);
    if (current.isFull) return null;
    final left = current.anchor.add(interval).difference(now);
    return left.isNegative ? Duration.zero : left;
  }

  @override
  bool operator ==(Object other) =>
      other is ExtraTubeCharges && other.charges == charges && other.anchor == anchor;

  @override
  int get hashCode => Object.hash(charges, anchor);
}
