<p align="center">
  <img src=".github/assets/icon.png" width="112" alt="TANS icon">
</p>

<h1 align="center">TANS</h1>

<p align="center">
  <b>Today · Activity · Nutrition · Sleep</b><br>
  An open, on-device health engine for iPhone. It reads a WHOOP strap over Bluetooth and works everything out on your phone.
</p>

<p align="center">
  <a href="https://github.com/ruedigermunz/sand-app/actions/workflows/tests.yml"><img alt="Tests" src="https://github.com/ruedigermunz/sand-app/actions/workflows/tests.yml/badge.svg"></a>
  <img alt="Early beta" src="https://img.shields.io/badge/status-early%20beta-orange">
  <img alt="iOS" src="https://img.shields.io/badge/platform-iOS-lightgrey">
  <img alt="Flutter" src="https://img.shields.io/badge/built%20with-Flutter-02569B">
  <a href="LICENSE"><img alt="AGPL-3.0" src="https://img.shields.io/badge/licence-AGPL--3.0-blue"></a>
</p>

<p align="center">
  <img src=".github/assets/screen-today.png" width="250" alt="Today: Reserve, score rings, your day and Load">
  &nbsp;
  <img src=".github/assets/screen-sleep.png" width="250" alt="Sleep: last night, stages, HRV and resting heart rate">
  &nbsp;
  <img src=".github/assets/screen-hrv.png" width="250" alt="HRV: last night against your normal, 21 nights">
</p>
<p align="center"><sub>Screenshots use synthetic sample data, not a real person's.</sub></p>

