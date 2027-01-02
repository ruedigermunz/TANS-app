import 'dart:async';

import 'package:flutter/material.dart';

import '../design/sand_ui.dart';
import '../design/signal.dart';
import '../devices/ringconn.dart';
import '../devices/ringconn_ble_probe.dart';
import '../devices/ringconn_diagnostics.dart';
import '../devices/ringconn_link.dart';
import '../sand_l10n.dart';

class RingConnGroup extends StatefulWidget {
  const RingConnGroup({super.key});

  @override
  State<RingConnGroup> createState() => _RingConnGroupState();
}

class _RingConnGroupState extends State<RingConnGroup> {
  Map<String, FoundRingConn> nearby = {};
  RingReading? reading;
  RingProbeResult? diagnostic;
  String? selected;
  RingStage? stage;
  bool timedOut = false;
  FoundRingConn? target;
  bool busy = false;
  bool failed = false;
  bool scanned = false;

  Future<void> _run({FoundRingConn? ring, bool inspectOnly = false}) async {
    if (busy) return;
    // Unidentified generations can be inspected, but may not receive
    // proprietary Gen 3 authentication or snapshot commands.
    if (ring != null && !inspectOnly && !isRingConn3(ring.name)) return;
    setState(() {
      busy = true;
      target = inspectOnly ? null : ring;
      stage = target == null ? null : RingStage.connect;
      timedOut = false;
      failed = false;
      reading = null;
      diagnostic = null;
      selected = ring?.name;
      if (ring == null) nearby = {};
    });
    try {
      if (ring == null) {
        final candidates = await findRings();
        if (!mounted) return;
        nearby = candidates;
        scanned = true;
      } else if (inspectOnly) {
        final report = await inspectRing(RingConnBleProbe(ring.device));
        if (!mounted) return;
        diagnostic = report;
      } else {
        final result = await readRing(ring.device, onStage: (next) {
          if (mounted) setState(() => stage = next);
        });
        if (!mounted) return;
        reading = result;
      }
    } catch (error) {
      timedOut = error is TimeoutException;
      failed = true;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final de = sandLocale().languageCode == 'de';
    final c = context.signal;
    final step = de ? stage?.de : stage?.en;
    final failure = timedOut
        ? (de ? 'Zeitüberschreitung' : 'Timed out')
        : (de ? 'Auslesen fehlgeschlagen' : 'Read failed');
    final result = reading;
    final report = diagnostic;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SandSectionTitle('RingConn Gen 3 · Beta', top: Gap.s32),
      SandGroup(children: [
        SandRow(
          title: busy
              ? (selected ?? (de ? 'Suche läuft …' : 'Scanning …'))
              : (de ? 'Ring suchen' : 'Find ring'),
          subtitle: failed
              ? (de ? 'Bluetooth und Kopplung prüfen, andere Ring-Apps schließen.' : 'Check Bluetooth and pairing, then close other ring apps.')
              : scanned && nearby.isEmpty && !busy
                  ? (de ? 'Kein Ring gefunden. Ring kurz auf die Ladestation legen.' : 'No ring found. Wake it on the charger.')
                  : (de ? 'Einmalige Messung über Bluetooth. Keine Cloud oder Speicherung.' : 'One Bluetooth snapshot. No cloud or storage.'),
          onTap: busy ? null : () => _run(),
        ),
        if (!busy || target != null)
          for (final ring in nearby.values) ...[
            SandRow(
              title: ring.name,
              subtitle: de ? 'BLE-Dienste · ${ring.rssi} dBm' : 'BLE services · ${ring.rssi} dBm',
              value: de ? 'Prüfen' : 'Inspect',
              onTap: busy ? null : () => _run(ring: ring, inspectOnly: true),
            ),
            if (isRingConn3(ring.name))
              SandRow(
                title: de ? 'Gen-3-Momentaufnahme' : 'Gen 3 snapshot',
                subtitle: target == ring && step != null && (busy || failed)
                    ? (busy ? '$step …' : '$failure · $step')
                    : ring.name,
                value: busy && target == ring ? '…' : (de ? 'Auslesen' : 'Read'),
                onTap: busy ? null : () => _run(ring: ring),
              ),
          ],
        if (result != null) ...[
          SandRow(title: selected!, value: result.firmware.isEmpty ? '–' : result.firmware),
          SandRow(title: sandL10n.battery, value: '${result.status.battery} %',
              valueNote: result.status.charging ? (de ? 'Lädt' : 'Charging') : null),
          if (result.status.steps case final steps?)
            SandRow(title: de ? 'Schritte im 15-Min.-Intervall' : 'Steps in 15 min interval', value: '$steps'),
          if (result.status.skin case final temp?)
            SandRow(title: de ? 'Hauttemperatur' : 'Skin temperature', value: '${formatDecimal(temp)} °C'),
        ],
        if (report != null) ...[
          SandRow(title: de ? 'Modell (BLE)' : 'Model (BLE)', value: report.model ?? '–'),
          SandRow(title: 'Firmware (BLE)', value: report.firmware ?? '–'),
          SandRow(
            title: sandL10n.battery,
            value: report.batteryPct == null ? '–' : '${report.batteryPct} %',
          ),
        ],
      ]),
      if (report != null) ...[
        const SizedBox(height: Gap.s12),
        Text(
          de
              ? 'Verfügbare GATT-Merkmale (keine Geräte-ID oder Messdaten):'
              : 'Available GATT characteristics (no device ID or health samples):',
          style: SandType.footnote.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: Gap.s8),
        SandCard(
          child: SelectableText(
            report.capabilityReport.isEmpty
                ? (de ? 'Keine Merkmale gemeldet.' : 'No characteristics reported.')
                : report.capabilityReport,
            style: SandType.footnote.copyWith(color: c.textSecondary),
          ),
        ),
      ],
    ]);
  }
}
