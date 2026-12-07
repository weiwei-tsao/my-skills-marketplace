# Handoff - <TICKET-ID>

## Current status

<!-- One short paragraph: where this ticket stands now. -->

## Completed

- 

## Current branch / repo state

```text
Repo:
Branch:
Git status:
PR:
```

## Important files

| Repo | File | Why it matters |
|---|---|---|
|  |  |  |

## Key findings (code facts — anchor each: path :: symbol)

- 

## Key decisions

- 

## Dead-ends (append-only — do not retry entries that state their search boundary)

<!-- Each entry: what was ruled out, surfaces searched (+ query), surfaces
     not searched. No boundary? Mark it "(unbounded)" — a lead to re-check,
     not a closed door. -->

- 

## Verification by environment

<!-- Same rows as test.md's "Verification by environment", built from its
     recorded checks: every passed, failed and pending check, each with
     steps as user actions and Expected, and for one that ran, Observed and
     Evidence (ID plus file or team link). Someone else must be able to run
     a pending check by hand or with any tool from this table alone. A
     failed check stays listed until it's fixed through ticket-implement. -->

| Environment (URL, build, time, tool) | Check: steps as user actions | Expected | Observed | Status | Evidence |
|---|---|---|---|---|---|
|  |  |  |  |  |  |

## Next steps

1. 

## Blockers

- 

## Do not do

- Do not refactor unrelated code.
- Do not change another repo/module unless investigation confirms ownership.
- Do not deploy until acceptance is confirmed.

## Prompt for next AI session

```text
You are continuing <TICKET-ID>.

Read these files first:
- ecosystem.md
- conventions.md
- tickets/<TICKET-ID>/context.md
- tickets/<TICKET-ID>/investigation.md
- tickets/<TICKET-ID>/implementation.md
- tickets/<TICKET-ID>/test.md
- tickets/<TICKET-ID>/handoff.md

Before editing code:
1. Summarize current status.
2. Verify the code facts above still hold (files/symbols may have moved).
3. Check current repo, branch, git status, and diff.
4. Confirm the next safest action.

Then continue from the Next steps section.
```
