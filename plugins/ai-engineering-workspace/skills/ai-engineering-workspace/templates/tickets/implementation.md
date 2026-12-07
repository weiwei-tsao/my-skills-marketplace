# <TICKET-ID> Implementation

Status: draft

## Current branch

```text
Repo:
Branch:
```

## Change scope

<!-- Small, specific description of what will change. -->

## Files to change

| Repo | File | Intended change |
|---|---|---|
|  |  |  |

## Implementation plan

1. 

## Actual changes made

<!-- Update after editing. -->

- 

## Diff summary

- 

## Behavior changes

<!-- ticket-workflow, "Behavior changes beyond the confirmed scope": from
     the code since the baseline, not the plan, how each existing feature
     the ticket touches behaves before and after. The baseline is the merge
     base with the target branch, so committed changes count too, and so do
     untracked new files (check git status; git diff <base> omits them).
     One row per change; the ticket's own change can be one row citing the
     context.md line it implements. A citation covers only what its quote
     says (a timer that now restarts is an extra change). An extra change is
     reverted or confirmed by its owner and added to Decisions; it blocks
     `complete`. Each timing change needs a targeted check in test.md. If
     nothing changed, replace the table with one line:
     None — checked <features, guards, timers> -->

Baseline: <target branch> @ <merge-base sha>

| Feature | Before | After | Allowed by (quote) |
|---|---|---|---|
|  |  |  |  |

## Requirements implemented

<!-- ticket-workflow, "Every confirmed requirement is implemented": one row
     per case of each requirement and behavior-setting decision in force
     (each panel, order or path it names); a superseded Decisions entry is
     replaced by the one that supersedes it. Where: file:line in the current
     code, read now. Check: the required check in test.md. A case with no
     implementation is `missing` and blocks `complete` unless the user defers
     it (who, when, plus a timeline.md row); a deferred case drops out with
     its required check. If the file
     predates this section, add it at the gate. -->

| Requirement or decision (case) | Where (file:line) | Required check (test.md) |
|---|---|---|
|  |  |  |

## Conventions applied

<!-- One row per "Always read" convention (conventions.md) for this repo,
     read before editing. Followed / not applicable / departed from with the
     user's agreement (say who and when). If the workspace lists none, write
     one line: None listed in conventions.md. -->

| Convention (document, rule) | Applied how |
|---|---|
|  |  |

## Constraints followed

- [ ] Minimal diff
- [ ] No unrelated formatting
- [ ] No broad refactor
- [ ] Ownership confirmed
- [ ] Cross-module impact considered
- [ ] Current repo path confirmed before editing
- [ ] Branch confirmed before editing
- [ ] Existing user/unrelated diff preserved
- [ ] Every behavior change since the baseline listed and covered by its citation
- [ ] No reopened decision waiting for its owner
- [ ] Every "Always read" convention for the repo recorded under Conventions applied (workspace mode)
- [ ] Every case of every requirement and behavior-setting decision has a file:line under Requirements implemented, or was deferred by the user
- [ ] Every required check in test.md has a result; any unverified one or substitute environment accepted by the user
- [ ] Verification commands passed or were explicitly N/A
- [ ] Changed files listed in this ticket record
- [ ] Known risks and rollback notes recorded
- [ ] No Finish recommended while any verification command failed

## Supporting documents

<!-- Authored structured detail this document OWNS (deep-dive analysis,
     runbook, migration plan, ...) that has its own structure and can be
     read independently. Default is inline. Material facts, anchors, verdicts
     and current-state conclusions stay in THIS document; a link is not an
     anchor. Files live in tickets/<TICKET-ID>/supporting/, first line
     `Owner: implementation.md`; File is a ticket-relative path. A document owned by
     another core document is linked in prose, not listed here. Delete this
     section if there are none. -->

| Document | Purpose | File |
|---|---|---|
|  |  |  |

## Risks

- 

## Rollback notes

<!-- How to safely revert or disable if needed. -->
