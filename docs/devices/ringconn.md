# RingConn Gen 3 direct Bluetooth snapshot (experimental)

On the strap screen choose **Find ring**, wake the ring and explicitly select
its advertised name. A RingConn-like name or the known service UUID is a
candidate hint, not proof of generation. Only explicit Gen 3 advertised names
are offered the proprietary **Read** action. Allow OS Bluetooth pairing if prompted. Close other ring
apps while reading. TANS never contacts RingConn or requires an account.
A working OS bond may be needed. Fresh pairing and Gen 3 hardware behaviour
remain to be verified on iPhone.

Only the selected peripheral is connected. The reader checks the proprietary
service and reads Device Information (System ID and firmware). Client
authentication and a single D0 status request run locally. The ring is then
disconnected. No sync open, history fetch, acknowledgement of history, firmware
operation or background job is sent. History reads can advance the device's
sync position, so this implementation deliberately leaves history alone.

The 19-byte status provides battery, charging, steps for the current 15-minute
bucket and two skin sensor values in tenths of a degree. TANS shows the mean
of available readings in active states. These experimental values remain in
the screen only, separate from WHOOP, iPhone totals and cycle baselines.

## Read-only diagnostics

**Inspect** is available for all nearby candidates. It enumerates the GATT
table and reads only the standard SIG model, firmware and battery fields, when
readable. The diagnostic connection sends no proprietary commands or writes,
and is disconnected after success or failure. No device IDs, serial numbers,
characteristic payloads or health samples are included in the selectable
capability report. Use it to identify firmware/GATT differences without
triggering history sync. Missing or denied standard reads stay unknown.

## Protocol and licensing

* [OpenStrap protocol at b819ee0](https://github.com/OpenStrap/protocol/tree/b819ee0)
  uses MIT at that revision. The authentication subset retains its licence.
* [OpenCircuit protocol notes](https://github.com/perezjuanj/OpenCircuit/blob/master/docs/PROTOCOL.md)
  §§1, 3, 5.4 and 5.8 describe GATT identifiers, framing and status observations.
  OpenCircuit uses PolyForm Noncommercial 1.0.0, incompatible with AGPL
  redistribution. Only interoperability facts were consulted. No OpenCircuit
  source, assets or captures were incorporated.

## Validation

Run `flutter test test/ringconn_test.dart test/ringconn_diagnostics_test.dart`
in `app`. Tests use synthetic frames and fake BLE transports for read-only
allowlisting, malformed or unavailable fields, connection cleanup and
existing-connection isolation. For a device check, keep WHOOP connected, turn off network access
and read the ring twice, worn and charging. Confirm firmware, battery and
charging against the device, no temperature on the charger, continued WHOOP
updates and unchanged iPhone totals. Repeat with the ring out of range and
verify that retry works after timeout.
