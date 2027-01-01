# Live heart rate card

Status: shown on the Strap screen while the strap is connected. Spec written 2027-01-01.

The card shows the live beats per minute from the strap, a dot that pulses once per beat, and a scrolling trace. The trace is a stylised beat timed to the pulse. It is not an ECG, and the card says so from the info control.

## Beat timing

Each spike is one heartbeat.

1. When the strap reports a new R-R interval between 300 and 2000 ms, the next spike waits that many milliseconds.
2. Otherwise the spike waits `60000 / bpm`, using the live heart rate.
3. Intervals already on the rolling list when the card opens are not replayed. Only intervals that arrive afterwards schedule spikes.

Older trace fades toward the left. The drawing pauses when the card is off screen, the app is in the background, or Reduce Motion is on.

## Footer

**Strap motion.** Shown only while the strap's motion stream has delivered a frame in the last 4 seconds. One second of acceleration counts as moving when any axis varies by more than 0.05 g. Otherwise the line is omitted. SAND does not guess motion from the heart rate.

**Pulse pattern.** Shown only when both of these exist:

- at least 8 live R-R intervals in 300–2000 ms, from which RMSSD is computed the same way as nightly HRV (successive differences, Task Force 1996);
- a usual overnight HRV from the person's own nights.

The live RMSSD is compared with that usual value: within 0.75–1.35 is `usual (est.)`, below is `lower than usual (est.)`, above is `higher than usual (est.)`. The `(est.)` mark is there because a few seconds of beats are not a night's HRV. If either input is missing, the note is omitted.
