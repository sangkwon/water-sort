import 'package:material_ui/material_ui.dart';
import 'package:watersort/l10n/app_localizations.dart';

/// GPL-3.0 "Appropriate Legal Notices" (section 5(d)) for this app.
///
/// The app is a fork of sidhant947/water-sort, so both copyright holders
/// are listed. Keep these lines in English: they are legal names.
/// The full GPL text (root LICENSE) is added to the license list by Flutter
/// itself, under the pubspec name "watersort".
const appSourceUrl = 'https://github.com/sangkwon/water-sort';
const gplLicenseUrl = 'https://www.gnu.org/licenses/gpl-3.0.html';
const appCopyrightLines = [
  'Copyright (C) 2026 sidhant947 (original author)',
  'Copyright (C) 2026 Commit101 Labs',
];

String appLegalese(AppLocalizations l10n) =>
    '${appCopyrightLines.join('\n')}\n\n'
    '${l10n.licenseNoticeMessage(appSourceUrl, gplLicenseUrl)}';

void showAppLicenses(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  showLicensePage(
    context: context,
    applicationName: l10n.appTitle,
    applicationLegalese: appLegalese(l10n),
  );
}
