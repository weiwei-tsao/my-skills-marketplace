---
description: "Phase 3 of ticket-workflow: minimal implementation. Requires investigation already confirmed."
argument-hint: <TICKET-ID>
disable-model-invocation: true
---

You are implementing ticket $ARGUMENTS. This is Phase 3 of 4: Implement
(minimal).

Workspace root: use the `WORKSPACE_ROOT` established in
`/ai-engineering-workspace:ticket-understand` earlier in this
conversation. If it isn't clear from context, re-detect it the same way
(current dir, or ask the user) — never assume it equals the current shell
cwd. This is separate from the implementation repo you'll edit in this
phase; the two are frequently different directories.

Precondition (workspace mode):
`$WORKSPACE_ROOT/tickets/$ARGUMENTS/investigation.md` must contain
`Status: confirmed`. If it doesn't (missing file, `Status: draft`, or any
other value), STOP and tell the user to run
`/ai-engineering-workspace:ticket-investigate $ARGUMENTS` first — check the
literal `Status:` value only, not whether
the content looks complete.

Precondition (standalone mode): require an explicit confirmation of root
cause/owner earlier in this conversation; if there isn't one, stop and ask
for it before editing.

Before editing:
1. Confirm the owner repo/module.
2. Workspace mode only: read the "Always read" entries in
   `$WORKSPACE_ROOT/conventions.md` that cover this repo: the documents themselves, now, not Investigate's
   `## Prior knowledge` record or a summary (`ticket-workflow`'s
   "Conventions that apply to every change"). The conventions decide what a
   file you touch must follow; minimal diff decides which files you touch.
   If you would depart from one, name it and ask the user first. If the
   section is missing, say once that such documents can be listed there.
3. Check current directory, branch, `git status`, and current diff.
4. Summarize the intended minimal change.

Then make the smallest safe change.

Rules:
- No unrelated refactors or formatting.
- Don't touch multiple repos/modules unless the investigation justifies
  it.
