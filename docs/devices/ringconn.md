# RingConn Gen 3 direct Bluetooth snapshot (experimental)

On the strap screen choose **Find ring**, wake the ring and explicitly select
its advertised name. Allow OS Bluetooth pairing if prompted. Close other ring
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

## Protocol and licensing

* [OpenStrap protocol at b819ee0](https://github.com/OpenStrap/protocol/tree/b819ee0)
  uses MIT at that revision. The authentication subset retains its licence.
* [OpenCircuit protocol notes](https://github.com/perezjuanj/OpenCircuit/blob/master/docs/PROTOCOL.md)
  §§1, 3, 5.4 and 5.8 describe GATT identifiers, framing and status observations.
  OpenCircuit uses PolyForm Noncommercial 1.0.0, incompatible with AGPL
  redistribution. Only interoperability facts were consulted. No OpenCircuit
  source, assets or captures were incorporated.

## Validation

Run `flutter test test/ringconn_test.dart` in `app`. The test uses synthetic
frames. For a device check, keep WHOOP connected, turn off network access
and read the ring twice, worn and charging. Confirm firmware, battery and
charging against the device, no temperature on the charger, continued WHOOP
updates and unchanged iPhone totals. Repeat with the ring out of range and
verify that retry works after timeout.
