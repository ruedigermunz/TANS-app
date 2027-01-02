import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../design/sand_ui.dart';
import '../devices/ringconn_link.dart';
import '../sand_l10n.dart';

class RingConnGroup extends StatefulWidget {
  const RingConnGroup({super.key});

  @override
  State<RingConnGroup> createState() => _RingConnGroupState();
}

class _RingConnGroupState extends State<RingConnGroup> {
  Map<String, BluetoothDevice> nearby = {};
  RingReading? reading;
  String? selected;
  bool busy = false;
  bool failed = false;
  bool scanned = false;

  Future<void> _run([String? name]) async {
    if (busy) return;
    setState(() {
      busy = true;
      failed = false;
      reading = null;
      selected = name;
    });
    try {
      if (name == null) {
        nearby = await findRings();
        scanned = true;
      } else {
        reading = await readRing(nearby[name]!);
      }
    } catch (_) {
      failed = true;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final de = sandLocale().languageCode == 'de';
    final result = reading;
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
        if (!busy)
          for (final name in nearby.keys)
            SandRow(title: name, value: de ? 'Auslesen' : 'Read', onTap: () => _run(name)),
        if (result != null) ...[
          SandRow(title: selected!, value: result.firmware),
          SandRow(title: sandL10n.battery, value: '${result.status.battery} %',
              valueNote: result.status.charging ? (de ? 'Lädt' : 'Charging') : null),
          if (result.status.steps case final steps?)
            SandRow(title: de ? 'Schritte im 15-Min.-Intervall' : 'Steps in 15 min interval', value: '$steps'),
          if (result.status.skin case final temp?)
            SandRow(title: de ? 'Hauttemperatur' : 'Skin temperature', value: '${formatDecimal(temp)} °C'),
        ],
      ]),
    ]);
  }
}
