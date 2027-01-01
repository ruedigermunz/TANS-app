# Home scores: Strain, Recovery, Sleep

Status: shown on Today as three rings. Spec updated 2027-01-01.

The rings show SAND's own readings wherever those exist, so Today matches the detail screens. OpenStrap analytics (https://github.com/OpenStrap/analytics, AGPL-3.0) is used only when SAND has no value. An estimated ring is drawn lighter and labelled `est.`. An empty ring with `--` means there is not enough data.

Tapping a ring opens the matching SAND screen: Load, the overnight refill, or the night.

## Recovery

**SAND value:** the morning Reserve score (`MorningLevel.score`, 0–100) once it exists. That score already uses imported WHOOP or NOOP nights the way Reserve does.

**Fallback:** OpenStrap `readinessComposite`, marked estimated. It needs at least two inputs, each with 14 earlier nights. Otherwise the ring is empty.

While Reserve is still learning (fewer than 7 baseline nights), the SAND score is absent and the fallback applies only if those 14 nights exist.

## Strain

**SAND value:** Load points (`loadPoints`), the same number as the Load screen.

**Ring percent:** `min(100, Load / 25 × 100)`. The Load screen's scale is an easy day of 1–3 points and a hard training day of 10–25, so 25 points fills the ring.

**Fallback:** OpenStrap `strainFromNetTrimp` on the day's impulse, marked estimated, only when Load is missing.

A measured rest day with Load 0 shows 0 %.

## Sleep

**SAND value:** `SleepNeed.lastNightPerformance`, time asleep ÷ learned baseline need, capped at 100 %. This is the same figure as the Sleep tab.

**Fallback:** OpenStrap `sleepPerformance` against the 8 h default, marked estimated, only while the need is still being learned. The ring is empty when there is no night.

## Display

Today shows Strain (orange), Recovery (green) and Sleep (indigo) as small rings at the top of the tide window card. The verdict sentence and Reserve bar sit below them.
