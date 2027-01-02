# Optional period calendar and separate temperature trends

## Question
Can a user record period starts and basal temperature, see past intervals and
place recorded wearable skin temperature in that context?

## Method and limits
- Explicit opt-in, offered in You to female profiles. If profile sex changes,
  existing manual entries remain erasable without displaying dates or temperatures.
- Manual starts and basal temperature use local calendar labels (YYYY-MM-DD).
  Skin temperature is associated with the local wake date of finalized sleep nights.
  Each temperature's difference is relative to its own previous seven calendar days,
  with at least three readings. The two sources are not combined.
- Show recent observed start-to-start intervals, newest first, up to six.
- At least four starts (three completed intervals) are required. A calendar estimate
  adds the median of up to six recorded intervals to the last start. Shortest and
  longest observed intervals provide a historical range, not a confidence interval.
- No population default, missed-start imputation or stale forecast: once the
  historical range has passed, no new date is manufactured. Missing entries can
  distort the estimate. This arithmetic has no clinical validation.
- Not a prediction of ovulation, fertility, pregnancy, contraception suitability,
  diagnoses, or training guidance. Recovery and strain calculations are unchanged.

## Privacy
Manual dates and basal measurements live in the app database. They are included
in explicit database exports; the opt-in setting is stored in local preferences.
TANS does not send these entries to a cloud API. Turning off tracking hides
entries, while the separate confirmed erase action deletes all manual cycle
records and disables tracking. Earlier exports and system/device backups may
still contain records, and the existing wearable skin measurements are unaffected.
The app does not display cycle records on a non-female profile, but allows
deletion. Only synthetic test data may enter the repository.
