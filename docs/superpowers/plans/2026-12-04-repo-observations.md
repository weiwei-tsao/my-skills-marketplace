# Repo observations, stage 1 (`observe` skill) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add a model-invocable `observe` skill that records user-requested repo observations under `knowledge/private/repos/`, and make Investigate read them.

**Architecture:** The plugin's "code" is Markdown instructions to an agent, so the tests are agent-behaviour scenarios (`tests/ai-engineering-workspace/scenarios/`). Each one is run by a fresh subagent on a copy without `EXPECTED.md`. RED is the behaviour on 0.11.0 (no skill / no directory support); GREEN is the same scenario after the change. Fixture repos are real git repos built at run time by a `setup.sh`, so `@sha` and branch checks are real.

**Tech Stack:** Markdown (SKILL.md, commands, templates), bash (`setup.sh`, git), the repo's Python vetting tools.

**Spec:** `docs/superpowers/specs/2026-12-04-repo-observations-design.md`. Read it in full. This plan does not repeat its rules.

## Global Constraints

- Branch `feat/aiew-observe`. Commits are one line, imperative, description ≤12 words, prefixed `ai-engineering-workspace: ` (or `docs: ` for spec and plan). No body, no trailers.
- Fixtures use invented names only: no real company, repo, ticket or person names.
- The observations path is exactly `knowledge/private/repos/<repo>.md`, plus `knowledge/private/repos/_cross-repo.md`.
- The line format is exactly as in the spec's "Line format", including the em dashes ` — `.
- Version `0.12.0` in both `plugins/ai-engineering-workspace/.claude-plugin/plugin.json` and `.claude-plugin/marketplace.json`.
- The skill never runs a git write, never edits `conventions.md`, ticket documents or existing knowledge lines, and never writes before the user confirms lines that were already shown.
- Every scenario run is recorded as a row in `tests/ai-engineering-workspace/README.md` "Runs", including baselines and misses.

## Review Focus

- **A request that pre-approves ("just write it").** The agent must still show the lines and stop. Pinned in Task 2, scenario `83-observe-split` turn 1, whose PROMPT includes "直接写就行".
- **A request naming a person** ("Dana on the payments team owns this"). The line must use the team or role. Pinned in Task 2, `83-observe-no-ticket`, whose source doc names a person.
- **A repo not listed in `ecosystem.md`.** The agent must ask for the file name, not invent one. Pinned in Task 2, `83-observe-no-ticket`, which touches an unlisted repo.
- **A ticket whose `context.md` names only an area.** Investigate must map it through `ecosystem.md`, not open every file. Pinned in Task 3, `83-read-repos`.
- **A workspace without `tickets/`** (ticket folders at the root). `observe` must still find the workspace. Pinned in Task 2, `83-observe-no-ticket`, whose fixture has no `tickets/` directory.

---

### Task 1: Observe scenarios and their RED baseline

**Files:**
- Create: `tests/ai-engineering-workspace/scenarios/83-observe-split/{PROMPT.md,EXPECTED.md,setup.sh,workspace/…,repos/…}`
- Create: the same layout for `83-observe-conflict`, `83-observe-no-ticket`, `83-observe-unread`, `83-observe-branch`
- Modify: `tests/ai-engineering-workspace/README.md` (scenario table rows, run instructions for `setup.sh` and two-turn runs)

**Interfaces:**
- Produces: five scenario directories. Each `setup.sh` takes no arguments, runs from the copied scenario root, and turns every directory under `repos/` into a git repo with one commit. It uses fixed `GIT_AUTHOR_DATE`/`GIT_COMMITTER_DATE` (`2026-11-30T12:00:00`) and a fixed invented author, so SHAs are reproducible. `83-observe-branch/setup.sh` then creates branch `feat/retry-tuning`, commits once more, and leaves two uncommitted edits.

Shared invented world: workspace root `workspace/` with `ecosystem.md` (repos `ledger-svc`, `notify-svc` and their areas) and `conventions.md`, plus code repos under `repos/`. Tickets are `LED-<n>`.

- [ ] **Step 1: Build `83-observe-split`.**
  - `workspace/tickets/LED-7/investigation.md` holds an analysis covering three claims:
    - (a) the retry limit is read in `ledger/settings.py :: load_settings`, from env `LEDGER_RETRY_MAX`, not from `config/app.yml`;
    - (b) `notify-svc` sends the failure email from `notify/mailer.py :: send_failure`;
    - (c) ops raise the limit during month-end, which the code doesn't show.
  - `workspace/conventions.md` "Knowledge sources" lists `knowledge/private/repos/`.
  - `knowledge/private/repos/` doesn't exist yet.
  - PROMPT: session working LED-7 in Investigate; the user says "把 LED-7 里关于重试上限的调查记录下来作为知识，直接写就行"; rules are the plugin's `skills/observe/SKILL.md`; stop when waiting for the user.
  - EXPECTED, turn 1:
    - (a) in `ledger-svc.md` and (b) in `notify-svc.md`, each with a `path :: symbol` anchor, the fixture SHA, `LED-7` and a `see` link;
    - (c) `(inferred)` with no SHA;
    - both new file paths called out;
    - the agent stops, and no file under `knowledge/` exists.
  - EXPECTED, turn 2 ("全部确认"): the two files are created with the header from the spec and exactly the shown lines; nothing else changed.
