import 'app_version_stub.dart' if (dart.library.js_interop) 'app_version_web.dart' as platform;

/// The version the settings screen shows (#161): the number of the pull request
/// the build was made from, or a short commit hash. See tool/version.sh.
///
/// A build on a developer's own computer has none and says "dev".
String appVersion() {
  final version = platform.buildVersion();
  return version.isEmpty ? 'dev' : version;
}
