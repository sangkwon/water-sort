import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:watersort/l10n/app_localizations.dart';
import 'package:watersort/ui/core/web_app/web_app.dart';
import 'package:watersort/ui/providers.dart';

/// Saves a backup file. Returns what to tell the player, or null when they
/// closed the dialog that asks where to save it.
Future<String?> exportBackup(WidgetRef ref, AppLocalizations l10n) async {
  try {
    final jsonString = await ref.read(homeViewModelProvider.notifier).exportBackupJson();
    final uri = await FilePicker.saveFile(
      fileName:
          'watersort_backup_${DateTime.now().toIso8601String().replaceAll(':', '-').split('.').first}.json',
      bytes: Uint8List.fromList(utf8.encode(jsonString)),
      mimeType: 'application/json',
    );
    // A browser only starts a download, and never says how it ended.
    if (WebApp.isWeb) return l10n.backupDownloadStarted;
    return uri == null ? null : l10n.backupExportedSuccess;
  } catch (_) {
    return l10n.backupExportFailed;
  }
}
