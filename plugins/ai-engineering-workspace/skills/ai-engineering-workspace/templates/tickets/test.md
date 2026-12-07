# <TICKET-ID> Test Plan

## Local checks

- [ ] `git status` checked before testing
- [ ] Typecheck
- [ ] Unit tests, if relevant
- [ ] Lint, if relevant
- [ ] Affected page/component checked locally, if possible

## Verification by environment

<!-- One row per check per environment, using this workspace's environment
     names (conventions.md): local, a staging or UAT, production. Every row
     has Expected; a row that ran also has Observed (what was actually seen,
     also when it passed) and Evidence. Status: Passed / Failed / Pending
     verification; when only part of the expected behavior is covered, split
     the row or say which part was verified and which is pending (a
     screenshot shows the dialog closed, not where focus went).
     Implement verifies locally. Acceptance planned from the start for
     after merge (UAT, production, by the user) is listed as Pending with
     its steps; it doesn't block `complete`, and Finish carries it into
     handoff.md and the PR notes. A check already planned as required
     stays in Environment checks under the required-check rules even if it
     can't run now. Keep failed items with their actual result and
     evidence; Finish carries them too. Steps and expected
     results are what a user does and sees, not one tool's commands. For a
     check outside local, record page or URL, time, build or version and
     tool, and link evidence the team can open. -->

| Environment (URL, build, time, tool) | Check: steps as user actions | Expected | Observed | Status | Evidence |
|---|---|---|---|---|---|
| local |  |  |  |  |  |

## Environment checks

<!-- One row per check of an environment/surface. Tool: what ran it (read the
     environment's "Always read" entries in conventions.md before choosing).
     For: the confirmed requirement or Decisions entry it verifies (required),
     or `optional`. Each confirmed requirement and each Decisions entry that
     sets behavior needs at least one required row; a further check of
     something already covered may be optional. Can fail: what shows the
     check could have failed: for "X doesn't happen", X seen happening
     without the condition in the same environment by the same trigger path;
     otherwise a known-bad version or input that made it fail; where that
     would mean changing live or shared state, the bad case reasoned through
     (say "reasoned"). Result: passed / failed / `unverified` (why, and what
     would let it fail) / decorative (accepted the known-bad input).
     A required row that failed or is decorative always blocks `complete`.
     A required row that is missing or `unverified` blocks too, unless the
     user accepted it as unverified: write "accepted by <who>, <date>" and
     add a timeline.md row. A row whose case the user deferred is marked
     "deferred by <who>, <date>" and no longer blocks; split a row that also
     covers cases still in scope. A row for a Decisions entry that was later
     superseded is marked "superseded by <entry>", kept, and no longer
     counts; the superseding entry gets its own required row. A result from anywhere other than the
     planned Environment / Tool is a substitute: keep the planned row and note
     the substitute's evidence; it counts only after "substitute agreed by
     <who>, <date>". Optional rows are recorded as they went and don't block;
     a decorative one counts as no evidence. -->

| Environment / surface | Tool | Check | For | Can fail (how shown) | Result | Notes |
|---|---|---|---|---|---|---|
|  |  |  |  |  |  |  |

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
     personal data, and say so in the row. Screenshots, recordings, traces
     and anything others need to open go where conventions.md's "Stages /
     acceptance" says the team can open them; File is then that link, and
     the row still gets an E<n>. For a browser check, How obtained gives
     page or URL, time, build or version and tool. -->

| ID | What it shows | How obtained (command or tool, date, environment, URL, build) | File or team link |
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
