import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('de'),
    Locale('ko'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Water Sort'**
  String get appTitle;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A Cozy Color Sorting Game'**
  String get homeSubtitle;

  /// No description provided for @homeLevelPill.
  ///
  /// In en, this message translates to:
  /// **'Level {level}'**
  String homeLevelPill(int level);

  /// No description provided for @startGame.
  ///
  /// In en, this message translates to:
  /// **'Start Game'**
  String get startGame;

  /// No description provided for @continueGame.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueGame;

  /// No description provided for @gameModes.
  ///
  /// In en, this message translates to:
  /// **'Game Modes'**
  String get gameModes;

  /// No description provided for @customization.
  ///
  /// In en, this message translates to:
  /// **'Customization'**
  String get customization;

  /// No description provided for @howToPlay.
  ///
  /// In en, this message translates to:
  /// **'How to Play'**
  String get howToPlay;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @gameModesTitle.
  ///
  /// In en, this message translates to:
  /// **'Game Modes'**
  String get gameModesTitle;

  /// No description provided for @selectLevel.
  ///
  /// In en, this message translates to:
  /// **'Select Level'**
  String get selectLevel;

  /// No description provided for @randomPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Random Puzzle'**
  String get randomPuzzle;

  /// No description provided for @multiplayer.
  ///
  /// In en, this message translates to:
  /// **'Multiplayer'**
  String get multiplayer;

  /// No description provided for @tubeCapacity.
  ///
  /// In en, this message translates to:
  /// **'Tube Capacity'**
  String get tubeCapacity;

  /// No description provided for @playPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Play Puzzle'**
  String get playPuzzle;

  /// No description provided for @selectProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Profile'**
  String get selectProfileTitle;

  /// No description provided for @createNewProfile.
  ///
  /// In en, this message translates to:
  /// **'+ Create New Profile'**
  String get createNewProfile;

  /// No description provided for @createProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Profile'**
  String get createProfileTitle;

  /// No description provided for @enterProfileName.
  ///
  /// In en, this message translates to:
  /// **'Enter profile name'**
  String get enterProfileName;

  /// No description provided for @selectAvatarEmoji.
  ///
  /// In en, this message translates to:
  /// **'Select Avatar Emoji'**
  String get selectAvatarEmoji;

  /// No description provided for @createUpper.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createUpper;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileTitle;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @levelsTitle.
  ///
  /// In en, this message translates to:
  /// **'Levels'**
  String get levelsTitle;

  /// No description provided for @howToPlayTitle.
  ///
  /// In en, this message translates to:
  /// **'How to Play'**
  String get howToPlayTitle;

  /// No description provided for @howToPlayStep.
  ///
  /// In en, this message translates to:
  /// **'Step {stepNumber}'**
  String howToPlayStep(int stepNumber);

  /// No description provided for @howToPlayStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Select a Tube'**
  String get howToPlayStep1Title;

  /// No description provided for @howToPlayStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap any tube to select it. The tube will float up and glow to show it is selected.'**
  String get howToPlayStep1Desc;

  /// No description provided for @howToPlayStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Pour into Matching Color'**
  String get howToPlayStep2Title;

  /// No description provided for @howToPlayStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap another tube to pour. Water can only be poured onto the same color or into an empty tube.'**
  String get howToPlayStep2Desc;

  /// No description provided for @howToPlayStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Sort All Colors'**
  String get howToPlayStep3Title;

  /// No description provided for @howToPlayStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Organize all water segments so each tube contains only one single color.'**
  String get howToPlayStep3Desc;

  /// No description provided for @howToPlayStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Elder & Child Friendly'**
  String get howToPlayStep4Title;

  /// No description provided for @howToPlayStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Use the distinct symbols inside each water block to match colors easily without eye strain.'**
  String get howToPlayStep4Desc;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got It!'**
  String get gotIt;

  /// No description provided for @multiplayerTitle.
  ///
  /// In en, this message translates to:
  /// **'Multiplayer'**
  String get multiplayerTitle;

  /// No description provided for @createRoom.
  ///
  /// In en, this message translates to:
  /// **'Create Room'**
  String get createRoom;

  /// No description provided for @diffEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get diffEasy;

  /// No description provided for @diffMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get diffMedium;

  /// No description provided for @diffHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get diffHard;

  /// No description provided for @diffExpert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get diffExpert;

  /// No description provided for @diffExtreme.
  ///
  /// In en, this message translates to:
  /// **'Extreme'**
  String get diffExtreme;

  /// No description provided for @roomCode.
  ///
  /// In en, this message translates to:
  /// **'Room Code'**
  String get roomCode;

  /// No description provided for @roomCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Room code copied to clipboard'**
  String get roomCodeCopied;

  /// No description provided for @playThisPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Play This Puzzle'**
  String get playThisPuzzle;

  /// No description provided for @joinRoom.
  ///
  /// In en, this message translates to:
  /// **'Join Room'**
  String get joinRoom;

  /// No description provided for @enterCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Enter Code (e.g. {code})'**
  String enterCodeHint(String code);

  /// No description provided for @joinPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Join Puzzle'**
  String get joinPuzzle;

  /// No description provided for @invalidRoomCode.
  ///
  /// In en, this message translates to:
  /// **'Invalid room code. Please check and try again.'**
  String get invalidRoomCode;

  /// No description provided for @random.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get random;

  /// No description provided for @levelTitle.
  ///
  /// In en, this message translates to:
  /// **'Level {levelNumber}'**
  String levelTitle(int levelNumber);

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @moves.
  ///
  /// In en, this message translates to:
  /// **'Moves'**
  String get moves;

  /// No description provided for @hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @noSolutionPossible.
  ///
  /// In en, this message translates to:
  /// **'No solution possible from current state. Try undoing some moves!'**
  String get noSolutionPossible;

  /// No description provided for @levelComplete.
  ///
  /// In en, this message translates to:
  /// **'Level Complete!'**
  String get levelComplete;

  /// No description provided for @levelCompleteRandomDesc.
  ///
  /// In en, this message translates to:
  /// **'You sorted this {difficulty} puzzle in {moveCount} moves.'**
  String levelCompleteRandomDesc(String difficulty, int moveCount);

  /// No description provided for @levelCompleteDesc.
  ///
  /// In en, this message translates to:
  /// **'You sorted Level {levelNumber} in {moveCount} moves.'**
  String levelCompleteDesc(int levelNumber, int moveCount);

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play Again'**
  String get playAgain;

  /// No description provided for @nextLevel.
  ///
  /// In en, this message translates to:
  /// **'Next Level'**
  String get nextLevel;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @restartLevel.
  ///
  /// In en, this message translates to:
  /// **'Restart Level?'**
  String get restartLevel;

  /// No description provided for @restartLevelDesc.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to restart the current level? Your current progress will be lost.'**
  String get restartLevelDesc;

  /// No description provided for @restart.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restart;

  /// No description provided for @addTube.
  ///
  /// In en, this message translates to:
  /// **'Add Tube'**
  String get addTube;

  /// No description provided for @addEmptyTube.
  ///
  /// In en, this message translates to:
  /// **'Add Empty Tube'**
  String get addEmptyTube;

  /// No description provided for @addEmptyTubeConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Empty Tube?'**
  String get addEmptyTubeConfirmTitle;

  /// No description provided for @addEmptyTubeConfirmDesc.
  ///
  /// In en, this message translates to:
  /// **'This uses 1 of your {count} tubes. You can add only one tube per level.'**
  String addEmptyTubeConfirmDesc(int count);

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @noTubeCharges.
  ///
  /// In en, this message translates to:
  /// **'No tubes left. Next one in {time}.'**
  String noTubeCharges(String time);

  /// No description provided for @extraTubeLimitReached.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You can add only one tube per level.} other{You can add up to {count} tubes per level.}}'**
  String extraTubeLimitReached(int count);

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cancelUpper.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelUpper;

  /// No description provided for @backupExportedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup exported successfully.'**
  String get backupExportedSuccess;

  /// No description provided for @backupExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to export backup.'**
  String get backupExportFailed;

  /// No description provided for @backupImportedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Backup imported successfully.'**
  String get backupImportedSuccess;

  /// No description provided for @backupImportInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid backup file format.'**
  String get backupImportInvalid;

  /// No description provided for @backupImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to import backup.'**
  String get backupImportFailed;

  /// No description provided for @resetProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Progress?'**
  String get resetProgressTitle;

  /// No description provided for @resetProgressDesc.
  ///
  /// In en, this message translates to:
  /// **'This will erase all completed levels, stars, and saved state for this profile. This action cannot be undone.'**
  String get resetProgressDesc;

  /// No description provided for @resetUpper.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetUpper;

  /// No description provided for @progressResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Progress has been reset.'**
  String get progressResetSuccess;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @sectionGameplayRules.
  ///
  /// In en, this message translates to:
  /// **'Gameplay & Rules'**
  String get sectionGameplayRules;

  /// No description provided for @settingHintHelperTitle.
  ///
  /// In en, this message translates to:
  /// **'Hint Helper'**
  String get settingHintHelperTitle;

  /// No description provided for @settingHintHelperDesc.
  ///
  /// In en, this message translates to:
  /// **'Show a hint button during gameplay to highlight the next optimal move.'**
  String get settingHintHelperDesc;

  /// No description provided for @settingSolvabilityIndicatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Solvability Indicator'**
  String get settingSolvabilityIndicatorTitle;

  /// No description provided for @settingSolvabilityIndicatorDesc.
  ///
  /// In en, this message translates to:
  /// **'Color the hint button green when the level can be solved and red when stuck.'**
  String get settingSolvabilityIndicatorDesc;

  /// No description provided for @settingPourTargetHintTitle.
  ///
  /// In en, this message translates to:
  /// **'Show Where to Pour'**
  String get settingPourTargetHintTitle;

  /// No description provided for @settingPourTargetHintDesc.
  ///
  /// In en, this message translates to:
  /// **'When you pick up a tube, softly highlight the tubes it can pour into.'**
  String get settingPourTargetHintDesc;

  /// No description provided for @settingIdleHintTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto Hint'**
  String get settingIdleHintTitle;

  /// No description provided for @settingIdleHintDesc.
  ///
  /// In en, this message translates to:
  /// **'After 5 seconds without a move, highlight a tube to pick up. It doesn\'t show where to pour.'**
  String get settingIdleHintDesc;

  /// No description provided for @settingSuperHardTitle.
  ///
  /// In en, this message translates to:
  /// **'Super Hard Difficulty'**
  String get settingSuperHardTitle;

  /// No description provided for @settingSuperHardDesc.
  ///
  /// In en, this message translates to:
  /// **'Only reveal the topmost color; all hidden liquid segments beneath are pure white.'**
  String get settingSuperHardDesc;

  /// No description provided for @settingDecrementMovesTitle.
  ///
  /// In en, this message translates to:
  /// **'Decrement Moves on Undo'**
  String get settingDecrementMovesTitle;

  /// No description provided for @settingDecrementMovesDesc.
  ///
  /// In en, this message translates to:
  /// **'Decrease the move counter when undoing a move.'**
  String get settingDecrementMovesDesc;

  /// No description provided for @sectionAudioAnimations.
  ///
  /// In en, this message translates to:
  /// **'Audio & Animations'**
  String get sectionAudioAnimations;

  /// No description provided for @settingSoundEffectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sound Effects'**
  String get settingSoundEffectsTitle;

  /// No description provided for @settingSoundEffectsDesc.
  ///
  /// In en, this message translates to:
  /// **'Liquid pouring sounds, tube completion chimes, and victory fanfare.'**
  String get settingSoundEffectsDesc;

  /// No description provided for @settingTurnOffAnimationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn Off Animations'**
  String get settingTurnOffAnimationsTitle;

  /// No description provided for @settingTurnOffAnimationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Instant gameplay mode. Disables pouring physics, ripples, waves, and all sound effects.'**
  String get settingTurnOffAnimationsDesc;

  /// No description provided for @sectionBackupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get sectionBackupRestore;

  /// No description provided for @actionExportBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Backup'**
  String get actionExportBackupTitle;

  /// No description provided for @actionExportBackupDesc.
  ///
  /// In en, this message translates to:
  /// **'Save your progress'**
  String get actionExportBackupDesc;

  /// No description provided for @actionImportBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Backup'**
  String get actionImportBackupTitle;

  /// No description provided for @actionImportBackupDesc.
  ///
  /// In en, this message translates to:
  /// **'Restore your progress'**
  String get actionImportBackupDesc;

  /// No description provided for @sectionSupportAbout.
  ///
  /// In en, this message translates to:
  /// **'Support & About'**
  String get sectionSupportAbout;

  /// No description provided for @actionReportBugsTitle.
  ///
  /// In en, this message translates to:
  /// **'Report Bugs / Suggestions'**
  String get actionReportBugsTitle;

  /// No description provided for @actionReportBugsDesc.
  ///
  /// In en, this message translates to:
  /// **'Open GitHub to submit bug reports or propose new features.'**
  String get actionReportBugsDesc;

  /// No description provided for @actionPrivacyPolicyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get actionPrivacyPolicyTitle;

  /// No description provided for @actionPrivacyPolicyDesc.
  ///
  /// In en, this message translates to:
  /// **'See how the app handles your data. Nothing is collected.'**
  String get actionPrivacyPolicyDesc;

  /// No description provided for @actionLicensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get actionLicensesTitle;

  /// No description provided for @actionLicensesDesc.
  ///
  /// In en, this message translates to:
  /// **'This game is free software under GPL-3.0. View copyright, source code, and licenses.'**
  String get actionLicensesDesc;

  /// No description provided for @actionResetExtraTubesTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Extra Tubes'**
  String get actionResetExtraTubesTitle;

  /// No description provided for @actionResetExtraTubesDesc.
  ///
  /// In en, this message translates to:
  /// **'Refill extra empty tubes to the maximum (5).'**
  String get actionResetExtraTubesDesc;

  /// No description provided for @extraTubesResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Extra tubes refilled to 5.'**
  String get extraTubesResetSuccess;

  /// No description provided for @actionResetAllProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset All Progress'**
  String get actionResetAllProgressTitle;

  /// No description provided for @actionResetAllProgressDesc.
  ///
  /// In en, this message translates to:
  /// **'Clear all solved level records, stars, and saved states.'**
  String get actionResetAllProgressDesc;

  /// No description provided for @themeCafe.
  ///
  /// In en, this message translates to:
  /// **'Cafe'**
  String get themeCafe;

  /// No description provided for @themeMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get themeMidnight;

  /// No description provided for @themeCyberpunk.
  ///
  /// In en, this message translates to:
  /// **'Cyberpunk'**
  String get themeCyberpunk;

  /// No description provided for @themeForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get themeForest;

  /// No description provided for @themeSpace.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get themeSpace;

  /// No description provided for @themeRetro.
  ///
  /// In en, this message translates to:
  /// **'Retro'**
  String get themeRetro;

  /// No description provided for @themeSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get themeSunset;

  /// No description provided for @themeNeon.
  ///
  /// In en, this message translates to:
  /// **'Neon'**
  String get themeNeon;

  /// No description provided for @themeOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get themeOcean;

  /// No description provided for @themeVolcano.
  ///
  /// In en, this message translates to:
  /// **'Volcano'**
  String get themeVolcano;

  /// No description provided for @themeAurora.
  ///
  /// In en, this message translates to:
  /// **'Aurora'**
  String get themeAurora;

  /// No description provided for @themeLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get themeLavender;

  /// No description provided for @themeDesert.
  ///
  /// In en, this message translates to:
  /// **'Desert'**
  String get themeDesert;

  /// No description provided for @themeGlitch.
  ///
  /// In en, this message translates to:
  /// **'Glitch'**
  String get themeGlitch;

  /// No description provided for @themeSakura.
  ///
  /// In en, this message translates to:
  /// **'Sakura'**
  String get themeSakura;

  /// No description provided for @themeMonochrome.
  ///
  /// In en, this message translates to:
  /// **'Monochrome'**
  String get themeMonochrome;

  /// No description provided for @themeAquamarine.
  ///
  /// In en, this message translates to:
  /// **'Aquamarine'**
  String get themeAquamarine;

  /// No description provided for @themeSolar.
  ///
  /// In en, this message translates to:
  /// **'Solar'**
  String get themeSolar;

  /// No description provided for @customizationTitle.
  ///
  /// In en, this message translates to:
  /// **'Customization'**
  String get customizationTitle;

  /// No description provided for @themePalettesTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme Palettes'**
  String get themePalettesTitle;

  /// No description provided for @customizeLiquidColorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Customize Liquid Colors'**
  String get customizeLiquidColorsTitle;

  /// No description provided for @jsonUpper.
  ///
  /// In en, this message translates to:
  /// **'JSON'**
  String get jsonUpper;

  /// No description provided for @liquidColorsResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Liquid colors reset to default.'**
  String get liquidColorsResetSuccess;

  /// No description provided for @resetAllUpper.
  ///
  /// In en, this message translates to:
  /// **'Reset All'**
  String get resetAllUpper;

  /// No description provided for @visualsTitle.
  ///
  /// In en, this message translates to:
  /// **'Visuals'**
  String get visualsTitle;

  /// No description provided for @frostSolvedTubesTitle.
  ///
  /// In en, this message translates to:
  /// **'Frost Solved Tubes'**
  String get frostSolvedTubesTitle;

  /// No description provided for @frostSolvedTubesDesc.
  ///
  /// In en, this message translates to:
  /// **'Apply an icy glass frosting effect to completed tubes to easily focus on active ones.'**
  String get frostSolvedTubesDesc;

  /// No description provided for @tubeThicknessTitle.
  ///
  /// In en, this message translates to:
  /// **'Tube Thickness'**
  String get tubeThicknessTitle;

  /// No description provided for @tubeThicknessDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose how wide or thin test tubes look on screen.'**
  String get tubeThicknessDesc;

  /// No description provided for @tubeThicknessSlim.
  ///
  /// In en, this message translates to:
  /// **'Slim'**
  String get tubeThicknessSlim;

  /// No description provided for @tubeThicknessMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get tubeThicknessMedium;

  /// No description provided for @tubeThicknessWide.
  ///
  /// In en, this message translates to:
  /// **'Wide'**
  String get tubeThicknessWide;

  /// No description provided for @tubeThicknessAdaptive.
  ///
  /// In en, this message translates to:
  /// **'Adaptive'**
  String get tubeThicknessAdaptive;

  /// No description provided for @customBackgroundTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Background Image'**
  String get customBackgroundTitle;

  /// No description provided for @customBackgroundDesc.
  ///
  /// In en, this message translates to:
  /// **'Set custom image from your deviice for gameplay background.'**
  String get customBackgroundDesc;

  /// No description provided for @customBackgroundSetSuccess.
  ///
  /// In en, this message translates to:
  /// **'Custom background image set successfully.'**
  String get customBackgroundSetSuccess;

  /// No description provided for @changeImage.
  ///
  /// In en, this message translates to:
  /// **'Change Image'**
  String get changeImage;

  /// No description provided for @setBackgroundImage.
  ///
  /// In en, this message translates to:
  /// **'Set Background Image'**
  String get setBackgroundImage;

  /// No description provided for @customBackgroundRemovedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Custom background image removed.'**
  String get customBackgroundRemovedSuccess;

  /// No description provided for @customizeColorTitle.
  ///
  /// In en, this message translates to:
  /// **'Customize Color'**
  String get customizeColorTitle;

  /// No description provided for @hexNumber.
  ///
  /// In en, this message translates to:
  /// **'HEX #'**
  String get hexNumber;

  /// No description provided for @iconColorTitle.
  ///
  /// In en, this message translates to:
  /// **'Icon Color'**
  String get iconColorTitle;

  /// No description provided for @whiteUpper.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get whiteUpper;

  /// No description provided for @blackUpper.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get blackUpper;

  /// No description provided for @hslAdjustmentTitle.
  ///
  /// In en, this message translates to:
  /// **'HSL Adjustment'**
  String get hslAdjustmentTitle;

  /// No description provided for @palettePresetsTitle.
  ///
  /// In en, this message translates to:
  /// **'Palette Presets'**
  String get palettePresetsTitle;

  /// No description provided for @defaultUpper.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultUpper;

  /// No description provided for @applyUpper.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyUpper;

  /// No description provided for @themeJsonTitle.
  ///
  /// In en, this message translates to:
  /// **'Theme JSON'**
  String get themeJsonTitle;

  /// No description provided for @themeJsonCopiedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Theme JSON copied to clipboard.'**
  String get themeJsonCopiedSuccess;

  /// No description provided for @themeJsonDesc.
  ///
  /// In en, this message translates to:
  /// **'Copy, paste or edit 16 liquid colors formatted as a JSON array of hex codes.'**
  String get themeJsonDesc;

  /// No description provided for @jsonMustBe16Hex.
  ///
  /// In en, this message translates to:
  /// **'JSON must be a list of 16 hex colors.'**
  String get jsonMustBe16Hex;

  /// No description provided for @jsonItemMustBeHex.
  ///
  /// In en, this message translates to:
  /// **'Every color item must be a hex string.'**
  String get jsonItemMustBeHex;

  /// No description provided for @themeAppliedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Theme applied successfully.'**
  String get themeAppliedSuccess;

  /// No description provided for @invalidJsonSyntax.
  ///
  /// In en, this message translates to:
  /// **'Invalid JSON syntax.'**
  String get invalidJsonSyntax;

  /// No description provided for @mustContainExactColors.
  ///
  /// In en, this message translates to:
  /// **'Must contain exactly {count} colors (found {found}).'**
  String mustContainExactColors(int count, int found);

  /// No description provided for @invalidHexColor.
  ///
  /// In en, this message translates to:
  /// **'Invalid hex color: {item}'**
  String invalidHexColor(String item);

  /// No description provided for @sectionLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get sectionLanguage;

  /// No description provided for @settingLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingLanguageTitle;

  /// No description provided for @settingLanguageDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred app language or match system.'**
  String get settingLanguageDesc;

  /// No description provided for @localeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get localeSystem;

  /// No description provided for @localeSystemDesc.
  ///
  /// In en, this message translates to:
  /// **'Follow device language'**
  String get localeSystemDesc;

  /// No description provided for @chooseLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Language'**
  String get chooseLanguageTitle;

  /// No description provided for @localeEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get localeEn;

  /// No description provided for @localeDe.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get localeDe;

  /// No description provided for @localeKo.
  ///
  /// In en, this message translates to:
  /// **'한국어'**
  String get localeKo;

  /// No description provided for @themeChristmas.
  ///
  /// In en, this message translates to:
  /// **'Christmas'**
  String get themeChristmas;

  /// No description provided for @holidayModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Holiday Mode'**
  String get holidayModeTitle;

  /// No description provided for @holidayModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Festive winter backgrounds, snowfall, and holiday effects.'**
  String get holidayModeDesc;

  /// No description provided for @holidayGreeting.
  ///
  /// In en, this message translates to:
  /// **'Happy Holidays'**
  String get holidayGreeting;

  /// No description provided for @holidayBackgroundsTitle.
  ///
  /// In en, this message translates to:
  /// **'Holiday Scenes'**
  String get holidayBackgroundsTitle;

  /// No description provided for @holidayDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Happy Holidays!'**
  String get holidayDialogTitle;

  /// No description provided for @holidayDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Wishing you a joyful holiday season! Try out our new festive holiday theme with winter scenes and snowfall.'**
  String get holidayDialogMessage;

  /// No description provided for @holidayDialogTryBtn.
  ///
  /// In en, this message translates to:
  /// **'Try Holiday Mode'**
  String get holidayDialogTryBtn;

  /// No description provided for @holidayDialogLaterBtn.
  ///
  /// In en, this message translates to:
  /// **'Maybe Later'**
  String get holidayDialogLaterBtn;

  /// No description provided for @homeGiftMe.
  ///
  /// In en, this message translates to:
  /// **'Gift Me'**
  String get homeGiftMe;

  /// No description provided for @licenseNoticeMessage.
  ///
  /// In en, this message translates to:
  /// **'This program is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License version 3 as published by the Free Software Foundation.\n\nThis program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for more details.\n\nSource code: {sourceUrl}\nLicense: {licenseUrl}'**
  String licenseNoticeMessage(String sourceUrl, String licenseUrl);

  /// No description provided for @dailyPuzzle.
  ///
  /// In en, this message translates to:
  /// **'Daily Puzzle'**
  String get dailyPuzzle;

  /// No description provided for @dailyDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily · {date}'**
  String dailyDateTitle(DateTime date);

  /// No description provided for @dailyPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get dailyPlay;

  /// No description provided for @dailyContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get dailyContinue;

  /// No description provided for @dailyReplay.
  ///
  /// In en, this message translates to:
  /// **'Play Again'**
  String get dailyReplay;

  /// No description provided for @dailyStreak.
  ///
  /// In en, this message translates to:
  /// **'{count}-day streak'**
  String dailyStreak(int count);

  /// No description provided for @dailyStreakNext.
  ///
  /// In en, this message translates to:
  /// **'Solve today for {count} days'**
  String dailyStreakNext(int count);

  /// No description provided for @dailyStreakStart.
  ///
  /// In en, this message translates to:
  /// **'Start a streak today!'**
  String get dailyStreakStart;

  /// No description provided for @dailyStreakBest.
  ///
  /// In en, this message translates to:
  /// **'Best {count}'**
  String dailyStreakBest(int count);

  /// No description provided for @dailyNewRecord.
  ///
  /// In en, this message translates to:
  /// **'New record!'**
  String get dailyNewRecord;

  /// No description provided for @dailyComplete.
  ///
  /// In en, this message translates to:
  /// **'Daily Puzzle Complete!'**
  String get dailyComplete;

  /// No description provided for @dailyCompleteDesc.
  ///
  /// In en, this message translates to:
  /// **'Solved in {moveCount} moves.'**
  String dailyCompleteDesc(int moveCount);

  /// No description provided for @dailyReplayDesc.
  ///
  /// In en, this message translates to:
  /// **'Solved again in {moveCount} moves. Today\'s record stays as your first solve.'**
  String dailyReplayDesc(int moveCount);

  /// No description provided for @dailyDoneSummary.
  ///
  /// In en, this message translates to:
  /// **'Solved in {moves} moves'**
  String dailyDoneSummary(int moves);

  /// No description provided for @dailyNextIn.
  ///
  /// In en, this message translates to:
  /// **'Next puzzle in {time}'**
  String dailyNextIn(String time);

  /// No description provided for @dailyCopyResult.
  ///
  /// In en, this message translates to:
  /// **'Copy Result'**
  String get dailyCopyResult;

  /// No description provided for @dailyCopied.
  ///
  /// In en, this message translates to:
  /// **'Result copied.'**
  String get dailyCopied;

  /// No description provided for @dailyShareText.
  ///
  /// In en, this message translates to:
  /// **'Water Sort Daily {date} {stars} {moves} moves 🔥{streak}'**
  String dailyShareText(String date, String stars, int moves, int streak);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
