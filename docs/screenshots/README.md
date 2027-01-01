# Screenshots

These pictures are the current fork UI, rendered on Linux with a Flutter widget test. There is no simulator and no strap. Every night, heart-rate sample and food row is synthetic demo data, not a real person.

| File | Screen |
|---|---|
| [01-home-rings.png](01-home-rings.png) | Today: beach hero, Strain / Recovery / Sleep rings |
| [02-home-rings-de.png](02-home-rings-de.png) | The same Today screen in German |
| [03-strap-live-hr.png](03-strap-live-hr.png) | Strap: live heart-rate trace and firmware |
| [04-nutrition-food-log.png](04-nutrition-food-log.png) | Nutrition: food log and + Food |
| [05-nutrition-scan-barcode.png](05-nutrition-scan-barcode.png) | Add food: Scan barcode entry (not the camera) |
| [06-data-spo2.png](06-data-spo2.png) | Data: overnight SpO2 estimate |
| [07-you-version.png](07-you-version.png) | You: `SAND 0.2.1 (build 684)` |
| [../../.github/assets/screen-today.png](../../.github/assets/screen-today.png) | README hero: Today with the beach card and score rings |
| [../../.github/assets/screen-sleep.png](../../.github/assets/screen-sleep.png) | README hero: Sleep, last night, stages, HRV and resting heart rate |
| [../../.github/assets/screen-hrv.png](../../.github/assets/screen-hrv.png) | README hero: HRV, last night against your normal, 21 nights |

The live heart-rate card is drawn from a fake connected strap state. The barcode camera itself is not captured: it needs the phone camera.

## Regenerate

Flutter 3.47 or later, from the repository root:

```bash
cd app
flutter test test/screenshots/ui_screenshots_test.dart
```

The test writes PNGs into this folder at 393×852 logical pixels, 3× (1179×2556). It also overwrites the three README heroes in `.github/assets/` at 506×1100. It lives in `app/test/screenshots/`, so `tools/check.sh` does not run it.

Geist, Geist Mono and the Phosphor icon fonts are loaded in the test so the text is real letters, not boxes.
