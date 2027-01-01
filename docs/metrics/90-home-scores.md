# Home scores: Strain, Recovery, Sleep

Status: estimate, shown on Today as three rings. Spec written with the rings (2027-01-01).

The three rings use methods from OpenStrap analytics (https://github.com/OpenStrap/analytics, AGPL-3.0), ported onto the night summaries and daily impulse SAND already stores. They are not WHOOP's proprietary scores.

Each ring is 0–100 %. An empty ring with `--` means there is not enough data.

## Recovery

**Question:** how well did the body bounce back overnight, compared with this person's own normal?

**Value:** OpenStrap `readinessComposite` (`lib/src/onehz/wellness/readiness_composite.dart`).

Each input is robustly z-scored against its own trailing baseline (median + MAD × 1.4826), sign-oriented so positive means better readiness, then combined with disclosed weights: autonomic HRV+RHR 0.70 (mean of their oriented z), breathing 0.20, skin temperature 0.10. Missing inputs drop out and the remaining weights renormalise. The composite z maps to 0–100 with `100 / (1 + exp(−z))`.

A score needs at least two inputs, each with 14 earlier nights. Otherwise the ring is empty.

Inputs come from SAND's stored nights: ln RMSSD, resting heart rate, breathing rate, and settled skin temperature when the strap recorded it.

## Sleep

**Question:** did last night's sleep meet the need?

**Value:** OpenStrap `sleepPerformance`: `(sleepSec / needSec) * 100`, clamped to 0–100.

Need is SAND's learned baseline once it exists, otherwise 8 h.

The ring is empty when there is no night.

## Strain

**Question:** how much cardiovascular load has the day taken so far?

**Value:** OpenStrap `strainFromNetTrimp`:

```
u = min(1, net / 400)
strain = 21 · ln(1 + u·14) / ln(15)
```

SAND's daily Banister impulse is the net-TRIMP stand-in: the per-second impulse SAND already stores sums to the same daily TRIMP OpenStrap builds from per-minute heart rate. The Today tank does not keep that per-minute series, so the quiet-waking subtraction in OpenStrap's full `strainScoreFromSeries` is not re-run here. Seconds below 30 % of heart-rate reserve already add no SAND impulse.

Ring percent = strain / 21 · 100.

The ring is empty when the day has no measured impulse. A measured rest day with impulse 0 shows 0 %.

## Display

Today shows Strain (orange), Recovery (green) and Sleep (indigo) as small rings at the top of the tide window card. The verdict sentence and Reserve bar sit below them. The existing Reserve window stays below.
