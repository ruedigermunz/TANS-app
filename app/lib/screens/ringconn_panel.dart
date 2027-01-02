import 'package:flutter/material.dart';

import '../design/sand_ui.dart';
import '../design/signal.dart';
import '../devices/ringconn_ble_probe.dart';
import '../devices/ringconn_diagnostics.dart';
import '../sand_l10n.dart';

/// Read-only, opt-in RingConn diagnostics. Never writes samples to the WHOOP
/// history database, keeps no device ID and does not auto-reconnect.
class RingConnPanel extends StatefulWidget {
  const RingConnPanel({
    super.key,
    required this.candidates,
    required this.scanning,
    required this.scan,
  });

  final List<FoundRingConn> candidates;
  final bool scanning;
  final VoidCallback scan;

  @override
  State<RingConnPanel> createState() => _RingConnPanelState();
}

class _RingConnPanelState extends State<RingConnPanel> {
  bool _busy = false;
  bool _failed = false;
  RingProbeResult? _result;

  Future<void> _inspect(FoundRingConn ring) async {
    if (_busy || widget.scanning) return;
    setState(() {
      _busy = true;
      _failed = false;
      _result = null;
    });
    RingProbeResult? result;
    var failed = false;
    try {
      result = await inspectRing(RingConnBleProbe(ring.device));
    } catch (_) {
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _result = result;
      _failed = failed;
      _busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final de = sandLocaleName == 'de_DE';
    final c = context.signal;
    final result = _result;
    final available = !_busy && !widget.scanning;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SandSectionTitle(
          'RingConn',
          top: Gap.s32,
          link: available ? sandL10n.scanAgain : null,
          onLink: available ? widget.scan : null,
        ),
        Text(
          de
              ? 'Experimentelle BLE-Diagnose. Ring-Modell und Messdatensynchronisation sind noch nicht verifiziert. Keine Cloud, keine Firmware-Änderung.'
              : 'Experimental BLE diagnostics. Ring model and health-data sync are not yet verified. No cloud or firmware changes.',
          style: SandType.footnote.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: Gap.s12),
        SandGroup(children: [
          if (widget.candidates.isEmpty)
            SandRow(
              title: widget.scanning
                  ? (de ? 'Suche nach RingConn…' : 'Looking for RingConn…')
                  : (de ? 'Kein RingConn gefunden' : 'No RingConn found'),
              subtitle: de
                  ? 'Ring in der Nähe halten und bei Bedarf die Hersteller-App trennen.'
                  : 'Keep the ring nearby and disconnect the vendor app if needed.',
            ),
          for (final ring in widget.candidates)
            SandRow(
              title: ring.name,
              subtitle: de ? 'BLE-Kandidat · ${ring.rssi} dBm' : 'BLE candidate · ${ring.rssi} dBm',
              value: de ? 'Prüfen' : 'Inspect',
              onTap: available ? () => _inspect(ring) : null,
            ),
          if (_busy)
            SandRow(title: de ? 'Dienste werden gelesen…' : 'Reading services…'),
          if (_failed)
            SandRow(
              title: de ? 'Diagnose fehlgeschlagen' : 'Inspection failed',
              subtitle: de
                  ? 'Bluetooth und Verbindung zur Hersteller-App prüfen und erneut versuchen.'
                  : 'Check Bluetooth and the vendor-app connection, then retry.',
            ),
          if (result != null) ...[
            SandRow(title: de ? 'Modell' : 'Model', value: result.model ?? '–'),
            SandRow(title: 'Firmware', value: result.firmware ?? '–'),
            SandRow(
              title: sandL10n.battery,
              value: result.batteryPct == null ? '–' : '${result.batteryPct} %',
            ),
          ],
        ]),
        if (result != null) ...[
          const SizedBox(height: Gap.s12),
          Text(
            de
                ? 'Verfügbare GATT-Merkmale (kein Verlauf, keine Geräte-ID):'
                : 'Available GATT characteristics (no history or device ID):',
            style: SandType.footnote.copyWith(color: c.textSecondary),
          ),
          const SizedBox(height: Gap.s8),
          SandCard(
            child: SelectableText(
              result.capabilityReport.isEmpty
                  ? (de ? 'Keine Merkmale gemeldet.' : 'No characteristics reported.')
                  : result.capabilityReport,
              style: SandType.footnote.copyWith(color: c.textSecondary),
            ),
          ),
        ],
      ],
    );
  }
}
