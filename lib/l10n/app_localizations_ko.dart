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
  String get howToPlayStep1Desc => '병을 탭하면 선택됩니다. 선택된 병은 위로 떠오르며 빛납니다.';

  @override
  String get howToPlayStep2Title => '같은 색에 붓기';

  @override
  String get howToPlayStep2Desc => '다른 병을 탭하면 물을 붓습니다. 같은 색 위나 빈 병에만 부을 수 있어요.';

  @override
  String get howToPlayStep3Title => '모든 색 분류하기';

  @override
  String get howToPlayStep3Desc => '병마다 한 가지 색만 담기도록 물을 모두 정리하세요.';

  @override
  String get howToPlayStep4Title => '누구나 쉽게';

  @override
  String get howToPlayStep4Desc => '물 칸마다 있는 기호를 보면 눈이 피로하지 않게 색을 쉽게 맞출 수 있어요.';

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
  String get roomCodeCopied => '방 코드를 클립보드에 복사했어요';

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
  String get invalidRoomCode => '잘못된 방 코드입니다. 확인 후 다시 시도하세요.';

  @override
  String get levelSolvable => '풀 수 있는 레벨이에요';

  @override
  String get levelNotSolvable => '풀 수 없는 레벨이에요';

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
  String get check => '확인';

  @override
  String get hint => '힌트';

  @override
  String get noSolutionPossible => '지금 상태로는 풀 수 없어요. 몇 수 되돌려 보세요!';

  @override
  String get levelComplete => '레벨 완료!';

  @override
  String levelCompleteRandomDesc(String difficulty, int moveCount) {
    return '$difficulty 퍼즐을 $moveCount번 만에 풀었어요.';
  }

  @override
  String levelCompleteDesc(int levelNumber, int moveCount) {
    return '레벨 $levelNumber을(를) $moveCount번 만에 풀었어요.';
  }

  @override
  String get playAgain => '다시 하기';

  @override
  String get nextLevel => '다음 레벨';

  @override
  String get home => '홈';

  @override
  String get buyMeACoffeeWithEmoji => '커피 한 잔 사주기 ☕';

  @override
  String get timesUp => '시간 종료!';

  @override
  String get timesUpDesc => '시간 안에 물 색깔을 다 정리하지 못했어요.';

  @override
  String get tryAgain => '다시 도전';

  @override
  String get restartLevel => '레벨을 다시 시작할까요?';

  @override
  String get restartLevelDesc => '현재 레벨을 다시 시작할까요? 지금까지의 진행 상황은 사라집니다.';

  @override
  String get restart => '다시 시작';

  @override
  String get noMovesLeft => '더 옮길 수 없어요';

  @override
  String get noMovesLeftDesc => '쓸모 있는 이동이 없어요. 마지막 이동을 되돌리거나 레벨을 다시 시작하세요.';

  @override
  String get addTube => '병 추가';

  @override
  String get addEmptyTube => '빈 병 추가';

  @override
  String get addEmptyTubeConfirmTitle => '빈 병을 추가할까요?';

  @override
  String addEmptyTubeConfirmDesc(int count) {
    return '가진 병 $count개 중 1개를 사용합니다. 레벨당 한 개만 추가할 수 있어요.';
  }

  @override
  String get yes => '예';

  @override
  String get no => '아니오';

  @override
  String noTubeCharges(String time) {
    return '남은 병이 없어요. $time 후에 하나 생겨요.';
  }

  @override
  String extraTubeLimitReached(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '레벨당 최대 $count개까지 추가할 수 있어요.',
      one: '레벨당 한 개만 추가할 수 있어요.',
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
  String get backupExportedSuccess => '백업을 내보냈어요.';

  @override
  String get backupExportFailed => '백업을 내보내지 못했어요.';

  @override
  String get backupImportedSuccess => '백업을 가져왔어요.';

  @override
  String get backupImportInvalid => '백업 파일 형식이 올바르지 않아요.';

  @override
  String get backupImportFailed => '백업을 가져오지 못했어요.';

  @override
  String get resetProgressTitle => '진행 상황을 초기화할까요?';

  @override
  String get resetProgressDesc =>
      '이 프로필의 완료한 레벨, 별, 저장된 상태가 모두 지워집니다. 되돌릴 수 없어요.';

  @override
  String get resetUpper => '초기화';

  @override
  String get progressResetSuccess => '진행 상황을 초기화했어요.';

  @override
  String get settingsTitle => '설정';

  @override
  String get sectionGameplayRules => '게임 플레이와 규칙';

  @override
  String get settingTimerTitle => '게임 타이머';

  @override
  String get settingTimerDesc => '레벨에 제한 시간을 걸어 도전해 보세요. 끄면 느긋하게 즐길 수 있어요.';

  @override
  String get settingHintHelperTitle => '힌트 도우미';

  @override
  String get settingHintHelperDesc => '게임 중 힌트 버튼을 보여 주고 다음 최선의 수를 강조합니다.';

  @override
  String get settingCheckButtonTitle => '확인 버튼';

  @override
  String get settingCheckButtonDesc =>
      '힌트 버튼 대신 확인 버튼을 보여 줍니다. 힌트 없이 레벨을 풀 수 있는지만 알려 줘요.';

  @override
  String get settingSuperHardTitle => '초고난도';

  @override
  String get settingSuperHardDesc => '맨 위 색만 보이고 그 아래 숨은 물은 모두 흰색으로 보여요.';

  @override
  String get settingDecrementMovesTitle => '되돌리면 이동 수 줄이기';

  @override
  String get settingDecrementMovesDesc => '이동을 되돌릴 때 이동 수도 함께 줄입니다.';

  @override
  String get sectionAudioAnimations => '소리와 애니메이션';

  @override
  String get settingSoundEffectsTitle => '효과음';

  @override
  String get settingSoundEffectsDesc => '물 붓는 소리, 병 완성 소리, 승리 팡파르.';

  @override
  String get settingTurnOffAnimationsTitle => '애니메이션 끄기';

  @override
  String get settingTurnOffAnimationsDesc =>
      '즉시 반영 모드. 붓기 물리 효과, 물결, 파동과 모든 효과음을 끕니다.';

  @override
  String get sectionBackupRestore => '백업과 복원';

  @override
  String get actionExportBackupTitle => '백업 내보내기';

  @override
  String get actionExportBackupDesc => '진행 상황 저장';

  @override
  String get actionImportBackupTitle => '백업 가져오기';

  @override
  String get actionImportBackupDesc => '진행 상황 복원';

  @override
  String get sectionSupportAbout => '지원 및 정보';

  @override
  String get actionReportBugsTitle => '버그 신고 / 제안';

  @override
  String get actionReportBugsDesc => 'GitHub에서 버그를 신고하거나 새 기능을 제안하세요.';

  @override
  String get actionBuyCoffeeTitle => '커피 한 잔 사주기';

  @override
  String get actionBuyCoffeeDesc => '개인 개발과 앞으로의 업데이트를 응원해 주세요.';

  @override
  String get actionResetAllProgressTitle => '전체 진행 상황 초기화';

  @override
  String get actionResetAllProgressDesc => '푼 레벨 기록, 별, 저장된 상태를 모두 지웁니다.';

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
  String get liquidColorsResetSuccess => '물 색깔을 기본값으로 되돌렸어요.';

  @override
  String get resetAllUpper => '모두 초기화';

  @override
  String get visualsTitle => '화면';

  @override
  String get frostSolvedTubesTitle => '완성된 병 얼리기';

  @override
  String get frostSolvedTubesDesc => '완성된 병에 얼음 유리 효과를 씌워 남은 병에 집중하기 쉽게 합니다.';

  @override
  String get tubeThicknessTitle => '병 굵기';

  @override
  String get tubeThicknessDesc => '화면에 보이는 병의 굵기를 고르세요.';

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
  String get customBackgroundDesc => '기기에 있는 이미지를 게임 배경으로 설정합니다.';

  @override
  String get customBackgroundSetSuccess => '배경 이미지를 설정했어요.';

  @override
  String get changeImage => '이미지 변경';

  @override
  String get setBackgroundImage => '배경 이미지 설정';

  @override
  String get customBackgroundRemovedSuccess => '배경 이미지를 지웠어요.';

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
  String get themeJsonCopiedSuccess => '테마 JSON을 클립보드에 복사했어요.';

  @override
  String get themeJsonDesc => '물 색깔 16개를 HEX 코드 JSON 배열로 복사, 붙여넣기, 편집할 수 있어요.';

  @override
  String get jsonMustBe16Hex => 'JSON은 HEX 색 16개로 된 목록이어야 해요.';

  @override
  String get jsonItemMustBeHex => '모든 색 항목은 HEX 문자열이어야 해요.';

  @override
  String get themeAppliedSuccess => '테마를 적용했어요.';

  @override
  String get invalidJsonSyntax => 'JSON 문법이 올바르지 않아요.';

  @override
  String mustContainExactColors(int count, int found) {
    return '색이 정확히 $count개여야 해요 (현재 $found개).';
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
  String get settingLanguageDesc => '앱 언어를 고르거나 시스템 언어를 따르세요.';

  @override
  String get localeSystem => '시스템';

  @override
  String get localeSystemDesc => '기기 언어 따르기';

  @override
  String get chooseLanguageTitle => '언어 선택';

  @override
  String get localeEn => 'English';

  @override
  String get localeDe => 'Deutsch';

  @override
  String get localeKo => '한국어';

  @override
  String get followTwitter => 'Twitter에서 팔로우하기';

  @override
  String get followMastodon => 'Mastodon에서 팔로우하기';

  @override
  String get themeChristmas => '크리스마스';

  @override
  String get holidayModeTitle => '연말 모드';

  @override
  String get holidayModeDesc => '겨울 축제 배경, 눈 내리는 효과와 연말 분위기 효과.';

  @override
  String get holidayGreeting => '즐거운 연말 보내세요';

  @override
  String get holidayBackgroundsTitle => '연말 배경';

  @override
  String get holidayDialogTitle => '즐거운 연말 보내세요!';

  @override
  String get holidayDialogMessage =>
      '행복한 연말 되세요! 겨울 풍경과 눈이 내리는 새 연말 테마를 사용해 보세요.';

  @override
  String get holidayDialogTryBtn => '연말 모드 사용하기';

  @override
  String get holidayDialogLaterBtn => '다음에';

  @override
  String get homeGiftMe => '선물하기';
}
