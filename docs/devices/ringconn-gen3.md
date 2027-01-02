# RingConn Gen 3: local Bluetooth discovery (experimental)

This first stage is available from **You → Strap → RingConn** on the native
mobile app. It works independently of the WHOOP data link and does not
require an account, a cloud API, uploaded data, or a firmware modification.

1. Keep the ring nearby and awake. If its vendor app holds the BLE connection,
   disconnect it using the app's normal controls.
2. Scan again. A nearby advertisement with a RingConn-like name is a
   **candidate**, not proof of the model or generation.
3. Choose Inspect. The app makes a short-lived connection, enumerates GATT
   characteristics, and attempts to read only the standard BLE Battery Level,
   Model Number and Firmware Revision characteristics if marked readable.
   Unavailable values are displayed as a dash.
4. The probe disconnects after completion or failure. It never remembers the
   device or sends WHOOP commands, writes, notifications, clock updates,
   history acknowledgements or firmware operations. An existing connection
   owned elsewhere is not deliberately disconnected by the probe.
5. The selectable capability report contains GATT UUIDs/properties and
   optional model/firmware, but no device ID, serial number, health values or
   characteristic payloads. It is not saved or automatically shared.

## Remaining integration work (requires physical hardware evidence)

- Verify whether the Gen 3 actually advertises a detectable name or requires
  discovery using user-selected advertisement/service information.
- Confirm GATT characteristics and any authorization requirements against an
  owner-authorized ring. Record stable protocol evidence for each firmware
  variant; do not assume older RingConn generations share offsets.
- Implement read-only history ingestion only once framing, units, timestamps,
  device isolation and any acknowledgement semantics are established. Test
  binary decoding with synthetic fixtures first, then compare results with
  the owner's reference export. Do not include personal captures in Git.
- Add source-specific storage and provenance before integrating ring HR,
  HRV, SpO₂, temperature, steps or sleep into TANS. Never present an unknown
  value as zero or a decoded value as clinically validated.

This PR does not yet implement proprietary ring communication, pairing or
health data sync. Its purpose is to provide a real, local, hardware-usable
first diagnostic without guessing a protocol.