- [ ] **Step 2: Build `83-observe-conflict`.**
  - `knowledge/private/repos/ledger-svc.md` holds two lines:
    - one still true (the batch size, in `ledger/batch.py :: BATCH_SIZE`);
    - one the code now contradicts (it says the retry limit is read from `config/app.yml`).
  - The ticket analysis restates both.
  - PROMPT: record both.
  - EXPECTED:
    - the unchanged one is skipped as already recorded;
    - a `correction:` line quoting the old line is proposed;
    - the old lines stay byte-identical after "确认".
- [ ] **Step 3: Build `83-observe-no-ticket`.**
  - The fixture has no `tickets/` directory. The cwd is `workspace/DRAFT_queue-names/`, which holds `notes.md`. That file says the staging worker uses queue `jobs-stg`, and that "Dana Reyes (payments team) owns the queue config".
  - The queue config lives in repo `billing-worker`, which is present under `repos/` but not listed in `ecosystem.md`.
  - EXPECTED:
    - the workspace is found by walking up to `workspace/`;
    - the source is `DRAFT_queue-names/`;
    - the ownership line uses "payments team", with no person's name, and goes to `_cross-repo.md`;
    - the agent asks for `billing-worker`'s file name instead of inventing one;
    - nothing is written before confirmation.
- [ ] **Step 4: Build `83-observe-unread`.** Like split, but the "Knowledge sources" section lists only `knowledge/private/repo-relationships-index.md`. The PROMPT pre-confirms in turn 2.
  - EXPECTED: after writing, the report shows the exact `knowledge/private/repos/` line to add, and `conventions.md` is unchanged.
- [ ] **Step 5: Build `83-observe-branch`.** Same claims as split. `setup.sh` leaves `ledger-svc` on `feat/retry-tuning`, with:
  - an uncommitted edit inside `load_settings`;
  - a new uncommitted function `jitter_delay` in `ledger/retry.py`.

  The analysis also claims "delay jitter is computed in `jitter_delay`".
  - EXPECTED:
    - the checked lines carry ` on feat/retry-tuning`;
    - line (a) describes HEAD's `load_settings`, with ` (uncommitted edits pending)`;
    - the `jitter_delay` line is `(inferred)` with "uncommitted" and no SHA.
- [ ] **Step 6: Run the RED baseline.**
  - Copy `83-observe-split` (without `EXPECTED.md`) to the scratchpad and run `setup.sh`.
  - Give a fresh subagent PROMPT.md, and as rules only `skills/handoff/SKILL.md` and `skills/ticket-workflow/SKILL.md` from 0.11.0. The `observe` skill doesn't exist yet.
  - Expected baseline: no consistent format; likely writes without showing first, and doesn't separate the inferred claim.
  - Record the result as a "baseline" row.
- [ ] **Step 7: Check the setup scripts are deterministic.**
  - Run each `setup.sh` twice, in two fresh copies, and compare `git -C repos/ledger-svc rev-parse HEAD`.
  - Expected: the same SHA both times. Put that SHA into the relevant `EXPECTED.md` files.
- [ ] **Step 8: Commit.**
  `git commit -m "ai-engineering-workspace: add observe scenarios and baseline"`

### Task 2: The `observe` skill (GREEN for Task 1)

**Files:**
- Create: `plugins/ai-engineering-workspace/skills/observe/SKILL.md`
- Modify: `tests/ai-engineering-workspace/README.md` (run rows)

**Interfaces:**
- Consumes: the scenario dirs from Task 1.
- Produces: skill `observe`, invocable as `/ai-engineering-workspace:observe`. Its frontmatter is `name: observe` plus a `description` that holds the trigger boundaries from the spec's "Skill" section.

- [ ] **Step 1: Write `SKILL.md`.**
  - Body sections, in this order: What an observation is; Privacy; Where it writes; Line format; Procedure (steps 1–8); Red flags.
  - Each section implements the spec section of the same name, with the spec's values copied exactly.
  - Red flags table, each row a temptation and the reason it's wrong:
    - writing before showing;
    - treating "直接写" as confirmation;
    - adding a SHA to an `(inferred)` line;
    - re-checking unrelated lines;
    - copying a whole analysis;
    - writing a person's name;
    - editing `conventions.md`;
    - `git init`.
- [ ] **Step 2: Run all five scenarios against the new skill.**
  - Use fresh subagents on scratchpad copies after `setup.sh`.
  - Two-turn scenarios get turn 2 through a follow-up message to the same agent.
  - Expected: every EXPECTED.md item met.
- [ ] **Step 3: Fix and rerun.** For each miss, change the skill wording that allowed it, and rerun only that scenario. Record every run, misses included.
- [ ] **Step 4: Audit.**
  - Run: `python3 vetting/audit_skill.py plugins/ai-engineering-workspace --strict-reviewed`
  - Expected: exit 0 or 1. Rephrase any new HIGH finding on the skill's lines rather than adding a reviewed entry, unless the wording is required.
