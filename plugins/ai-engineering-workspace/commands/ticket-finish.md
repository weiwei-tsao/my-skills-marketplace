---
description: "Phase 4 of ticket-workflow: PR notes, an implementation-repo commit report, and handoff."
argument-hint: <TICKET-ID>
disable-model-invocation: true
---

You are finishing ticket $ARGUMENTS. This is Phase 4 of 4: Finish.

Workspace root: use the `WORKSPACE_ROOT` established in
`/ai-engineering-workspace:ticket-understand` earlier in this
conversation. If it isn't clear from context, re-detect it the same way
(current dir, or ask the user) — never assume it equals the current shell
cwd or the implementation repo from Phase 3.

Precondition (workspace mode):
`$WORKSPACE_ROOT/tickets/$ARGUMENTS/implementation.md` must contain
`Status: complete`. If it doesn't (missing file, `Status: draft`, or any
other value), STOP and tell the user to run
`/ai-engineering-workspace:ticket-implement $ARGUMENTS` first — check the
literal `Status:` value only, not whether PR notes already look ready to
write.

Precondition (standalone mode): require an explicit indication earlier in
this conversation that implementation and verification finished; if there
isn't one, stop and ask before generating PR notes.

1. Generate PR title, PR description, test notes, and a short status
   update (follow `$WORKSPACE_ROOT/conventions.md`'s style, or repo
   precedent if unset). The test notes say per environment what
   passed, what failed (with the actual result and evidence link) and what
   is still pending. Build this from `test.md`'s recorded checks (Local
   checks, Environment checks, Acceptance, Evidence), not only from its
   "Verification by environment" section: if that section is missing,
   empty, or doesn't list a recorded check, fill it in from those records
   first. Never describe a local result as a staging, UAT or production
   result. Save into
   `$WORKSPACE_ROOT/tickets/$ARGUMENTS/pr.md` (create it from
   `$WORKSPACE_ROOT/tickets/_template/pr.md` if it doesn't exist yet,
   replacing `<TICKET-ID>` with $ARGUMENTS). Append the status update as a
   row to `$WORKSPACE_ROOT/tickets/$ARGUMENTS/timeline.md` too (create it
   from `$WORKSPACE_ROOT/tickets/_template/timeline.md` if it doesn't
   exist yet, replacing `<TICKET-ID>` with $ARGUMENTS): the event is the
   status update, and the update text goes in Notes.
2. Implementation repo — report only, never commit or push:
   - Identify the implementation repo(s) touched during Phase 3
     (Implement). This is a different directory from `WORKSPACE_ROOT`
     whenever the ticket workspace is a dedicated notes repo.
   - For each: report the repo path, the changed files (`git status` /
     `git diff --stat`), and a suggested commit message. Draft it using
     the `git-commit` skill's message rules (follow the target repo's
     own commit convention, ≤12-word description, imperative mood) if that
     skill is available, falling back to
     `$WORKSPACE_ROOT/conventions.md`'s "Commit / PR title style"
     otherwise — this only borrows its message-format rules. Either way
     the message is the subject line only: no body and no trailers
     (no `Co-Authored-By:` or "Generated with …" lines).
   - Do not run `git commit` or `git push` yourself, and do not invoke
     the `git-commit` skill to execute a commit on your behalf — this
     applies whether or not that skill is installed. The user commits
     and pushes the implementation repo manually.
3. Save a handoff — invoke the `handoff` skill's save flow, targeting
   `$WORKSPACE_ROOT/tickets/$ARGUMENTS/handoff.md` explicitly. Do not let
   the handoff skill's own file-location detection decide the path here:
   that detection is cwd-relative, and if the agent's cwd is still the
   implementation repo from Phase 3, it would resolve against the wrong
   repo and could write `.handoff/HANDOFF.md` into the implementation
   repo instead of the workspace. A ticket isn't finished until the next
   session could continue it cold. Include `## Verification by environment`:
   the same rows as `test.md`'s, every passed, failed and pending check,
   each with steps as user actions and expected result, and for one that
   ran, the observed result and evidence (ID plus file or team link), so the
   user or another agent can run a pending check by hand or with any tool.
   Cover every environment the change still reaches after merge, as
   `conventions.md` lists them (UAT, production): where `test.md` lists no
   check for one, or leaves a confirmed requirement unchecked there, add a
   pending row yourself, rather than writing "not planned", but only when
   the requirement applies in that environment (the changed behavior exists
   or is reachable there) and the check stays within what that environment
   allows (production read-only unless `conventions.md` says otherwise).
   A requirement that doesn't apply there (a flow only enabled on UAT), or
   that can't be checked within those limits, gets no pending row: say so
   in one line with the reason. Where `investigation.md` records the bug
   reproduced in one of those environments (often production, observed
   read-only), its pending row there reruns those reproduction steps,
   expects the bug not to occur, and cites the original reproduction
   evidence as the before: that is what shows the check can fail. Before saving, check the evidence chain: every `E<n>` cited in
   `handoff.md`, `pr.md` and `test.md` has an Evidence row and its file or
   link exists, and every row that ran has an observed result. Fix what you
   can from the records; list what's still missing in the handoff's
   Blockers and tell the user. Pending
   checks don't block Finish. A failed check is never dropped or folded into
   "pending": name it in the handoff and the PR notes, and tell the user that
   a fix goes back through `/ai-engineering-workspace:ticket-implement`. Do this before step 4 — `handoff.md`
   must exist before the notes repo is committed, or step 4 will commit
   every workflow artifact except it.
4. Ticket workspace / notes files (`context.md`, `investigation.md`,
   `implementation.md`, `test.md`, `pr.md`, `timeline.md`, `handoff.md`,
   all under `$WORKSPACE_ROOT/tickets/$ARGUMENTS/`):
   - If `WORKSPACE_ROOT` is the same git repository as the implementation
     repo from step 2, treat these files under the same manual-only rule
     as step 2 — do not commit them either, since they'd get bundled with
     that repo's pending code changes.
   - If `WORKSPACE_ROOT` is a separate git repository, and
     `$WORKSPACE_ROOT/conventions.md`'s "Notes repo automation" field
     allows it, commit the workflow file changes (and push them too, only
     if that field also allows push) without asking, drafting that
     commit's message with the same rule as step 2 (the `git-commit`
     skill's format if available, else `conventions.md`'s style). If the
     field is unset or says no, leave them uncommitted and say so in the
     summary.
