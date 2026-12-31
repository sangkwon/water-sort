import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:watersort/ui/core/wide_screen.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
import 'package:watersort/ui/core/widgets/page_header.dart';
import 'package:watersort/ui/core/widgets/premium_switch.dart';
import 'package:watersort/ui/core/widgets/tangible_button.dart';
import 'package:watersort/ui/features/game/views/game_view.dart';
import 'package:watersort/ui/features/home/view_models/home_view_model.dart';
import 'package:watersort/ui/providers.dart';

/// Picks the difficulty, tube size and special rules of a random puzzle
/// (#88, #143, #146). The choice is
/// kept for next time (#81), so Start alone repeats the last one.
class RandomSetupView extends ConsumerWidget {
  const RandomSetupView({super.key});

  static const _orange = Color(0xFFF5A33C);

  static String _difficultyLabel(AppLocalizations l10n, String value) => switch (value) {
        'Easy' => l10n.diffEasy,
        'Medium' => l10n.diffMedium,
        'Hard' => l10n.diffHard,
        'Super Hard' => l10n.diffExpert,
        'Super Duper Hard' => l10n.diffExtreme,
        _ => value,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(homeViewModelProvider);
    final vm = ref.read(homeViewModelProvider.notifier);
    final side = WideScreen.margin(context);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            PageHeader(title: l10n.randomPuzzle),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20 + side, 12, 20 + side, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _title(l10n.difficultyTitle),
                    for (final d in randomDifficulties) ...[
                      const SizedBox(height: 8),
                      _option(
                        key: Key('random_difficulty_$d'),
                        label: _difficultyLabel(l10n, d),
                        selected: state.randomDifficulty == d,
                        onTap: () => vm.selectRandomDifficulty(d),
                      ),
                    ],
                    const SizedBox(height: 24),
                    _title(l10n.tubeSizeShort),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        for (final c in const [4, 5, 6]) ...[
                          if (c > 4) const SizedBox(width: 8),
                          Expanded(
                            child: _option(
                              key: Key('random_capacity_$c'),
                              label: l10n.tubeSizeCells(c),
                              selected: state.randomCapacity == c,
                              onTap: () => vm.selectRandomCapacity(c),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 24),
                    _title(l10n.randomSpecialRules),
                    const SizedBox(height: 8),
                    _switchRow(
                      key: const Key('random_ice'),
                      label: l10n.randomIce,
                      description: l10n.randomIceDesc,
                      value: state.randomIce,
                      onTap: vm.toggleRandomIce,
                    ),
                    const SizedBox(height: 8),
                    _switchRow(
                      key: const Key('random_cover'),
                      label: l10n.randomCover,
                      description: l10n.randomCoverDesc,
                      value: state.randomCover,
                      onTap: vm.toggleRandomCover,
                    ),
                    const SizedBox(height: 8),
                    _switchRow(
                      key: const Key('random_hidden_water'),
                      label: l10n.randomHiddenWater,
                      description: l10n.randomHiddenWaterDesc,
                      value: state.randomHiddenWater,
                      onTap: vm.toggleRandomHiddenWater,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20 + side, 8, 20 + side, 20),
              child: TangibleButton(
                key: const Key('random_start_button'),
                text: l10n.startShort,
                height: 60,
                fontSize: 22,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => GameView(
                      levelNumber: 0,
                      isRandom: true,
                      randomDifficulty: state.randomDifficulty,
                      randomCapacity: state.randomCapacity,
                      randomIce: state.randomIce,
                      randomCover: state.randomCover,
                      randomHiddenWater: state.randomHiddenWater,
                      // A new seed so a saved puzzle with the same settings
                      // is not resumed.
                      randomSeed: DateTime.now().millisecondsSinceEpoch,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _title(String text) => Text(
    text,
    style: TextStyle(
      fontFamily: AppColors.font,
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.subtext,
    ),
  );

  Widget _switchRow({
    required Key key,
    required String label,
    required String description,
    required bool value,
    required VoidCallback onTap,
  }) {
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        child: GestureDetector(
          key: key,
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontFamily: AppColors.font,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: AppColors.headingWhite,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: TextStyle(
                          fontFamily: AppColors.font,
                          fontSize: 13,
                          color: AppColors.subtext,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                PremiumSwitch(value: value, onTap: onTap),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _option({
    required Key key,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        key: key,
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFD9A8) : AppColors.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? _orange : AppColors.border,
              width: selected ? 2 : 1.5,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppColors.font,
              fontSize: 17,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: AppColors.headingWhite,
            ),
          ),
        ),
      ),
    );
  }
}
