# Main protection: installation and verification

The checked-in `main-ruleset.json` is an importable GitHub ruleset, not an active setting by itself. Use repository **Settings → Rules → Rulesets → New ruleset → Import a ruleset** (repository admin access required). Review the preview; target only `refs/heads/main`, apply Active enforcement, and retain the empty bypass list.

The eight required contexts match the current Ubuntu Tests workflow jobs: `static-analysis`, `app-screens-light`, `app-screens-other`, `app-unit-widget`, `metrics`, `store`, `strap`, `importers`. Verify their exact names against an actual completed Tests run before activation, and again after renaming or splitting CI jobs. The separate aggregate `check` job remains in the workflow for compatibility; this ruleset directly requires each of the eight constituent jobs.

After activating, verify in the repository's ruleset interface that direct pushes, force pushes and branch deletion are blocked, PRs require resolved review threads and the branch is up to date with all eight checks passing. Do not try a destructive test on main; use a normal PR and inspect its merge status. If checks remain expected but absent, compare their exact names and workflow trigger with a recent run, correcting the configuration rather than bypassing required checks.

The IPA workflow is manual-only and is deliberately **not** a required check. Codemagic and firmware changes are not part of this policy. The checked-in ruleset does not prove protection is active on GitHub; verify the effective repository settings explicitly.
