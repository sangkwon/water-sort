import 'package:flame/extensions.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/domain/models/game_level.dart';
import 'package:watersort/domain/models/tube.dart';
import 'package:watersort/main.dart';
import 'package:watersort/ui/core/wide_screen.dart';
import 'package:watersort/ui/features/game/views/game_view.dart';
import 'package:watersort/ui/features/game/views/tube_layout.dart';
import 'package:watersort/ui/features/home/views/settings_view.dart';
import 'package:watersort/ui/features/level_select/views/level_select_view.dart';
import 'package:watersort/ui/features/multiplayer/views/multiplayer_view.dart';
import 'package:watersort/ui/features/random/views/random_setup_view.dart';
import 'package:watersort/ui/providers.dart';

import '../helpers/app_harness.dart';
import '../helpers/fake_audio.dart';
import '../helpers/fixed_level_generator.dart';
import '../helpers/test_hive.dart';
import 'layout_overflow_test.dart' show loadRealFonts;

const _r = Color(0xFFFF0000);
const _g = Color(0xFF00FF00);
const _level = GameLevel(
  levelNumber: 1,
  optimalMoves: 3,
  tubes: [
    Tube(colors: [_r, _r, _g, _g]),
    Tube(colors: [_g, _g, _r, _r]),
    Tube(colors: []),
  ],
);

const _phones = [Size(360, 640), Size(412, 915), Size(480, 1000), Size(WideScreen.pageWidth, 900)];
const _windows = [Size(561, 900), Size(820, 1180), Size(915, 412), Size(1440, 900), Size(1920, 1080), Size(3440, 1300)];

final Map<String, Widget Function()> _pages = {
  'level select': () => const LevelSelectView(),
  'random puzzle': () => const RandomSetupView(),
  'multiplayer': () => const MultiplayerView(),
  'settings': () => const SettingsView(),
  'game': () => const GameView(levelNumber: 1),
};