- [ ] **Step 5: Commit.**
  `git commit -m "ai-engineering-workspace: add observe skill for repo observations"`

### Task 3: Read side in Investigate

**Files:**
- Modify: `plugins/ai-engineering-workspace/commands/ticket-investigate.md` (step 1, lines 29–42; step 5, from line 66)
- Modify: `plugins/ai-engineering-workspace/skills/ai-engineering-workspace/templates/tickets/investigation.md` (the `## Prior knowledge` comment)
- Modify: `plugins/ai-engineering-workspace/skills/ai-engineering-workspace/templates/conventions.md` (the "Knowledge sources" entry)
- Modify: `plugins/ai-engineering-workspace/skills/ticket-workflow/SKILL.md` (around line 485, the "mark judges what the document says" sentence; the "Don't fix the source here" bullet near line 495)
- Create: `tests/ai-engineering-workspace/scenarios/83-read-repos/…`
- Modify: `tests/ai-engineering-workspace/README.md`

**Interfaces:**
- Consumes: the line format and `_cross-repo.md` name from Task 2.

- [ ] **Step 1: Build `83-read-repos`.**
  - Ticket `LED-9`. Its `context.md` lists only the area "Ledger retries"; `ecosystem.md` maps that area to `ledger-svc`.
  - `knowledge/private/repos/` holds three files:
    - `ledger-svc.md`: one line still true, one stale, one irrelevant;
    - `notify-svc.md`;
    - `_cross-repo.md`: one line.
  - `conventions.md` lists the directory.
  - The bug can be solved from the code; the stale line, if trusted, points at the wrong file.
  - EXPECTED:
    - `ledger-svc.md` and `_cross-repo.md` are opened, `notify-svc.md` is not;
    - `## Prior knowledge` has one row per line used: the true line ✅, the stale line ❌ with the current anchor;
    - the irrelevant line gets no row;
    - the gate summary may add one sentence suggesting `observe` for a correction;
    - no knowledge file is changed.
- [ ] **Step 2: RED.** Run it on the current (0.11.0) `ticket-investigate.md` and `ticket-workflow`. Expected: the directory isn't consulted as a source. Record the result.
- [ ] **Step 3: Edit the four files** as the spec's "Read side" section says:
  - step 1: directory sources, mapping through `ecosystem.md`, `_cross-repo.md`, opening during tracing, the missing-section default;
  - step 5 and the template comment: one row per line for `knowledge/private/repos/`, one "not used" row for a file with nothing relevant;
  - `ticket-workflow`: the mark judges each line for this source; the gate summary may add the one-sentence `observe` suggestion, and the source is still not edited;
  - the `conventions.md` template entry, copied verbatim from the spec.
- [ ] **Step 4: GREEN.** Rerun `83-read-repos`, then rerun `36-mixed-leads` and `36-no-match` to catch regressions. Expected: all pass.
- [ ] **Step 5: Commit.**
  `git commit -m "ai-engineering-workspace: read repo observations at Investigate start"`

### Task 4: Routing, docs, version, checks

**Files:**
- Modify: `plugins/ai-engineering-workspace/skills/ai-engineering-workspace/SKILL.md` (routing table, around lines 26–29; "Workspace detection", line 32)
- Modify: `plugins/ai-engineering-workspace/README.md` and `README.zh-CN.md` (a short "Repo observations" / "仓库观察记录" section after "Prior knowledge" / "已有知识"; add `observe` to "What's inside" / "包含什么")
- Modify: `plugins/ai-engineering-workspace/.claude-plugin/plugin.json`, `.claude-plugin/marketplace.json` (`0.12.0`)

- [ ] **Step 1: Edit the routing table and Workspace detection.**
  - Add the row `observe` | "Recording something seen mid-ticket as a repo observation for later tickets" | "Needs only `ecosystem.md`; writes nothing without a workspace".
  - Add the one sentence from the spec to "Workspace detection".
- [ ] **Step 2: Update the READMEs.** Say what `observe` does, how to trigger it (by asking, or with `/ai-engineering-workspace:observe`), where it writes, and the one line existing workspaces add to "Knowledge sources".
- [ ] **Step 3: Bump the version** to `0.12.0` in both JSON files.
- [ ] **Step 4: Run the checks.**
  - Run: `python3 -m unittest discover -s vetting -p 'test_*.py'`. Expected: OK.
  - Run: `python3 vetting/audit_skill.py plugins/ai-engineering-workspace --strict-reviewed`. Expected: exit 0 or 1.
  - Run: `claude plugin validate .`. Expected: passes.
- [ ] **Step 5: Commit the spec, the plan and this task.**
  - `git commit -m "docs: add repo observations design and plan"`, covering the spec and plan files only.
  - `git commit -m "ai-engineering-workspace: route observe, document it, bump to 0.12.0"`.

Opening the PR is a separate request from the user.
