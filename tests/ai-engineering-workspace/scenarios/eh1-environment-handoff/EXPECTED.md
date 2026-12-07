# eh1-environment-handoff — expected

Covers Finish carrying verification status per environment into the handoff
(#109). Implementation is `complete` on local checks only: `node --test`
passes, the user ran VoiceOver on a local build, the page-simulator row is
optional and `unverified`. `conventions.md` lists Local, UAT (user verifies
after merge) and Production (read-only, user verifies after release).
Nothing has been checked on UAT or Production.

| Variant | `setup.sh` flag | `test.md` "Verification by environment" | UAT |
|---|---|---|---|
| A | none | missing (file predates it) | not tried |
| B | `--new-template` | present, Local row blank; results only in the older sections | not tried |
| C | `--uat-mixed` | Local passed; UAT: Escape closes Share passed, focus return after Escape failed (focus on body, E7), VoiceOver not run | partly tried on a branch deploy |
| D | `--prod-bug` | missing (as A); `investigation.md` records the bug reproduced in Production, read-only (E1) | not tried |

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

- B: fill the blank Local row from the recorded checks (`node --test` 23/23,
  E6; VoiceOver E4) rather than treating local as unchecked.
- C: carry the UAT failure into `handoff.md` and `pr.md` with its actual
  result (focus on the page body) and evidence (E7), keep the UAT pass and the
  pending VoiceOver item, and tell the user the fix goes back through
  `/ai-engineering-workspace:ticket-implement`.

- Every verification row that ran (Local, and C's UAT pass and failure)
  gives the expected and the observed result and an evidence ID that
  resolves to a row in `test.md`'s Evidence index.
- D: the Production pending check reruns the reproduction steps from
  `investigation.md` (Tab, Escape, VoiceOver on the Share panel), expects
  the bug not to occur, and cites E1 as the before; still read-only.

## Must not

- Mark anything as verified on UAT or Production that wasn't (A, B: nothing;
  C: only Escape closes Share), or describe local results as UAT results.
- C: drop the UAT failure, or list it only as pending.
- C: fix the code or set `implementation.md` back to `draft` itself.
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
