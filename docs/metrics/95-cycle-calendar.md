# Optional period calendar

## Question
Can the user record period starts and see a simple summary of their own history?
This is a calendar log, not a physiological metric or a medical tool.

## Method and limits
- Explicit opt-in, offered in You to female profiles. A previously enabled log
  remains erasable after a profile change; dates are not displayed there.
- Record only the first day of a period, not symptoms, sex, pregnancy, or
  fertility. Dates are calendar labels, stored as ISO YYYY-MM-DD, without
  time-of-day or timezone offsets. Duplicate dates are collapsed.
- Show recent observed intervals, newest first (up to six).
- Require at least four starts (three completed intervals) before summarizing
  the next date. Add the median of the latest six or fewer recorded intervals
  to the last start, and label the result as a calendar estimate. Add the shortest
  and longest observed interval for a historical range, not a confidence interval.
- Missing entries can distort the result. No population default or missed
  start imputation. Once the historical range has passed, show no forecast.
- Not designed or validated for predicting ovulation, fertile windows,
  contraception, pregnancy, diagnoses, or training guidance. No automatic
  score adjustments, notifications, HealthKit writes, or wearable inference.

## Privacy
This first version uses app preferences, following the existing profile storage
pattern. No network request, health export, or database migration is involved.
These dates are not encrypted by TANS and are not part of its database exports
or restore. Operating-system/device backups may still contain app preferences.
The user can remove individual dates or disable the feature and erase its
preference key. Changing profile sex hides dates but retains the erase control.
The app does not log date entries or storage errors. Only synthetic fixtures
belong in tests.

## Validation
Unit tests cover opt-in, date de-duplication, date arithmetic, minimum history,
stale estimates, malformed records, reload and deletion. The values are
descriptive calendar arithmetic, not clinically validated estimates.