TANS is based on [SAND by rohit0709](https://github.com/rohit0709/sand-app) under [AGPL-3.0](LICENSE). "SAND", the orb logo and the upstream app icon are the upstream author's marks and are not used by this fork.

## Screenshots

Current fork UI, dark theme, synthetic demo data. How to regenerate: [docs/screenshots/README.md](docs/screenshots/README.md).

| Today | Today (German) | Strap |
|---|---|---|
| <img src="docs/screenshots/01-home-rings.png" width="220" alt="Today with Strain, Recovery and Sleep rings"> | <img src="docs/screenshots/02-home-rings-de.png" width="220" alt="Heute with Belastung, Erholung and Schlaf rings"> | <img src="docs/screenshots/03-strap-live-hr.png" width="220" alt="Strap live heart-rate card and firmware"> |
| Beach hero and score rings | Same screen, locale `de` | Live heart-rate trace and firmware line |

| Nutrition | Scan barcode | Data | You |
|---|---|---|---|
| <img src="docs/screenshots/04-nutrition-food-log.png" width="180" alt="Nutrition food log"> | <img src="docs/screenshots/05-nutrition-scan-barcode.png" width="180" alt="Add food with Scan barcode"> | <img src="docs/screenshots/06-data-spo2.png" width="180" alt="Data tab SpO2 estimate"> | <img src="docs/screenshots/07-you-version.png" width="180" alt="You version row"> |
| Food log | Scan barcode entry | SpO2 estimate | Version and build |

## What it does
- **Sleep:** when you fell asleep and woke, light, deep and REM (an estimate), HRV and resting heart rate overnight.
- **Load and Reserve:** how hard your day has been, how much you have left, and how much the night gave back (the Overnight refill).
- **Your day:** a plan from waking to wind-down, with a bedtime that fits your sleep need.
- **Training:** log lifting with real plates and dumbbells, BJJ rounds, runs and routes; personal records over time.
- **Nutrition:** daily targets from your goal and your body weight.

Every number has a written method in [`docs/metrics/`](docs/metrics/): the question, the method, the papers behind it and how it is checked.

## Private by design
Everything is computed and stored on the phone. No account, no TANS server, no analytics, no ads. Your health data leaves the phone only when you export it yourself. The one network request is for OpenStreetMap map tiles on route screens.

## Status: early beta
TANS is young. Expect rough edges, and treat every number as an estimate until its method says it has been checked.
- **WHOOP 4.0** is the most tested. **WHOOP 5.0** support is newer.
- Some numbers are still being validated against reference data; each metric's doc says how far it has got.
- It is not a medical device. Don't use it to diagnose or treat anything.

Found something wrong? See [Feedback](#feedback).

## Install it on your iPhone
TANS isn't on the App Store. Install the ready-made app with SideStore (no Mac needed after setup), or build it yourself. Both are free.

### IPA aus GitHub Actions (ohne Mac)
Dieser Fork baut eine **unsignierte** IPA. Du lädst sie herunter und signierst sie selbst.

1. Öffne den Tab **[Actions](https://github.com/ruedigermunz/sand-app/actions)** und den Workflow **Build TANS iOS IPA**.
2. Öffne den neuesten erfolgreichen Lauf (Push auf `main`, Pull Request oder **Run workflow**).
3. Lade unter **Artifacts** die Datei `TANS-<Version>-<Build>-<SHA>-unsigned` herunter. Das ist ein ZIP; darin liegt die `.ipa`. Die Datei bleibt 30 Tage gespeichert. Name und Größe stehen auch in der Job-Zusammenfassung.
4. **SideStore:** IPA aufs iPhone legen und in SideStore über **+** bzw. Teilen installieren. SideStore signiert sie mit deiner Apple-ID.
5. **Signing-Dienst:** die unsignierte IPA hochladen, die signierte App installieren. Die App-ID möglichst unverändert lassen.

Die IPA ist nicht signiert und braucht auf dem Build-Rechner kein Apple-Team. Updates nur über dieselbe Installationsart und dieselbe Apple-ID bzw. denselben Dienst, sonst startet TANS leer.

The bundle identifier stays `dev.trainingos.trainingOs`, so an update over an existing SAND or TANS install keeps the data on the phone. Restore on You still accepts a SAND export as well as a TANS export.

### IPA über Codemagic (ohne Mac)
Wenn GitHub Actions keinen Mac zuweist, kann Codemagic dieselbe unsignierte IPA bauen.

1. Auf [codemagic.io](https://codemagic.io) mit GitHub anmelden.
2. **Add application**, das Repository `ruedigermunz/sand-app` wählen und als Konfiguration `codemagic.yaml` nehmen.
3. Unter Webhooks **Create webhook** klicken, damit Pushes auf `main` den Build starten. Ohne Webhook geht nur der manuelle Start.
4. E-Mail für die IPA-Links setzen, die Adresse bleibt außerhalb des öffentlichen Repos:
   1. App-Einstellungen öffnen, Tab **Environment variables**.
   2. **Variable name:** `NOTIFY_EMAIL`
   3. **Variable value:** deine E-Mail-Adresse
   4. **Group:** `notify` (Gruppe anlegen, falls sie noch fehlt)
   5. Optional **Secret** anhaken, dann **Add**.
5. **Start new build**, Workflow **TANS unsigned iOS IPA**, Branch `main`, dann starten.
6. Bei Erfolg kommt eine E-Mail mit Download-Links zu den Artifacts (standardmäßig 24 Stunden gültig). Beim ersten Mal kann Codemagic eine Bestätigungsmail schicken; den Link darin öffnen. Die `.ipa` geht danach wie oben an SideStore oder einen Signing-Dienst.

### Keeping your data when you update
- **Update over the installed app. Never delete it first:** deleting TANS deletes everything it has stored.
- **Stay with one way of installing.** Updates keep your data only when they come signed by the same Apple ID or service as before. Switching (say, from a signing service to SideStore) installs a fresh, empty TANS.
- **Keep the app ID as it is** if your signing service offers to change it.
- **Before a big update,** You › Export everything saves a copy of all your data.
- **Daily raw strap data without a Mac:** You › Day archives › Export today (partial) shares what the phone has synced so far, including the current hour. Choose **Save to Files** in the share sheet. You can also share finished `.sandday` files from the last 14 days. A partial snapshot is not a completed archive and does not remove data or change normal archiving. Files contain sensitive health data and BLE device identifiers; never attach them to public issues. Keep a copy outside TANS before the local retention period expires.
- **Existing SAND exports still restore.** You › Restore from SAND/TANS export reads the same backup format.

### Or build it yourself
It takes about 30 minutes the first time, and a free Apple ID is enough.

#### What you need
- A Mac with [Xcode](https://apps.apple.com/app/xcode/id497799835) (open it once after installing so it finishes setting up).
- [Flutter](https://docs.flutter.dev/get-started/install/macos/mobile-ios) 3.47 or later. `flutter doctor` should show no problems for iOS.
- An iPhone and its cable, and a WHOOP 4.0 or 5.0 strap.

#### Build and install
1. **Download the code:**
   ```bash
   git clone https://github.com/ruedigermunz/sand-app.git
   cd sand-app
   ```
2. **Give the app your own ID.** The app ID in the code belongs to the project's Apple account, so Xcode won't sign it for yours. Replace `com.yourname` below with something of yours (letters, digits and dots, for example `com.alexsmith`) and run it in the `sand-app` folder:
   ```bash
   grep -rl dev.trainingos app/ios | xargs sed -i '' 's/dev\.trainingos/com.yourname/g'
   ```
   This changes the app, its widget and the app group they share in one go; they must match.
3. **Choose your Apple account in Xcode.** Open `app/ios/Runner.xcworkspace`. Click **Runner** at the top of the left sidebar, then for both the **Runner** and **SandWidgets** targets open Signing & Capabilities and pick your team (add your Apple ID under Xcode › Settings › Accounts if it isn't listed).
4. **Prepare the iPhone.** Plug it in, unlock it, tap Trust if it asks, and turn on Developer Mode (Settings › Privacy & Security › Developer Mode; the phone restarts).
5. **Install:**
   ```bash
   cd app
   flutter pub get
   flutter run --release
   ```
   If several devices are listed, pick your iPhone.
6. **Trust yourself as a developer.** The first time, iOS blocks the app. Go to Settings › General › VPN & Device Management, tap your Apple ID and tap Trust.

### First day
1. **Fill in your body details first:** tap the round button at the top right of Today, then **Body** (sex, birth year, height, weight). Without them, some numbers start from defaults that won't fit you.
2. **Pair the strap:** tap **Pair your strap** on Today and allow Bluetooth. A WHOOP 5.0 must be in pairing mode when it meets a new phone.
3. **Wear it tonight.** Sleep, Reserve and the rest appear after your first night. Some numbers say they are still learning; they settle over about two weeks.

### Keeping it running
- With a free Apple ID, the app stops opening after **7 days** until it is signed again. SideStore renews it by itself over Wi-Fi; if you built it, plug in the iPhone and run `flutter run --release` again. Your data stays either way.
- To update a build of your own, run `git pull` in the `sand-app` folder, then step 5 again.

### If something goes wrong
- **"Failed to register bundle identifier" in Xcode:** that ID is taken. Pick a different one in step 2 (run `git checkout app/ios` first to start over).
- **"Untrusted Developer" or the app won't open:** do step 6. After 7 days, see Keeping it running.
- **TANS can't find the strap:** make sure it's charged and on your wrist. If the WHOOP app is open, close it and try again.
- **"Peer removed pairing information":** in Settings › Bluetooth, tap ⓘ next to the strap, choose Forget This Device, then pair again in TANS.
- **Still stuck?** Open an issue on [this repository](https://github.com/ruedigermunz/sand-app/issues).

### For developers
`flutter run` without `--release` starts it on the iOS Simulator (no strap there). `tools/check.sh` from the repository root runs the analyzer and every test. Keep your app ID and team changes out of pull requests.

## Feedback
This is how TANS gets better, so every report helps:
- **[Report a bug](https://github.com/ruedigermunz/sand-app/issues/new?template=bug.yml)**: something broke, froze or looks wrong.
- **[Report a wrong number](https://github.com/ruedigermunz/sand-app/issues/new?template=accuracy.yml)**: sleep, HRV, Load or anything else that doesn't match what you expected.
- **[Suggest an idea](https://github.com/ruedigermunz/sand-app/issues/new?template=idea.yml)**.

Issues are public. Never attach your database, exports, strap logs or screenshots with your real health data. Describe what you saw instead, and round the numbers if you like.

## What is here
| Path | What |
|---|---|
| `app/` | The Flutter app: screens, design system and charts, device links (native iOS code in `ios/Runner`) |
| `packages/metrics` | Every algorithm, pure Dart with tests: sleep and stages, HRV, Load, Reserve, stress, activity, training |
| `packages/store` | The on-phone database (drift), schema and migrations |
| `packages/strap` | Strap protocol code: commands and record decoding |
| `packages/model`, `packages/importers` | Shared record types; CSV import used as a calibration reference |
| `docs/metrics/` | One spec per metric. Start with [00-process.md](docs/metrics/00-process.md) |
| `docs/design/` | The design system and the reasoning behind each screen. Start with [system.md](docs/design/system.md) |

## Contributing
Bug reports, wrong-number reports and ideas are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Licence and ownership
- **This fork:** TANS is based on [SAND by rohit0709](https://github.com/rohit0709/sand-app) under the [GNU AGPL-3.0](LICENSE).
- **Code:** upstream copyright © 2026 rohit0709. Released under the AGPL-3.0. You may use, study, change and share it under that licence; if you distribute a changed version, or run it as a service, you must share your source under the same licence.
- **Name and brand:** "SAND", the orb logo and the upstream app icon are **not** covered by the AGPL. All rights reserved. This fork uses the name TANS and its own icon. Those upstream marks are not used here.
- **Not affiliated with WHOOP.** WHOOP is a trademark of WHOOP, Inc. TANS contains no WHOOP code or firmware; it talks to a strap you own so you can read your own data.

Details, and the third-party parts TANS includes, are in [NOTICE.md](NOTICE.md).
