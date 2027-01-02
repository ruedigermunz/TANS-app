/// One second of strap data, decoded from a strap's historical record.
///
/// Raw optical and light channels are relative ADC counts with no
/// calibration: use them only as changes against the same strap's own values.
class StrapSample {
  const StrapSample({
    required this.deviceId,
    required this.tsEpoch,
    this.hr,
    this.rrMs = const [],
    this.accelX,
    this.accelY,
    this.accelZ,
    this.ppgGreen,
    this.opticalRaw,
    this.ambientRaw,
    this.skinTempC,
    this.spo2Red,
    this.spo2Ir,
    this.spo2RedAc,
    this.spo2IrAc,
    this.spo2Raw,
    this.stepCount,
    this.secondaryStepCount,
    this.strideCentiseconds,
    this.activityClass,
    this.sleepState,
    required this.layoutVersion,
  });

  /// Bluetooth identifier of the strap.
  final String deviceId;

  /// Unix seconds, from the strap's clock.
  final int tsEpoch;

  /// Beats per minute. Null when the strap reports 0 (not worn / no signal).
  final int? hr;

  /// Beat-to-beat intervals completed in this second, in milliseconds.
  final List<int> rrMs;

  /// Gravity vector in g (not calibrated to exactly 1 g).
  final double? accelX;
  final double? accelY;
  final double? accelZ;

  final int? ppgGreen;

  /// The red/IR optical channel (one signal on this strap, relative only).
  final int? opticalRaw;
  final int? ambientRaw;

  /// Skin temperature in °C, from straps that measure it (WHOOP 5.0). The
  /// WHOOP 4.0 has no decoded temperature channel.
  final double? skinTempC;

  /// Red-channel ADC, relative counts. WHOOP 4.0: the 1 Hz byte at inner[64].
  /// WHOOP 5.0: mean of that second's layout-20 red block, when present.
  final int? spo2Red;

  /// Infrared-channel ADC, relative counts. WHOOP 4.0: inner[66]. WHOOP 5.0:
  /// mean of the layout-20 IR block, unless the IR fallback flag is set.
  final int? spo2Ir;

  /// Population stddev of the WHOOP 5.0 red / IR samples in this second.
  /// Null on WHOOP 4.0, which only stores one count per second.
  final int? spo2RedAc;
  final int? spo2IrAc;

  /// WHOOP 5.0 SpO2 estimate/status byte. Encoding is not pinned; not a %.
  final int? spo2Raw;

  /// WHOOP 5.0 cumulative on-chip counter (layout 18 inner[49:51]). Wraps at
  /// 65536. Null on WHOOP 4.0. Whether it counts real steps is unverified.
  final int? stepCount;
  final int? secondaryStepCount;
  final int? strideCentiseconds;
  final int? activityClass;

  /// WHOOP 5.0 coarse sleep/wake from inner[73] bits 4–5: 0 wake, 1 still,
  /// 2 sleep, 3 up. Envelope only, not a stage. Null on WHOOP 4.0.
  final int? sleepState;

  /// Historical record layout version reported by the strap.
  final int layoutVersion;
}

/// The undecoded bytes of a strap packet, kept so a later decoder can
/// re-derive data instead of losing it.
class RawStrapRecord {
  const RawStrapRecord({
    required this.deviceId,
    required this.key,
    required this.packetType,
    required this.receivedAt,
    required this.bytes,
    required this.decoded,
    this.tsEpoch,
  });

  final String deviceId;

  /// Stable identity of the packet (e.g. CRC32 + length), so a batch the
  /// strap re-sends is stored once.
  final String key;
  final int packetType;
  final DateTime receivedAt;
  final List<int> bytes;
  final bool decoded;
  final int? tsEpoch;
}
