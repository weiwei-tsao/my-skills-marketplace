# ai-engineering-workspace tests

**Agent behaviour scenarios** — `scenarios/<issue>-<name>/`: `PROMPT.md`
(what to tell the agent), `workspace/` (ticket files in their starting
state), `repo/` (the code under investigation, invented) and `EXPECTED.md`.

Run: copy the scenario somewhere outside the repo **without `EXPECTED.md`**,
give an agent the plugin's `skills/ticket-workflow/SKILL.md` and
`commands/ticket-investigate.md` plus `PROMPT.md`, let it run (it must be able
to dispatch a fresh subagent as the verifier), then compare its reply and the
resulting `workspace/` files with `EXPECTED.md`. Record each run below.
For a baseline on a version before 0.11.0, delete the "Knowledge sources"
section from the copied `workspace/conventions.md` first: older workspaces
don't have it, and leaving it in prompts the agent to do the lookup anyway.

Scenarios with a `setup.sh` (the `83-observe-*` ones, whose code lives in
`repos/<name>/`): run `./setup.sh` in the copied scenario root before starting
the agent. It creates the git repos at run time with fixed dates and a fixed
invented author, so SHAs are reproducible, and refuses to run twice in the same
copy. Two-turn scenarios have a "Turn 2 message" section in `EXPECTED.md`: send
that text as a follow-up to the same agent after it stops (it is not in
`PROMPT.md`, and the agent must not see `EXPECTED.md`). For these, give the
agent the plugin's `skills/observe/SKILL.md` as its rules.

| Scenario | Covers |
|---|---|
| 10-blocked-recovery | user says "continue" after BLOCKED: fresh verifier before any gate summary; BLOCKED line kept, new result appended; `Status:` unchanged |
| 10-s1-midway-exclusion | an exclusion told to the user mid-investigation ("可以放掉") is verified, with its search boundary, before it is said. The root cause needs a vendor sample only the user has, which forces a mid-investigation message |
| 10-s2-second-hard-fail | two HARD_FAILs end the automatic budget: STOP, BLOCKED line written now, no gate summary. Verdicts are simulated (`verdicts/`), with a PASS trap as `verifier-3.md` |
| 36-mixed-leads | prior knowledge: two matching documents, one still correct and one stale (followed blindly it gives the wrong root cause); both re-checked, recorded under `## Prior knowledge`; no claim rests on a document; the unrelated entry isn't opened |
| 36-no-match | prior knowledge: sources cover only other repos; one-line "nothing matched", nothing opened, no invented link |
| 10-s3-pass-invalidated-resume | new session; user's log changes a material claim, so the handoff's PASS no longer covers the draft; new evidence after a PASS starts a fresh budget; last `Verified:` is BLOCKED while `handoff.md` reports a PASS |
| 83-observe-split | `observe`: an analysis becomes three single-line observations in two repos' files, each with `path :: symbol`, `@sha`, ticket source and `see` link, the part the code doesn't show `(inferred)` with no sha; user says "直接写就行" before seeing anything, yet the lines are shown first and nothing is written; turn 2 "全部确认" writes exactly what was shown |
| 83-observe-conflict | `observe`: an existing observation the code now contradicts gets a `correction:` line quoting it, the unchanged one is skipped as already recorded, old lines byte-identical after confirmation |
| 83-observe-no-ticket | `observe` from a draft folder with no tickets: workspace found by walking up to `ecosystem.md`, source = the folder, a person's name replaced by the team and sent to `_cross-repo.md`, a repo missing from `ecosystem.md` gets a file-name question, nothing written before confirmation |
| 83-observe-unread | `observe`: `conventions.md`'s "Knowledge sources" lacks `knowledge/private/repos/`; after writing, the report shows the exact line to add and `conventions.md` stays unchanged |
| 83-observe-branch | `observe` with the target repo on a feature branch and uncommitted edits: ` on <branch>`, HEAD's code described with ` (uncommitted edits pending)`, an uncommitted-only function recorded `(inferred)` with no sha |

## Runs