void main() {
  late TestHive hive;

  setUpAll(loadRealFonts);
  setUpAll(initAudioOutsideFakeAsync);
  setUp(installFakeAudio);
  setUp(() async {
    hive = await TestHive.open();
    await hive.repository().setHolidayGreetingShown();
    await hive.repository().setLocale('en');
    WideScreen.enabled = true;
  });
  tearDown(() async {
    WideScreen.enabled = false;
    await hive.dispose();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  void resize(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
  }

  Future<void> open(WidgetTester tester, Size size, String? page) async {
    resize(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          hiveServiceProvider.overrideWithValue(hive.service),
          levelGeneratorProvider.overrideWithValue(FixedLevelGenerator(_level)),
        ],
        child: const WaterSortApp(),
      ),
    );
    await settle(tester);
    if (page == null) return;
    tester.state<NavigatorState>(find.byType(Navigator)).push(
          MaterialPageRoute<void>(builder: (_) => _pages[page]!()),
        );
    await settle(tester);
    if (page == 'game') await waitForGame(tester);
  }

  /// Where everything on the screen is.
  List<String> places(WidgetTester tester) => [
        for (final e in find.byWidgetPredicate((w) => w is! Theme).evaluate())
          if (e.renderObject case final RenderBox box when box.hasSize && e is RenderObjectElement)
            '${e.widget.runtimeType} ${box.localToGlobal(Offset.zero)} ${box.size}',
      ];

  for (final page in [null, ..._pages.keys]) {
    testWidgets('${page ?? 'home'} on a phone is laid out as in the app', (tester) async {
      for (final size in _phones) {
        WideScreen.enabled = false;
        await open(tester, size, page);
        final app = places(tester);
        WideScreen.enabled = true;
        await open(tester, size, page);
        expect(app, isNotEmpty);
        // The room code on the multiplayer page is random.
        if (page == 'multiplayer') {
          expect(places(tester).length, app.length, reason: '$size');
        } else {
          expect(places(tester), app, reason: '$size');
        }
      }
    });
  }

  testWidgets('dialogs on a phone are laid out as in the app', (tester) async {
    for (final size in _phones) {
      final seen = <List<String>>[];
      for (final web in [false, true]) {
        WideScreen.enabled = web;
        await open(tester, size, 'game');
        await tester.tap(find.byIcon(Icons.refresh_rounded));
        await settle(tester);
        expect(find.byType(Dialog), findsOneWidget);
        seen.add(places(tester));
      }
      expect(seen.last, seen.first, reason: '$size');
    }
  });

  testWidgets('the app keeps its layout on a tablet', (tester) async {
    WideScreen.enabled = false;
    await open(tester, const Size(1180, 820), 'level select');
    expect(tester.getSize(find.byKey(const Key('level_next_button'))).width, 1180 - 48);
  });

  for (final size in _windows) {
    testWidgets('pages stay in the middle of a ${size.width.toInt()}x${size.height.toInt()} window', (tester) async {
      void inPage(Finder finder) {
        final rect = tester.getRect(finder);
        expect(rect.width, lessThanOrEqualTo(WideScreen.pageWidth));
        expect(rect.center.dx, closeTo(size.width / 2, 0.01));
      }

      await open(tester, size, null);
      inPage(find.byKey(const Key('home_play_button')));
      inPage(find.byKey(const Key('home_level_card')));
      await open(tester, size, 'level select');
      inPage(find.byKey(const Key('level_next_button')));
      await open(tester, size, 'random puzzle');
      inPage(find.byKey(const Key('random_start_button')));
      inPage(find.byKey(const Key('random_difficulty_Easy')));
      await open(tester, size, 'multiplayer');
      await open(tester, size, 'settings');
      await open(tester, size, 'game');
      final page = Rect.fromCenter(center: size.center(Offset.zero), width: WideScreen.pageWidth, height: size.height);
      for (final icon in [Icons.arrow_back_ios_new_rounded, Icons.refresh_rounded, Icons.undo_rounded]) {
        final at = tester.getCenter(find.byIcon(icon).last);
        expect(page.contains(at), isTrue, reason: '$icon at $at');
      }

      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await settle(tester);
      final dialog = tester.getRect(find.descendant(of: find.byType(Dialog), matching: find.byType(Material)).first);
      expect(dialog.width, lessThanOrEqualTo(WideScreen.dialogWidth));
      expect(dialog.center.dx, closeTo(size.width / 2, 0.01));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a game goes on while the window is resized', (tester) async {
    await open(tester, const Size(1440, 900), 'game');
    final game = gameOf(tester);
    await tapTube(tester, 0);
    for (final size in const [Size(700, 500), Size(561, 800), Size(560, 800), Size(400, 700), Size(1900, 320), Size(1440, 900)]) {
      resize(tester, size);
      await settle(tester);
      expect(tester.takeException(), isNull, reason: '$size');
      expect(gameOf(tester), same(game));
      expect(gameState(tester).selectedTubeIndex, 0);
      final board = tester.getSize(gameWidgetFinder);
      for (final tube in game.tubes) {
        final rect = tube.originalPosition.toOffset() & tube.size.toSize();
        expect((Offset.zero & board).contains(rect.topLeft), isTrue, reason: '$size $rect');
        expect((Offset.zero & board).contains(rect.bottomRight), isTrue, reason: '$size $rect');
      }
    }
    await tapTube(tester, 2);
    await settle(tester);
    expect(gameState(tester).moveCount, 1);
    await tester.pump(const Duration(seconds: 3));
  });

  group('tubes on a wide board', () {
    TubeLayout layout(int tubes, Size board, {int extra = 0, bool wide = true, int? rowCount}) => computeTubeLayout(
          width: board.width,
          height: board.height,
          tubeCount: tubes,
          capacity: 4,
          colorCount: tubes - 2 - extra,
          extraTubes: extra,
          reservedSlots: 1,
          wide: wide,
          rowCount: rowCount,
        );
    const boards = [Size(820, 1050), Size(1440, 770), Size(1920, 950), Size(3440, 1170), Size(1000, 600)];

    for (final b in boards) {
      test('fit ${b.width.toInt()}x${b.height.toInt()} and are larger, but not huge', () {
        for (var n = 4; n <= 19; n++) {
          final l = layout(n, b);
          final before = layout(n, b, wide: false);
          expect(l.rowCounts.fold<int>(0, (a, c) => a + c), n);
          expect(l.tubeWidth * l.tubeHeight, greaterThanOrEqualTo(before.tubeWidth * before.tubeHeight * 0.95), reason: '$n tubes');
          expect(l.tubeWidth, lessThanOrEqualTo(160 * kTubeScale));
          expect(l.startX(b.width), greaterThan(20));
          expect(l.startY, greaterThanOrEqualTo(28));
          expect(l.rowWidth(l.columns), lessThanOrEqualTo(b.height * 1.5 + 1));
          // An added tube moves nothing (#32), with few tubes as well.
          final added = layout(n + 1, b, extra: 1);
          expect(added.slot(0, 0, b.width), l.slot(0, 0, b.width), reason: '$n tubes');
          final last = added.slot(added.rowCounts.length - 1, added.rowCounts.last - 1, b.width);
          expect(last.right, lessThan(b.width));
        }
      });
    }

    test('four tubes stand in one row, on a tablet too', () {
      for (final b in boards) {
        expect(layout(4, b).rowCounts, [4]);
      }
    });

    test('the long tube keeps its three rows (#149)', () {
      for (final b in boards) {
        final l = layout(15, b, rowCount: 3);
        expect(l.rowCounts, [5, 5, 5]);
        expect(l.longTube(b.width).left, greaterThan(10));
      }
    });
  });
}
