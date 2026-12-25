import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watersort/ui/features/home/views/settings_view.dart';

import 'helpers/app_harness.dart';
import 'helpers/test_hive.dart';

/// The version at the bottom of the settings screen (#161).
void main() {
  group('tool/version.sh', () {
    late Directory repository;

    String run(String command, List<String> arguments) {
      final result = Process.runSync(command, arguments, workingDirectory: repository.path);
      expect(result.exitCode, 0, reason: '${result.stderr}');
      return (result.stdout as String).trim();
    }

    String versionOf(String message) {
      run('git', [
        ...['-c', 'user.name=test', '-c', 'user.email=test@example.com', '-c', 'commit.gpgsign=false'],
        ...['commit', '--quiet', '--allow-empty', '-m', message],
      ]);
      return run('bash', ['tool/version.sh']);
    }

    setUp(() {
      repository = Directory.systemTemp.createTempSync('version_test');
      Directory('${repository.path}/tool').createSync();
      File('tool/version.sh').copySync('${repository.path}/tool/version.sh');
      run('git', ['init', '--quiet']);
    });
    tearDown(() => repository.deleteSync(recursive: true));

    test('is the pull request, not the issue in its title', () {
      expect(versionOf('Merge pull request #166 from sangkwon/some-branch\n\nA title (#165)'), '166');
    });

    test('is the short hash of a commit without a pull request', () {
      final version = versionOf('A title (#165)');
      expect(version, hasLength(7));
      expect(run('git', ['rev-parse', 'HEAD']), startsWith(version));
    });
  });

  testWidgets('the settings screen ends with the version', (tester) async {
    final hive = await TestHive.open();
    addTearDown(hive.dispose);
    await tester.pumpWidget(buildTestApp(hive: hive.service, child: const SettingsView()));
    // Tests are built without a version, as on a developer's computer.
    final version = find.text('Version dev');
    await tester.scrollUntilVisible(version, 300, scrollable: find.byType(Scrollable).first);
    expect(version, findsOneWidget);
    expect(
      tester.getTopLeft(version).dy,
      greaterThan(tester.getBottomLeft(find.text('Reset All Progress')).dy),
    );
  });
}
