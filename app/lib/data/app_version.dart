import 'package:package_info_plus/package_info_plus.dart';

/// Short git SHA baked in by CI (`--dart-define=GIT_SHA=…`). Empty in a local run.
const kGitSha = String.fromEnvironment('GIT_SHA');

/// Version, build number and SHA for You and About.
class SandVersion {
  const SandVersion({required this.version, required this.build, this.sha = kGitSha});

  final String version;
  final String build;
  final String sha;

  /// "SAND 0.2.1 (build 14) · 2df5f12 · open source"
  String get row {
    final shaBit = sha.isEmpty ? '' : ' · $sha';
    return 'SAND $version (build $build)$shaBit · open source';
  }

  /// "SAND 0.2.1 (build 14)"
  String get about => 'SAND $version (build $build)';

  static Future<SandVersion> load() async {
    final info = await PackageInfo.fromPlatform();
    return SandVersion(version: info.version, build: info.buildNumber);
  }
}
