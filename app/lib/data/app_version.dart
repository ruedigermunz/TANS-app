import 'package:package_info_plus/package_info_plus.dart';

import '../sand_l10n.dart';

/// Short git SHA baked in by CI (`--dart-define=GIT_SHA=…`). Empty in a local run.
const kGitSha = String.fromEnvironment('GIT_SHA');

/// Version, build number and SHA for You and About.
class SandVersion {
  const SandVersion({required this.version, required this.build, this.sha = kGitSha});

  final String version;
  final String build;
  final String sha;

  /// "TANS 0.2.1 (build 14) · 2df5f12 · open source"
  String get row {
    final shaBit = sha.isEmpty ? '' : ' · $sha';
    return sandL10n.sandVersionRow(version, build, shaBit);
  }

  /// "TANS 0.2.1 (build 14)"
  String get about => sandL10n.sandVersionAbout(version, build);

  static Future<SandVersion> load() async {
    final info = await PackageInfo.fromPlatform();
    return SandVersion(version: info.version, build: info.buildNumber);
  }
}
