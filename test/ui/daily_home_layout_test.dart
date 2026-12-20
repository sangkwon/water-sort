import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/main.dart';
import 'package:watersort/ui/providers.dart';
import '../helpers/fake_audio.dart';
import '../helpers/test_hive.dart';

/// Dark-theme home keeps fitting with the daily puzzle button (#76).
void main() {
  setUpAll(initAudioOutsideFakeAsync);
  setUp(installFakeAudio);
  for (final (w, h) in [(411.0, 914.0), (360.0, 780.0), (360.0, 760.0), (360.0, 759.0), (320.0, 693.0)]) {
    testWidgets('dark home fits at $w x $h', (tester) async {
      final hive = await tester.runAsync(TestHive.open);
      await hive!.repository().setHolidayGreetingShown();
      await hive.repository().setThemePack('midnight');
      tester.view.physicalSize = Size(w * 2, h * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(overrides: [hiveServiceProvider.overrideWithValue(hive.service)], child: const WaterSortApp()),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
    });
  }
}
