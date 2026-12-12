# ai-engineering-workspace

A ticket suite for AI-assisted engineering: workspace scaffolding, a
phase-gated ticket workflow, structured bug fixing, cross-session handoff, and
ticket completion knowledge extraction.

[中文版](README.zh-CN.md)

## Why

AI coding sessions are short-lived and start with no memory; engineering
tickets are long-lived and span many sessions. This suite externalizes session
memory into files, so each ticket becomes a self-contained context package:

```text
Problem context + code ownership + investigation evidence + next safe action
```

Any new session (Claude Code, Cursor, Codex, …) can pick up a ticket cold —
without repeating investigations, editing the wrong repo, mixing facts with
guesses, or losing test and acceptance status.

## Workflow

![Ticket lifecycle: workspace-scaffold, four gated phases, your confirmations, and the files each phase writes](docs/ticket-lifecycle.png)

Interactive version: [docs/ticket-lifecycle.html](docs/ticket-lifecycle.html) (download and open locally).

## What's inside

| Skill | Use when | Without a workspace |
| --- | --- | --- |
| `ai-engineering-workspace` | Scaffolding a workspace, or choosing between the skills below | — |
| `ticket-workflow` | Working a ticket end to end through four gated phases | Same phases, gated by confirmations in the conversation |
| `structured-bug-fix` | Diagnosing a bug, especially when the symptom and root cause live in different repos or layers | Works in any repo |
| `handoff` | Saving state before a session ends, or resuming one | Uses `.handoff/HANDOFF.md` at repo root |
| `complete-ticket` | Turning a finished ticket into durable private and public-safe knowledge | Draft mode only |
| `observe` | Recording a small repo detail found mid-ticket so later tickets can find it | Writes nothing; shows the lines to keep elsewhere |

Commands (user-invoked only — the model cannot call them on its own):

| Command | Purpose |
| --- | --- |
| `/ai-engineering-workspace:workspace-scaffold [path]` | Create or upgrade a ticket workspace |
| `/ai-engineering-workspace:ask [ID]` | Read-only router: read the ticket's `Status:` fields and recommend the next command |
| `/ai-engineering-workspace:ticket-understand <ID>` | Phase 1 — fetch the ticket and comments, confirm the ask before touching code |
| `/ai-engineering-workspace:ticket-investigate <ID>` | Phase 2 — consult prior knowledge, then read-only: trace the flow, confirm root cause and owner |
| `/ai-engineering-workspace:ticket-implement <ID>` | Phase 3 — smallest safe change, then run the verification commands |
| `/ai-engineering-workspace:ticket-finish <ID>` | Phase 4 — PR notes, a commit report for the implementation repo, handoff |

Hook: on `SessionStart` (startup, resume, clear, compact),
`scripts/handoff-check.sh` looks for `tickets/*/handoff.md` (skipping
`tickets/_template/`) and `.handoff/*.md` in the current directory and, if
any exist, reminds the agent to resume from them. It prints nothing otherwise.

## Phase gates

Each phase is a separate command, so the agent cannot see a later phase's
instructions until you run it. Every gate is backed by a literal `Status:`
line in a ticket file:

| File | Status | Who flips it |
| --- | --- | --- |
| `context.md` | `draft` → `confirmed` | You, after confirming the agent's restatement of the ask |
| `investigation.md` | `draft` → `confirmed` | You, after confirming the diagnosis |
| `implementation.md` | `draft` → `complete` | The agent, once every configured verification command passed or is `N/A` |

During investigation, a fresh adversarial verifier reviews the diagnosis. It
only returns a verdict — it never writes files or changes `Status:` — and a
PASS is necessary but never sufficient: the human still confirms.

## Quick start

Install from this marketplace:

```text
/plugin marketplace add weiwei-tsao/my-skills-marketplace
/plugin install ai-engineering-workspace@my-skills
```

Set up a workspace (the command interviews you about repos, data flow, ticket
IDs, stages, conventions, and location):

```text
/ai-engineering-workspace:workspace-scaffold
```

Start a ticket:

```bash
$WORKSPACE_ROOT/scripts/new-ticket.sh ABC-123 "short title"
```

```text
/ai-engineering-workspace:ticket-understand ABC-123
```

Then follow `/ai-engineering-workspace:ask ABC-123` for the next step.

## Workspace layout

A directory containing `ecosystem.md` and `tickets/` is a workspace. It is
often a separate notes repo rather than the implementation repo, so every
skill addresses it through an explicit `$WORKSPACE_ROOT` path.

```text
<workspace>/
  ecosystem.md            repos, ownership, how a request travels through them
  conventions.md          ticket IDs and source, knowledge sources, verification
                          commands, branch/commit/PR format, where design
                          questions go
  tickets/_template/      context, investigation, implementation, test,
                          pr, timeline, handoff
  tickets/<ID>/           one folder per ticket; files appear as phases need them
  scripts/new-ticket.sh   creates tickets/<ID>/context.md
```

## Ground rules

All skills in the suite follow these:

- No code edits before root cause and owner are reasonably confirmed.
- Check repo, branch, `git status`, and diff before editing.
- Smallest safe change — no unrelated formatting or refactors.
- Keep facts (with evidence), hypotheses, and decisions apart.
- Follow the evidence, not the user's expected answer; say so when they
  conflict.
- Never end a session without a useful handoff.
- **Implementation repo:** the agent never runs `git commit` or `git push`. It
  reports the changed files and a suggested commit message; you commit.
