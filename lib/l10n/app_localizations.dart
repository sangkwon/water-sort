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

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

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

  /// No description provided for @levelGame.
  ///
  /// In en, this message translates to:
  /// **'Level Game'**
  String get levelGame;

  /// No description provided for @difficultyTitle.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get difficultyTitle;

  /// No description provided for @tubeSizeShort.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get tubeSizeShort;

  /// No description provided for @randomSpecialRules.
  ///
  /// In en, this message translates to:
  /// **'Special rules'**
  String get randomSpecialRules;

  /// No description provided for @randomIce.
  ///
  /// In en, this message translates to:
  /// **'Ice tube'**
  String get randomIce;

  /// No description provided for @randomIceDesc.
  ///
  /// In en, this message translates to:
  /// **'One tube starts frozen. Complete another tube to melt it.'**
  String get randomIceDesc;

  /// No description provided for @randomCover.
  ///
  /// In en, this message translates to:
  /// **'Covered tube'**
  String get randomCover;

  /// No description provided for @randomCoverDesc.
  ///
  /// In en, this message translates to:
  /// **'One tube starts under a cloth. Complete the color on the cloth to take it off.'**
  String get randomCoverDesc;

  /// No description provided for @randomHiddenWater.
  ///
  /// In en, this message translates to:
  /// **'Hidden colors'**
  String get randomHiddenWater;

  /// No description provided for @randomHiddenWaterDesc.
  ///
  /// In en, this message translates to:
  /// **'The bottom colors show ? until they reach the top.'**
  String get randomHiddenWaterDesc;

  /// No description provided for @startShort.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startShort;

  /// No description provided for @tubeSizeCells.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String tubeSizeCells(int count);

  /// No description provided for @multiplayer.
  ///
  /// In en, this message translates to:
  /// **'Multiplayer'**
  String get multiplayer;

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

  /// No description provided for @starMoveLimit.
  ///
  /// In en, this message translates to:
  /// **'up to {count}'**
  String starMoveLimit(int count);

  /// No description provided for @starGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'How to earn stars'**
  String get starGuideTitle;

  /// No description provided for @starGuideUpTo.
  ///
  /// In en, this message translates to:
  /// **'up to {count} moves'**
  String starGuideUpTo(int count);

  /// No description provided for @starGuideFrom.
  ///
  /// In en, this message translates to:
  /// **'from {count} moves'**
  String starGuideFrom(int count);

  /// No description provided for @starGuideAnyMoves.
  ///
  /// In en, this message translates to:
  /// **'any number of moves'**
  String get starGuideAnyMoves;

  /// No description provided for @starGuideLostToHint.
  ///
  /// In en, this message translates to:
  /// **'not with hints used'**
  String get starGuideLostToHint;

  /// No description provided for @starGuideLostToTube.
  ///
  /// In en, this message translates to:
  /// **'not with a tube added'**
  String get starGuideLostToTube;

  /// No description provided for @starGuideFewHints.
  ///
  /// In en, this message translates to:
  /// **'1–2 hints used'**
  String get starGuideFewHints;

  /// No description provided for @starGuideOneLess.
  ///
  /// In en, this message translates to:
  /// **'1 star less'**
  String get starGuideOneLess;

  /// No description provided for @starGuideManyHints.
  ///
  /// In en, this message translates to:
  /// **'3 or more hints'**
  String get starGuideManyHints;

  /// No description provided for @starGuideTwoLess.
  ///
  /// In en, this message translates to:
  /// **'2 stars less'**
  String get starGuideTwoLess;

  /// No description provided for @starGuideTube.
  ///
  /// In en, this message translates to:
  /// **'Tube added'**
  String get starGuideTube;

  /// No description provided for @starGuideOneOnly.
  ///
  /// In en, this message translates to:
  /// **'1 star only'**
  String get starGuideOneOnly;

  /// No description provided for @starGuideNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get starGuideNow;

  /// No description provided for @hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @hintsUsed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hint used} other{{count} hints used}}'**
  String hintsUsed(int count);

  /// No description provided for @extraTubeUsed.
  ///
  /// In en, this message translates to:
  /// **'Empty tube added'**
  String get extraTubeUsed;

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

  /// No description provided for @backupDownloadStarted.
  ///
  /// In en, this message translates to:
  /// **'Backup download started. Check your downloads.'**
  String get backupDownloadStarted;

  /// No description provided for @webStorageNote.
  ///
  /// In en, this message translates to:
  /// **'Your progress is saved only in this browser, not on a server. Clearing browser data erases it, and other devices do not have it. Export a backup now and then.'**
  String get webStorageNote;

  /// No description provided for @installApp.
  ///
  /// In en, this message translates to:
  /// **'Install app'**
  String get installApp;

  /// No description provided for @installAppDesc.
  ///
  /// In en, this message translates to:
  /// **'Open the game from your home screen, like any other app'**
  String get installAppDesc;

  /// No description provided for @iosInstallTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to Home Screen'**
  String get iosInstallTitle;

  /// No description provided for @iosInstallReason.
  ///
  /// In en, this message translates to:
  /// **'The game opens like an app. Safari may also erase the data of sites you have not used for a while, but not that of apps on the Home Screen.'**
  String get iosInstallReason;

  /// No description provided for @iosInstallStepBackup.
  ///
  /// In en, this message translates to:
  /// **'The new app starts without your progress. To take it along, export a backup first.'**
  String get iosInstallStepBackup;

  /// No description provided for @iosInstallStepShare.
  ///
  /// In en, this message translates to:
  /// **'Tap Share in your browser (it may be inside the ... menu), then Add to Home Screen. Leave Open as Web App turned on.'**
  String get iosInstallStepShare;

  /// No description provided for @iosInstallStepImport.
  ///
  /// In en, this message translates to:
  /// **'Open the game from the Home Screen and choose Import Backup in its settings.'**
  String get iosInstallStepImport;

  /// No description provided for @closeShort.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeShort;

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
  /// **'After 20 seconds without a move, a tube is picked up for you. Tap where to pour it.'**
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

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersion(String version);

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
