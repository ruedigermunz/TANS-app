# Changelog

Fork notes: This fork of [rohit0709/sand-app](https://github.com/rohit0709/sand-app) is built unsigned via Codemagic and GitHub Actions, then sideloaded.

All notable changes in this fork are listed here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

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
