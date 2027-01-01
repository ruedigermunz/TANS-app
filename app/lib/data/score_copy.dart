import 'package:metrics/metrics.dart' show kWhoopZoneFloors, kZoneFloors, kZoneNames;

import '../sand_l10n.dart';
import 'whoop_like_mode.dart';

export '../sand_l10n.dart' show formatDecimal;

/// One place for score names and formats.
///
/// Mode off: TANS names (Reserve, Load, Overnight refill) and today's formats.
/// Mode on: WHOOP's official names and formats in the active language
/// (Recovery / Erholung as %, Strain / Belastung 0–21 with one decimal and no
/// unit, Sleep performance / Schlafleistung as %, Sleep need / Schlafbedarf as
/// h:mm, Zone 1–5 as % of heart-rate reserve).
bool get whoopLikeOn => whoopLike.value.enabled;

String recoveryLabel() => whoopLikeOn ? sandL10n.recovery : sandL10n.reserve;

String recoveryNowLabel() => whoopLikeOn ? sandL10n.recovery : sandL10n.reserveNow;

String strainLabel() => whoopLikeOn ? sandL10n.strain : sandL10n.load;

String overnightRecoveryLabel() => whoopLikeOn ? sandL10n.recovery : sandL10n.overnightRefill;

String sleepPerformanceLabel() => sandL10n.sleepPerformance;

String sleepNeedLabel() => sandL10n.sleepNeed;

/// Respiratory rate. WHOOP-like mode uses WHOOP's official name
/// (Respiratory Rate / Atemfrequenz).
String respiratoryRateLabel() => whoopLikeOn ? sandL10n.whoopRespiratoryRate : sandL10n.respiratoryRate;

/// Skin temperature. WHOOP's official names match TANS (Skin temperature /
/// Hauttemperatur).
String skinTemperatureLabel() => sandL10n.skinTemperature;

String respiratoryRateUnit() => sandL10n.breathsPerMin;

/// Last night's respiratory rate, one decimal, locale separator.
String formatRespiratoryRate(double value) => formatDecimal(value);

/// Skin-temperature deviation from the personal baseline, ± with one decimal
/// (WHOOP's overnight format).
String formatSkinTempDeviation(double value) {
  final sign = value >= 0 ? '+' : '−';
  return '$sign${formatDecimal(value.abs())}';
}

String formatRecovery(double value) => whoopLikeOn ? '${value.round()} %' : '${value.round()}';

String formatStrain(double value) => formatDecimal(value);

String strainUnit() => whoopLikeOn ? '' : 'pts';

String formatSleepPerformance(double fractionOrPercent, {bool alreadyPercent = false}) {
  final pct = alreadyPercent ? fractionOrPercent : fractionOrPercent * 100;
  return '${pct.round()} %';
}

/// Sleep need. WHOOP-like mode uses h:mm; otherwise the existing long form.
String formatSleepNeed(double seconds, {required String Function(double minutes) longForm}) {
  if (!whoopLikeOn) return longForm(seconds / 60);
  final total = (seconds / 60).round();
  final h = total ~/ 60;
  final m = total % 60;
  return '$h:${m.toString().padLeft(2, '0')}';
}

List<String> zoneNames() => whoopLikeOn
    ? const ['Zone 1', 'Zone 2', 'Zone 3', 'Zone 4', 'Zone 5']
    : kZoneNames;

List<double> zoneFloors() => whoopLikeOn ? kWhoopZoneFloors : kZoneFloors;

String zoneRangeLabel(int i, {required double rest, required double max, bool unit = true}) {
  final floors = zoneFloors();
  if (whoopLikeOn) {
    final lo = (floors[i] * 100).round();
    final hi = i == floors.length - 1 ? 100 : (floors[i + 1] * 100).round();
    return '$lo–$hi %';
  }
  final lo = rest + floors[i] * (max - rest);
  final hi = i == 4 ? max : rest + floors[i + 1] * (max - rest);
  final span = '${lo.round()}–${hi.round()}';
  return unit ? '$span bpm' : span;
}

/// Strain card numbers for Today / widgets. [load] and [room] are TANS Load.
({double value, String unit, double barValue, double? barTarget, double? barMax, String? note}) strainCard({
  required DateTime wake,
  required double load,
  required double? room,
  required bool past,
  required String soFar,
  required String pastUsual,
}) {
  final strain = whoopLikeScoresFor(wake)?.strain;
  if (strain != null) {
    return (
      value: strain,
      unit: '',
      barValue: strain,
      barTarget: 21,
      barMax: 21,
      note: '0–21',
    );
  }
  final target = room == null ? null : load + (room < 0 ? 0 : room);
  final note = room == null
      ? (past ? 'that day' : soFar)
      : room >= 0.5
          ? 'room for ${room.toStringAsFixed(1)}'
          : pastUsual;
  return (value: load, unit: 'pts', barValue: load, barTarget: target, barMax: null, note: note);
}
