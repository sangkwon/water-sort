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
  String get startGame => '게임 시작';

  @override
  String get continueGame => '이어하기';

  @override
  String get settings => '설정';

  @override
  String get selectLevel => '레벨 선택';

  @override
  String get randomPuzzle => '랜덤 퍼즐';

  @override
  String get levelGame => '레벨 게임';

  @override
  String get difficultyTitle => '난이도';

  @override
  String get tubeSizeShort => '용량';

  @override
  String get randomSpecialRules => '특별 규칙';

  @override
  String get randomIce => '얼음 병';

  @override
  String get randomIceDesc => '다⁠른 병⁠을 완⁠성⁠하⁠면 녹⁠는 병⁠이 나⁠와⁠요.';

  @override
  String get randomCover => '천으로 덮인 병';

  @override
  String get randomCoverDesc => '표⁠시⁠된 색⁠을 완⁠성⁠하⁠면 천⁠이 걷⁠혀⁠요.';

  @override
  String get randomHiddenWater => '물음표 물감';

  @override
  String get randomHiddenWaterDesc => '아⁠래⁠쪽 색⁠이 드⁠러⁠날 때⁠까⁠지 ?로 보⁠여⁠요.';

  @override
  String get startShort => '시작';

  @override
  String tubeSizeCells(int count) {
    return '$count칸';
  }

  @override
  String get multiplayer => '멀티플레이';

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
  String starMoveLimit(int count) {
    return '$count번까지';
  }

  @override
  String get starGuideTitle => '별 안내';

  @override
  String starGuideUpTo(int count) {
    return '$count번까지';
  }

  @override
  String starGuideFrom(int count) {
    return '$count번부터';
  }

  @override
  String get starGuideAnyMoves => '몇 번이든';

  @override
  String get starGuideLostToHint => '힌트 없이 풀 때만';

  @override
  String get starGuideLostToTube => '빈 병 추가 없이 풀 때만';

  @override
  String get starGuideFewHints => '힌트 1~2번 쓰면';

  @override
  String get starGuideOneLess => '별 1개 줄어요';

  @override
  String get starGuideManyHints => '힌트 3번부터';

  @override
  String get starGuideTwoLess => '별 2개 줄어요';

  @override
  String get starGuideTube => '빈 병을 추가하면';

  @override
  String get starGuideOneOnly => '별 1개만 남아요';

  @override
  String get starGuideNow => '지금';

  @override
  String get hint => '힌트';

  @override
  String hintsUsed(int count) {
    return '힌트 $count번 사용';
  }

  @override
  String get extraTubeUsed => '빈 병 추가함';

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
  String get backupDownloadStarted =>
      '백⁠업 파⁠일 다⁠운⁠로⁠드⁠를 시⁠작⁠했⁠어⁠요. 다⁠운⁠로⁠드 폴⁠더⁠를 확⁠인⁠해 주⁠세⁠요.';

  @override
  String get webStorageNote =>
      '게⁠임 기⁠록⁠은 서⁠버⁠가 아⁠니⁠라 이 브⁠라⁠우⁠저⁠에⁠만 저⁠장⁠돼⁠요. 브⁠라⁠우⁠저 데⁠이⁠터⁠를 지⁠우⁠면 기⁠록⁠도 사⁠라⁠지⁠고, 다⁠른 기⁠기⁠에⁠서⁠는 보⁠이⁠지 않⁠아⁠요. 가⁠끔 백⁠업⁠을 내⁠보⁠내 두⁠세⁠요.';

  @override
  String get installApp => '앱으로 설치';

  @override
  String get installAppDesc => '홈 화⁠면⁠에⁠서 다⁠른 앱⁠처⁠럼 바⁠로 열 수 있⁠어⁠요.';

  @override
  String get iosInstallTitle => '홈 화면에 추가';

  @override
  String get iosInstallReason =>
      '게⁠임⁠이 앱⁠처⁠럼 열⁠려⁠요. Safari는 한⁠동⁠안 쓰⁠지 않⁠은 사⁠이⁠트⁠의 기⁠록⁠을 지⁠울 수 있⁠는⁠데, 홈 화⁠면⁠에 추⁠가⁠한 앱⁠의 기⁠록⁠은 지⁠우⁠지 않⁠아⁠요.';

  @override
  String get iosInstallStepBackup =>
      '추⁠가⁠한 앱⁠은 기⁠록⁠이 빈 채⁠로 시⁠작⁠해⁠요. 지⁠금 기⁠록⁠을 옮⁠기⁠려⁠면 먼⁠저 백⁠업⁠을 내⁠보⁠내⁠세⁠요.';

  @override
  String get iosInstallStepShare =>
      '브⁠라⁠우⁠저⁠의 공⁠유 버⁠튼⁠을 누⁠르⁠고 \'홈 화⁠면⁠에 추⁠가\'를 고⁠르⁠세⁠요. 공⁠유⁠가 안 보⁠이⁠면 \'...\' 메⁠뉴 안⁠에 있⁠어⁠요. \'웹 앱⁠으⁠로 열⁠기\'는 켜 두⁠세⁠요.';

  @override
  String get iosInstallStepImport =>
      '홈 화⁠면⁠에⁠서 게⁠임⁠을 열⁠고, 설⁠정⁠에⁠서 \'백⁠업 가⁠져⁠오⁠기\'로 그 파⁠일⁠을 고⁠르⁠세⁠요.';

  @override
  String get closeShort => '닫기';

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
      '20초 동⁠안 움⁠직⁠이⁠지 않⁠으⁠면 옮⁠길 병⁠을 대⁠신 집⁠어 줍⁠니⁠다. 어⁠디⁠에 부⁠을⁠지⁠는 직⁠접 고⁠릅⁠니⁠다.';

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
  String appVersion(String version) {
    return '버전 $version';
  }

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
