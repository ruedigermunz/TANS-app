# Changelog

Fork notes: This fork of [rohit0709/sand-app](https://github.com/rohit0709/sand-app) is built unsigned via Codemagic and GitHub Actions, then sideloaded.

All notable changes in this fork are listed here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [0.3.2] - 2027-01-02

App version in `app/pubspec.yaml`: `0.3.2+689`.

- Decode WHOOP R18 secondary step counter, stride period and movement class; preserve metadata locally and recover it from raw packets still available. Prefer the secondary counter when complete and increasing; otherwise retain the primary counter.
- Exclude counter increments entirely inside known sleep; phone fills uncovered spans. Add a disabled-by-default experimental armswing filter pending hardware validation.
- Add guarded live step streaming for firmware 50.44+; fall back to historical steps on refusal or unsupported frames. No firmware update commands.
- Display Sleep, Recovery, Strain in that order in shared Today gauges and the comparison page.
- IPA workflows are manual; PR validation remains separate.

## [0.3.1] - 2027-01-01

App version in `app/pubspec.yaml`: `0.3.1+688`.

### Added

- Data tab cards for last night's respiratory rate (breaths/min, one decimal, personal normal range, 30-night trend) and skin temperature (deviation from the personal baseline in °C, plus a trend). Tapping a card opens the existing night metric screen. WHOOP-like mode uses WHOOP's official names (Respiratory Rate / Atemfrequenz, Skin temperature / Hauttemperatur).
- Today and the other tabs use German for previously hard-coded English lines (sync header, since waking, woke/usual/bed, overnight/today, Now, and the room sentence).
- Today gauges keep plain labels (Sleep / Schlaf, Strain, Recovery) even when a value is an OpenStrap fallback. The estimate note appears only on the tapped detail screen.

## [0.3.0] - 2027-01-01

App version in `app/pubspec.yaml`: `0.3.0+687`.

### Changed

- This fork is now **TANS** (Today, Activity, Nutrition, Sleep). The iPhone display name, in-app copy in English and German, widgets, Live Activities, notifications, IPA file names and the app icon all use TANS.
- The upstream SAND orb logo and SAND app icon are gone. The new icon is a gold lowercase t with a heartbeat crossbar on dark charcoal.
- Bundle identifier, app group, database and keychain names, and the export file format are unchanged, so an update keeps existing data. Restore still accepts SAND exports as well as TANS exports.
- TANS is based on [SAND by rohit0709](https://github.com/rohit0709/sand-app) under AGPL-3.0. "SAND" and its logo remain the upstream author's marks and are not used by this fork.
- WHOOP-like mode now uses WHOOP's names and formats everywhere it is on: Recovery as %, Strain on 0–21 with one decimal and no unit, Sleep performance as %, Sleep need as h:mm, and Zone 1–5 as % of heart-rate reserve. The Today "So far today" card, rings, detail screens, sleep tab, widgets, history charts and the comparison page follow that switch. With the mode off, TANS names and values stay as before.
- Today’s beach hero replaces the three score rings with three segmented semicircle gauges across the card. Strain, Recovery and Sleep keep the same sources, tap targets and German labels. A missing value shows `--` with empty segments. WHOOP-like mode shows Strain on 0–21. The gauges fill once on load, and stay still under Reduce Motion.

## [0.2.3] - 2027-01-01

App version in `app/pubspec.yaml`: `0.2.3+686`.

### Added

- Optional scoring mode **Näher an WHOOP rechnen** / Score closer to WHOOP, off by default. The toggle swaps Recovery, Strain, sleep performance, sleep need and HR zones on the existing screens; a small marker sits next to the value. Imported WHOOP days keep WHOOP's own scores. Stored SAND values stay untouched; switching back restores them at once.
- Personal calibration from imported WHOOP history: older days fit the constants, the newest days stay held out. Falls back to the published whoop-formulas constants when there is too little paired data. A settings row shows the held-out deviation; a comparison page lists mean absolute error for SAND standard, published constants and the personal fit.
- Language on You: Same as iPhone (default), Deutsch, English. The choice is saved on the phone and applies immediately.

## [0.2.2] - 2027-01-01

App version in `app/pubspec.yaml`: `0.2.2+685`.

### Added

- Daily steps from the WHOOP 5 strap counter, with iPhone steps only where strap data is missing. Strap and iPhone counts are shown side by side because the counter is unverified on firmware 50.38.1.0.
- WHOOP 5 strap sleep/wake state as a confirming signal for sleep onset and wake. Heart rate, HRV and motion stay authoritative.
- Padel, Spinning and Tischtennis (table tennis). Spinning is indoor cycling: cardio, no GPS track.
- Strap SpO₂ percent from WHOOP 5 layout-18 bytes 70–100, shown as the primary overnight value with valid-window count. The relative optical index stays below it. Compared with imported WHOOP export SpO₂ when that is present. Encoding unverified on firmware 50.38.1.0.

## [0.2.1] - 2027-01-01

Fork of SAND 0.2.0. App version in `app/pubspec.yaml`: `0.2.1+684`.

### Added

- Strap firmware on the Strap page. ([#5](https://github.com/ruedigermunz/sand-app/pull/5), [screenshot](docs/screenshots/03-strap-live-hr.png))
- Strain, Recovery and Sleep score rings on the Today hero card. ([#5](https://github.com/ruedigermunz/sand-app/pull/5), [screenshot](docs/screenshots/01-home-rings.png))
- Restore from a SAND export on You. ([#6](https://github.com/ruedigermunz/sand-app/pull/6))
- Live heart-rate card on the Strap screen, with BPM and a scrolling trace. ([#8](https://github.com/ruedigermunz/sand-app/pull/8), [screenshot](docs/screenshots/03-strap-live-hr.png))
- Food log on the Nutrition tab, with recents, favourites and barcode scan via Open Food Facts (ported from OpenStrap Edge, AGPL). ([#9](https://github.com/ruedigermunz/sand-app/pull/9), [food log](docs/screenshots/04-nutrition-food-log.png), [scan entry](docs/screenshots/05-nutrition-scan-barcode.png))
- Nightly relative SpO2 estimate on the Data tab (OpenStrap). Estimate, not medical. ([#10](https://github.com/ruedigermunz/sand-app/pull/10), [screenshot](docs/screenshots/06-data-spo2.png))
- German localization that follows the iPhone language. ([#11](https://github.com/ruedigermunz/sand-app/pull/11), [Today in German](docs/screenshots/02-home-rings-de.png), [Today in English](docs/screenshots/01-home-rings.png))

### Changed

- Home rings show SAND's Reserve, Load and sleep-need values. OpenStrap is used only when SAND has no value, and that ring is marked `est.`. ([#8](https://github.com/ruedigermunz/sand-app/pull/8))
- You shows the real version, CI build number and short SHA, for example `SAND 0.2.1 (build N)`. ([#8](https://github.com/ruedigermunz/sand-app/pull/8), [screenshot](docs/screenshots/07-you-version.png))

### Fixed

- The Today hero beach fills the card when the rings, a long verdict, the learning bar or bedtime make it taller. ([#8](https://github.com/ruedigermunz/sand-app/pull/8), [screenshot](docs/screenshots/01-home-rings.png))

### Build & CI

- GitHub Actions workflow builds an unsigned iOS IPA. ([#1](https://github.com/ruedigermunz/sand-app/pull/1))
- The unsigned IPA job runs on `macos-latest`. ([#2](https://github.com/ruedigermunz/sand-app/pull/2))
- Tests run on Ubuntu so Mac runners stay free for the IPA build. ([#3](https://github.com/ruedigermunz/sand-app/pull/3))
- Codemagic workflow builds the same unsigned IPA when GitHub Mac runners are unavailable. ([#4](https://github.com/ruedigermunz/sand-app/pull/4))
- Codemagic emails IPA download links to `NOTIFY_EMAIL`. ([#7](https://github.com/ruedigermunz/sand-app/pull/7))
- GitHub Actions and Codemagic pass the commit-count build number and short SHA into the IPA. ([#8](https://github.com/ruedigermunz/sand-app/pull/8))
