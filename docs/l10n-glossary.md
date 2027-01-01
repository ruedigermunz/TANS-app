# Localization glossary

TANS follows the iPhone language: German when the device language is German, otherwise English. Copy uses informal **du**, short sentences, and the same calm tone as the English app.

WHOOP terms follow WHOOP’s official German wording. TANS’s own metrics keep a distinct German name so they are not confused with WHOOP Strain or Recovery.

## WHOOP terms

Verified on 1 January 2027.

| English in TANS | German | Decision | Sources |
|---|---|---|---|
| Strain | Belastung | WHOOP’s German membership and App Store copy use Belastung / Belastungswert, not the English word Strain. | [join.whoop.com/de/de](https://join.whoop.com/de/de/) (“Einblicke in Schlaf, Belastung und Erholung”, “Werte zu Schlaf, Belastung und Erholung”); [WHOOP App Store DE](https://apps.apple.com/de/app/whoop/id933944389) (“Belastungsanalyse”, “Belastungswert”, “Belastungsziel”) |
| Recovery | Erholung | Official German Recovery article title is “WHOOP Erholung”; the score is Erholungswert. | [support.whoop.com WHOOP-Recovery?language=de](https://support.whoop.com/s/article/WHOOP-Recovery?language=de); App Store DE (“Erholungsanalyse”, “Erholungswert”) |
| Sleep | Schlaf | Unchanged; WHOOP German uses Schlaf throughout. | [support.whoop.com WHOOP-Sleep?language=de](https://support.whoop.com/s/article/WHOOP-Sleep?language=de); join.whoop.com/de/de |
| Sleep performance | Schlafleistung | WHOOP German sleep article. | WHOOP-Sleep?language=de |
| Sleep need | Schlafbedarf | WHOOP German sleep article. | WHOOP-Sleep?language=de |
| Sleep debt | Schlafdefizit | WHOOP German sleep article. | WHOOP-Sleep?language=de |
| Sleep consistency | Schlafkonsistenz | WHOOP German sleep article. | WHOOP-Sleep?language=de |
| Sleep efficiency | Schlafeffizienz | WHOOP German sleep article. | WHOOP-Sleep?language=de |
| HRV | HFV | WHOOP German support uses HFV (Herzfrequenzvariabilität), not the English abbreviation HRV. Short labels use HFV. | [HFV article, language=de](https://support.whoop.com/s/article/Heart-Rate-Variability-HRV-Insights-WHOOP-Metrics?language=de); Recovery article lists “HFV (Herzfrequenzvariabilität)” |
| Resting heart rate | Ruheherzfrequenz | WHOOP German uses Ruheherzfrequenz / RHF, not Ruhepuls. | Recovery article (“RHF (Ruheherzfrequenz)”); App Store DE (“Ruheherzfrequenz”) |
| Respiratory rate / breathing | Atemfrequenz | WHOOP German Recovery article (AF / Atemfrequenz). | WHOOP-Recovery?language=de |
| Skin temperature | Hauttemperatur | WHOOP German Recovery article. | WHOOP-Recovery?language=de |
| SpO2 | SpO₂ | WHOOP German Recovery article: “SpO₂ (Sauerstoffsättigung)”. | WHOOP-Recovery?language=de |
| Heart rate zones | Herzfrequenzzonen | WHOOP German membership page. | join.whoop.com/de/de |
| Strap / band | Band | WHOOP German shop copy uses Band (CoreKnit-Band, SuperKnit-Band). | join.whoop.com/de/de |
| Padel | Padel | WHOOP German activity list. | [List of WHOOP Activities, language=de](https://support.whoop.com/s/article/List-of-WHOOP-Activities?language=de) |
| Spinning | Spinning | WHOOP German activity list (English list: Spin). | same |
| Table tennis | Tischtennis | WHOOP German activity list: Tischtennis / Pingpong. TANS uses Tischtennis. | same |

### Notes on sources

- `https://www.whoop.com/de-de/` returned 404. The German storefront that loaded is [join.whoop.com/de/de](https://join.whoop.com/de/de/). `https://www.whoop.com/de/` and `https://www.whoop.com/de/de/` served the English homepage.
- `de.support.whoop.com` article pages returned a CSS error shell. The same articles were read on `support.whoop.com` with `?language=de`.
- The German Strain support article currently titles the metric **Sforzo** and mixes Sforzo with Belastung. That wording does not match WHOOP’s German membership page or App Store listing, which use Belastung. TANS follows Belastung.
- Ruhepuls appears in third-party reviews, not in WHOOP’s German Recovery or App Store copy. TANS uses Ruheherzfrequenz.
- HRV as an English abbreviation is not what WHOOP German support uses; TANS uses HFV.

## TANS terms

These are TANS names, not WHOOP metrics. They stay distinct from Belastung and Erholung.

| English | German | Decision |
|---|---|---|
| Reserve | Reserve | Already a German word and the product name of the metric. Kept. |
| Load | Last | TANS’s day load, separate from WHOOP Belastung. “Last” is the training-load word and stays short on tiles. |
| Overnight refill | Auffüllen über Nacht | Describes the night giving Reserve back. |
| tide window | Gezeitenfenster | The Today hero card. “Tide window” is internal geometry; if the phrase appears in the UI it is Gezeitenfenster. |
| Learning / still learning | lernt noch | Calm, short. |
| Pair your strap | Band koppeln | Matches Band. |
| Today / Sleep / Activity / Nutrition / Data | Heute / Schlaf / Aktivität / Ernährung / Daten | Tab labels. |
| You | Du | Profile entry. |

## Formats (de_DE)

- Thousands: `1.450 kcal`
- Decimal comma: `3,1`
- Long date: `Freitag, 1. Januar`
- Units stay SI in German: kg, km, kcal, HFV in ms, heart rate in bpm unless a screen already spells the unit out.
