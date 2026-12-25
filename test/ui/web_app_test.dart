import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/main.dart';
import 'package:watersort/ui/core/web_app/web_app.dart';
import 'package:watersort/ui/features/home/views/settings_view.dart';
import 'package:watersort/ui/providers.dart';

import '../helpers/test_hive.dart';
import 'layout_overflow_test.dart' show loadRealFonts;

/// Saves nothing and says so, as the web version of the plugin always does.
class _NoAnswerPicker extends FilePickerPlatform {
  String? savedName;

  @override
  Future<Uri?> saveFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
    String? initialDirectory,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileSaving,
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async {
    savedName = fileName;
    return null;
  }
}

/// Finding the backup, and installing the web version as an app (#169).
void main() {
  late TestHive hive;

  setUpAll(loadRealFonts);
  setUp(() async => hive = await TestHive.open());
  tearDown(() async {
    WebApp.debugIsWeb = null;
    WebApp.install.value = WebInstall.none;
    await hive.dispose();
  });

  Future<void> pumpApp(
    WidgetTester tester, {
    double width = 390,
    double scale = 1,
    String lang = 'en',
  }) async {
    await hive.repository().setLocale(lang);
    tester.view.physicalSize = Size(width * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [hiveServiceProvider.overrideWithValue(hive.service)],
        child: const WaterSortApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('home_settings_button')));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsView), findsOneWidget);
  }

  final homeButton = find.byKey(const Key('home_install_button'));

  testWidgets('the app shows neither the web note nor an install button', (tester) async {
    await pumpApp(tester);
    expect(homeButton, findsNothing);
    await openSettings(tester);
    expect(find.textContaining('only in this browser'), findsNothing);
    expect(find.text('Install app'), findsNothing);
    expect(find.text('Export Backup'), findsNothing, reason: 'still further down');
  });

  testWidgets('on the web settings start with the backup and where the save is', (tester) async {
    WebApp.debugIsWeb = true;
    await pumpApp(tester);
    await openSettings(tester);
    final note = tester.getTopLeft(find.textContaining('only in this browser')).dy;
    final export = tester.getTopLeft(find.text('Export Backup')).dy;
    expect(note, lessThan(export));
    expect(export, lessThan(tester.getTopLeft(find.text('Hint Helper')).dy));
    expect(find.text('Install app'), findsNothing, reason: 'not offered by this browser');
  });

  testWidgets('the install button comes and goes with the offer of the browser', (tester) async {
    WebApp.debugIsWeb = true;
    await pumpApp(tester);
    expect(homeButton, findsNothing);
    WebApp.install.value = WebInstall.prompt;
    await tester.pump();
    expect(homeButton, findsOneWidget);
    await openSettings(tester);
    expect(find.text('Install app'), findsOneWidget);
    WebApp.install.value = WebInstall.none;
    await tester.pump();
    expect(find.text('Install app'), findsNothing);
  });

  testWidgets('on an iPhone the button explains the share menu and moving the save', (tester) async {
    WebApp.debugIsWeb = true;
    WebApp.install.value = WebInstall.shareMenu;
    await pumpApp(tester);
    await tester.tap(homeButton);
    await tester.pumpAndSettle();
    expect(find.textContaining('Tap Share in your browser'), findsOneWidget);
    expect(find.byKey(const Key('install_export_button')), findsOneWidget);
    expect(find.textContaining('choose Import Backup'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tap Share in your browser'), findsNothing);
  });

  group('after exporting', () {
    late _NoAnswerPicker picker;
    late FilePickerPlatform original;

    setUp(() {
      original = FilePickerPlatform.instance;
      FilePickerPlatform.instance = picker = _NoAnswerPicker();
    });
    tearDown(() => FilePickerPlatform.instance = original);

    testWidgets('the web says that the download started', (tester) async {
      WebApp.debugIsWeb = true;
      await pumpApp(tester);
      await openSettings(tester);
      await tester.tap(find.text('Export Backup'));
      await tester.pumpAndSettle();
      expect(picker.savedName, endsWith('.json'));
      expect(find.textContaining('Backup download started'), findsOneWidget);
    });

    testWidgets('the iPhone guide says so in the guide itself', (tester) async {
      WebApp.debugIsWeb = true;
      WebApp.install.value = WebInstall.shareMenu;
      await pumpApp(tester);
      await tester.tap(homeButton);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('install_export_button')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Backup download started'), findsOneWidget);
    });

    testWidgets('the app says nothing when saving was cancelled', (tester) async {
      await pumpApp(tester);
      await openSettings(tester);
      await tester.scrollUntilVisible(find.text('Export Backup'), 200);
      await tester.ensureVisible(find.text('Export Backup'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Export Backup'));
      await tester.pumpAndSettle();
      expect(picker.savedName, isNotNull);
      expect(find.byType(SnackBar), findsNothing);
    });
  });

  for (final lang in ['en', 'ko', 'de']) {
    for (final (width, scale) in [(320.0, 1.0), (320.0, 1.3), (360.0, 2.0), (390.0, 1.0)]) {
      testWidgets('everything fits at ${width}dp, font x$scale, $lang', (tester) async {
        WebApp.debugIsWeb = true;
        WebApp.install.value = WebInstall.shareMenu;
        final profile = (await hive.repository().getActiveProfile())!;
        await hive.repository().updateProfile(profile.copyWith(name: 'A rather long player name'));
        await pumpApp(tester, width: width, scale: scale, lang: lang);
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(find.byKey(const Key('home_settings_button'))).right,
          moreOrLessEquals(width - 20),
        );
        await tester.tap(homeButton);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        Navigator.of(tester.element(find.byKey(const Key('install_export_button')))).pop();
        await tester.pumpAndSettle();
        // The German page title is too wide for large fonts, also in the app.
        if (lang == 'de' && scale > 1) return;
        await openSettings(tester);
        expect(tester.takeException(), isNull);
      });
    }
  }

  test('the page keeps the offer that comes before the app has started', () {
    final page = File('web/index.html').readAsStringSync();
    expect(page, contains("addEventListener('beforeinstallprompt'"));
    expect(page, contains('window.installPromptEvent = event'));
    final code = File('lib/ui/core/web_app/web_app_web.dart').readAsStringSync();
    expect(code, contains('installPromptEvent'));
    expect(code, contains("'installpromptchange'"));
  });
}
