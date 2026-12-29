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
  String get startGame => 'Start Game';

  @override
  String get continueGame => 'Continue';

  @override
  String get settings => 'Settings';

  @override
  String get selectLevel => 'Select Level';

  @override
  String get randomPuzzle => 'Random Puzzle';

  @override
  String get levelGame => 'Level Game';

  @override
  String get difficultyTitle => 'Difficulty';

  @override
  String get tubeSizeShort => 'Size';

  @override
  String get randomSpecialRules => 'Special rules';

  @override
  String get randomIce => 'Ice tube';

  @override
  String get randomIceDesc =>
      'One tube starts frozen. Complete another tube to melt it.';

  @override
  String get randomCover => 'Covered tube';

  @override
  String get randomCoverDesc =>
      'One tube starts under a cloth. Complete the color on the cloth to take it off.';

  @override
  String get randomHiddenWater => 'Hidden colors';

  @override
  String get randomHiddenWaterDesc =>
      'The bottom colors show ? until they reach the top.';

  @override
  String get startShort => 'Start';

  @override
  String tubeSizeCells(int count) {
    return '$count';
  }

  @override
  String get multiplayer => 'Multiplayer';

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
  String starMoveLimit(int count) {
    return 'up to $count';
  }

  @override
  String get starGuideTitle => 'How to earn stars';

  @override
  String starGuideUpTo(int count) {
    return 'up to $count moves';
  }

  @override
  String starGuideFrom(int count) {
    return 'from $count moves';
  }

  @override
  String get starGuideAnyMoves => 'any number of moves';

  @override
  String get starGuideLostToHint => 'not with hints used';

  @override
  String get starGuideLostToTube => 'not with a tube added';

  @override
  String get starGuideFewHints => '1–2 hints used';

  @override
  String get starGuideOneLess => '1 star less';

  @override
  String get starGuideManyHints => '3 or more hints';

  @override
  String get starGuideTwoLess => '2 stars less';

  @override
  String get starGuideTube => 'Tube added';

  @override
  String get starGuideOneOnly => '1 star only';

  @override
  String get starGuideNow => 'now';

  @override
  String get hint => 'Hint';

  @override
  String hintsUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hints used',
      one: '1 hint used',
    );
    return '$_temp0';
  }

  @override
  String get extraTubeUsed => 'Empty tube added';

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
  String get tryAgain => 'Try Again';

  @override
  String get restartLevel => 'Restart Level?';

  @override
  String get restartLevelDesc =>
      'Are you sure you want to restart the current level? Your current progress will be lost.';

  @override
  String get restart => 'Restart';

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
  String get backupDownloadStarted =>
      'Backup download started. Check your downloads.';

  @override
  String get webStorageNote =>
      'Your progress is saved only in this browser, not on a server. Clearing browser data erases it, and other devices do not have it. Export a backup now and then.';

  @override
  String get installApp => 'Install app';

  @override
  String get installAppDesc =>
      'Open the game from your home screen, like any other app';

  @override
  String get iosInstallTitle => 'Add to Home Screen';

  @override
  String get iosInstallReason =>
      'The game opens like an app. Safari may also erase the data of sites you have not used for a while, but not that of apps on the Home Screen.';

  @override
  String get iosInstallStepBackup =>
      'The new app starts without your progress. To take it along, export a backup first.';

  @override
  String get iosInstallStepShare =>
      'Tap Share in your browser (it may be inside the ... menu), then Add to Home Screen. Leave Open as Web App turned on.';

  @override
  String get iosInstallStepImport =>
      'Open the game from the Home Screen and choose Import Backup in its settings.';

  @override
  String get closeShort => 'Close';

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
  String get settingHintHelperTitle => 'Hint Helper';

  @override
  String get settingHintHelperDesc =>
      'Show a hint button during gameplay to highlight the next optimal move.';

  @override
  String get settingSolvabilityIndicatorTitle => 'Solvability Indicator';

  @override
  String get settingSolvabilityIndicatorDesc =>
      'Color the hint button green when the level can be solved and red when stuck.';

  @override
  String get settingPourTargetHintTitle => 'Show Where to Pour';

  @override
  String get settingPourTargetHintDesc =>
      'When you pick up a tube, softly highlight the tubes it can pour into.';

  @override
  String get settingIdleHintTitle => 'Auto Hint';

  @override
  String get settingIdleHintDesc =>
      'After 20 seconds without a move, a tube is picked up for you. Tap where to pour it.';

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
  String get actionPrivacyPolicyTitle => 'Privacy Policy';

  @override
  String get actionPrivacyPolicyDesc =>
      'See how the app handles your data. Nothing is collected.';

  @override
  String get actionLicensesTitle => 'Licenses';

  @override
  String get actionLicensesDesc =>
      'This game is free software under GPL-3.0. View copyright, source code, and licenses.';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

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
  String get homeGiftMe => 'Gift Me';

  @override
  String licenseNoticeMessage(String sourceUrl, String licenseUrl) {
    return 'This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License version 3 as published by the Free Software Foundation.\n\nThis program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for more details.\n\nSource code: $sourceUrl\nLicense: $licenseUrl';
  }

  @override
  String get dailyPuzzle => 'Daily Puzzle';

  @override
  String dailyDateTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Daily · $dateString';
  }

  @override
  String get dailyPlay => 'Play';

  @override
  String get dailyContinue => 'Continue';

  @override
  String get dailyReplay => 'Play Again';

  @override
  String dailyStreak(int count) {
    return '$count-day streak';
  }

  @override
  String dailyStreakNext(int count) {
    return 'Solve today for $count days';
  }

  @override
  String get dailyStreakStart => 'Start a streak today!';

  @override
  String dailyStreakBest(int count) {
    return 'Best $count';
  }

  @override
  String get dailyNewRecord => 'New record!';

  @override
  String get dailyComplete => 'Daily Puzzle Complete!';

  @override
  String dailyCompleteDesc(int moveCount) {
    return 'Solved in $moveCount moves.';
  }

  @override
  String dailyReplayDesc(int moveCount) {
    return 'Solved again in $moveCount moves. Today\'s record stays as your first solve.';
  }

  @override
  String dailyDoneSummary(int moves) {
    return 'Solved in $moves moves';
  }

  @override
  String dailyNextIn(String time) {
    return 'Next puzzle in $time';
  }

  @override
  String get dailyCopyResult => 'Copy Result';

  @override
  String get dailyCopied => 'Result copied.';

  @override
  String dailyShareText(String date, String stars, int moves, int streak) {
    return 'Water Sort Daily $date $stars $moves moves 🔥$streak';
  }
}
