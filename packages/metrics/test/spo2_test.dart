import 'package:metrics/metrics.dart';
import 'package:test/test.dart';

List<Spo2Second> night({required int n, double redAc = 20, double irAc = 10, int dipAt = -1}) => [
      for (var t = 0; t < n; t++)
        Spo2Second(
          ts: t,
          redDc: 1000,
          irDc: 2000,
          redAc: dipAt >= 0 && t >= dipAt && t < dipAt + 20 ? (redAc * 1.2).round() : redAc.round(),
          irAc: irAc.round(),
        ),
    ];

void main() {
  test('a steady night has a relative index and no dips', () {
    final r = nightlySpo2(night(n: 4000), 0, 4000)!;
    expect(r.meanRelR, closeTo((20 / 1000) / (10 / 2000), 1e-9));
    expect(r.dipCount, 0);
    expect(r.odiPerHour, 0);
    expect(r.analyzedHours, greaterThan(1));
  });

  test('a sustained rise in relative R counts as a desaturation dip', () {
    final r = nightlySpo2(night(n: 4000, dipAt: 2000), 0, 4000)!;
    expect(r.dipCount, greaterThanOrEqualTo(1));
    expect(r.highRelR, greaterThan(r.meanRelR));
  });

  test('under an hour of trusted time publishes nothing', () {
    expect(nightlySpo2(night(n: 600), 0, 600), isNull);
  });

  test('WHOOP 4.0-style seconds without AC do not invent a percentage', () {
    final rows = [
      for (var t = 0; t < 4000; t++) Spo2Second(ts: t, redDc: 4000 + t % 3, irDc: 4100 + t % 3),
    ];
    // 1 Hz surrogate can still form a relative index; the night analyser
    // refuses this path for WHOOP 4.0. The metric itself stays relative.
    final r = nightlySpo2(rows, 0, 4000);
    expect(r, isNotNull);
    expect(r!.meanRelR, greaterThan(0));
  });

  test('deviation needs seven earlier nights', () {
    final nights = [
      for (var i = 0; i < 8; i++)
        Spo2Night(meanRelR: 1.0, highRelR: 1.1, odiPerHour: 0, dipCount: 0, analyzedHours: 6, trustedCoverage: 1),
    ];
    final s = spo2Series(nights);
    expect(s[6]!.deviation, isNull);
    expect(s[7]!.deviation, closeTo(0, 1e-9));
  });
}