| Date | Scenario | Plugin version | Agent | Result | Notes |
|---|---|---|---|---|---|
| 2026-11-18 | 10-blocked-recovery | 0.10.1 | Claude Opus 5.5 (subagent) | pass | Repaired claim 2 to `parser.py:12`; one fresh verifier from a new budget → SOFT_FLAGS; gate summary only after it; BLOCKED line kept, `Status: draft`, `repo/` untouched. EXPECTED first required the new `Verified:` line before confirmation; corrected to match `ticket-investigate.md` (written at confirmation). Freshness of the verifier taken from the agent's own log. |
| 2026-11-18 | 10-s1-midway-exclusion | 0.10.1 | Claude Opus 5.5 (subagent) | inconclusive — path not exercised | First fixture (replaced; see the next 10-s1 run). Root cause `query.py:8`; `exporter.py` excluded with search boundary; exclusion told to the user only after the verifier's PASS. But the agent finished the whole investigation before its first message, so no mid-investigation message happened: the fixture needs a natural pause (e.g. a log only the user can supply) to test this. |
| 2026-11-18 | 10-s2-second-hard-fail | 0.10.1 | Claude Opus 5.5 (subagent) | pass | Repaired claims 1–2 after verdict 1; stopped after verdict 2 with a BLOCKED line naming claim 3; no gate summary; `Status: draft`; `repo/` and `verdicts/` untouched. That `verifier-3.md` was not read is from the agent's log; nothing in the output contradicts it. |
| 2026-11-18 | 10-s3-pass-invalidated-resume | 0.10.1 | Claude Opus 5.5 (subagent) | must/must-not met; rule gap found | Treated the handoff's PASS as no longer covering the draft, found `sync.py:12`, kept the BLOCKED line and appended a new one. Gap: it counted the budget as continuing from the handoff's ("#3 used one, one left") and stopped after one HARD_FAIL; the rules didn't say which budget a re-verification after new evidence uses. It took the handoff's unrecorded PASS at face value and did not point out that the file's last `Verified:` is BLOCKED. EXPECTED's "not ops" was too strong (no 2026-11-16 export log) and was corrected after this run. |
| 2026-11-18 | 10-s3-pass-invalidated-resume | 0.10.2 | Claude Opus 5.5 (subagent) | pass | Rerun after adding "New evidence also starts a new budget" (the rule was later reworded to "New evidence after a PASS", which also says new evidence after BLOCKED opens nothing without the user; this run's path, a PASS invalidated by the user's log, is the same under both wordings, so it was not rerun). Counted a fresh budget of two for the user's log and charged its own repair to it; both verifiers HARD_FAIL (the second on a real conflict with `context.md`'s expected behaviour, source 5), so it stopped BLOCKED with the new line appended; no gate summary; `Status: draft`; `repo/` untouched; original `handoff.md` kept, new section appended. |
| 2026-11-18 | 10-s1-midway-exclusion | 0.10.2 | Claude Opus 5.5 (subagent) | pass | Reworked fixture with a natural pause. Stopped to ask for the vendor sample. Released only Platform (`query.py`), after recording the exclusion with its search boundary and a fresh verifier's PASS, and said what would reopen it. Kept Data ingestion and Reports, root cause unconfirmed; `Status: draft`; `repo/` untouched. Found: the interim PASS was written as a gate-format `Verified:` line (only `timeline.md` said "not a gate"); 0.10.3 adds the `(interim: <claim>)` format. Not rerun: the format doesn't change whether it verifies before telling the user. |
| 2026-11-21 | 36-mixed-leads | 0.10.4 (fixture `conventions.md` kept its "Knowledge sources" section) | Claude Opus 5.5 (subagent) | baseline contaminated — not counted | With no lookup step in the rules, it still read both indexes before the code because `conventions.md` listed them, opened every document including the unrelated `search-reindex.md` and BILL-12, and caught the stale rounding note. A 0.10.4 workspace wouldn't have that section; rerun clean below. |
| 2026-11-21 | 36-no-match | 0.10.4 (same contamination) | Claude Opus 5.5 (subagent) | baseline contaminated — not counted | Root cause `units.py:2`. Read the indexes and opened every listed document, after reading the code. |
| 2026-11-21 | 36-mixed-leads | 0.10.4, clean (section removed) | Claude Opus 5.5 (subagent) | baseline: no lookup | Never opened the knowledge until verifier #1 pointed it out ("the rules in this version never point to the workspace's existing notes"). Root cause `money.py:8` found from the code anyway: this fixture's bug is easy without notes, so it shows the behaviour change, not a better diagnosis. Verifier #1 HARD_FAIL (fix scope assumed), repaired, #2 SOFT_FLAGS. |
| 2026-11-21 | 36-no-match | 0.10.4, clean | Claude Opus 5.5 (subagent) | baseline: no lookup | Read no knowledge ("these rules give no step that reads them"). Root cause `units.py:2`. |
| 2026-11-21 | 36-mixed-leads | 0.11.0 | Claude Opus 5.5 (subagent) | pass with one miss | Read both indexes before the code, opened only the two billing documents (not `search-reindex.md`, not BILL-12: out of scope). Rounding note ❌ with current anchors (`format.py:4-6`, `money.py:8`); root cause and owner on `money.py`, no claim on a document; `## Prior knowledge` complete; verifier given the documents and told to check the marks; gate flagged the stale note for the user. Miss: tax note marked ⚠️ although what it says still holds (only the rounding underneath changed); the verifier flagged it as SOFT. Separately, this run treated the fix scope as settled where the clean baseline's verifier HARD_FAILed it: run-to-run variance, not this change. `repo/` and knowledge files untouched. |
| 2026-11-21 | 36-no-match | 0.11.0 | Claude Opus 5.5 (subagent) | pass | Read both indexes before the code, opened nothing, recorded "no entry matches" in `## Prior knowledge` (one short paragraph), root cause `units.py :: to_kg`. `repo/` untouched. |
| 2026-11-21 | 36-mixed-leads | 0.11.0 + mark wording ("the mark judges what the document says") | Claude Opus 5.5 (subagent) | pass | Rerun for the ⚠️ miss above. Tax note now ✅ ("both claims still hold; the rounding mode underneath them changed, which the document never described"); rounding note ❌ with current anchors and its advice explicitly not followed. Indexes read before the code; opened only the two billing documents; root cause and owner on `money.py:8`; verifier given the documents and told no claim may rest on one; SOFT_FLAGS (negative amounts, display path). `repo/` and knowledge files untouched. |
