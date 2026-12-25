import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/theme/app_colors.dart';
import 'package:watersort/ui/core/web_app/web_app.dart';
import 'package:watersort/ui/core/widgets/tangible_button.dart';
import 'package:watersort/ui/features/home/views/backup_export.dart';

/// Installs the web version as an app (#169): with the browser's own dialog, or
/// on an iPhone with a guide to the share menu.
void installApp(BuildContext context) {
  switch (WebApp.install.value) {
    case WebInstall.none:
      break;
    case WebInstall.prompt:
      WebApp.showInstallPrompt();
    case WebInstall.shareMenu:
      showModalBottomSheet<void>(
        context: context,
        backgroundColor: AppColors.card,
        isScrollControlled: true,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          side: BorderSide(color: AppColors.border, width: 1.0),
        ),
        builder: (_) => const _ShareMenuGuide(),
      );
  }
}

/// The small button on home. Takes no room where the game cannot be installed.
class InstallAppButton extends StatelessWidget {
  const InstallAppButton({super.key});

  @override
  Widget build(BuildContext context) {
    final label = AppLocalizations.of(context)!.installApp;
    return ValueListenableBuilder(
      valueListenable: WebApp.install,
      builder: (context, install, _) {
        if (install == WebInstall.none) return const SizedBox.shrink();
        return Semantics(
          button: true,
          child: GestureDetector(
            key: const Key('home_install_button'),
            onTap: () => installApp(context),
            behavior: HitTestBehavior.opaque,
            child: Container(
              // With large fonts the name of the player still needs some room.
              constraints: BoxConstraints(
                minHeight: 44,
                maxWidth: math.min(200, MediaQuery.sizeOf(context).width / 2),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.borderStrong, width: 1.5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.install_mobile_rounded, size: 20, color: AppColors.subtext),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.headingWhite,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// How to add the game to the home screen of an iPhone. The app there has a
/// save of its own, so the way to move this one comes with it.
class _ShareMenuGuide extends ConsumerStatefulWidget {
  const _ShareMenuGuide();

  @override
  ConsumerState<_ShareMenuGuide> createState() => _ShareMenuGuideState();
}

class _ShareMenuGuideState extends ConsumerState<_ShareMenuGuide> {
  /// Shown here: a message at the bottom of the page would be behind the sheet.
  String? _exportResult;

  Future<void> _export() async {
    final result = await exportBackup(ref, AppLocalizations.of(context)!);
    if (mounted) setState(() => _exportResult = result);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final body = TextStyle(fontSize: 14, color: AppColors.headingWhite, height: 1.4);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: Text(
                l10n.iosInstallTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppColors.font,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.headingWhite,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.iosInstallReason,
              style: TextStyle(fontSize: 13, color: AppColors.subtext, height: 1.4),
            ),
            const SizedBox(height: 18),
            _step(1, [
              Text(l10n.iosInstallStepBackup, style: body),
              const SizedBox(height: 10),
              TangibleButton(
                key: const Key('install_export_button'),
                text: l10n.actionExportBackupTitle,
                icon: Icons.file_upload_rounded,
                height: 44,
                fontSize: 15,
                onPressed: _export,
              ),
              if (_exportResult != null) ...[
                const SizedBox(height: 8),
                Text(
                  _exportResult!,
                  style: TextStyle(fontSize: 13, color: AppColors.subtext, height: 1.4),
                ),
              ],
            ]),
            _step(2, [
              Text(l10n.iosInstallStepShare, style: body),
              const SizedBox(height: 6),
              Icon(Icons.ios_share_rounded, size: 24, color: AppColors.accent),
            ]),
            _step(3, [Text(l10n.iosInstallStepImport, style: body)]),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  l10n.closeShort,
                  style: TextStyle(
                    fontFamily: AppColors.font,
                    fontSize: 15,
                    color: AppColors.subtext,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _step(int number, List<Widget> children) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 13,
            backgroundColor: AppColors.accent.withValues(alpha: 0.16),
            child: Text(
              '$number',
              textScaler: TextScaler.noScaling,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.accent),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
          ),
        ],
      ),
    );
  }
}
