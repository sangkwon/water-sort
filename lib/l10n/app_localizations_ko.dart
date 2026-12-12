// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => '워⁠터 소⁠트';

  @override
  String get homeSubtitle => '아⁠늑⁠한 색⁠깔 분⁠류 게⁠임';

  @override
  String homeLevelPill(int level) {
    return '레⁠벨 $level';
  }

  @override
  String get startGame => '게⁠임 시⁠작';

  @override
  String get continueGame => '이⁠어⁠하⁠기';

  @override
  String get gameModes => '게⁠임 모⁠드';

  @override
  String get customization => '꾸⁠미⁠기';

  @override
  String get howToPlay => '게⁠임 방⁠법';

  @override
  String get settings => '설⁠정';

  @override
  String get gameModesTitle => '게⁠임 모⁠드';

  @override
  String get selectLevel => '레⁠벨 선⁠택';

  @override
  String get randomPuzzle => '랜⁠덤 퍼⁠즐';

  @override
  String get multiplayer => '멀⁠티⁠플⁠레⁠이';

  @override
  String get tubeCapacity => '병 용⁠량';

  @override
  String get playPuzzle => '퍼⁠즐 시⁠작';

  @override
  String get selectProfileTitle => '프⁠로⁠필 선⁠택';

  @override
  String get createNewProfile => '+ 새 프⁠로⁠필 만⁠들⁠기';

  @override
  String get createProfileTitle => '프⁠로⁠필 만⁠들⁠기';

  @override
  String get enterProfileName => '프⁠로⁠필 이⁠름 입⁠력';

  @override
  String get selectAvatarEmoji => '아⁠바⁠타 이⁠모⁠지 선⁠택';

  @override
  String get createUpper => '만⁠들⁠기';

  @override
  String get editProfileTitle => '프⁠로⁠필 편⁠집';

  @override
  String get saveChanges => '변⁠경 사⁠항 저⁠장';

  @override
  String get levelsTitle => '레⁠벨';

  @override
  String get howToPlayTitle => '게⁠임 방⁠법';

  @override
  String howToPlayStep(int stepNumber) {
    return '$stepNumber단⁠계';
  }

  @override
  String get howToPlayStep1Title => '병 선⁠택⁠하⁠기';

  @override
  String get howToPlayStep1Desc =>
      '병⁠을 탭⁠하⁠면 선⁠택⁠됩⁠니⁠다. 선⁠택⁠된 병⁠은 위⁠로 떠⁠오⁠르⁠며 빛⁠납⁠니⁠다.';

  @override
  String get howToPlayStep2Title => '같⁠은 색⁠에 붓⁠기';

  @override
  String get howToPlayStep2Desc =>
      '다⁠른 병⁠을 탭⁠하⁠면 물⁠을 붓⁠습⁠니⁠다. 같⁠은 색 위⁠나 빈 병⁠에⁠만 부⁠을 수 있⁠어⁠요.';

  @override
  String get howToPlayStep3Title => '모⁠든 색 분⁠류⁠하⁠기';

  @override
  String get howToPlayStep3Desc => '병⁠마⁠다 한 가⁠지 색⁠만 담⁠기⁠도⁠록 물⁠을 모⁠두 정⁠리⁠하⁠세⁠요.';

  @override
  String get howToPlayStep4Title => '누⁠구⁠나 쉽⁠게';

  @override
  String get howToPlayStep4Desc =>
      '물 칸⁠마⁠다 있⁠는 기⁠호⁠를 보⁠면 눈⁠이 피⁠로⁠하⁠지 않⁠게 색⁠을 쉽⁠게 맞⁠출 수 있⁠어⁠요.';

  @override
  String get gotIt => '알⁠겠⁠어⁠요!';

  @override
  String get multiplayerTitle => '멀⁠티⁠플⁠레⁠이';

  @override
  String get createRoom => '방 만⁠들⁠기';

  @override
  String get diffEasy => '쉬⁠움';

  @override
  String get diffMedium => '보⁠통';

  @override
  String get diffHard => '어⁠려⁠움';

  @override
  String get diffExpert => '전⁠문⁠가';

  @override
  String get diffExtreme => '극⁠한';

  @override
  String get roomCode => '방 코⁠드';

  @override
  String get roomCodeCopied => '방 코⁠드⁠를 클⁠립⁠보⁠드⁠에 복⁠사⁠했⁠어⁠요';

  @override
  String get playThisPuzzle => '이 퍼⁠즐 플⁠레⁠이';

  @override
  String get joinRoom => '방 참⁠가';

  @override
  String enterCodeHint(String code) {
    return '코⁠드 입⁠력 (예: $code)';
  }

  @override
  String get joinPuzzle => '퍼⁠즐 참⁠가';

  @override
  String get invalidRoomCode => '잘⁠못⁠된 방 코⁠드⁠입⁠니⁠다. 확⁠인 후 다⁠시 시⁠도⁠하⁠세⁠요.';

  @override
  String get levelSolvable => '풀 수 있⁠는 레⁠벨⁠이⁠에⁠요';

  @override
  String get levelNotSolvable => '풀 수 없⁠는 레⁠벨⁠이⁠에⁠요';

  @override
  String get random => '랜⁠덤';

  @override
  String levelTitle(int levelNumber) {
    return '레⁠벨 $levelNumber';
  }

  @override
  String get retry => '다⁠시';

  @override
  String get undo => '되⁠돌⁠리⁠기';

  @override
  String get moves => '이⁠동';

  @override
  String get check => '확⁠인';

  @override
  String get hint => '힌⁠트';

  @override
  String get noSolutionPossible => '지⁠금 상⁠태⁠로⁠는 풀 수 없⁠어⁠요. 몇 수 되⁠돌⁠려 보⁠세⁠요!';

  @override
  String get levelComplete => '레⁠벨 완⁠료!';

  @override
  String levelCompleteRandomDesc(String difficulty, int moveCount) {
    return '$difficulty 퍼⁠즐⁠을 $moveCount번 만⁠에 풀⁠었⁠어⁠요.';
  }

  @override
  String levelCompleteDesc(int levelNumber, int moveCount) {
    return '레⁠벨 $levelNumber을(를) $moveCount번 만⁠에 풀⁠었⁠어⁠요.';
  }

  @override
  String get playAgain => '다⁠시 하⁠기';

  @override
  String get nextLevel => '다⁠음 레⁠벨';

  @override
  String get home => '홈';

  @override
  String get buyMeACoffeeWithEmoji => '커⁠피 한 잔 사⁠주⁠기 ☕';

  @override
  String get timesUp => '시⁠간 종⁠료!';

  @override
  String get timesUpDesc => '시⁠간 안⁠에 물 색⁠깔⁠을 다 정⁠리⁠하⁠지 못⁠했⁠어⁠요.';

  @override
  String get tryAgain => '다⁠시 도⁠전';

  @override
  String get restartLevel => '레⁠벨⁠을 다⁠시 시⁠작⁠할⁠까⁠요?';

  @override
  String get restartLevelDesc => '지⁠금⁠까⁠지 진⁠행⁠한 내⁠용⁠은 사⁠라⁠져⁠요.';

  @override
  String get restart => '다⁠시 시⁠작';

  @override
  String get noMovesLeft => '더 옮⁠길 수 없⁠어⁠요';

  @override
  String get noMovesLeftDesc =>
      '쓸⁠모 있⁠는 이⁠동⁠이 없⁠어⁠요. 마⁠지⁠막 이⁠동⁠을 되⁠돌⁠리⁠거⁠나 레⁠벨⁠을 다⁠시 시⁠작⁠하⁠세⁠요.';

  @override
  String get addTube => '병 추⁠가';

  @override
  String get addEmptyTube => '빈 병 추⁠가';

  @override
  String get addEmptyTubeConfirmTitle => '빈 병⁠을 추⁠가⁠할⁠까⁠요?';

  @override
  String addEmptyTubeConfirmDesc(int count) {
    return '빈 병 1개⁠를 사⁠용⁠해⁠요(보⁠유 $count개). 레⁠벨⁠당 한 개⁠만 추⁠가⁠할 수 있⁠어⁠요.';
  }

  @override
  String get yes => '예';

  @override
  String get no => '아⁠니⁠오';

  @override
  String noTubeCharges(String time) {
    return '남⁠은 병⁠이 없⁠어⁠요. $time 후⁠에 하⁠나 생⁠겨⁠요.';
  }

  @override
  String extraTubeLimitReached(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '레⁠벨⁠당 최⁠대 $count개⁠까⁠지 추⁠가⁠할 수 있⁠어⁠요.',
      one: '레⁠벨⁠당 한 개⁠만 추⁠가⁠할 수 있⁠어⁠요.',
    );
    return '$_temp0';
  }

  @override
  String minutesShort(int minutes) {
    return '$minutes분';
  }

  @override
  String get cancel => '취⁠소';

  @override
  String get cancelUpper => '취⁠소';

  @override
  String get backupExportedSuccess => '백⁠업⁠을 내⁠보⁠냈⁠어⁠요.';

  @override
  String get backupExportFailed => '백⁠업⁠을 내⁠보⁠내⁠지 못⁠했⁠어⁠요.';

  @override
  String get backupImportedSuccess => '백⁠업⁠을 가⁠져⁠왔⁠어⁠요.';

  @override
  String get backupImportInvalid => '백⁠업 파⁠일 형⁠식⁠이 올⁠바⁠르⁠지 않⁠아⁠요.';

  @override
  String get backupImportFailed => '백⁠업⁠을 가⁠져⁠오⁠지 못⁠했⁠어⁠요.';

  @override
  String get resetProgressTitle => '진⁠행 상⁠황⁠을 초⁠기⁠화⁠할⁠까⁠요?';

  @override
  String get resetProgressDesc =>
      '이 프⁠로⁠필⁠의 완⁠료⁠한 레⁠벨, 별, 저⁠장⁠된 상⁠태⁠가 모⁠두 지⁠워⁠집⁠니⁠다. 되⁠돌⁠릴 수 없⁠어⁠요.';

  @override
  String get resetUpper => '초⁠기⁠화';

  @override
  String get progressResetSuccess => '진⁠행 상⁠황⁠을 초⁠기⁠화⁠했⁠어⁠요.';

  @override
  String get settingsTitle => '설⁠정';

  @override
  String get sectionGameplayRules => '게⁠임 플⁠레⁠이⁠와 규⁠칙';

  @override
  String get settingTimerTitle => '게⁠임 타⁠이⁠머';

  @override
  String get settingTimerDesc =>
      '레⁠벨⁠에 제⁠한 시⁠간⁠을 걸⁠어 도⁠전⁠해 보⁠세⁠요. 끄⁠면 느⁠긋⁠하⁠게 즐⁠길 수 있⁠어⁠요.';

  @override
  String get settingHintHelperTitle => '힌⁠트 도⁠우⁠미';

  @override
  String get settingHintHelperDesc =>
      '게⁠임 중 힌⁠트 버⁠튼⁠을 보⁠여 주⁠고 다⁠음 최⁠선⁠의 수⁠를 강⁠조⁠합⁠니⁠다.';

  @override
  String get settingCheckButtonTitle => '확⁠인 버⁠튼';

  @override
  String get settingCheckButtonDesc =>
      '힌⁠트 버⁠튼 대⁠신 확⁠인 버⁠튼⁠을 보⁠여 줍⁠니⁠다. 힌⁠트 없⁠이 레⁠벨⁠을 풀 수 있⁠는⁠지⁠만 알⁠려 줘⁠요.';

  @override
  String get settingSuperHardTitle => '초⁠고⁠난⁠도';

  @override
  String get settingSuperHardDesc =>
      '맨 위 색⁠만 보⁠이⁠고 그 아⁠래 숨⁠은 물⁠은 모⁠두 흰⁠색⁠으⁠로 보⁠여⁠요.';

  @override
  String get settingDecrementMovesTitle => '되⁠돌⁠리⁠면 이⁠동 수 줄⁠이⁠기';

  @override
  String get settingDecrementMovesDesc => '이⁠동⁠을 되⁠돌⁠릴 때 이⁠동 수⁠도 함⁠께 줄⁠입⁠니⁠다.';

  @override
  String get sectionAudioAnimations => '소⁠리⁠와 애⁠니⁠메⁠이⁠션';

  @override
  String get settingSoundEffectsTitle => '효⁠과⁠음';

  @override
  String get settingSoundEffectsDesc => '물 붓⁠는 소⁠리, 병 완⁠성 소⁠리, 승⁠리 팡⁠파⁠르.';

  @override
  String get settingTurnOffAnimationsTitle => '애⁠니⁠메⁠이⁠션 끄⁠기';

  @override
  String get settingTurnOffAnimationsDesc =>
      '즉⁠시 반⁠영 모⁠드. 붓⁠기 물⁠리 효⁠과, 물⁠결, 파⁠동⁠과 모⁠든 효⁠과⁠음⁠을 끕⁠니⁠다.';

  @override
  String get sectionBackupRestore => '백⁠업⁠과 복⁠원';

  @override
  String get actionExportBackupTitle => '백⁠업 내⁠보⁠내⁠기';

  @override
  String get actionExportBackupDesc => '진⁠행 상⁠황 저⁠장';

  @override
  String get actionImportBackupTitle => '백⁠업 가⁠져⁠오⁠기';

  @override
  String get actionImportBackupDesc => '진⁠행 상⁠황 복⁠원';

  @override
  String get sectionSupportAbout => '지⁠원 및 정⁠보';

  @override
  String get actionReportBugsTitle => '버⁠그 신⁠고 / 제⁠안';

  @override
  String get actionReportBugsDesc =>
      'GitHub에⁠서 버⁠그⁠를 신⁠고⁠하⁠거⁠나 새 기⁠능⁠을 제⁠안⁠하⁠세⁠요.';

  @override
  String get actionBuyCoffeeTitle => '커⁠피 한 잔 사⁠주⁠기';

  @override
  String get actionBuyCoffeeDesc => '개⁠인 개⁠발⁠과 앞⁠으⁠로⁠의 업⁠데⁠이⁠트⁠를 응⁠원⁠해 주⁠세⁠요.';

  @override
  String get actionResetAllProgressTitle => '전⁠체 진⁠행 상⁠황 초⁠기⁠화';

  @override
  String get actionResetAllProgressDesc =>
      '푼 레⁠벨 기⁠록, 별, 저⁠장⁠된 상⁠태⁠를 모⁠두 지⁠웁⁠니⁠다.';

  @override
  String get themeCafe => '카⁠페';

  @override
  String get themeMidnight => '한⁠밤';

  @override
  String get themeCyberpunk => '사⁠이⁠버⁠펑⁠크';

  @override
  String get themeForest => '숲';

  @override
  String get themeSpace => '우⁠주';

  @override
  String get themeRetro => '레⁠트⁠로';

  @override
  String get themeSunset => '노⁠을';

  @override
  String get themeNeon => '네⁠온';

  @override
  String get themeOcean => '바⁠다';

  @override
  String get themeVolcano => '화⁠산';

  @override
  String get themeAurora => '오⁠로⁠라';

  @override
  String get themeLavender => '라⁠벤⁠더';

  @override
  String get themeDesert => '사⁠막';

  @override
  String get themeGlitch => '글⁠리⁠치';

  @override
  String get themeSakura => '벚⁠꽃';

  @override
  String get themeMonochrome => '흑⁠백';

  @override
  String get themeAquamarine => '아⁠쿠⁠아⁠마⁠린';

  @override
  String get themeSolar => '태⁠양';

  @override
  String get customizationTitle => '꾸⁠미⁠기';

  @override
  String get themePalettesTitle => '테⁠마 팔⁠레⁠트';

  @override
  String get customizeLiquidColorsTitle => '물 색⁠깔 바⁠꾸⁠기';

  @override
  String get jsonUpper => 'JSON';

  @override
  String get liquidColorsResetSuccess => '물 색⁠깔⁠을 기⁠본⁠값⁠으⁠로 되⁠돌⁠렸⁠어⁠요.';

  @override
  String get resetAllUpper => '모⁠두 초⁠기⁠화';

  @override
  String get visualsTitle => '화⁠면';

  @override
  String get frostSolvedTubesTitle => '완⁠성⁠된 병 얼⁠리⁠기';

  @override
  String get frostSolvedTubesDesc =>
      '완⁠성⁠된 병⁠에 얼⁠음 유⁠리 효⁠과⁠를 씌⁠워 남⁠은 병⁠에 집⁠중⁠하⁠기 쉽⁠게 합⁠니⁠다.';

  @override
  String get tubeThicknessTitle => '병 굵⁠기';

  @override
  String get tubeThicknessDesc => '화⁠면⁠에 보⁠이⁠는 병⁠의 굵⁠기⁠를 고⁠르⁠세⁠요.';

  @override
  String get tubeThicknessSlim => '얇⁠게';

  @override
  String get tubeThicknessMedium => '보⁠통';

  @override
  String get tubeThicknessWide => '굵⁠게';

  @override
  String get tubeThicknessAdaptive => '자⁠동';

  @override
  String get customBackgroundTitle => '배⁠경 이⁠미⁠지 직⁠접 설⁠정';

  @override
  String get customBackgroundDesc => '기⁠기⁠에 있⁠는 이⁠미⁠지⁠를 게⁠임 배⁠경⁠으⁠로 설⁠정⁠합⁠니⁠다.';

  @override
  String get customBackgroundSetSuccess => '배⁠경 이⁠미⁠지⁠를 설⁠정⁠했⁠어⁠요.';

  @override
  String get changeImage => '이⁠미⁠지 변⁠경';

  @override
  String get setBackgroundImage => '배⁠경 이⁠미⁠지 설⁠정';

  @override
  String get customBackgroundRemovedSuccess => '배⁠경 이⁠미⁠지⁠를 지⁠웠⁠어⁠요.';

  @override
  String get customizeColorTitle => '색 바⁠꾸⁠기';

  @override
  String get hexNumber => 'HEX #';

  @override
  String get iconColorTitle => '아⁠이⁠콘 색';

  @override
  String get whiteUpper => '흰⁠색';

  @override
  String get blackUpper => '검⁠은⁠색';

  @override
  String get hslAdjustmentTitle => 'HSL 조⁠정';

  @override
  String get palettePresetsTitle => '팔⁠레⁠트 프⁠리⁠셋';

  @override
  String get defaultUpper => '기⁠본⁠값';

  @override
  String get applyUpper => '적⁠용';

  @override
  String get themeJsonTitle => '테⁠마 JSON';

  @override
  String get themeJsonCopiedSuccess => '테⁠마 JSON을 클⁠립⁠보⁠드⁠에 복⁠사⁠했⁠어⁠요.';

  @override
  String get themeJsonDesc =>
      '물 색⁠깔 16개⁠를 HEX 코⁠드 JSON 배⁠열⁠로 복⁠사, 붙⁠여⁠넣⁠기, 편⁠집⁠할 수 있⁠어⁠요.';

  @override
  String get jsonMustBe16Hex => 'JSON은 HEX 색 16개⁠로 된 목⁠록⁠이⁠어⁠야 해⁠요.';

  @override
  String get jsonItemMustBeHex => '모⁠든 색 항⁠목⁠은 HEX 문⁠자⁠열⁠이⁠어⁠야 해⁠요.';

  @override
  String get themeAppliedSuccess => '테⁠마⁠를 적⁠용⁠했⁠어⁠요.';

  @override
  String get invalidJsonSyntax => 'JSON 문⁠법⁠이 올⁠바⁠르⁠지 않⁠아⁠요.';

  @override
  String mustContainExactColors(int count, int found) {
    return '색⁠이 정⁠확⁠히 $count개⁠여⁠야 해⁠요 (현⁠재 $found개).';
  }

  @override
  String invalidHexColor(String item) {
    return '잘⁠못⁠된 HEX 색: $item';
  }

  @override
  String get sectionLanguage => '언⁠어';

  @override
  String get settingLanguageTitle => '언⁠어';

  @override
  String get settingLanguageDesc => '앱 언⁠어⁠를 고⁠르⁠거⁠나 시⁠스⁠템 언⁠어⁠를 따⁠르⁠세⁠요.';

  @override
  String get localeSystem => '시⁠스⁠템';

  @override
  String get localeSystemDesc => '기⁠기 언⁠어 따⁠르⁠기';

  @override
  String get chooseLanguageTitle => '언⁠어 선⁠택';

  @override
  String get localeEn => 'English';

  @override
  String get localeDe => 'Deutsch';

  @override
  String get localeKo => '한⁠국⁠어';

  @override
  String get followTwitter => 'Twitter에⁠서 팔⁠로⁠우⁠하⁠기';

  @override
  String get followMastodon => 'Mastodon에⁠서 팔⁠로⁠우⁠하⁠기';

  @override
  String get themeChristmas => '크⁠리⁠스⁠마⁠스';

  @override
  String get holidayModeTitle => '연⁠말 모⁠드';

  @override
  String get holidayModeDesc => '겨⁠울 축⁠제 배⁠경, 눈 내⁠리⁠는 효⁠과⁠와 연⁠말 분⁠위⁠기 효⁠과.';

  @override
  String get holidayGreeting => '즐⁠거⁠운 연⁠말 보⁠내⁠세⁠요';

  @override
  String get holidayBackgroundsTitle => '연⁠말 배⁠경';

  @override
  String get holidayDialogTitle => '즐⁠거⁠운 연⁠말 보⁠내⁠세⁠요!';

  @override
  String get holidayDialogMessage =>
      '행⁠복⁠한 연⁠말 되⁠세⁠요! 겨⁠울 풍⁠경⁠과 눈⁠이 내⁠리⁠는 새 연⁠말 테⁠마⁠를 사⁠용⁠해 보⁠세⁠요.';

  @override
  String get holidayDialogTryBtn => '연⁠말 모⁠드 사⁠용⁠하⁠기';

  @override
  String get holidayDialogLaterBtn => '다⁠음⁠에';

  @override
  String get homeGiftMe => '선⁠물⁠하⁠기';
}
