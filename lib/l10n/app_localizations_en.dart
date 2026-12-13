// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Water Sort';

  @override
  String get homeSubtitle => 'A Cozy Color Sorting Game';

  @override
  String homeLevelPill(int level) {
    return 'Level $level';
  }

  @override
  String get startGame => 'Start Game';

  @override
  String get continueGame => 'Continue';

  @override
  String get gameModes => 'Game Modes';

  @override
  String get customization => 'Customization';

  @override
  String get howToPlay => 'How to Play';

  @override
  String get settings => 'Settings';

  @override
  String get gameModesTitle => 'Game Modes';

  @override
  String get selectLevel => 'Select Level';

  @override
  String get randomPuzzle => 'Random Puzzle';

  @override
  String get multiplayer => 'Multiplayer';

  @override
  String get tubeCapacity => 'Tube Capacity';

  @override
  String get playPuzzle => 'Play Puzzle';

  @override
  String get selectProfileTitle => 'Select Profile';

  @override
  String get createNewProfile => '+ Create New Profile';

  @override
  String get createProfileTitle => 'Create Profile';

  @override
  String get enterProfileName => 'Enter profile name';

  @override
  String get selectAvatarEmoji => 'Select Avatar Emoji';

  @override
  String get createUpper => 'Create';

  @override
  String get editProfileTitle => 'Edit Profile';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get levelsTitle => 'Levels';

  @override
  String get howToPlayTitle => 'How to Play';

  @override
  String howToPlayStep(int stepNumber) {
    return 'Step $stepNumber';
  }

  @override
  String get howToPlayStep1Title => 'Select a Tube';

  @override
  String get howToPlayStep1Desc =>
      'Tap any tube to select it. The tube will float up and glow to show it is selected.';

  @override
  String get howToPlayStep2Title => 'Pour into Matching Color';

  @override
  String get howToPlayStep2Desc =>
      'Tap another tube to pour. Water can only be poured onto the same color or into an empty tube.';

  @override
  String get howToPlayStep3Title => 'Sort All Colors';

  @override
  String get howToPlayStep3Desc =>
      'Organize all water segments so each tube contains only one single color.';

  @override
  String get howToPlayStep4Title => 'Elder & Child Friendly';

  @override
  String get howToPlayStep4Desc =>
      'Use the distinct symbols inside each water block to match colors easily without eye strain.';

  @override
  String get gotIt => 'Got It!';

  @override
  String get multiplayerTitle => 'Multiplayer';

  @override
  String get createRoom => 'Create Room';

  @override
  String get diffEasy => 'Easy';

  @override
  String get diffMedium => 'Medium';

  @override
  String get diffHard => 'Hard';

  @override
  String get diffExpert => 'Expert';

  @override
  String get diffExtreme => 'Extreme';

  @override
  String get roomCode => 'Room Code';

  @override
  String get roomCodeCopied => 'Room code copied to clipboard';

  @override
  String get playThisPuzzle => 'Play This Puzzle';

  @override
  String get joinRoom => 'Join Room';

  @override
  String enterCodeHint(String code) {
    return 'Enter Code (e.g. $code)';
  }

  @override
  String get joinPuzzle => 'Join Puzzle';

  @override
  String get invalidRoomCode =>
      'Invalid room code. Please check and try again.';

  @override
  String get levelSolvable => 'Level is solvable';

  @override
  String get levelNotSolvable => 'Level is not solvable';

  @override
  String get random => 'Random';

  @override
  String levelTitle(int levelNumber) {
    return 'Level $levelNumber';
  }

  @override
  String get retry => 'Retry';

  @override
  String get undo => 'Undo';

  @override
  String get moves => 'Moves';

  @override
  String get check => 'Check';

  @override
  String get hint => 'Hint';

  @override
  String get noSolutionPossible =>
      'No solution possible from current state. Try undoing some moves!';

  @override
  String get levelComplete => 'Level Complete!';

  @override
  String levelCompleteRandomDesc(String difficulty, int moveCount) {
    return 'You sorted this $difficulty puzzle in $moveCount moves.';
  }

  @override
  String levelCompleteDesc(int levelNumber, int moveCount) {
    return 'You sorted Level $levelNumber in $moveCount moves.';
  }

  @override
  String get playAgain => 'Play Again';

  @override
  String get nextLevel => 'Next Level';

  @override
  String get home => 'Home';

  @override
  String get buyMeACoffeeWithEmoji => 'Buy Me a Coffee ☕';

  @override
  String get timesUp => 'Time\'s Up!';

  @override
  String get timesUpDesc => 'You ran out of time to sort the water colors.';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get restartLevel => 'Restart Level?';

  @override
  String get restartLevelDesc =>
      'Are you sure you want to restart the current level? Your current progress will be lost.';

  @override
  String get restart => 'Restart';

  @override
  String get noMovesLeft => 'Can\'t Be Solved';

  @override
  String get noMovesLeftDesc =>
      'The level can no longer be completed from here. Undo your last move or restart the level.';

  @override
  String get addTube => 'Add Tube';

  @override
  String get addEmptyTube => 'Add Empty Tube';

  @override
  String get addEmptyTubeConfirmTitle => 'Add Empty Tube?';

  @override
  String addEmptyTubeConfirmDesc(int count) {
    return 'This uses 1 of your $count tubes. You can add only one tube per level.';
  }

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String noTubeCharges(String time) {
    return 'No tubes left. Next one in $time.';
  }

  @override
  String extraTubeLimitReached(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You can add up to $count tubes per level.',
      one: 'You can add only one tube per level.',
    );
    return '$_temp0';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get cancelUpper => 'Cancel';

  @override
  String get backupExportedSuccess => 'Backup exported successfully.';

  @override
  String get backupExportFailed => 'Failed to export backup.';

  @override
  String get backupImportedSuccess => 'Backup imported successfully.';

  @override
  String get backupImportInvalid => 'Invalid backup file format.';

  @override
  String get backupImportFailed => 'Failed to import backup.';

  @override
  String get resetProgressTitle => 'Reset Progress?';

  @override
  String get resetProgressDesc =>
      'This will erase all completed levels, stars, and saved state for this profile. This action cannot be undone.';

  @override
  String get resetUpper => 'Reset';

  @override
  String get progressResetSuccess => 'Progress has been reset.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get sectionGameplayRules => 'Gameplay & Rules';

  @override
  String get settingTimerTitle => 'Gameplay Timer';

  @override
  String get settingTimerDesc =>
      'Add countdown timer to levels for an extra challenge, or keep it off to play relaxed.';

  @override
  String get settingHintHelperTitle => 'Hint Helper';

  @override
  String get settingHintHelperDesc =>
      'Show a hint button during gameplay to highlight the next optimal move.';

  @override
  String get settingCheckButtonTitle => 'Check Button';

  @override
  String get settingCheckButtonDesc =>
      'Replace the hint button with a check button that tells if the level is solvable via tooltip without giving hints.';

  @override
  String get settingSuperHardTitle => 'Super Hard Difficulty';

  @override
  String get settingSuperHardDesc =>
      'Only reveal the topmost color; all hidden liquid segments beneath are pure white.';

  @override
  String get settingDecrementMovesTitle => 'Decrement Moves on Undo';

  @override
  String get settingDecrementMovesDesc =>
      'Decrease the move counter when undoing a move.';

  @override
  String get sectionAudioAnimations => 'Audio & Animations';

  @override
  String get settingSoundEffectsTitle => 'Sound Effects';

  @override
  String get settingSoundEffectsDesc =>
      'Liquid pouring sounds, tube completion chimes, and victory fanfare.';

  @override
  String get settingTurnOffAnimationsTitle => 'Turn Off Animations';

  @override
  String get settingTurnOffAnimationsDesc =>
      'Instant gameplay mode. Disables pouring physics, ripples, waves, and all sound effects.';

  @override
  String get sectionBackupRestore => 'Backup & Restore';

  @override
  String get actionExportBackupTitle => 'Export Backup';

  @override
  String get actionExportBackupDesc => 'Save your progress';

  @override
  String get actionImportBackupTitle => 'Import Backup';

  @override
  String get actionImportBackupDesc => 'Restore your progress';

  @override
  String get sectionSupportAbout => 'Support & About';

  @override
  String get actionReportBugsTitle => 'Report Bugs / Suggestions';

  @override
  String get actionReportBugsDesc =>
      'Open GitHub to submit bug reports or propose new features.';

  @override
  String get actionBuyCoffeeTitle => 'Buy Me a Coffee';

  @override
  String get actionBuyCoffeeDesc =>
      'Support independent development and future game updates.';

  @override
  String get actionResetExtraTubesTitle => 'Reset Extra Tubes';

  @override
  String get actionResetExtraTubesDesc =>
      'Refill extra empty tubes to the maximum (5).';

  @override
  String get extraTubesResetSuccess => 'Extra tubes refilled to 5.';

  @override
  String get actionResetAllProgressTitle => 'Reset All Progress';

  @override
  String get actionResetAllProgressDesc =>
      'Clear all solved level records, stars, and saved states.';

  @override
  String get themeCafe => 'Cafe';

  @override
  String get themeMidnight => 'Midnight';

  @override
  String get themeCyberpunk => 'Cyberpunk';

  @override
  String get themeForest => 'Forest';

  @override
  String get themeSpace => 'Space';

  @override
  String get themeRetro => 'Retro';

  @override
  String get themeSunset => 'Sunset';

  @override
  String get themeNeon => 'Neon';

  @override
  String get themeOcean => 'Ocean';

  @override
  String get themeVolcano => 'Volcano';

  @override
  String get themeAurora => 'Aurora';

  @override
  String get themeLavender => 'Lavender';

  @override
  String get themeDesert => 'Desert';

  @override
  String get themeGlitch => 'Glitch';

  @override
  String get themeSakura => 'Sakura';

  @override
  String get themeMonochrome => 'Monochrome';

  @override
  String get themeAquamarine => 'Aquamarine';

  @override
  String get themeSolar => 'Solar';

  @override
  String get customizationTitle => 'Customization';

  @override
  String get themePalettesTitle => 'Theme Palettes';

  @override
  String get customizeLiquidColorsTitle => 'Customize Liquid Colors';

  @override
  String get jsonUpper => 'JSON';

  @override
  String get liquidColorsResetSuccess => 'Liquid colors reset to default.';

  @override
  String get resetAllUpper => 'Reset All';

  @override
  String get visualsTitle => 'Visuals';

  @override
  String get frostSolvedTubesTitle => 'Frost Solved Tubes';

  @override
  String get frostSolvedTubesDesc =>
      'Apply an icy glass frosting effect to completed tubes to easily focus on active ones.';

  @override
  String get tubeThicknessTitle => 'Tube Thickness';

  @override
  String get tubeThicknessDesc =>
      'Choose how wide or thin test tubes look on screen.';

  @override
  String get tubeThicknessSlim => 'Slim';

  @override
  String get tubeThicknessMedium => 'Medium';

  @override
  String get tubeThicknessWide => 'Wide';

  @override
  String get tubeThicknessAdaptive => 'Adaptive';

  @override
  String get customBackgroundTitle => 'Custom Background Image';

  @override
  String get customBackgroundDesc =>
      'Set custom image from your deviice for gameplay background.';

  @override
  String get customBackgroundSetSuccess =>
      'Custom background image set successfully.';

  @override
  String get changeImage => 'Change Image';

  @override
  String get setBackgroundImage => 'Set Background Image';

  @override
  String get customBackgroundRemovedSuccess =>
      'Custom background image removed.';

  @override
  String get customizeColorTitle => 'Customize Color';

  @override
  String get hexNumber => 'HEX #';

  @override
  String get iconColorTitle => 'Icon Color';

  @override
  String get whiteUpper => 'White';

  @override
  String get blackUpper => 'Black';

  @override
  String get hslAdjustmentTitle => 'HSL Adjustment';

  @override
  String get palettePresetsTitle => 'Palette Presets';

  @override
  String get defaultUpper => 'Default';

  @override
  String get applyUpper => 'Apply';

  @override
  String get themeJsonTitle => 'Theme JSON';

  @override
  String get themeJsonCopiedSuccess => 'Theme JSON copied to clipboard.';

  @override
  String get themeJsonDesc =>
      'Copy, paste or edit 16 liquid colors formatted as a JSON array of hex codes.';

  @override
  String get jsonMustBe16Hex => 'JSON must be a list of 16 hex colors.';

  @override
  String get jsonItemMustBeHex => 'Every color item must be a hex string.';

  @override
  String get themeAppliedSuccess => 'Theme applied successfully.';

  @override
  String get invalidJsonSyntax => 'Invalid JSON syntax.';

  @override
  String mustContainExactColors(int count, int found) {
    return 'Must contain exactly $count colors (found $found).';
  }

  @override
  String invalidHexColor(String item) {
    return 'Invalid hex color: $item';
  }

  @override
  String get sectionLanguage => 'Language';

  @override
  String get settingLanguageTitle => 'Language';

  @override
  String get settingLanguageDesc =>
      'Choose your preferred app language or match system.';

  @override
  String get localeSystem => 'System';

  @override
  String get localeSystemDesc => 'Follow device language';

  @override
  String get chooseLanguageTitle => 'Choose Language';

  @override
  String get localeEn => 'English';

  @override
  String get localeDe => 'Deutsch';

  @override
  String get localeKo => '한국어';

  @override
  String get followTwitter => 'Follow Me on Twitter';

  @override
  String get followMastodon => 'Follow Me on Mastodon';

  @override
  String get themeChristmas => 'Christmas';

  @override
  String get holidayModeTitle => 'Holiday Mode';

  @override
  String get holidayModeDesc =>
      'Festive winter backgrounds, snowfall, and holiday effects.';

  @override
  String get holidayGreeting => 'Happy Holidays';

  @override
  String get holidayBackgroundsTitle => 'Holiday Scenes';

  @override
  String get holidayDialogTitle => 'Happy Holidays!';

  @override
  String get holidayDialogMessage =>
      'Wishing you a joyful holiday season! Try out our new festive holiday theme with winter scenes and snowfall.';

  @override
  String get holidayDialogTryBtn => 'Try Holiday Mode';

  @override
  String get holidayDialogLaterBtn => 'Maybe Later';

  @override
  String get homeGiftMe => 'Gift Me';
}
