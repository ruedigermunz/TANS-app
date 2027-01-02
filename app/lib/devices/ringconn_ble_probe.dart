import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import 'ringconn_diagnostics.dart';

/// RingConn candidates use their own probe, never the WHOOP command link.
class FoundRingConn {
  const FoundRingConn(this.device, this.name, this.rssi);
  final BluetoothDevice device;
  final String name;
  final int rssi;
}

/// A short-lived, explicitly initiated BLE connection. No proprietary
/// characteristic is read, subscribed to or written; nothing is persisted.
class RingConnBleProbe implements RingProbeTransport {
  RingConnBleProbe(this.device);
  final BluetoothDevice device;
  final Map<RingGattCharacteristic, BluetoothCharacteristic> _handles = {};

  @override
  bool get connected => device.isConnected;

  @override
  Future<void> connect() async {
    await device.connect(timeout: const Duration(seconds: 15), mtu: null);
  }

  @override
  Future<List<RingGattCharacteristic>> discover() async {
    _handles.clear();
    for (final service in await device.discoverServices()) {
      for (final c in service.characteristics) {
        final info = RingGattCharacteristic(
          service: service.uuid.str128.toLowerCase(),
          uuid: c.uuid.str128.toLowerCase(),
          readable: c.properties.read,
          writable: c.properties.write || c.properties.writeWithoutResponse,
          notifiable: c.properties.notify,
          indicatable: c.properties.indicate,
        );
        _handles[info] = c;
      }
    }
    return _handles.keys.toList();
  }

  @override
  Future<List<int>> read(RingGattCharacteristic characteristic) =>
      _handles[characteristic]!.read();

  @override
  Future<void> disconnect() async {
    _handles.clear();
    await device.disconnect();
  }
}
