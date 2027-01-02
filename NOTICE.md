# Notice: ownership, licences and trademarks

## This fork
**TANS** (Today, Activity, Nutrition, Sleep) is a fork of [SAND by rohit0709](https://github.com/rohit0709/sand-app). The source code of the upstream project is copyright © 2026 rohit0709 and is used here under the GNU AGPL-3.0.

"SAND", the orb logo and the upstream app icon are the upstream author's marks. They are **not** used by this fork. TANS uses its own name and icon.

## Copyright
The upstream SAND code is copyright © 2026 rohit0709 (github.com/rohit0709), unless a file says otherwise. Changes in this fork are offered under the same AGPL-3.0 licence.

## Licence of the code
The source code is licensed under the GNU Affero General Public License, version 3 (AGPL-3.0); the full text is in [LICENSE](LICENSE). In short, and the licence text governs:
- you may use, study, change and share TANS;
- if you distribute TANS or a changed version, or let people use it over a network, you must offer them the complete source under AGPL-3.0;
- there is no warranty.

## Name, logo and icon
Upstream reserves "SAND", the orb logo and the SAND app icon. All rights reserved. The AGPL covers the code, not the right to use that name or brand. This fork does not ship those marks.

TANS, the gold t-and-heartbeat mark and this fork's app icon identify this fork only. They do not suggest that TANS is SAND or endorsed by it.

## WHOOP
WHOOP is a trademark of WHOOP, Inc. TANS is an independent project; it is not made, endorsed or supported by WHOOP. TANS contains no WHOOP source code, firmware or app code. It communicates with a strap its owner already has, so that person can read their own data on their own phone.

## RingConn
The experimental RingConn Gen 3 reader is independent of RingConn. SM3 and client authentication in `app/lib/devices/ringconn_auth.dart` are adapted from [OpenStrap/protocol b819ee0](https://github.com/OpenStrap/protocol/blob/b819ee0/lib/src/ringconn.dart), MIT, copyright 2026 OpenStrap. The full MIT notice is included in that file. See [protocol review](docs/devices/ringconn.md).

## Contributions
See [CONTRIBUTING.md](CONTRIBUTING.md).

## Not medical advice
TANS is not a medical device and does not give medical advice. Its numbers are estimates. Do not use it to diagnose, treat or prevent any condition.

## Third-party parts included in this repository
| Part | Where | Licence |
|---|---|---|
| Geist and Geist Mono fonts | `app/assets/fonts/Geist*.ttf` | SIL Open Font License 1.1 (`app/assets/fonts/OFL-Geist.txt`) |
| Phosphor icons | `app/assets/fonts/Phosphor-*.ttf` | MIT (`app/assets/fonts/Phosphor-LICENSE.txt`) |
| Exercise list, from free-exercise-db (github.com/yuhonas/free-exercise-db) | `app/assets/data/exercises.json` | Public domain |
| SQLite, compiled for the web build | `app/web/sqlite3.wasm` | Public domain |
| OpenStrap analytics score methods, ported; used on Today only when TANS has no Reserve, Load or sleep-need value | `packages/metrics/lib/src/scores.dart` | AGPL-3.0 (github.com/OpenStrap/analytics) |
| WHOOP-like recovery, strain, sleep need, sleep performance and HR-zone formulas, adapted from majcheradam/whoop-formulas | `packages/metrics/lib/src/whoop_like.dart`, `packages/metrics/lib/src/whoop_like_calibrate.dart` | MIT (github.com/majcheradam/whoop-formulas). Copyright (c) 2026 majcheradam. |
| OpenStrap protocol WHOOP 5 HELLO firmware offsets | `packages/strap/lib/src/control.dart` | AGPL-3.0 (github.com/OpenStrap/protocol) |
| OpenStrap protocol SpO2 channel offsets (WHOOP 4 red/IR, WHOOP 5 candidate byte and layout-20 red/IR blocks) | `packages/strap/lib/src/history.dart` | AGPL-3.0 (github.com/OpenStrap/protocol) |
| OpenStrap protocol WHOOP 5 layout-18 step counter (inner[49:51]) and sleep/wake nibble (inner[73] bits 4–5) | `packages/strap/lib/src/history.dart` | AGPL-3.0 (github.com/OpenStrap/protocol) |
| OpenStrap Edge daily steps from the gen5 counter (wrap, reset, plausibility budget) | `packages/metrics/lib/src/steps.dart` | AGPL-3.0 (github.com/OpenStrap/edge) |
| OpenStrap analytics use of the strap sleep/wake envelope as a confirming signal | `packages/metrics/lib/src/sleep.dart` | AGPL-3.0 (github.com/OpenStrap/analytics) |
| OpenStrap analytics relative oxygen-desaturation method | `packages/metrics/lib/src/spo2.dart` | AGPL-3.0 (github.com/OpenStrap/analytics) |
| OpenStrap Edge food log, barcode reader and Open Food Facts lookup, ported and adapted | `app/lib/screens/log_food.dart`, `app/lib/data/off_lookup.dart`, `app/lib/scan/barcode_reader.dart` | AGPL-3.0 (github.com/OpenStrap/edge) |
| Open Food Facts product data (looked up when you scan a barcode) | fetched at scan time from world.openfoodfacts.org | Open Database License (ODbL) |

Dart and Flutter packages are fetched by `flutter pub get` and keep their own licences; `pubspec.lock` lists them. The app shows map tiles from OpenStreetMap (© OpenStreetMap contributors, ODbL) on route screens.

### TANS step processing (0.3.2)

Counter delta and sleep exclusion concepts: OpenStrap Edge (AGPL-3.0), `counterDeltasFromSubstrate` in `substrate.dart`. The new implementation uses TANS code and protocol facts supplied in the development handoff; no Gosling, NOOP, Meridian or decompiled WHOOP source code is incorporated.
