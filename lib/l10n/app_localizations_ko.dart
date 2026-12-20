// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => '워터 소트';

  @override
  String get homeSubtitle => '아늑한 색깔 분류 게임';

  @override
  String homeLevelPill(int level) {
    return '레벨 $level';
  }

  @override
  String get startGame => '게임 시작';

  @override
  String get continueGame => '이어하기';

  @override
  String get gameModes => '게임 모드';

  @override
  String get customization => '꾸미기';

  @override
  String get howToPlay => '게임 방법';

  @override
  String get settings => '설정';

  @override
  String get gameModesTitle => '게임 모드';

  @override
  String get selectLevel => '레벨 선택';

  @override
  String get randomPuzzle => '랜덤 퍼즐';

  @override
  String get multiplayer => '멀티플레이';

  @override
  String get tubeCapacity => '병 용량';

  @override
  String get playPuzzle => '퍼즐 시작';

  @override
  String get selectProfileTitle => '프로필 선택';

  @override
  String get createNewProfile => '+ 새 프로필 만들기';

  @override
  String get createProfileTitle => '프로필 만들기';

  @override
  String get enterProfileName => '프로필 이름 입력';

  @override
  String get selectAvatarEmoji => '아바타 이모지 선택';

  @override
  String get createUpper => '만들기';

  @override
  String get editProfileTitle => '프로필 편집';

  @override
  String get saveChanges => '변경 사항 저장';

  @override
  String get levelsTitle => '레벨';

  @override
  String get howToPlayTitle => '게임 방법';

  @override
  String howToPlayStep(int stepNumber) {
    return '$stepNumber단계';
  }

  @override
  String get howToPlayStep1Title => '병 선택하기';

  @override
  String get howToPlayStep1Desc =>
      '병⁠을 탭⁠하⁠면 선⁠택⁠됩⁠니⁠다. 선⁠택⁠된 병⁠은 위⁠로 떠⁠오⁠르⁠며 빛⁠납⁠니⁠다.';

  @override
  String get howToPlayStep2Title => '같은 색에 붓기';

  @override
  String get howToPlayStep2Desc =>
      '다⁠른 병⁠을 탭⁠하⁠면 물⁠을 붓⁠습⁠니⁠다. 같⁠은 색 위⁠나 빈 병⁠에⁠만 부⁠을 수 있⁠어⁠요.';

  @override
  String get howToPlayStep3Title => '모든 색 분류하기';

  @override
  String get howToPlayStep3Desc => '병⁠마⁠다 한 가⁠지 색⁠만 담⁠기⁠도⁠록 물⁠을 모⁠두 정⁠리⁠하⁠세⁠요.';

  @override
  String get howToPlayStep4Title => '누구나 쉽게';

  @override
  String get howToPlayStep4Desc =>
      '물 칸⁠마⁠다 있⁠는 기⁠호⁠를 보⁠면 눈⁠이 피⁠로⁠하⁠지 않⁠게 색⁠을 쉽⁠게 맞⁠출 수 있⁠어⁠요.';

  @override
  String get gotIt => '알겠어요!';

  @override
  String get multiplayerTitle => '멀티플레이';

  @override
  String get createRoom => '방 만들기';

  @override
  String get diffEasy => '쉬움';

  @override
  String get diffMedium => '보통';

  @override
  String get diffHard => '어려움';

  @override
  String get diffExpert => '전문가';

  @override
  String get diffExtreme => '극한';

  @override
  String get roomCode => '방 코드';

  @override
  String get roomCodeCopied => '방 코⁠드⁠를 클⁠립⁠보⁠드⁠에 복⁠사⁠했⁠어⁠요';

  @override
  String get playThisPuzzle => '이 퍼즐 플레이';

  @override
  String get joinRoom => '방 참가';

  @override
  String enterCodeHint(String code) {
    return '코드 입력 (예: $code)';
  }

  @override
  String get joinPuzzle => '퍼즐 참가';

  @override
  String get invalidRoomCode => '잘⁠못⁠된 방 코⁠드⁠입⁠니⁠다. 확⁠인 후 다⁠시 시⁠도⁠하⁠세⁠요.';

  @override
  String get random => '랜덤';

  @override
  String levelTitle(int levelNumber) {
    return '레벨 $levelNumber';
  }

  @override
  String get retry => '다시';

  @override
  String get undo => '되돌리기';

  @override
  String get moves => '이동';

  @override
  String get hint => '힌트';

  @override
  String get noSolutionPossible => '지⁠금 상⁠태⁠로⁠는 풀 수 없⁠어⁠요. 몇 수 되⁠돌⁠려 보⁠세⁠요!';

  @override
  String get levelComplete => '레벨 완료!';

  @override
  String levelCompleteRandomDesc(String difficulty, int moveCount) {
    return '$difficulty 퍼⁠즐⁠을 $moveCount번 만⁠에 풀⁠었⁠어⁠요.';
  }

  @override
  String levelCompleteDesc(int levelNumber, int moveCount) {
    return '레⁠벨 $levelNumber을(를) $moveCount번 만⁠에 풀⁠었⁠어⁠요.';
  }

  @override
  String get playAgain => '다시 하기';

  @override
  String get nextLevel => '다음 레벨';

  @override
  String get home => '홈';

  @override
  String get tryAgain => '다시 도전';

  @override
  String get restartLevel => '레⁠벨⁠을 다⁠시 시⁠작⁠할⁠까⁠요?';

  @override
  String get restartLevelDesc => '지⁠금⁠까⁠지 진⁠행⁠한 내⁠용⁠은 사⁠라⁠져⁠요.';

  @override
  String get restart => '다시 시작';

  @override
  String get addTube => '병 추가';

  @override
  String get addEmptyTube => '빈 병 추가';

  @override
  String get addEmptyTubeConfirmTitle => '빈 병⁠을 추⁠가⁠할⁠까⁠요?';

  @override
  String addEmptyTubeConfirmDesc(int count) {
    return '빈 병 1개⁠를 사⁠용⁠해⁠요(보⁠유 $count개). 레⁠벨⁠당 한 개⁠만 추⁠가⁠할 수 있⁠어⁠요.';
  }

  @override
  String get yes => '예';

  @override
  String get no => '아니오';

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
  String get cancel => '취소';

  @override
  String get cancelUpper => '취소';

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
  String get resetUpper => '초기화';

  @override
  String get progressResetSuccess => '진⁠행 상⁠황⁠을 초⁠기⁠화⁠했⁠어⁠요.';

  @override
  String get settingsTitle => '설정';

  @override
  String get sectionGameplayRules => '게임 플레이와 규칙';

  @override
  String get settingHintHelperTitle => '힌트 도우미';

  @override
  String get settingHintHelperDesc =>
      '게⁠임 중 힌⁠트 버⁠튼⁠을 보⁠여 주⁠고 다⁠음 최⁠선⁠의 수⁠를 강⁠조⁠합⁠니⁠다.';

  @override
  String get settingSolvabilityIndicatorTitle => '풀이 가능 여부 표시';

  @override
  String get settingSolvabilityIndicatorDesc =>
      '힌⁠트 버⁠튼 색⁠으⁠로 풀 수 있⁠는⁠지 알⁠려 줍⁠니⁠다. 풀 수 있⁠으⁠면 녹⁠색, 막⁠히⁠면 붉⁠은⁠색⁠으⁠로 바⁠뀝⁠니⁠다.';

  @override
  String get settingPourTargetHintTitle => '부을 곳 표시';

  @override
  String get settingPourTargetHintDesc =>
      '병⁠을 집⁠으⁠면 물⁠을 부⁠을 수 있⁠는 병⁠을 살⁠짝 표⁠시⁠합⁠니⁠다.';

  @override
  String get settingIdleHintTitle => '자동 힌트';

  @override
  String get settingIdleHintDesc =>
      '10초 동⁠안 움⁠직⁠이⁠지 않⁠으⁠면 옮⁠길 병⁠을 대⁠신 집⁠어 줍⁠니⁠다. 어⁠디⁠에 부⁠을⁠지⁠는 직⁠접 고⁠릅⁠니⁠다.';

  @override
  String get settingSuperHardTitle => '초고난도';

  @override
  String get settingSuperHardDesc =>
      '맨 위 색⁠만 보⁠이⁠고 그 아⁠래 숨⁠은 물⁠은 모⁠두 흰⁠색⁠으⁠로 보⁠여⁠요.';

  @override
  String get settingDecrementMovesTitle => '되돌리면 이동 수 줄이기';

  @override
  String get settingDecrementMovesDesc => '이⁠동⁠을 되⁠돌⁠릴 때 이⁠동 수⁠도 함⁠께 줄⁠입⁠니⁠다.';

  @override
  String get sectionAudioAnimations => '소리와 애니메이션';

  @override
  String get settingSoundEffectsTitle => '효과음';

  @override
  String get settingSoundEffectsDesc => '물 붓⁠는 소⁠리, 병 완⁠성 소⁠리, 승⁠리 팡⁠파⁠르.';

  @override
  String get settingTurnOffAnimationsTitle => '애니메이션 끄기';

  @override
  String get settingTurnOffAnimationsDesc =>
      '즉⁠시 반⁠영 모⁠드. 붓⁠기 물⁠리 효⁠과, 물⁠결, 파⁠동⁠과 모⁠든 효⁠과⁠음⁠을 끕⁠니⁠다.';

  @override
  String get sectionBackupRestore => '백업과 복원';

  @override
  String get actionExportBackupTitle => '백업 내보내기';

  @override
  String get actionExportBackupDesc => '진⁠행 상⁠황 저⁠장';

  @override
  String get actionImportBackupTitle => '백업 가져오기';

  @override
  String get actionImportBackupDesc => '진⁠행 상⁠황 복⁠원';

  @override
  String get sectionSupportAbout => '지원 및 정보';

  @override
  String get actionReportBugsTitle => '버그 신고 / 제안';

  @override
  String get actionReportBugsDesc =>
      'GitHub에⁠서 버⁠그⁠를 신⁠고⁠하⁠거⁠나 새 기⁠능⁠을 제⁠안⁠하⁠세⁠요.';

  @override
  String get actionPrivacyPolicyTitle => '개인정보처리방침';

  @override
  String get actionPrivacyPolicyDesc =>
      '앱⁠이 데⁠이⁠터⁠를 어⁠떻⁠게 다⁠루⁠는⁠지 확⁠인⁠하⁠세⁠요. 수⁠집⁠하⁠는 정⁠보⁠는 없⁠어⁠요.';

  @override
  String get actionLicensesTitle => '라이선스';

  @override
  String get actionLicensesDesc =>
      '이 게⁠임⁠은 GPL-3.0 자⁠유 소⁠프⁠트⁠웨⁠어⁠예⁠요. 저⁠작⁠권, 소⁠스 코⁠드, 라⁠이⁠선⁠스⁠를 확⁠인⁠하⁠세⁠요.';

  @override
  String get actionResetExtraTubesTitle => '추가 빈 병 리셋하기';

  @override
  String get actionResetExtraTubesDesc => '추⁠가 빈 병⁠을 최⁠대⁠치(5⁠개)⁠로 채⁠웁⁠니⁠다.';

  @override
  String get extraTubesResetSuccess => '추⁠가 빈 병⁠을 5⁠개⁠로 채⁠웠⁠어⁠요.';

  @override
  String get actionResetAllProgressTitle => '전체 진행 상황 초기화';

  @override
  String get actionResetAllProgressDesc =>
      '푼 레⁠벨 기⁠록, 별, 저⁠장⁠된 상⁠태⁠를 모⁠두 지⁠웁⁠니⁠다.';

  @override
  String get themeCafe => '카페';

  @override
  String get themeMidnight => '한밤';

  @override
  String get themeCyberpunk => '사이버펑크';

  @override
  String get themeForest => '숲';

  @override
  String get themeSpace => '우주';

  @override
  String get themeRetro => '레트로';

  @override
  String get themeSunset => '노을';

  @override
  String get themeNeon => '네온';

  @override
  String get themeOcean => '바다';

  @override
  String get themeVolcano => '화산';

  @override
  String get themeAurora => '오로라';

  @override
  String get themeLavender => '라벤더';

  @override
  String get themeDesert => '사막';

  @override
  String get themeGlitch => '글리치';

  @override
  String get themeSakura => '벚꽃';

  @override
  String get themeMonochrome => '흑백';

  @override
  String get themeAquamarine => '아쿠아마린';

  @override
  String get themeSolar => '태양';

  @override
  String get customizationTitle => '꾸미기';

  @override
  String get themePalettesTitle => '테마 팔레트';

  @override
  String get customizeLiquidColorsTitle => '물 색깔 바꾸기';

  @override
  String get jsonUpper => 'JSON';

  @override
  String get liquidColorsResetSuccess => '물 색⁠깔⁠을 기⁠본⁠값⁠으⁠로 되⁠돌⁠렸⁠어⁠요.';

  @override
  String get resetAllUpper => '모두 초기화';

  @override
  String get visualsTitle => '화면';

  @override
  String get frostSolvedTubesTitle => '완성된 병 얼리기';

  @override
  String get frostSolvedTubesDesc =>
      '완⁠성⁠된 병⁠에 얼⁠음 유⁠리 효⁠과⁠를 씌⁠워 남⁠은 병⁠에 집⁠중⁠하⁠기 쉽⁠게 합⁠니⁠다.';

  @override
  String get tubeThicknessTitle => '병 굵기';

  @override
  String get tubeThicknessDesc => '화⁠면⁠에 보⁠이⁠는 병⁠의 굵⁠기⁠를 고⁠르⁠세⁠요.';

  @override
  String get tubeThicknessSlim => '얇게';

  @override
  String get tubeThicknessMedium => '보통';

  @override
  String get tubeThicknessWide => '굵게';

  @override
  String get tubeThicknessAdaptive => '자동';

  @override
  String get customBackgroundTitle => '배경 이미지 직접 설정';

  @override
  String get customBackgroundDesc => '기⁠기⁠에 있⁠는 이⁠미⁠지⁠를 게⁠임 배⁠경⁠으⁠로 설⁠정⁠합⁠니⁠다.';

  @override
  String get customBackgroundSetSuccess => '배⁠경 이⁠미⁠지⁠를 설⁠정⁠했⁠어⁠요.';

  @override
  String get changeImage => '이미지 변경';

  @override
  String get setBackgroundImage => '배경 이미지 설정';

  @override
  String get customBackgroundRemovedSuccess => '배⁠경 이⁠미⁠지⁠를 지⁠웠⁠어⁠요.';

  @override
  String get customizeColorTitle => '색 바꾸기';

  @override
  String get hexNumber => 'HEX #';

  @override
  String get iconColorTitle => '아이콘 색';

  @override
  String get whiteUpper => '흰색';

  @override
  String get blackUpper => '검은색';

  @override
  String get hslAdjustmentTitle => 'HSL 조정';

  @override
  String get palettePresetsTitle => '팔레트 프리셋';

  @override
  String get defaultUpper => '기본값';

  @override
  String get applyUpper => '적용';

  @override
  String get themeJsonTitle => '테마 JSON';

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
    return '잘못된 HEX 색: $item';
  }

  @override
  String get sectionLanguage => '언어';

  @override
  String get settingLanguageTitle => '언어';

  @override
  String get settingLanguageDesc => '앱 언⁠어⁠를 고⁠르⁠거⁠나 시⁠스⁠템 언⁠어⁠를 따⁠르⁠세⁠요.';

  @override
  String get localeSystem => '시스템';

  @override
  String get localeSystemDesc => '기⁠기 언⁠어 따⁠르⁠기';

  @override
  String get chooseLanguageTitle => '언어 선택';

  @override
  String get localeEn => 'English';

  @override
  String get localeDe => 'Deutsch';

  @override
  String get localeKo => '한국어';

  @override
  String get themeChristmas => '크리스마스';

  @override
  String get holidayModeTitle => '연말 모드';

  @override
  String get holidayModeDesc => '겨⁠울 축⁠제 배⁠경, 눈 내⁠리⁠는 효⁠과⁠와 연⁠말 분⁠위⁠기 효⁠과.';

  @override
  String get holidayGreeting => '즐거운 연말 보내세요';

  @override
  String get holidayBackgroundsTitle => '연말 배경';

  @override
  String get holidayDialogTitle => '즐거운 연말 보내세요!';

  @override
  String get holidayDialogMessage =>
      '행⁠복⁠한 연⁠말 되⁠세⁠요! 겨⁠울 풍⁠경⁠과 눈⁠이 내⁠리⁠는 새 연⁠말 테⁠마⁠를 사⁠용⁠해 보⁠세⁠요.';

  @override
  String get holidayDialogTryBtn => '연말 모드 사용하기';

  @override
  String get holidayDialogLaterBtn => '다음에';

  @override
  String get homeGiftMe => '선물하기';

  @override
  String licenseNoticeMessage(String sourceUrl, String licenseUrl) {
    return '이 프⁠로⁠그⁠램⁠은 자⁠유 소⁠프⁠트⁠웨⁠어⁠입⁠니⁠다. 자⁠유 소⁠프⁠트⁠웨⁠어 재⁠단⁠이 공⁠표⁠한 GNU 일⁠반 공⁠중 사⁠용 허⁠가⁠서(GPL) 버⁠전 3의 조⁠건⁠에 따⁠라 재⁠배⁠포⁠하⁠거⁠나 수⁠정⁠할 수 있⁠습⁠니⁠다.\n\n이 프⁠로⁠그⁠램⁠은 유⁠용⁠하⁠게 쓰⁠이⁠기⁠를 바⁠라⁠며 배⁠포⁠되⁠지⁠만, 상⁠품⁠성⁠이⁠나 특⁠정 목⁠적 적⁠합⁠성⁠에 대⁠한 묵⁠시⁠적 보⁠증⁠을 포⁠함⁠하⁠여 어⁠떠⁠한 보⁠증⁠도 제⁠공⁠하⁠지 않⁠습⁠니⁠다. 자⁠세⁠한 내⁠용⁠은 GNU 일⁠반 공⁠중 사⁠용 허⁠가⁠서⁠를 참⁠고⁠하⁠세⁠요.\n\n소⁠스 코⁠드: $sourceUrl\n라⁠이⁠선⁠스 전⁠문: $licenseUrl';
  }

  @override
  String get dailyPuzzle => '오늘의 퍼즐';

  @override
  String dailyDateTitle(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '오늘의 퍼즐 · $dateString';
  }

  @override
  String get dailyPlay => '풀기';

  @override
  String get dailyContinue => '이어서 풀기';

  @override
  String get dailyReplay => '다시 풀기';

  @override
  String dailyStreak(int count) {
    return '$count일 연속';
  }

  @override
  String dailyStreakNext(int count) {
    return '오늘 풀면 $count일 연속';
  }

  @override
  String get dailyStreakStart => '오늘부터 연속 기록 시작!';

  @override
  String dailyStreakBest(int count) {
    return '최고 $count일';
  }

  @override
  String get dailyNewRecord => '새 기록!';

  @override
  String get dailyComplete => '오늘의 퍼즐 완료!';

  @override
  String dailyCompleteDesc(int moveCount) {
    return '$moveCount번 만⁠에 풀⁠었⁠어⁠요.';
  }

  @override
  String dailyReplayDesc(int moveCount) {
    return '$moveCount번 만⁠에 다⁠시 풀⁠었⁠어⁠요. 오⁠늘 기⁠록⁠은 처⁠음 푼 기⁠록⁠으⁠로 남⁠아⁠요.';
  }

  @override
  String dailyDoneSummary(int moves) {
    return '$moves번 만에 완료';
  }

  @override
  String dailyNextIn(String time) {
    return '다음 퍼즐까지 $time';
  }

  @override
  String get dailyCopyResult => '결과 복사';

  @override
  String get dailyCopied => '결과를 복사했어요.';

  @override
  String dailyShareText(String date, String stars, int moves, int streak) {
    return 'Water Sort 오늘의 퍼즐 $date $stars $moves번 🔥$streak';
  }
}
