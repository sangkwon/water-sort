// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Water Sort';

  @override
  String get homeSubtitle => 'Ein gemütliches Farbsortier-Spiel';

  @override
  String get startGame => 'Spiel starten';

  @override
  String get continueGame => 'Fortsetzen';

  @override
  String get settings => 'Einstellungen';

  @override
  String get selectLevel => 'Level auswählen';

  @override
  String get randomPuzzle => 'Zufälliges Rätsel';

  @override
  String get levelGame => 'Level-Spiel';

  @override
  String get difficultyTitle => 'Schwierigkeit';

  @override
  String get tubeSizeShort => 'Größe';

  @override
  String get randomSpecialRules => 'Sonderregeln';

  @override
  String get randomIce => 'Eisglas';

  @override
  String get randomIceDesc =>
      'Ein Glas ist anfangs eingefroren. Es taut auf, sobald ein anderes fertig ist.';

  @override
  String get randomCover => 'Verhülltes Glas';

  @override
  String get randomCoverDesc =>
      'Ein Glas ist anfangs verhüllt. Mach die Farbe auf dem Tuch fertig, um es aufzudecken.';

  @override
  String get randomHiddenWater => 'Verdeckte Farben';

  @override
  String get randomHiddenWaterDesc =>
      'Die unteren Farben zeigen ?, bis sie oben liegen.';

  @override
  String get startShort => 'Start';

  @override
  String tubeSizeCells(int count) {
    return '$count';
  }

  @override
  String get multiplayer => 'Mehrspieler';

  @override
  String get selectProfileTitle => 'Profil auswählen';

  @override
  String get createNewProfile => '+ Neues Profil erstellen';

  @override
  String get createProfileTitle => 'Profil erstellen';

  @override
  String get enterProfileName => 'Profilnamen eingeben';

  @override
  String get selectAvatarEmoji => 'Avatar-Emoji auswählen';

  @override
  String get createUpper => 'Erstellen';

  @override
  String get editProfileTitle => 'Profil bearbeiten';

  @override
  String get saveChanges => 'Änderungen speichern';

  @override
  String get multiplayerTitle => 'Mehrspieler';

  @override
  String get createRoom => 'Raum erstellen';

  @override
  String get diffEasy => 'Einfach';

  @override
  String get diffMedium => 'Mittel';

  @override
  String get diffHard => 'Schwer';

  @override
  String get diffExpert => 'Experte';

  @override
  String get diffExtreme => 'Extrem';

  @override
  String get roomCode => 'Raum-Code';

  @override
  String get roomCodeCopied => 'Raum-Code in die Zwischenablage kopiert';

  @override
  String get playThisPuzzle => 'Dieses Rätsel spielen';

  @override
  String get joinRoom => 'Raum beitreten';

  @override
  String enterCodeHint(String code) {
    return 'Code eingeben (z. B. $code)';
  }

  @override
  String get joinPuzzle => 'Rätsel beitreten';

  @override
  String get invalidRoomCode =>
      'Ungültiger Raum-Code. Bitte überprüfen und erneut versuchen.';

  @override
  String get random => 'Zufall';

  @override
  String levelTitle(int levelNumber) {
    return 'Level $levelNumber';
  }

  @override
  String get retry => 'Wiederholen';

  @override
  String get undo => 'Rückgängig';

  @override
  String get moves => 'Züge';

  @override
  String starMoveLimit(int count) {
    return 'bis $count';
  }

  @override
  String get starGuideTitle => 'So gibt es Sterne';

  @override
  String starGuideUpTo(int count) {
    return 'bis $count Züge';
  }

  @override
  String starGuideFrom(int count) {
    return 'ab $count Zügen';
  }

  @override
  String get starGuideAnyMoves => 'egal wie viele Züge';

  @override
  String get starGuideLostToHint => 'nicht mit Hinweisen';

  @override
  String get starGuideLostToTube => 'nicht mit Zusatzglas';

  @override
  String get starGuideFewHints => '1–2 Hinweise';

  @override
  String get starGuideOneLess => '1 Stern weniger';

  @override
  String get starGuideManyHints => 'Ab 3 Hinweisen';

  @override
  String get starGuideTwoLess => '2 Sterne weniger';

  @override
  String get starGuideTube => 'Zusatzglas';

  @override
  String get starGuideOneOnly => 'nur 1 Stern';

  @override
  String get starGuideNow => 'jetzt';

  @override
  String get hint => 'Hinweis';

  @override
  String hintsUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Hinweise genutzt',
      one: '1 Hinweis genutzt',
    );
    return '$_temp0';
  }

  @override
  String get extraTubeUsed => 'Leeres Glas hinzugefügt';

  @override
  String get noSolutionPossible =>
      'Aus dem aktuellen Zustand ist keine Lösung möglich. Versuche, einige Züge rückgängig zu machen!';

  @override
  String get levelComplete => 'Level abgeschlossen!';

  @override
  String levelCompleteRandomDesc(String difficulty, int moveCount) {
    return 'Du hast dieses $difficulty-Rätsel in $moveCount Zügen gelöst.';
  }

  @override
  String levelCompleteDesc(int levelNumber, int moveCount) {
    return 'Du hast Level $levelNumber in $moveCount Zügen gelöst.';
  }

  @override
  String get playAgain => 'Nochmals spielen';

  @override
  String get nextLevel => 'Nächstes Level';

  @override
  String get home => 'Hauptmenü';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get restartLevel => 'Level neu starten?';

  @override
  String get restartLevelDesc =>
      'Bist du sicher, dass du das aktuelle Level neu starten möchtest? Dein aktueller Fortschritt geht verloren.';

  @override
  String get restart => 'Neustart';

  @override
  String get addTube => '+ Glas';

  @override
  String get addEmptyTube => 'Leeres Glas hinzufügen';

  @override
  String get addEmptyTubeConfirmTitle => 'Leeres Glas hinzufügen?';

  @override
  String addEmptyTubeConfirmDesc(int count) {
    return 'Dafür wird 1 deiner $count Gläser verbraucht. Pro Level kannst du nur ein Glas hinzufügen.';
  }

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nein';

  @override
  String noTubeCharges(String time) {
    return 'Keine Gläser übrig. Das nächste kommt in $time.';
  }

  @override
  String extraTubeLimitReached(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du kannst pro Level bis zu $count Gläser hinzufügen.',
      one: 'Du kannst pro Level nur ein Glas hinzufügen.',
    );
    return '$_temp0';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes Min.';
  }

  @override
  String get cancel => 'Abbrechen';

  @override
  String get cancelUpper => 'Abbrechen';

  @override
  String get backupExportedSuccess => 'Backup erfolgreich exportiert.';

  @override
  String get backupExportFailed => 'Export des Backups fehlgeschlagen.';

  @override
  String get backupImportedSuccess => 'Backup erfolgreich importiert.';

  @override
  String get backupImportInvalid => 'Ungültiges Backup-Dateiformat.';

  @override
  String get backupImportFailed => 'Import des Backups fehlgeschlagen.';

  @override
  String get backupDownloadStarted =>
      'Backup-Download gestartet. Sieh in deinen Downloads nach.';

  @override
  String get webStorageNote =>
      'Dein Fortschritt wird nur in diesem Browser gespeichert, nicht auf einem Server. Beim Löschen der Browserdaten geht er verloren, und andere Geräte haben ihn nicht. Exportiere ab und zu ein Backup.';

  @override
  String get installApp => 'App installieren';

  @override
  String get installAppDesc =>
      'Öffne das Spiel vom Startbildschirm wie jede andere App';

  @override
  String get iosInstallTitle => 'Zum Home-Bildschirm';

  @override
  String get iosInstallReason =>
      'Das Spiel öffnet sich wie eine App. Außerdem löscht Safari manchmal Daten von Websites, die du länger nicht genutzt hast, aber nicht die von Apps auf dem Home-Bildschirm.';

  @override
  String get iosInstallStepBackup =>
      'Die neue App startet ohne deinen Fortschritt. Um ihn mitzunehmen, exportiere zuerst ein Backup.';

  @override
  String get iosInstallStepShare =>
      'Tippe im Browser auf „Teilen“ (eventuell im Menü „...“) und dann auf „Zum Home-Bildschirm“. Lass „Als Web-App öffnen“ eingeschaltet.';

  @override
  String get iosInstallStepImport =>
      'Öffne das Spiel vom Home-Bildschirm und wähle in den Einstellungen „Backup importieren“.';

  @override
  String get closeShort => 'Schließen';

  @override
  String get resetProgressTitle => 'Fortschritt zurücksetzen?';

  @override
  String get resetProgressDesc =>
      'Dadurch werden alle abgeschlossenen Level, Sterne und gespeicherten Zustände für dieses Profil gelöscht. Diese Aktion kann nicht rückgängig gemacht werden.';

  @override
  String get resetUpper => 'Zurücksetzen';

  @override
  String get progressResetSuccess => 'Fortschritt wurde zurückgesetzt.';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get sectionGameplayRules => 'Spieleinstellungen';

  @override
  String get settingHintHelperTitle => 'Hinweis-Helfer';

  @override
  String get settingHintHelperDesc =>
      'Zeige während des Spiels eine Hinweis-Schaltfläche an, um den nächsten optimalen Zug hervorzuheben.';

  @override
  String get settingSolvabilityIndicatorTitle => 'Lösbarkeitsanzeige';

  @override
  String get settingSolvabilityIndicatorDesc =>
      'Färbt die Hinweis-Schaltfläche grün, wenn das Level lösbar ist, und rot, wenn kein Zug mehr hilft.';

  @override
  String get settingPourTargetHintTitle => 'Ziele anzeigen';

  @override
  String get settingPourTargetHintDesc =>
      'Hebt beim Aufnehmen eines Glases dezent die Gläser hervor, in die du gießen kannst.';

  @override
  String get settingIdleHintTitle => 'Auto-Hinweis';

  @override
  String get settingIdleHintDesc =>
      'Nimmt nach 20 Sekunden ohne Zug ein Glas für dich auf. Wohin du gießt, entscheidest du.';

  @override
  String get settingSuperHardTitle => 'Super-schwerer Schwierigkeitsgrad';

  @override
  String get settingSuperHardDesc =>
      'Zeige nur die oberste Farbe an. Alle darunter verborgenen Flüssigkeitssegmente sind rein weiß.';

  @override
  String get settingDecrementMovesTitle => 'Züge bei Rückgängig verringern';

  @override
  String get settingDecrementMovesDesc =>
      'Verringere den Zugzähler, wenn ein Zug rückgängig gemacht wird.';

  @override
  String get sectionAudioAnimations => 'Audio & Animationen';

  @override
  String get settingSoundEffectsTitle => 'Soundeffekte';

  @override
  String get settingSoundEffectsDesc =>
      'Geräusche beim Umfüllen von Flüssigkeiten, Töne beim Fertigstellen von Röhrchen und Siegesfanfaren.';

  @override
  String get settingTurnOffAnimationsTitle => 'Animationen ausschalten';

  @override
  String get settingTurnOffAnimationsDesc =>
      'Sofortiges Gameplay. Deaktiviert Gießphysik, Wellen, Effekte und alle Soundeffekte.';

  @override
  String get sectionBackupRestore => 'Sicherung & Wiederherstellung';

  @override
  String get actionExportBackupTitle => 'Backup exportieren';

  @override
  String get actionExportBackupDesc => 'Sichere deinen Fortschritt';

  @override
  String get actionImportBackupTitle => 'Backup importieren';

  @override
  String get actionImportBackupDesc => 'Stelle deinen Fortschritt wieder her';

  @override
  String get sectionSupportAbout => 'Support & Info';

  @override
  String get actionReportBugsTitle => 'Fehler melden / Vorschläge';

  @override
  String get actionReportBugsDesc =>
      'Öffne GitHub, um Fehlerberichte einzureichen oder neue Funktionen vorzuschlagen.';

  @override
  String get actionPrivacyPolicyTitle => 'Datenschutzerklärung';

  @override
  String get actionPrivacyPolicyDesc =>
      'So geht die App mit deinen Daten um. Es wird nichts erfasst.';

  @override
  String get actionLicensesTitle => 'Lizenzen';

  @override
  String get actionLicensesDesc =>
      'Dieses Spiel ist freie Software unter der GPL-3.0. Urheberrecht, Quellcode und Lizenzen ansehen.';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get actionResetExtraTubesTitle => 'Zusätzliche Gläser zurücksetzen';

  @override
  String get actionResetExtraTubesDesc =>
      'Füllt die zusätzlichen leeren Gläser auf das Maximum (5) auf.';

  @override
  String get extraTubesResetSuccess => 'Zusätzliche Gläser auf 5 aufgefüllt.';

  @override
  String get actionResetAllProgressTitle => 'Gesamten Fortschritt zurücksetzen';

  @override
  String get actionResetAllProgressDesc =>
      'Lösche alle gelösten Level-Einträge, Sterne und gespeicherten Zustände.';

  @override
  String get sectionLanguage => 'Sprache';

  @override
  String get settingLanguageTitle => 'Sprache';

  @override
  String get settingLanguageDesc =>
      'Wähle deine bevorzugte App-Sprache oder folge dem System.';

  @override
  String get localeSystem => 'System';

  @override
  String get localeSystemDesc => 'Gerätesprache verwenden';

  @override
  String get chooseLanguageTitle => 'Sprache wählen';

  @override
  String get localeEn => 'English';

  @override
  String get localeDe => 'Deutsch';

  @override
  String get localeKo => '한국어';

  @override
  String get homeGiftMe => 'Geschenk';

  @override
  String licenseNoticeMessage(String sourceUrl, String licenseUrl) {
    return 'Dieses Programm ist freie Software: Du kannst es unter den Bedingungen der GNU General Public License Version 3, wie von der Free Software Foundation veröffentlicht, weitergeben und/oder verändern.\n\nDieses Programm wird in der Hoffnung verbreitet, dass es nützlich ist, jedoch OHNE JEDE GEWÄHRLEISTUNG – sogar ohne die implizite Gewährleistung der MARKTREIFE oder der EIGNUNG FÜR EINEN BESTIMMTEN ZWECK. Details findest du in der GNU General Public License.\n\nQuellcode: $sourceUrl\nLizenz: $licenseUrl';
  }

  @override
  String get dailyPuzzle => 'Tagesrätsel';

  @override
  String dailyDateTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Tagesrätsel · $dateString';
  }

  @override
  String get dailyPlay => 'Spielen';

  @override
  String get dailyContinue => 'Weiter';

  @override
  String get dailyReplay => 'Nochmal';

  @override
  String dailyStreak(int count) {
    return '$count Tage in Folge';
  }

  @override
  String dailyStreakNext(int count) {
    return 'Heute lösen: $count Tage';
  }

  @override
  String get dailyStreakStart => 'Starte heute eine Serie!';

  @override
  String dailyStreakBest(int count) {
    return 'Rekord $count';
  }

  @override
  String get dailyNewRecord => 'Neuer Rekord!';

  @override
  String get dailyComplete => 'Tagesrätsel gelöst!';

  @override
  String dailyCompleteDesc(int moveCount) {
    return 'In $moveCount Zügen gelöst.';
  }

  @override
  String dailyReplayDesc(int moveCount) {
    return 'Erneut in $moveCount Zügen gelöst. Es zählt dein erster Versuch.';
  }

  @override
  String dailyDoneSummary(int moves) {
    return 'In $moves Zügen gelöst';
  }

  @override
  String dailyNextIn(String time) {
    return 'Nächstes Rätsel in $time';
  }

  @override
  String get dailyCopyResult => 'Ergebnis kopieren';

  @override
  String get dailyCopied => 'Ergebnis kopiert.';

  @override
  String dailyShareText(String date, String stars, int moves, int streak) {
    return 'Water Sort Tagesrätsel $date $stars $moves Züge 🔥$streak';
  }
}
