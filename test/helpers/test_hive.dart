import 'package:hive_ce/hive.dart';
import 'package:watersort/data/repositories/progress_repository.dart';
import 'package:watersort/data/services/hive_service.dart';

/// A [HiveService] whose boxes live only in memory: every test starts from an
/// empty save, and no real file I/O happens (which a widget test's fake clock
/// would never let finish).
class TestHive {
  TestHive._(this.service);

  final HiveService service;

  ProgressRepository repository() => ProgressRepository(hiveService: service);

  static Future<TestHive> open() async {
    final service = HiveService();
    await service.init(inMemory: true);
    return TestHive._(service);
  }

  Future<void> dispose() async {
    // Let fire-and-forget writes from the app code land before closing.
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await Hive.close();
  }
}