- Preserve existing behavior unless the ticket requires changing it. A
  change outside the confirmed scope (`ticket-workflow`'s "Behavior
  changes beyond the confirmed scope") is left out, or the owner confirms
  it first.
- If a fact turns up here that contradicts something
  `investigation.md` already marked `confirmed`, append a dated
  `## Correction (<date>)` note to `investigation.md` — don't rewrite the
  confirmed sections.
- Run verification commands in the confirmed implementation owner
  repository — not `WORKSPACE_ROOT` or ambient cwd. If
  `$WORKSPACE_ROOT/conventions.md`'s "Per-repo overrides" table has a row
  for this repo, use those typecheck/lint/test/build commands; otherwise
  use the default "Verification commands". Skip any entry marked `N/A` or
  left unset. Report results honestly, including failures. If the ticket
  touches multiple repos, repeat this for each repo touched.
- Before choosing where, and with what tool, to check an environment
  (local, staging, a browser, a simulator), read the "Always read" entries
  for that environment (workspace mode).
- A check counts only if it could have failed (`ticket-workflow`'s
  Decorative checks). For a check that something does not happen, show it
  does happen without the condition, in the same environment and by the
  same trigger path (a positive control); for others, a known-bad version
  or a controlled input that makes it fail. Where the bad case would mean
  changing live or shared state, state the observable bad case and why the
  check would tell it apart, recorded as reasoned. Record that next to the
  check in `test.md`. If none of these can be produced, mark the check
  `unverified` and say what stopped it and what would let it fail.
- In `test.md`, each check's `For` names the confirmed requirement or
  Decisions entry it verifies, or says `optional`. Each requirement and
  each behavior-setting Decisions entry in force (a superseded entry is
  replaced by the one that supersedes it) has at least one required check;
  add one for any that has none. A check whose entry was superseded stays in
  `test.md`, marked "superseded by <entry>"; it no longer counts, and the
  superseding entry needs its own required check. A further check of
  something already covered may be optional. Don't relabel a planned
  required check optional without the user's agreement.
- A required check runs where `test.md` planned it. Satisfying it with
  results from anywhere else (a modified copy of the tool, another
  environment, a fixture that changes the starting state, a narrower check),
  because it can't fail there or because that environment isn't available
  now, is a substitute: propose it with its evidence and keep the planned
  row `unverified` until the user agrees (`ticket-workflow`'s "A substitute
  environment needs the user's agreement").
- Before the gate, fill `## Requirements implemented` in `implementation.md`
  (`ticket-workflow`'s "Every confirmed requirement is implemented"): each
  case of each requirement and behavior-setting decision in force (a
  superseded entry is replaced by the one that supersedes it), with its
  `file:line` in the current code and its required check, or `missing`. A
  case the user deferred drops out with its required check; split a check
  that also covers cases still in scope.
- Record what changed and how it was tested into
  `$WORKSPACE_ROOT/tickets/$ARGUMENTS/implementation.md` and
  `$WORKSPACE_ROOT/tickets/$ARGUMENTS/test.md` (create them from
  `$WORKSPACE_ROOT/tickets/_template/implementation.md` and
  `$WORKSPACE_ROOT/tickets/_template/test.md` if they don't exist yet,
  replacing `<TICKET-ID>` with $ARGUMENTS in each; `implementation.md`'s
  `Status:` line starts as `draft`). Keep them short: put raw test output in
  `$WORKSPACE_ROOT/tickets/$ARGUMENTS/evidence/` and index it under
  `## Evidence` in `test.md`, per `ticket-workflow`'s "Evidence". A
  self-contained runbook, dry-run procedure, or migration/rollout plan may go
  in `supporting/` and be indexed under `## Supporting documents` in its
  owner (`implementation.md` or `test.md`), per `ticket-workflow`'s
  "Supporting documents"; verdicts and results stay in the owner. There is no
  verifier at this gate; supporting documents don't change that.

Before the gate, do the Implement check in `ticket-workflow`'s "Behavior
changes beyond the confirmed scope". Compare against the merge base with
the target branch (`git merge-base HEAD <target>`; ask if the target isn't
clear), so committed and uncommitted ticket changes both count, including
new files not yet `git add`ed (check `git status`; `git diff <base>` omits
them); record the target and base sha under `## Behavior changes` in
`implementation.md` (add the section if the file predates it). Leave the user's edits that aren't
part of the ticket alone. A citation covers only what its quote says; an
extra change is reverted, or confirmed by its owner and added to Decisions
as `(added at Implement, <date>)` with a `timeline.md` row. If a fix here
removed a decision's recorded reason (its `Premise:`, or an older entry's
`Why:`), put that decision back to its owner. A review fix after `complete`
comes back through this command: set `Status:` back to `draft` and repeat
the check from the same baseline.

Gate: if every verification command that ran passed (or all were `N/A`
or unset), every change since the baseline under `## Behavior changes` is
covered by what its citation says (asking without an answer doesn't count),
each timing change has a targeted check, no reopened decision is waiting
for its owner, each "Always read" convention for the repo is recorded under
`## Conventions applied` (workspace mode; add the section if the file
predates it), every case under `## Requirements implemented` has a
`file:line` or was deferred by the user (who and when, with a `timeline.md`
row), and every required check has a result: passed, or
`unverified` and explicitly accepted as unverified by the user (recorded
with who and when in `test.md`, and a `timeline.md` row). A required check
that is missing, not run, failed, or `unverified` without that acceptance
blocks (a check of a case the user deferred, or of a superseded Decisions
entry, no longer counts; a substitute result counts only once the user
agreed to it); optional checks are recorded as they went and don't block. If all
that holds, update
`$WORKSPACE_ROOT/tickets/$ARGUMENTS/implementation.md`'s `Status:` line
to `complete` (if `implementation.md` predates this field and has no
`Status:` line at all, add one directly under the H1 title reading
`Status: complete` instead of trying to find a line to replace), append a
`timeline.md` row with the verification result (see `ticket-workflow`'s
"Keeping records in sync without over-documenting"), then
tell the user to run `/ai-engineering-workspace:ticket-finish $ARGUMENTS`.
If any verification command failed, do not update `Status:` — report the
failure and stop; do not suggest running `/ticket-finish` until it's
fixed and re-verified. Exception: a deliberate negative-control run
confirming a check fails on known-bad input (`ticket-workflow`'s
Decorative checks) is not one of these verification commands — an
expected failure there is a successful demonstration, not a gate failure;
record it as evidence in `implementation.md`/`test.md` and don't let that
expected failure's exit code affect this gate. "Failure" here means the
check's own rejection or diagnostic for the fabricated condition — a
nonzero exit from an unrelated cause (a parser error before validation
even runs, a missing dependency in the scratch worktree) is not a
demonstration either way; fix the setup and rerun rather than counting it
as evidence. If the negative control does *not* produce that expected
rejection — the check accepts the known-bad input — that's not a neutral
result: it's exactly the defect Decorative checks exists to catch. Report
which check turned out to be decorative, and record it in `test.md`; it
counts as no evidence. If it is a verification command or a required check,
treat it as a blocking verification failure like any other and do not mark
`Status: complete`. If it is an optional check, it doesn't block.
Run negative controls on isolated/disposable test data, outside the
working tree: a scratch copy, a temporary worktree (`git worktree add`),
or a generated fixture, as the repo's test conventions prefer; delete it
afterwards. The working tree may hold the user's uncommitted edits: never
set up or undo a control there with `git checkout -- <path>`, `git
restore`, `git reset --hard`, `git clean` or `git stash`. Note `git
status` and the working-tree diff before and after the control and record
that they match in `test.md`; if they differ, stop and report it to the user. Do
not leave deliberately corrupted fixtures or other negative-control state
in the working tree when `Status:` is marked `complete`.
