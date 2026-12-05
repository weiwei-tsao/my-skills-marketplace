# <TICKET-ID> Test Plan

## Local checks

- [ ] `git status` checked before testing
- [ ] Typecheck
- [ ] Unit tests, if relevant
- [ ] Lint, if relevant
- [ ] Affected page/component checked locally, if possible

## Environment checks

<!-- One row per environment/surface that must be verified. Tool: what ran
     the check (read the environment's "Always read" entries in
     conventions.md before choosing). Control: for a check that something
     does NOT happen, what you saw happen without the condition, in the same
     environment and by the same trigger path. A check with no observed
     control stays unchecked and says `unverified`, why, and what would let
     it fire; it blocks `complete` unless the user accepts it (who, when). -->

| Environment / surface | Tool | Check | Control (negative checks) | Checked | Notes |
|---|---|---|---|---|---|
|  |  |  |  | [ ] |  |

## Trigger-scenario coverage

<!-- Only if investigation.md has a Trigger conditions section. Both tables
     are required — per-condition rows can each pass independently without
     ever combining the conditions, which proves nothing about the
     scenario (e.g. one test with only condition A active, another with
     only B active, neither reproducing an A-&&-B bug). -->

### Per-condition (boundary checks)

<!-- For each condition, confirm a test actually drives it to its
     triggering value — not a neutral/empty value that runs the code path
     without exercising the condition. A test that "saves twice" with an
     empty payload both times is not testing "second save with stale
     data"; it's a structural no-op. To show a condition is NECESSARY,
     flip only that condition to non-triggering while holding every other
     known condition in the scenario at its triggering value — flipping
     more than one at once means a non-reproduction can't tell you which
     condition mattered. -->

| Scenario | Condition | Test that drives it to the triggering value | Confirmed |
|---|---|---|---|
|  |  |  | [ ] |

### Full scenario (all conditions simultaneously)

<!-- One test per scenario that activates every condition in that scenario
     at once — the only test that can actually reproduce the bug. -->

| Scenario | Test that activates the complete conjunction | Confirmed |
|---|---|---|
|  |  | [ ] |

## Regression checks

- [ ] Existing behavior still works
- [ ] No new console/log errors
- [ ] No obvious visual regression
- [ ] No unrelated area affected

## Acceptance

| Person | Role | Status | Date | Notes |
|---|---|---|---|---|
|  |  | Pending |  |  |

## Production deploy check

- [ ] Accepted on staging
- [ ] Safe for production
- [ ] Deployed
- [ ] Ticket marked done
- [ ] Status update sent, if needed

## Evidence

<!-- Index of raw test output. Keep only what a reader needs inline; put
     longer output (logs, command output, screenshots) in
     tickets/<TICKET-ID>/evidence/ as E<n>-<short-name>.<ext> and add a row
     here. IDs are unique across the whole ticket (next unused E<n> in
     evidence/, shared with investigation.md); the File column is a
     ticket-relative path, e.g. evidence/E5-test-run.txt. Redact secrets and
     personal data, and say so in the row. -->

| ID | What it shows | How obtained (command, date, environment) | File |
|---|---|---|---|
|  |  |  |  |

## Supporting documents

<!-- Authored structured detail this document OWNS (deep-dive analysis,
     runbook, migration plan, ...) that has its own structure and can be
     read independently. Default is inline. Material facts, anchors, verdicts
     and current-state conclusions stay in THIS document; a link is not an
     anchor. Files live in tickets/<TICKET-ID>/supporting/, first line
     `Owner: test.md`; File is a ticket-relative path. A document owned by
     another core document is linked in prose, not listed here. Delete this
     section if there are none. -->

| Document | Purpose | File |
|---|---|---|
|  |  |  |

## Final test notes for PR

```text
- 
```
