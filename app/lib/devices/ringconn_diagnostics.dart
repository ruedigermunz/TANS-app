import 'dart:convert';

/// Discovery only: a Bluetooth name does not prove the vendor or generation.
bool isRingConnCandidate(String name) =>
    name.trim().toLowerCase().replaceAll(RegExp(r'[\s_-]'), '').startsWith('ringconn');

String _sigUuid(String short) => '0000$short-0000-1000-8000-00805f9b34fb';

class RingGattCharacteristic {
  const RingGattCharacteristic({
    required this.service,
    required this.uuid,
    this.readable = false,
    this.writable = false,
    this.notifiable = false,
    this.indicatable = false,
  });

  final String service;
  final String uuid;
  final bool readable;
  final bool writable;
  final bool notifiable;
  final bool indicatable;

  String get flags => [
        if (readable) 'read',
        if (writable) 'write',
        if (notifiable) 'notify',
        if (indicatable) 'indicate',
      ].join(', ');
}

/// Deliberately has no write, notification, pairing, clock or firmware API.
abstract interface class RingProbeTransport {
  bool get connected;
  Future<void> connect();
  Future<List<RingGattCharacteristic>> discover();
  Future<List<int>> read(RingGattCharacteristic characteristic);
  Future<void> disconnect();
}

class RingProbeResult {
  const RingProbeResult({
    required this.characteristics,
    this.batteryPct,
    this.model,
    this.firmware,
  });

  final List<RingGattCharacteristic> characteristics;
  final int? batteryPct;
  final String? model;
  final String? firmware;

  /// No device identifier, serial number, health samples or proprietary values.
  String get capabilityReport => [
        if (model != null) 'Model: $model',
        if (firmware != null) 'Firmware: $firmware',
        for (final c in characteristics) '${c.service} / ${c.uuid} [${c.flags}]',
      ].join('\n');
}

int? _battery(List<int>? bytes) =>
    bytes != null && bytes.length == 1 && bytes.single >= 0 && bytes.single <= 100
        ? bytes.single
        : null;

String? _label(List<int>? bytes) {
  if (bytes == null || bytes.length > 128) return null;
  try {
    final value = utf8.decode(bytes).replaceFirst(RegExp(r'\x00+$'), '').trim();
    if (value.isEmpty || RegExp(r'[\x00-\x1f\x7f]').hasMatch(value)) return null;
    return value;
  } on FormatException {
    return null;
  }
}

/// Inspect the advertised GATT table and optionally read only Bluetooth SIG
/// model, firmware and battery characteristics. A missing/denied standard
/// read stays null; a failed discovery is not reported as successful.
/// The caller must explicitly choose a nearby candidate. Never disrupt a
/// connection that another feature already owns.
Future<RingProbeResult> inspectRing(RingProbeTransport transport) async {
  if (transport.connected) throw StateError('Device is already connected');
  try {
    await transport.connect();
    final characteristics = await transport.discover();
    Future<List<int>?> standard(String service, String uuid) async {
      for (final c in characteristics) {
        if (c.service.toLowerCase() != _sigUuid(service) ||
            c.uuid.toLowerCase() != _sigUuid(uuid) ||
            !c.readable) {
          continue;
        }
        try {
          return await transport.read(c);
        } catch (_) {
          // Standard read not supported or access denied; other data can
          // still help identify the protocol without assuming defaults.
          return null;
        }
      }
      return null;
    }

    final battery = _battery(await standard('180f', '2a19'));
    final model = _label(await standard('180a', '2a24'));
    final firmware = _label(await standard('180a', '2a26'));
    return RingProbeResult(
      characteristics: List.unmodifiable(characteristics),
      batteryPct: battery,
      model: model,
      firmware: firmware,
    );
  } finally {
    await transport.disconnect();
  }
}
