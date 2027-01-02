import 'dart:convert';

import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import 'ringconn.dart';

typedef RingReading = ({String firmware, RingStatus status});

Future<Map<String, BluetoothDevice>> findRings() async {
  final nearby = <String, BluetoothDevice>{};
  await FlutterBluePlus.adapterState
      .firstWhere((state) => state == BluetoothAdapterState.on)
      .timeout(const Duration(seconds: 20));
  // The scanner is shared with WHOOP. Join an ongoing scan, never stop it.
  Object? scanError;
  final sub = FlutterBluePlus.onScanResults.listen((results) {
    for (final result in results) {
      final advertised = result.advertisementData.advName;
      final name = advertised.isEmpty ? result.device.platformName : advertised;
      if (isRingConn3(name)) nearby[name] = result.device;
    }
  }, onError: (Object error) => scanError = error);
  try {
    if (!FlutterBluePlus.isScanningNow) {
      await FlutterBluePlus.startScan(timeout: const Duration(seconds: 10));
    }
    await FlutterBluePlus.isScanning.firstWhere((active) => !active)
        .timeout(const Duration(seconds: 15));
    if (scanError case final error?) throw error;
    return nearby;
  } finally {
    await sub.cancel();
  }
}

Future<RingReading> readRing(BluetoothDevice ring) async {
  if (ring.isConnected) throw StateError('Ring already in use');
  await ring.connect(timeout: const Duration(seconds: 15), mtu: null);
  try {
    final services = await ring.discoverServices();
    BluetoothCharacteristic find(String service, String id) => services
        .singleWhere((s) => s.uuid == Guid(service))
        .characteristics.singleWhere((c) => c.uuid == Guid(id));
    final tx = find(ringService, ringWrite);
    final rx = find(ringService, ringNotify);
    if (!tx.properties.write || !rx.properties.notify) {
      throw const FormatException('Unsupported RingConn GATT profile');
    }
    final systemId = await find('180a','2a23').read();
    final firmware = ascii.decode(await find('180a','2a26').read())
        .replaceAll('\x00', '').trim();
    await rx.setNotifyValue(true);
    final status = await readRingStatus(
      systemId: systemId, notifications: rx.onValueReceived,
      send: (command) => tx.write(command),
    );
    return (firmware: firmware, status: status);
  } finally {
    await ring.disconnect();
  }
}
