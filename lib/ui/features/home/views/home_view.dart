import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:watersort/ui/core/wide_screen.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
import 'package:watersort/ui/core/widgets/snowfall_overlay.dart';
import 'package:watersort/ui/core/widgets/tangible_button.dart';
import 'package:watersort/domain/models/daily_puzzle.dart';
import 'package:watersort/ui/features/daily/daily_widgets.dart';
import 'package:watersort/ui/features/game/views/game_view.dart';
import 'package:watersort/ui/features/level_select/views/level_select_view.dart';
import 'package:watersort/ui/features/random/views/random_setup_view.dart';
import 'package:watersort/ui/providers.dart';
import 'package:watersort/ui/features/home/view_models/home_view_model.dart';
import 'package:watersort/domain/models/user_profile.dart';
import 'package:watersort/ui/features/home/views/settings_view.dart';
import 'package:watersort/ui/features/multiplayer/views/multiplayer_view.dart';

/// Tells [HomeView] when the page above it closes. Must be one of the app
/// navigator's observers.
final homeRouteObserver = RouteObserver<PageRoute<dynamic>>();

class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> with RouteAware {
  late final AppLifecycleListener _lifecycleListener;
  Timer? _midnightTimer;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(onResume: _refresh);
    _scheduleMidnightRefresh();
    Future.microtask(
      () => ref.read(homeViewModelProvider.notifier).loadProgress(),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) homeRouteObserver.subscribe(this, route);
  }

  /// Home is shown again. Awaiting the push instead would miss games opened
  /// with the Next Level button: it replaces the route, which ends that wait
  /// before the next level is played (#93).
  @override
  void didPopNext() => _refresh();

  @override
  void dispose() {
    homeRouteObserver.unsubscribe(this);
    _midnightTimer?.cancel();
    _lifecycleListener.dispose();
    super.dispose();
  }

  /// Re-reads everything home shows: saved game, progress and daily puzzle.
  /// Timers may not run while the app is in the background, so the midnight
  /// one is set again too.
  void _refresh() {
    ref.read(homeViewModelProvider.notifier).loadProgress();
    _scheduleMidnightRefresh();
  }

  /// Shows the new day's puzzle once the date has changed.
  void _refreshDaily() {
    ref.read(homeViewModelProvider.notifier).refreshDaily();
    _scheduleMidnightRefresh();
  }

  void _scheduleMidnightRefresh() {
    _midnightTimer?.cancel();
    final now = DailyPuzzle.clock();
    final midnight = DateTime(now.year, now.month, now.day + 1);
    // A second late, so the date has surely changed when it fires.
    _midnightTimer = Timer(
      midnight.difference(now) + const Duration(seconds: 1),
      _refreshDaily,
    );
  }

  void _showHolidayGreetingDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: const Color(0xFFFFD166).withValues(alpha: 0.45),
            width: 1.2,
          ),
        ),
        title: Row(
          children: [
            const Icon(
              Icons.ac_unit_rounded,
              color: Color(0xFFFFD166),
              size: 22,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l10n.holidayDialogTitle,
                style: TextStyle(
                  fontFamily: AppColors.font,
                  fontSize: 24,
                  color: AppColors.headingWhite,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          l10n.holidayDialogMessage,
          style: TextStyle(
            fontSize: 14,
            color: AppColors.headingWhite.withValues(alpha: 0.85),
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              l10n.holidayDialogLaterBtn,
              style: TextStyle(
                fontFamily: AppColors.font,
                fontSize: 15,
                color: AppColors.subtext,
                letterSpacing: 0.8,
              ),
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD166),
              foregroundColor: const Color(0xFF141418),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              if (!ref.read(homeViewModelProvider).isHolidayModeEnabled) {
                ref.read(homeViewModelProvider.notifier).toggleHolidayMode();
              }
            },
            icon: const Icon(Icons.ac_unit_rounded, size: 18),
            label: Text(
              l10n.holidayDialogTryBtn,
              style: TextStyle(
                fontFamily: AppColors.font,
                fontSize: 15,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(homeViewModelProvider, (prev, next) {
      if (next.shouldShowHolidayGreeting &&
          !(prev?.shouldShowHolidayGreeting ?? false)) {
        ref.read(homeViewModelProvider.notifier).markHolidayGreetingShown();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _showHolidayGreetingDialog(context);
        });
      }
    });

    final state = ref.watch(homeViewModelProvider);
    final l10n = AppLocalizations.of(context)!;
    final bgImage = holidayBackgroundImage(state.isHolidayModeEnabled);
    final side = WideScreen.margin(context);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Container(
        decoration: bgImage != null
            ? BoxDecoration(
                image: DecorationImage(
                  image: bgImage,
                  fit: BoxFit.cover,
                  colorFilter: ColorFilter.mode(
                    Colors.black.withValues(alpha: 0.45),
                    BlendMode.darken,
                  ),
                ),
              )
            : null,
        child: Stack(
          children: [
            if (state.isHolidayModeEnabled) const SnowfallOverlay(),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20 + side, 12, 20 + side, 16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (state.activeProfile != null)
                          _profileChip(state.activeProfile!)
                        else
                          const SizedBox.shrink(),
                        _SettingsButton(
                          tooltip: l10n.settings,
                          onTap: () => _push(const SettingsView()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (state.isHolidayModeEnabled) ...[
                      _holidayPill(l10n),
                      const SizedBox(height: 8),
                    ],
                    // Home never scrolls (#81) and is not scaled down (#88):
                    // the menu keeps its size and the logo takes what is left.
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, area) => Column(
                          children: [
                            Expanded(child: _hero(l10n)),
                            // Only shrinks when the menu alone is taller than
                            // the window, e.g. in split screen.
                            ConstrainedBox(
                              constraints: BoxConstraints(maxHeight: area.maxHeight),
                              child: FittedBox(
                                key: const Key('home_menu'),
                                fit: BoxFit.scaleDown,
                                child: SizedBox(
                                  width: area.maxWidth,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: _buildMenu(state, l10n),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileChip(UserProfile profile) {
    return GestureDetector(
      onTap: () => _showProfileSwitcherDialog(context),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.accent.withOpacity(0.3),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withOpacity(0.1),
              blurRadius: 8,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              profile.avatarEmoji,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(width: 6),
            Text(
              profile.name,
              style: TextStyle(
                color: AppColors.headingWhite,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _holidayPill(AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: const Color(
          0xFFFFD166,
        ).withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(
            0xFFFFD166,
          ).withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.ac_unit_rounded,
            size: 14,
            color: Color(0xFFFFD166),
          ),
          const SizedBox(width: 6),
          Text(
            l10n.holidayGreeting,
            style: TextStyle(
              fontFamily: AppColors.font,
              fontSize: 13,
              color: Color(0xFFFFD166),
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  /// Opens today's puzzle (#76). The date is fixed when it opens, so a game
  /// that runs past midnight still counts for the day it started.
  void _openDaily() =>
      _push(GameView.daily(dateKey: DailyPuzzle.today().dateKey));

  void _openGame(HomeViewModelState state) => _push(_continueView(state));

  /// Continue resumes whichever game was left unfinished last (#36).
  GameView _continueView(HomeViewModelState state) => GameView.continueFrom(
    ref.read(homeViewModelProvider.notifier).savedGame(),
    currentLevel: state.progress?.currentLevel ?? 1,
  );

  /// The game Continue opens: the saved unfinished game, else the current
  /// level (#59).
  ContinueTarget _continueTarget(HomeViewModelState state) =>
      state.continueTarget ??
      ContinueTarget(level: state.progress?.currentLevel ?? 1);

  /// Opens a page. [didPopNext] refreshes home when it closes.
  void _push(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }

  static const double _bottlesHeight = 96;

  /// Logo, subtitle and, where there is room, the bottle picture. Shrinks to
  /// the space the menu leaves.
  Widget _hero(AppLocalizations l10n) {
    return LayoutBuilder(
      builder: (context, area) => Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: area.maxWidth,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // The logo is a picture: it does not follow the font size.
                MediaQuery.withClampedTextScaling(
                  minScaleFactor: 1.15,
                  maxScaleFactor: 1.15,
                  child: CafeLogo(text: l10n.appTitle.toUpperCase()),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.homeSubtitle.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppColors.font,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.subtext,
                    letterSpacing: 1.4,
                  ),
                ),
                if (area.maxHeight >= 180 + _bottlesHeight) ...[
                  const SizedBox(height: 16),
                  const SizedBox(
                    width: 175,
                    height: _bottlesHeight,
                    child: CustomPaint(painter: CafeBottlesPainter()),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Home (#88): one big button that keeps playing, today's puzzle, then an
  /// entry to each mode. Level and difficulty are picked on their own pages.
  List<Widget> _buildMenu(HomeViewModelState state, AppLocalizations l10n) {
    return [
      const SizedBox(height: 16),
      _playButton(state, l10n),
      const SizedBox(height: 14),
      if (state.daily != null) ...[
        DailyPuzzleCard(summary: state.daily!, onTap: _openDaily),
        const SizedBox(height: 10),
      ],
      _modeCard(
        key: const Key('home_level_card'),
        icon: Icons.emoji_events_rounded,
        title: l10n.levelGame,
        page: const LevelSelectView(),
      ),
      const SizedBox(height: 10),
      _modeCard(
        key: const Key('home_random_card'),
        icon: Icons.casino_rounded,
        title: l10n.randomPuzzle,
        page: const RandomSetupView(),
      ),
      const SizedBox(height: 10),
      _modeCard(
        key: const Key('home_multiplayer_card'),
        icon: Icons.people_alt_rounded,
        title: l10n.multiplayer,
        page: const MultiplayerView(),
      ),
    ];
  }

  static const _orange = Color(0xFFF5A33C);
  static const _orangeDark = Color(0xFFD9822B);

  /// Continue when a game was left unfinished, else the next level.
  Widget _playButton(HomeViewModelState state, AppLocalizations l10n) {
    final target = _continueTarget(state);
    final isNewPlayer =
        target.level == 1 && (state.progress?.highestLevelCompleted ?? 0) == 0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        TangibleButton(
          key: const Key('home_play_button'),
          text: target.isSaved
              ? l10n.continueGame
              : (isNewPlayer ? l10n.startGame : l10n.nextLevel),
          icon: Icons.play_arrow_rounded,
          height: 64,
          fontSize: 24,
          color: _orange,
          lipColor: _orangeDark,
          onPressed: state.isLoading ? null : () => _openGame(state),
        ),
        Positioned(
          right: -8,
          top: -14,
          child: IgnorePointer(
            child: target.isRandom
                ? const CafeLevelBadge.random()
                : CafeLevelBadge(level: target.level),
          ),
        ),
      ],
    );
  }

  Widget _modeCard({
    required Key key,
    required IconData icon,
    required String title,
    required Widget page,
  }) {
    return GestureDetector(
      key: key,
      onTap: () => _push(page),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 13, 12, 13),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderStrong, width: 1.5),
        ),
        child: Row(
          children: [
            Icon(icon, size: 26, color: _orange),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: AppColors.font,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.headingWhite,
                ),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppColors.subtext),
          ],
        ),
      ),
    );
  }

  void _showProfileSwitcherDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final state = ref.watch(homeViewModelProvider);
            final l10n = AppLocalizations.of(context)!;

            return Dialog(
              backgroundColor: AppColors.card,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppColors.surface, width: 1.0),
              ),
              child: SingleChildScrollView(
                child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.selectProfileTitle,
                      style: TextStyle(
                        fontFamily: AppColors.font,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: AppColors.headingWhite,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 280),
                      child: SingleChildScrollView(
                        child: Column(
                          children: state.profiles.map((profile) {
                            final isActive =
                                state.activeProfile?.id == profile.id;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: InkWell(
                                onTap: () {
                                  ref
                                      .read(homeViewModelProvider.notifier)
                                      .switchProfile(profile.id);
                                  Navigator.pop(context);
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? AppColors.accent.withOpacity(0.08)
                                        : AppColors.surface,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isActive
                                          ? AppColors.accent.withOpacity(0.5)
                                          : AppColors.border,
                                      width: isActive ? 1.5 : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: AppColors.card,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Text(
                                          profile.avatarEmoji,
                                          style: const TextStyle(fontSize: 18),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          profile.name,
                                          style: TextStyle(
                                            color: AppColors.headingWhite,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          Icons.edit_rounded,
                                          color: AppColors.subtext,
                                          size: 18,
                                        ),
                                        onPressed: () {
                                          Navigator.pop(context);
                                          _showEditProfileDialog(
                                            context,
                                            profile,
                                          );
                                        },
                                      ),
                                      if (isActive)
                                        Icon(
                                          Icons.check_circle_rounded,
                                          color: AppColors.accent,
                                          size: 20,
                                        )
                                      else if (state.profiles.length > 1)
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline_rounded,
                                            color: Colors.redAccent,
                                            size: 20,
                                          ),
                                          onPressed: () {
                                            ref
                                                .read(
                                                  homeViewModelProvider
                                                      .notifier,
                                                )
                                                .deleteProfile(profile.id);
                                          },
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TangibleButton(
                      text: l10n.createNewProfile,
                      onPressed: () {
                        Navigator.pop(context);
                        _showCreateProfileDialog(context);
                      },
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        l10n.cancelUpper,
                        style: TextStyle(
                          fontFamily: AppColors.font,
                          color: AppColors.subtext,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ),
            );
          },
        );
      },
    );
  }

  void _showCreateProfileDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController();
    String selectedEmoji = '🧪';
    final emojis = ['🧪', '🧬', '💧', '🎨', '🔮', '🌟', '🔥', '🏆', '👾', '🚀'];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: AppColors.card,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppColors.surface, width: 1.0),
              ),
              child: SingleChildScrollView(
                child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.createProfileTitle,
                      style: TextStyle(
                        fontFamily: AppColors.font,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: AppColors.headingWhite,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      style: TextStyle(color: AppColors.headingWhite),
                      decoration: InputDecoration(
                        hintText: l10n.enterProfileName,
                        hintStyle: const TextStyle(color: Color(0xFF666666)),
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppColors.border,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.accent),
                        ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.selectAvatarEmoji,
                        style: TextStyle(
                          color: AppColors.subtext,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: emojis.map((emoji) {
                        final isSelected = selectedEmoji == emoji;
                        return GestureDetector(
                          onTap: () => setState(() => selectedEmoji = emoji),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.accent.withOpacity(0.12)
                                  : AppColors.surface,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.accent
                                    : AppColors.border,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    TangibleButton(
                      text: l10n.createUpper,
                      onPressed: nameController.text.trim().isEmpty
                          ? null
                          : () {
                              ref
                                  .read(homeViewModelProvider.notifier)
                                  .createProfile(
                                    nameController.text.trim(),
                                    selectedEmoji,
                                  );
                              Navigator.pop(context);
                            },
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        l10n.cancelUpper,
                        style: TextStyle(
                          fontFamily: AppColors.font,
                          color: AppColors.subtext,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ),
            );
          },
        );
      },
    );
  }

  void _showEditProfileDialog(BuildContext context, UserProfile profile) {
    final l10n = AppLocalizations.of(context)!;
    final nameController = TextEditingController(text: profile.name);
    String selectedEmoji = profile.avatarEmoji;
    final emojis = ['🧪', '🧬', '💧', '🎨', '🔮', '🌟', '🔥', '🏆', '👾', '🚀'];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: AppColors.card,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppColors.surface, width: 1.0),
              ),
              child: SingleChildScrollView(
                child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.editProfileTitle,
                      style: TextStyle(
                        fontFamily: AppColors.font,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: AppColors.headingWhite,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      style: TextStyle(color: AppColors.headingWhite),
                      decoration: InputDecoration(
                        hintText: l10n.enterProfileName,
                        hintStyle: const TextStyle(color: Color(0xFF666666)),
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppColors.border,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: AppColors.accent),
                        ),
                      ),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        l10n.selectAvatarEmoji,
                        style: TextStyle(
                          color: AppColors.subtext,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: emojis.map((emoji) {
                        final isSelected = selectedEmoji == emoji;
                        return GestureDetector(
                          onTap: () => setState(() => selectedEmoji = emoji),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.accent.withOpacity(0.12)
                                  : AppColors.surface,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.accent
                                    : AppColors.border,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 20),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    TangibleButton(
                      text: l10n.saveChanges,
                      onPressed: nameController.text.trim().isEmpty
                          ? null
                          : () {
                              final updated = profile.copyWith(
                                name: nameController.text.trim(),
                                avatarEmoji: selectedEmoji,
                              );
                              ref
                                  .read(homeViewModelProvider.notifier)
                                  .updateProfile(updated);
                              Navigator.pop(context);
                            },
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        _showProfileSwitcherDialog(context);
                      },
                      child: Text(
                        l10n.cancelUpper,
                        style: TextStyle(
                          fontFamily: AppColors.font,
                          color: AppColors.subtext,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Chunky two-tone "WATER SORT" logo.
class CafeLogo extends StatelessWidget {
  const CafeLogo({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final words = text.split(' ');
    final display = words.length == 2 ? '${words[0]}\n${words[1]}' : text;
    TextStyle style(Paint? fg, Color? color) => TextStyle(
          fontFamily: 'Fredoka',
          fontSize: 58,
          height: 0.95,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
          foreground: fg,
          color: color,
        );
    return Stack(
      alignment: Alignment.center,
      children: [
        // Drop shadow.
        Transform.translate(
          offset: const Offset(0, 5),
          child: Text(
            display,
            textAlign: TextAlign.center,
            style: style(null, const Color(0xFFB0773A)),
          ),
        ),
        // Brown outline.
        Text(
          display,
          textAlign: TextAlign.center,
          style: style(
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 7
              ..strokeJoin = StrokeJoin.round
              ..color = const Color(0xFF8A5527),
            null,
          ),
        ),
        // Honey gradient fill.
        ShaderMask(
          shaderCallback: (rect) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFE9A6), Color(0xFFFFC94D), Color(0xFFF2A23A)],
          ).createShader(rect),
          child: Text(
            display,
            textAlign: TextAlign.center,
            style: style(null, Colors.white),
          ),
        ),
      ],
    );
  }
}

/// Orange scalloped badge on the PLAY button showing what Continue opens:
/// the saved game's level, or a shuffle icon for a saved random puzzle (#59).
class CafeLevelBadge extends StatelessWidget {
  const CafeLevelBadge({super.key, required this.level}) : isRandom = false;

  const CafeLevelBadge.random({super.key}) : level = 0, isRandom = true;

  final int level;
  final bool isRandom;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 62,
      height: 62,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          colors: [Color(0xFFFFA94D), Color(0xFFF08A24)],
        ),
        border: Border.all(color: const Color(0xFFFFF3E0), width: 3),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33704A28),
            offset: Offset(0, 3),
            blurRadius: 6,
          ),
        ],
      ),
      alignment: Alignment.center,
      // Fixed-size circle: large device fonts would overflow it.
      child: MediaQuery.withNoTextScaling(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
          Text(
            isRandom ? 'RANDOM' : 'LEVEL',
            style: const TextStyle(
              fontFamily: 'Fredoka',
              fontSize: 10,
              height: 1.0,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          if (isRandom)
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(Icons.shuffle_rounded, size: 22, color: Colors.white),
            )
          else
            Text(
              '$level',
              style: const TextStyle(
                fontFamily: 'Fredoka',
                fontSize: 22,
                height: 1.05,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
        ],
      ),
      ),
    );
  }
}

/// Small round settings button at the top right of home (#81).
class _SettingsButton extends StatelessWidget {
  const _SettingsButton({required this.tooltip, required this.onTap});

  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        key: const Key('home_settings_button'),
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.borderStrong, width: 1.5),
          ),
          child: Icon(Icons.settings_rounded, size: 24, color: AppColors.subtext),
        ),
      ),
    );
  }
}

/// Three little potion bottles for the cafe home screen.
class CafeBottlesPainter extends CustomPainter {
  const CafeBottlesPainter();

  void _bottle(Canvas canvas, Rect body, double neckW, double neckH,
      Color liquid, double fill) {
    final neck = Rect.fromLTWH(
        body.center.dx - neckW / 2, body.top - neckH + 4, neckW, neckH);
    final glass = Paint()..color = const Color(0xCCFFFFFF);
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = const Color(0xFFB99872);
    final bodyR = RRect.fromRectAndRadius(body, Radius.circular(body.width * 0.42));
    final neckR = RRect.fromRectAndRadius(neck, const Radius.circular(4));
    canvas.drawRRect(neckR, glass);
    canvas.drawRRect(bodyR, glass);
    canvas.save();
    canvas.clipRRect(bodyR);
    final top = body.bottom - body.height * fill;
    canvas.drawRect(Rect.fromLTRB(body.left, top, body.right, body.bottom),
        Paint()..color = liquid);
    canvas.drawRect(Rect.fromLTRB(body.left, top, body.right, top + 3),
        Paint()..color = Color.lerp(liquid, Colors.white, 0.4)!);
    canvas.restore();
    canvas.drawRRect(neckR, outline);
    canvas.drawRRect(bodyR, outline);
    // Cork.
    final cork = RRect.fromRectAndRadius(
      Rect.fromLTWH(neck.left - 2, neck.top - 9, neck.width + 4, 11),
      const Radius.circular(3),
    );
    canvas.drawRRect(cork, Paint()..color = const Color(0xFFC28A55));
    canvas.drawRRect(
        cork,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = const Color(0xFF94623A));
    // Shine.
    canvas.drawLine(
      Offset(body.left + body.width * 0.22, body.top + body.height * 0.25),
      Offset(body.left + body.width * 0.22, body.top + body.height * 0.55),
      Paint()
        ..color = const Color(0xAAFFFFFF)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    // Leaves.
    final leaf = Paint()..color = const Color(0xFF8DBA6A);
    for (final dx in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(w / 2 + dx * w * 0.42, h * 0.82);
      canvas.rotate(dx * -0.7);
      canvas.drawOval(const Rect.fromLTWH(-6, -16, 12, 22), leaf);
      canvas.restore();
    }
    _bottle(canvas, Rect.fromLTWH(w * 0.18, h * 0.42, w * 0.2, h * 0.56), 12, 16,
        const Color(0xFF6FA8DC), 0.55);
    _bottle(canvas, Rect.fromLTWH(w * 0.62, h * 0.46, w * 0.19, h * 0.52), 11, 16,
        const Color(0xFFF4A3B4), 0.6);
    _bottle(canvas, Rect.fromLTWH(w * 0.33, h * 0.24, w * 0.34, h * 0.74), 18, 20,
        const Color(0xFFFFC46B), 0.62);
    // Cute face on the middle bottle.
    final face = Paint()..color = const Color(0xFF6B4423);
    final cx = w * 0.5, cy = h * 0.72;
    canvas.drawCircle(Offset(cx - 9, cy), 2.6, face);
    canvas.drawCircle(Offset(cx + 9, cy), 2.6, face);
    canvas.drawArc(Rect.fromCenter(center: Offset(cx, cy + 3), width: 10, height: 8),
        0.2, 2.74, false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = face.color);
    final blush = Paint()..color = const Color(0x66FF8A80);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx - 16, cy + 5), width: 8, height: 5), blush);
    canvas.drawOval(Rect.fromCenter(center: Offset(cx + 16, cy + 5), width: 8, height: 5), blush);
  }

  @override
  bool shouldRepaint(covariant CafeBottlesPainter oldDelegate) => false;
}
