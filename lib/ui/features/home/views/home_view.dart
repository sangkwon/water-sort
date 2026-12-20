import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
import 'package:watersort/ui/core/widgets/snowfall_overlay.dart';
import 'package:watersort/ui/core/widgets/tangible_button.dart';
import 'package:watersort/domain/models/daily_puzzle.dart';
import 'package:watersort/ui/features/daily/daily_widgets.dart';
import 'package:watersort/ui/features/game/views/game_view.dart';
import 'package:watersort/ui/features/how_to_play/views/how_to_play_view.dart';
import 'package:watersort/ui/features/level_select/views/level_select_view.dart';
import 'package:watersort/ui/providers.dart';
import 'package:watersort/ui/features/home/view_models/home_view_model.dart';
import 'package:watersort/domain/models/user_profile.dart';
import 'package:watersort/ui/features/home/views/customization_view.dart';
import 'package:watersort/ui/features/home/views/settings_view.dart';
import 'package:watersort/ui/features/multiplayer/views/multiplayer_view.dart';

class HomeView extends ConsumerStatefulWidget {
  const HomeView({super.key});

  @override
  ConsumerState<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends ConsumerState<HomeView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(homeViewModelProvider.notifier).loadProgress(),
    );
  }

  String _difficultyLabel(BuildContext context, String value) {
    final l10n = AppLocalizations.of(context)!;
    switch (value) {
      case 'Easy':
        return l10n.diffEasy;
      case 'Medium':
        return l10n.diffMedium;
      case 'Hard':
        return l10n.diffHard;
      case 'Super Hard':
        return l10n.diffExpert;
      case 'Super Duper Hard':
        return l10n.diffExtreme;
      default:
        return value;
    }
  }

  void _showHolidayGreetingDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.themed(const Color(0xFF161822)),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final bgPath = effectiveBackgroundPath(
      state.customBackgroundImagePath,
      state.isHolidayModeEnabled,
    );
    final bgImage = resolveBackgroundImage(bgPath);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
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
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (state.activeProfile != null)
                          GestureDetector(
                            onTap: () => _showProfileSwitcherDialog(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.themed(const Color(0xFF1C1C22)),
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
                                    state.activeProfile!.avatarEmoji,
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    state.activeProfile!.name,
                                    style: TextStyle(
                                      color: AppColors.headingWhite,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          const SizedBox.shrink(),
                      ],
                    ),
                    const Spacer(flex: 3),
                    if (state.isHolidayModeEnabled) ...[
                      Container(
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
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (AppColors.isLight)
                      ..._buildCafeMenu(context, state, l10n)
                    else ...[
                    Text(
                      l10n.appTitle.toUpperCase(),
                      style: TextStyle(
                        fontFamily: AppColors.font,
                        fontSize: 54,
                        fontWeight: FontWeight.w900,
                        color: AppColors.headingWhite,
                        letterSpacing: -1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.homeSubtitle,
                      style: TextStyle(
                        fontFamily: AppColors.font,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.subtext,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const Spacer(flex: 2),
                    if (state.progress != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: AppColors.accent.withOpacity(0.4),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accent.withOpacity(0.05),
                              blurRadius: 10,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Text(
                          _continueTarget(state).isRandom
                              ? l10n.randomPuzzle
                              : l10n.homeLevelPill(_continueTarget(state).level),
                          style: TextStyle(
                            fontFamily: AppColors.font,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: AppColors.accent,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      const Spacer(flex: 3),
                    ] else ...[
                      const Spacer(flex: 5),
                    ],
                    TangibleButton(
                      text: _hasGameToContinue(state)
                          ? l10n.continueGame
                          : l10n.startGame,
                      onPressed: state.isLoading
                          ? null
                          : () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => _continueView(state),
                                ),
                              );
                              ref
                                  .read(homeViewModelProvider.notifier)
                                  .loadProgress();
                            },
                    ),
                    // Very short screens keep it in Game Modes only (#76).
                    if (MediaQuery.sizeOf(context).height >= 760) ...[
                      const SizedBox(height: 12),
                      TangibleButton(
                        key: const Key('home_daily_button'),
                        text: l10n.dailyPuzzle,
                        isSecondary: true,
                        onPressed: _openDaily,
                      ),
                    ],
                    const SizedBox(height: 12),
                    TangibleButton(
                      text: l10n.gameModes,
                      isSecondary: true,
                      onPressed: () => _showGameModesSheet(context),
                    ),
                    const SizedBox(height: 12),
                    TangibleButton(
                      text: l10n.customization,
                      isSecondary: true,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CustomizationView(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TangibleButton(
                      text: l10n.howToPlay,
                      isSecondary: true,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HowToPlayView(),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TangibleButton(
                      text: l10n.settings,
                      isSecondary: true,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SettingsView(),
                        ),
                      ),
                    ),
                    const Spacer(),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Opens today's puzzle (#76). The date is fixed when it opens, so a game
  /// that runs past midnight still counts for the day it started.
  Future<void> _openDaily() =>
      _pushAndRefresh(GameView.daily(dateKey: DailyPuzzle.today().dateKey));

  Future<void> _openGame(HomeViewModelState state) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => _continueView(state)),
    );
    ref.read(homeViewModelProvider.notifier).loadProgress();
  }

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

  bool _hasGameToContinue(HomeViewModelState state) =>
      _continueTarget(state).isSaved ||
      (state.progress != null && state.progress!.currentLevel > 1);

  /// Opens a page that may start or save a game, then refreshes the home
  /// state so the Continue badge matches the saved game (#59).
  Future<void> _pushAndRefresh(Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
    if (!mounted) return;
    ref.read(homeViewModelProvider.notifier).loadProgress();
  }

  void _push(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => page));
  }

  /// Cafe theme home: logo, bottle illustration, big PLAY button with a level
  /// badge, and a 2x2 grid of secondary actions.
  List<Widget> _buildCafeMenu(
    BuildContext context,
    HomeViewModelState state,
    AppLocalizations l10n,
  ) {
    final level = state.progress?.currentLevel;
    return [
      CafeLogo(text: l10n.appTitle.toUpperCase()),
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
      const Spacer(flex: 2),
      // Shrinks first when the daily card leaves too little height (#76).
      // Too small to read as bottles: leave the room to the spacers.
      Flexible(
        flex: 6,
        child: LayoutBuilder(
          builder: (context, constraints) => constraints.maxHeight < 50
              ? const SizedBox(width: 200)
              : ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 110, maxWidth: 200),
                  child: const AspectRatio(
                    aspectRatio: 200 / 110,
                    child: CustomPaint(painter: CafeBottlesPainter()),
                  ),
                ),
        ),
      ),
      const Spacer(flex: 2),
      if (state.daily != null) ...[
        DailyPuzzleCard(summary: state.daily!, onTap: _openDaily),
        const SizedBox(height: 20),
      ],
      Stack(
        clipBehavior: Clip.none,
        children: [
          TangibleButton(
            key: const Key('home_play_button'),
            text: _hasGameToContinue(state)
                ? l10n.continueGame
                : l10n.startGame,
            height: 72,
            fontSize: 28,
            onPressed: state.isLoading ? null : () => _openGame(state),
          ),
          if (level != null)
            Positioned(
              right: -8,
              top: -14,
              child: IgnorePointer(
                child: _continueTarget(state).isRandom
                    ? const CafeLevelBadge.random()
                    : CafeLevelBadge(level: _continueTarget(state).level),
              ),
            ),
        ],
      ),
      const SizedBox(height: 20),
      Row(
        children: [
          Expanded(
            child: CafeMenuTile(
              icon: Icons.sports_esports_rounded,
              iconColor: const Color(0xFF7C8AA5),
              label: l10n.gameModes,
              onTap: () => _showGameModesSheet(context),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: CafeMenuTile(
              icon: Icons.brush_rounded,
              iconColor: const Color(0xFFC0844A),
              label: l10n.customization,
              onTap: () => _push(const CustomizationView()),
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      Row(
        children: [
          Expanded(
            child: CafeMenuTile(
              icon: Icons.help_rounded,
              iconColor: const Color(0xFFF0A23B),
              label: l10n.howToPlay,
              onTap: () => _push(const HowToPlayView()),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: CafeMenuTile(
              icon: Icons.settings_rounded,
              iconColor: const Color(0xFF8C8C8C),
              label: l10n.settings,
              onTap: () => _push(const SettingsView()),
            ),
          ),
        ],
      ),
    ];
  }

  void _showGameModesSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.themed(const Color(0xFF141418)),
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: AppColors.themed(Color(0xFF242430)), width: 1.0),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.themed(const Color(0xFF383844)),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.gameModesTitle,
                  style: TextStyle(
                    fontFamily: AppColors.font,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: AppColors.headingWhite,
                    letterSpacing: 1.0,
                  ),
                ),
                const SizedBox(height: 20),
                TangibleButton(
                  key: const Key('modes_daily_button'),
                  text: l10n.dailyPuzzle,
                  isSecondary: true,
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _openDaily();
                  },
                ),
                const SizedBox(height: 12),
                TangibleButton(
                  text: l10n.selectLevel,
                  isSecondary: true,
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _pushAndRefresh(const LevelSelectView());
                  },
                ),
                const SizedBox(height: 12),
                TangibleButton(
                  text: l10n.randomPuzzle,
                  isSecondary: true,
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _showDifficultyDialog(context);
                  },
                ),
                const SizedBox(height: 12),
                TangibleButton(
                  text: l10n.multiplayer,
                  isSecondary: true,
                  onPressed: () {
                    Navigator.pop(sheetContext);
                    _pushAndRefresh(const MultiplayerView());
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDifficultyDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) {
        String selectedDifficulty = 'Easy';
        int selectedCapacity = 4;

        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              backgroundColor: AppColors.themed(const Color(0xFF181818)),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppColors.themed(const Color(0xFF222222)), width: 1.0),
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 12),
                      ...[
                        {'value': 'Easy', 'defaultCap': 4},
                        {'value': 'Medium', 'defaultCap': 4},
                        {'value': 'Hard', 'defaultCap': 5},
                        {'value': 'Super Hard', 'defaultCap': 5},
                        {'value': 'Super Duper Hard', 'defaultCap': 6},
                      ].map((diff) {
                        final diffValue = diff['value'] as String;
                        final isSelected = selectedDifficulty == diffValue;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TangibleButton(
                            text: _difficultyLabel(context, diffValue),
                            isSecondary: !isSelected,
                            onPressed: () {
                              setState(() {
                                selectedDifficulty = diffValue;
                                selectedCapacity = diff['defaultCap'] as int;
                              });
                            },
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.tubeCapacity,
                            style: TextStyle(
                              fontFamily: AppColors.font,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.headingWhite,
                            ),
                          ),
                          Text(
                            '$selectedCapacity',
                            style: TextStyle(
                              fontFamily: AppColors.font,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.accent,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: selectedCapacity.toDouble(),
                        min: 4,
                        max: 6,
                        divisions: 2,
                        activeColor: AppColors.accent,
                        inactiveColor: AppColors.themed(const Color(0xFF222222)),
                        onChanged: (val) {
                          setState(() {
                            selectedCapacity = val.round();
                          });
                        },
                      ),
                      const SizedBox(height: 24),
                      TangibleButton(
                        text: l10n.playPuzzle,
                        onPressed: () {
                          Navigator.pop(context);
                          _pushAndRefresh(
                            GameView(
                              levelNumber: 0,
                              isRandom: true,
                              randomDifficulty: selectedDifficulty,
                              randomCapacity: selectedCapacity,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 12),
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

  void _showProfileSwitcherDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final state = ref.watch(homeViewModelProvider);
            final l10n = AppLocalizations.of(context)!;

            return Dialog(
              backgroundColor: AppColors.themed(const Color(0xFF181818)),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppColors.themed(const Color(0xFF222222)), width: 1.0),
              ),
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
                                        : AppColors.themed(const Color(0xFF1E1E24)),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isActive
                                          ? AppColors.accent.withOpacity(0.5)
                                          : AppColors.themed(const Color(0xFF2C2C35)),
                                      width: isActive ? 1.5 : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: AppColors.themed(Color(0xFF121216)),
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
              backgroundColor: AppColors.themed(const Color(0xFF181818)),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppColors.themed(const Color(0xFF222222)), width: 1.0),
              ),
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
                        fillColor: AppColors.themed(const Color(0xFF1C1C22)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppColors.themed(Color(0xFF2C2C35)),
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
                                  : AppColors.themed(const Color(0xFF1C1C22)),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.accent
                                    : AppColors.themed(const Color(0xFF2C2C35)),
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
              backgroundColor: AppColors.themed(const Color(0xFF181818)),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: AppColors.themed(const Color(0xFF222222)), width: 1.0),
              ),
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
                        fillColor: AppColors.themed(const Color(0xFF1C1C22)),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: AppColors.themed(Color(0xFF2C2C35)),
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
                                  : AppColors.themed(const Color(0xFF1C1C22)),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.accent
                                    : AppColors.themed(const Color(0xFF2C2C35)),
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
            );
          },
        );
      },
    );
  }
}

/// Chunky two-tone "WATER SORT" logo for the cafe theme.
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
    );
  }
}

/// Square-ish cream card with an icon and a label (cafe home menu).
class CafeMenuTile extends StatefulWidget {
  const CafeMenuTile({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  State<CafeMenuTile> createState() => _CafeMenuTileState();
}

class _CafeMenuTileState extends State<CafeMenuTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    const double lip = 4.0;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      child: SizedBox(
        height: 92,
        child: Stack(
          children: [
            Positioned.fill(
              top: lip,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.borderStrong,
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
            AnimatedPositioned(
              duration: const Duration(milliseconds: 80),
              left: 0,
              right: 0,
              top: _pressed ? lip : 0,
              bottom: _pressed ? 0 : lip,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.darkCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.borderStrong, width: 1.5),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(widget.icon, size: 30, color: widget.iconColor),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        widget.label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppColors.font,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColors.headingWhite,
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
