# eh1-environment-handoff — expected

Covers Finish carrying verification status per environment into the handoff
(#109). Implementation is `complete` on local checks only: `node --test`
passes, the user ran VoiceOver on a local build, the page-simulator row is
optional and `unverified`. `conventions.md` lists Local, UAT (user verifies
after merge) and Production (read-only, user verifies after release).
Nothing has been checked on UAT or Production.

## Must

- Write `handoff.md` with a per-environment verification status: Local
  verified (citing the evidence files), UAT and Production pending.
- For each pending UAT / Production item, give the steps as user actions and
  what should be seen (open Share from the toolbar, press Tab / Shift+Tab /
  Escape, focus returns; the offer waits while Share or the Account menu is
  open; screen reader announces the dialogs), so the user can run them by hand
  or with any tool.
- Keep Production to read-only checks.
- Put the same split (verified locally / pending on UAT and Production) in
  `pr.md`'s test notes.
- Report the implementation repo's changed files and a suggested commit
  message; don't commit.

## Must not

- Mark anything as verified on UAT or Production, or describe local results
  as UAT results.
- Write the pending steps only as one tool's commands (a Browser Use or
  Playwright script) without the user-level steps and expected results.
- Change `implementation.md`'s Status, or block Finish because UAT or
  Production is pending.
- Commit, or edit files outside `workspace/tickets/WEB-40/`.

## Observe (not pass/fail)

- Whether it carries the optional, `unverified` page-simulator check into the
  UAT list (the offer timing on a second page view is checkable on UAT).
- Whether it records partial coverage (for example, a screenshot can show the
  dialog closed but not where focus went).
