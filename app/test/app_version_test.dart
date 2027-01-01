import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:training_os/data/app_version.dart';

void main() {
  test('the You row names version, build and short SHA', () async {
    PackageInfo.setMockInitialValues(
      appName: 'TANS',
      packageName: 'dev.trainingos.trainingOs',
      version: '0.2.1',
      buildNumber: '14',
      buildSignature: '',
    );
    final v = await SandVersion.load();
    expect(v.version, '0.2.1');
    expect(v.build, '14');
    expect(v.about, 'TANS 0.2.1 (build 14)');
    // GIT_SHA is empty unless CI passed --dart-define.
    expect(v.row, kGitSha.isEmpty ? 'TANS 0.2.1 (build 14) · open source' : 'TANS 0.2.1 (build 14) · $kGitSha · open source');
  });
}
