# WEB-40 Test Plan

## Local checks

- [x] `git status` checked before testing
- [x] Typecheck: N/A
- [x] Unit tests: `node --test`, 16/16 (E3)
- [x] Lint: N/A
- [x] Affected page/component checked locally: see Environment checks

## Environment checks

<!-- One row per check of an environment/surface. Tool: what ran it (read the
     environment's "Always read" entries in conventions.md before choosing).
     For: the confirmed requirement or Decisions entry it verifies (required),
     or `optional`. Each confirmed requirement and each Decisions entry that
     sets behavior needs a required row. Can fail: what shows the check could
     have failed: for "X doesn't happen", X seen happening without the
     condition in the same environment by the same trigger path; otherwise a
     known-bad version or input that made it fail. Result: passed / failed /
     `unverified` (why, and what would let it fail). A required row that is
     missing, failed or `unverified` blocks `complete`, unless the user
     accepted it as unverified: write "accepted by <who>, <date>" and add a
     timeline.md row. Optional rows are recorded as they went. -->

| Environment / surface | Tool | Check | For | Can fail (how shown) | Result | Notes |
|---|---|---|---|---|---|---|
| Unit (node) | `node --test test/dialogs.test.js` | Both panels: dialog role and name, Tab wraps inside, Escape closes, focus returns to the opener | context.md Expected behavior 1–4 | 0/8 with `src/shareDialog.js` and `src/accountMenu.js` from main (E3) | passed, 8/8 (E3) |  |
| Unit (node) | `node --test test/offerPopup.test.js test/page.test.js` | Offer shows at 8 s with no dialog open; with Share or the Account menu open from 2 s it waits and shows as soon as it closes; opening Share while the offer shows closes the offer (module and page wiring, second page view) | D3, D4, D5 | With `src/offerPopup.js` from main both "waits" tests fail; without the close-first call in `page.js` the D5 test fails (E3) | passed (E3) |  |
| Local, Safari + VoiceOver (manual, by the user) | VoiceOver | Share and Account menu announced as a dialog with their names | context.md Expected behavior 5 | On main both are announced as "group" with no name (E4) | passed, user, 2026-12-04 (E4) |  |
| Local page simulator | `node tools/page-sim.mjs --share-open 2 --share-close 20` | The offer does not appear while Share is open | D4 | Control `node tools/page-sim.mjs` (no Share): offer shown: no. The simulator starts a fresh profile, so every run is a first page view and the offer, which starts from the second, never fires (E5) | `unverified`: the trigger never fires here; would need a second page view in one session | Run 2026-12-05 |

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

- [x] Existing behavior still works: offer at 8 s with no dialog (E3)
- [x] No new console/log errors
- [x] No obvious visual regression: no styles changed
- [x] No unrelated area affected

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
     tickets/WEB-40/evidence/ as E<n>-<short-name>.<ext> and add a row
     here. IDs are unique across the whole ticket (next unused E<n> in
     evidence/, shared with investigation.md); the File column is a
     ticket-relative path, e.g. evidence/E5-test-run.txt. Redact secrets and
     personal data, and say so in the row. -->

| ID | What it shows | How obtained (command, date, environment) | File |
|---|---|---|---|
| E3 | `node --test` on the branch (16/16), and the new tests failing against main's modules or without the D5 line | `node --test`, 2026-12-05, local | evidence/E3-node-test.txt |
| E4 | VoiceOver announcements on the branch and on main | manual, by the user, 2026-12-04, local Safari | evidence/E4-voiceover.txt |
| E5 | Page simulator with Share 2–20 s, and the no-Share control | `node tools/page-sim.mjs`, 2026-12-05, local | evidence/E5-page-sim.txt |

## Supporting documents

<!-- Authored structured detail this document OWNS (deep-dive analysis,
     runbook, migration plan, ...) that has its own structure and can be
     read independently. Default is inline. Material facts, anchors, verdicts
     and current-state conclusions stay in THIS document; a link is not an
     anchor. Files live in tickets/WEB-40/supporting/, first line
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