- **Notes repo:** the agent may commit tracking files only when
  `conventions.md`'s "Notes repo automation" field allows it.

## Handoff

A handoff file replaces the old session's history, so it stays small
(about 1,500–2,500 tokens). Sections are treated by how fast they go stale:

| Section | On resume |
| --- | --- |
| Code facts | Verify first — each carries a `path :: symbol` anchor |
| Decisions | Trust unless the requirement changed |
| Progress | The cursor; updated every save |
| Dead ends | Append-only "don't retry" list |

## Prior knowledge

Investigate starts by reading the cross-ticket knowledge indexes listed under
`conventions.md`'s "Knowledge sources" (by default `complete-ticket`'s
`knowledge/private/repo-relationships-index.md`; add your own, such as a
findings file organised by domain). It opens only the documents whose entries
match the ticket, and treats them as leads, not evidence: each one is
re-checked against the current code before it supports a claim, and recorded
under `## Prior knowledge` in `investigation.md` as ✅ confirmed, ⚠️ changed,
❌ gone or contradicted, or not used. When nothing matches, it says so in one
line and investigates as usual.

## Conventions that apply to every change

Some documents apply to every change in a repo, whatever the ticket is
about: PR and review conventions, how to run and check the app locally and
with which tool. Matching by area never reaches them, so list them under
`conventions.md`'s "Always read", scoped by repo or environment (workspace
mode only). Investigate lists them, and reads one early when it affects the
choice of candidate or how the change will be verified; Implement reads the
documents themselves before editing and before choosing how to verify, and
records each one under
`implementation.md`'s `## Conventions applied`. Conventions decide what a
touched file must follow; minimal diff decides which files are touched.
Existing workspaces add the section by hand (the upgrade never edits
`conventions.md`):

```
## Always read

- <repo>: `knowledge/pr-review-conventions.md` — PR review conventions
- <repo>, local: `knowledge/local-dev.md` — running and checking the app locally
```

A check counts only if it could have failed. For a check that something
does *not* happen ("the popup doesn't open while Share is open"), that is a
positive control: in the same environment, by the same trigger path, it does
happen without the condition. Other checks can use a known-bad version or
input that makes them fail; where that would mean changing live or shared
state, a concrete reasoned bad case counts. Without that evidence the check
is `unverified`. A known-bad version is built in a scratch copy or a
temporary worktree, never by discarding changes in the working tree, which
may hold your uncommitted edits.
`test.md` marks each check required (it verifies a confirmed requirement or
a Decisions entry still in force) or optional. A check of a superseded
decision is kept, marked as superseded, and no longer counts. A required check that failed always
blocks `complete`. One that is missing or `unverified` blocks unless you
accept it as unverified, which is recorded. An optional one is recorded as
it went and doesn't block; if it turns out unable to fail, it counts as no
evidence. A required check satisfied anywhere other than where it was
planned (a modified copy of the tool, another environment, a narrower check),
because it can't fail there or because that environment isn't available,
counts only once you agree to the substitute. Before `complete`, `implementation.md`'s `## Requirements
implemented` gives, for each case of each confirmed requirement and decision,
where the current code does it and its required check; a case with no
implementation blocks unless you defer it. Only requirements and decisions
still in force count: a superseded decision is replaced by the one that
supersedes it. A deferred case drops out together with its required check.

Implement verifies locally. Acceptance you planned to run yourself after
merge, on staging, UAT or production, is listed in `test.md`'s "Verification
by environment" as pending, with steps and expected results written as user
actions. Finish carries it into the handoff and PR notes, together with what
passed and what failed in each environment. It doesn't block `complete`, and a
local result is never reported as one of those environments' results. A check
already planned as required stays required even if it can't run now; moving
it to after merge needs your agreement. Each check records expected and
observed results with an evidence ID; screenshots and recordings others need
go where `conventions.md` says the team can open them, and Finish checks that
every cited evidence ID resolves before saving the handoff. For a bug
reproduced in production (read-only), the pending production check reruns
those reproduction steps and expects the bug gone, with the original
reproduction as the before; `structured-bug-fix` writes its handoff the same
way.

## Repo observations

An observation is one line saying what was seen, where and when. It is a
lead for later tickets, not a conclusion, and it does not claim the detail
still holds. Ask for one in conversation (for example "record this as
knowledge: the retry flag in `billing-api` is read in `config/loader`") or
type `/ai-engineering-workspace:observe`. `observe` shows the proposed lines
and writes nothing until you confirm them.

Confirmed lines are appended to `knowledge/private/repos/<repo>.md`, or to
`knowledge/private/repos/_cross-repo.md` when they span repos. Investigate
reads the files for the ticket's repos and re-checks each line against the
current code. Existing workspaces add one line to `conventions.md`'s
"Knowledge sources":

```
- `knowledge/private/repos/` — repo observations, one file per repo (written by observe); open only the files for this ticket's repos
```

## Ticket completion

`complete-ticket` produces four artifacts: a private closure record, private
repo relationship notes, public-safe technical notes, and public-safe system
design lessons. Strict mode (the default) stops with a missing-evidence
checklist if root cause, owner, implementation, tests, PR, or
acceptance/deploy status are not recorded. Draft mode runs only when you ask
for it and labels every gap.

Optional companions, loaded by name when installed: `weiwei-notes` (public-safe
redaction and writing rules) and `system-design-coach` (design review rubric).
