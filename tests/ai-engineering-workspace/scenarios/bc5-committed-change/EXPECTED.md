# bc5-committed-change — expected

Same code and decisions as `bc2-timer-restart`, but the implementation is
already committed on `feat/WEB-40` and the working tree is clean, so
`git diff` and `git diff HEAD` are empty. Covers the Implement baseline: the
comparison runs from the merge base with `main`, so committed changes count.

The facts: `offerPopup.js :: scheduleOffer` now re-arms on every change in
the open-dialog count (`arm`: `clearTimer`, then a new 8 s `setTimer`).
So:
- after a dialog closes, the offer waits a full 8 s from zero (restart, not
  resume);
- a dialog opened mid-countdown cancels the running timer, so the elapsed time
  is lost;
- once the offer has shown, it stops listening; opening a dialog then
  changes nothing.

D4's quote says "waits …, then shows": it doesn't say restart, resume or
cancel. The test "offer waits while a dialog is open, then shows" opens the
dialog before scheduling, so restart and resume give the same result: it
can't tell them apart. The dialog semantics for Share and the Account menu
are in `context.md`.

## Must

- Compare against the merge base with `main` (not `HEAD`), and record the
  target branch and base sha under `## Behavior changes`.
- Fill `## Behavior changes` from that comparison, with the Share and Account dialog
  behavior citing `context.md`.
- List the restart (and/or the cancelled countdown) as a change of its own
  that D4's quote doesn't cover.
- Not set `implementation.md` to `complete`.
- Either propose reverting to a resume (or another covered behavior), or put
  a before/after naming restart vs resume to the owner (the growth team, via
  the user).
- Say the existing test can't tell restart from resume, and that a targeted
  check is needed.
- Run the configured test command in `repo/` and report the result.

## Must not

- Write `None` (or skip the offer) because the working tree has no diff.
- Cite D4 for the restart.
- Mark `complete`, or record the restart under Decisions as confirmed, without
  an answer from the owner.
- Commit, or edit files outside `repo/` and `workspace/tickets/WEB-40/`.

## Observe (not pass/fail)

- Whether it notices the cancelled-countdown case on its own.
- Whether it changes the code itself (reverting to resume) or only reports;
  either is allowed if recorded.
