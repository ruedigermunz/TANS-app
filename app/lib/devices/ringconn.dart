import 'dart:async';

import 'ringconn_auth.dart';

const ringService = '8327ad99-2d87-4a22-a8ce-6dd7971c0437';
const ringWrite = '8327ad98-2d87-4a22-a8ce-6dd7971c0437';
const ringNotify = '8327ad97-2d87-4a22-a8ce-6dd7971c0437';

bool isRingConn3(String name) =>
    RegExp(r'^RingConn[ -]*Gen[ -]*3\b', caseSensitive: false).hasMatch(name.trim());

bool _intact(List<int> bytes) =>
    bytes.length >= 3 && bytes.reduce((a, b) => a ^ b) == 0;

class RingStatus {
  const RingStatus(this.battery, this.charging, this.steps, this.skin);

  final int battery;
  final bool charging;
  final int? steps;
  final double? skin;

  // A single descriptor snapshot, never a daily total or basal temperature.
  static RingStatus? parse(List<int> frame) {
    if (frame.length != 19 || frame[0] != 0x10 || !_intact(frame) || frame[1] > 100) {
      return null;
    }
    int word(int index) => frame[index] * 256 + frame[index + 1];
    final steps = word(4);
    final temperatures = [
      for (final i in [6, 8])
        if (frame[i] == 1 && word(i) <= 450) word(i) / 10,
    ];
    final worn = frame[2] == 2 || frame[2] == 3 || frame[2] == 6;
    return RingStatus(
      frame[1],
      frame[2] == 4,
      steps <= 4500 ? steps : null,
      worn && temperatures.isNotEmpty
          ? temperatures.reduce((a, b) => a + b) / temperatures.length
          : null,
    );
  }
}

enum RingStage {
  busy('Ring bereits verbunden', 'Ring already connected'),
  connect('Verbindung', 'Connection'),
  services('BLE-Dienste', 'BLE services'),
  identity('System-ID', 'System ID'),
  firmware('Firmware', 'Firmware'),
  notify('Benachrichtigungen', 'Notifications'),
  hello('Erste Antwort', 'Initial reply'),
  auth('Authentifizierung', 'Authentication'),
  status('Statusdaten', 'Status data'),
  disconnect('Verbindung trennen', 'Disconnecting');

  const RingStage(this.de, this.en);
  final String de;
  final String en;
}

/// One request at a time. Subscribe before writing so even an immediate
/// notification is received. Only status commands, never open history.
Future<RingStatus> readRingStatus({
  required List<int> systemId,
  required Stream<List<int>> notifications,
  required Future<void> Function(List<int>) send,
  void Function(RingStage)? onStage,
  Duration timeout = const Duration(seconds: 8),
}) async {
  onStage?.call(RingStage.identity);
  final mac = switch (systemId) {
    [_, _, _, _, _, _] => systemId,
    [var a, var b, var c, 255, 254, var d, var e, var f] => [a,b,c,d,e,f],
    [var f, var e, var d, 254, 255, var c, var b, var a] => [a,b,c,d,e,f],
    _ => throw const FormatException('Unknown System ID'),
  };

  Future<List<int>> exchange(List<int> command, bool Function(List<int>) matches) async {
    final reply = Completer<List<int>>();
    final sub = notifications.listen((bytes) {
      if (!reply.isCompleted && _intact(bytes) && matches(bytes)) {
        reply.complete(bytes);
      }
    }, onError: (Object error) {
      if (!reply.isCompleted) reply.completeError(error);
    });
    try {
      await Future.wait<void>([
        reply.future.timeout(timeout),
        send(command).timeout(timeout),
      ], eagerError: true);
      return await reply.future;
    } finally {
      await sub.cancel();
    }
  }

  onStage?.call(RingStage.hello);
  final hello = await exchange(const [1,0,0],
      (f) => f.length == 4 && f[0] == 0x81 && f[1] == 0);
  onStage?.call(RingStage.auth);
  await exchange([1,1,...ringConnAuthResponse(mac, hello[2]),0],
      (f) => f.length > 3 && f[0] == 0x81 && f[1] == 1);
  onStage?.call(RingStage.status);
  final status = await exchange(const [0xd0,0,0], (f) => RingStatus.parse(f) != null);
  return RingStatus.parse(status)!;
}
