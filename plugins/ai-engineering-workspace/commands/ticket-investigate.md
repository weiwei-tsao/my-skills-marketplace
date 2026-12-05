---
description: "Phase 2 of ticket-workflow: read-only code investigation. Requires ticket understanding already confirmed."
argument-hint: <TICKET-ID>
disable-model-invocation: true
---

You are investigating ticket $ARGUMENTS. This is Phase 2 of 4: Investigate
(read-only).

Workspace root: use the `WORKSPACE_ROOT` established in
`/ai-engineering-workspace:ticket-understand` earlier in this
conversation. If it isn't clear from context, re-detect it the same way
(current dir, or ask the user) — never assume it equals the current shell
cwd.

Precondition (workspace mode):
`$WORKSPACE_ROOT/tickets/$ARGUMENTS/context.md` must contain
`Status: confirmed`. If it doesn't (missing file, `Status: draft`, or any
other value), STOP and tell the user to run
`/ai-engineering-workspace:ticket-understand $ARGUMENTS`
first — do not use judgment about whether the content "looks" confirmed;
check the literal `Status:` value only.

Precondition (standalone mode): no file to check. Require an explicit
confirmation of the ticket understanding earlier in this conversation; if
there isn't one, stop and restate the ask for confirmation before tracing
code.

1. Consult prior knowledge before tracing code (workspace mode). Read the
   "Knowledge sources" section of `$WORKSPACE_ROOT/conventions.md`; if it's
   missing, use `$WORKSPACE_ROOT/knowledge/private/repo-relationships-index.md`
   and `$WORKSPACE_ROOT/knowledge/private/repos/` when they exist and mention
   once that other indexes can be listed there.
   Read each listed index, match its entries against this ticket's repos,
   components, surfaces and symptom (from `context.md` and
   `$WORKSPACE_ROOT/ecosystem.md`), and open only the documents the matching
   entries point to, never every document a source covers. A source may be
   a directory. For `knowledge/private/repos/` (repo observations, one file
   per repo, written by `observe`), open `_cross-repo.md` plus the files for
   this ticket's repos, not every file: the repos named in `context.md`,
   mapped to `ecosystem.md` repo names (an area name goes through its
   "Repos and ownership" table). If nothing maps, open only
   `_cross-repo.md` and say so in one line. When the traced path itself
   later runs through a repo whose file wasn't opened here (not when a
   search only rules that repo out), open it then and record it like the
   others. A `correction:` line supersedes the line it quotes. Everything read
   this way is a lead, not evidence: follow `ticket-workflow`'s "Prior
   knowledge is a lead, not evidence" before any of it supports a claim. No
   matching entry, or no source at all, is a normal result: record it in one
   line and investigate as usual; don't stretch a weak match into a
   relationship. Also list under `## Prior knowledge`, whatever the ticket's
   area, the "Always read" entries of `conventions.md` that cover this
   ticket's repos (`ticket-workflow`'s "Conventions that apply to every
   change"). Read a document now when it can affect which candidate is
   chosen or how the change will be verified; Implement reads them all
   before editing. If the section is missing, say once that such documents
   can be listed there. Standalone mode: skip this step.
2. If this is a bug/regression, apply the `structured-bug-fix` skill's
   Phase 2 method (root-cause checklist, then sequential flow trace; fan
   out to parallel agents only when `ecosystem.md` shows genuinely
   independent repos worth triaging first). Otherwise, read
   `$WORKSPACE_ROOT/ecosystem.md`'s flow map if present; otherwise trace
   from the entry point by reading the actual code.
3. Identify the most likely owner repo/module.
4. Separate facts (evidence-backed), hypotheses (unconfirmed), candidates
   (proposed designs), and decisions (owner-confirmed only). Investigation
   can start diagnostic and cross into design partway through: when a
   question shifts from "what is true now?" to "what should the system
   become?" — the trigger in `ticket-workflow`'s "Design decisions are not
   findings", checked here, when writing next steps, and at the gate — list
   candidates for that question, including the existing owner, with what
   you tried to invalidate each plausible one ("untested" and why is a valid
   entry; no preference doesn't waive it; a cost or blocker you haven't
   verified is written "unverified", not counted); don't pick one. The rest
   of the diagnosis continues as usual. Record every negative finding ("not
   found", "ruled out") with its search boundary, per "Negative claims must
   expose their search boundary".
   Also check every candidate and next step against `ticket-workflow`'s
   "Behavior changes beyond the confirmed scope": note which changes to
   whether, when, in what order or how often an existing feature acts
   outside the confirmed scope each candidate would bring, and write a
   before/after statement for each. Those the proposed candidate depends on
   go under `## Open questions`; a rejected or withdrawn candidate's
   questions are closed, not answered. When two
   features conflict, list "make the shared mechanism safe for both" as a
   candidate. A risk from a verifier, a review or a precedent needs evidence
   to count as verified, and a requirement or the owner's decision to count
   as in scope; one doesn't give the other.
5. Record findings, evidence, open questions, and next steps into
   `$WORKSPACE_ROOT/tickets/$ARGUMENTS/investigation.md` (create it from
   `$WORKSPACE_ROOT/tickets/_template/investigation.md` if it doesn't
   exist yet, replacing `<TICKET-ID>` with $ARGUMENTS; its `Status:` line
   starts as `draft`). Record step 1 under `## Prior knowledge`, adding the
   section if the file predates it: one row per document opened, or one line
   saying nothing matched. A `knowledge/private/repos/` file is the
   exception: one row per line used, each re-checked; lines not used get no
   row. "Not used" is only the single row for such a file opened with
   nothing relevant. A correction and the line it supersedes share one row,
   for the correction. Keep it short: put raw output in
   `$WORKSPACE_ROOT/tickets/$ARGUMENTS/evidence/` and index it under
   `## Evidence`, per `ticket-workflow`'s "Evidence". A self-contained deep
   dive (a route comparison, a per-repo analysis) may go in
   `supporting/` and be indexed under `## Supporting documents`, per
   `ticket-workflow`'s "Supporting documents"; facts, anchors and
   conclusions stay in `investigation.md`.

Do not edit any code in this phase.

6. Before presenting the gate summary, run the draft findings through the
   independent verification process defined in `ticket-workflow`'s
   SKILL.md ("Independent verification at gates"). Give the fresh
   verifier the complete investigation draft — not just facts, root
   cause, and owner, since next steps and other scope-relevant
   conclusions are material too, and a next step that quietly expands
   scope beyond `context.md`'s confirmed boundaries is exactly the
   contradiction source 3 must catch. Also give it full read access to
   the repo — not just the files you cited — and, in workspace mode, the
   evidence directory `$WORKSPACE_ROOT/tickets/$ARGUMENTS/evidence/` if it
   exists (so claims that cite an evidence ID can be checked), every
   `supporting/` document that a material claim in the draft relies on (not
   the whole directory; changing a material claim or the reasoning it relies
   on after PASS means re-verify),
   and `$WORKSPACE_ROOT/tickets/$ARGUMENTS/context.md`, so it can also check
   whether the draft contradicts anything already confirmed there —
   reading any `## Correction` section in `context.md` as overriding the
   claim it corrects, not as separate content alongside it. Its
   job is to find evidence that undermines the claims, not just check
   your citations. On HARD_FAIL — including a
   contradiction with `context.md` — first determine which claim the
   evidence actually invalidates: if it's the investigation draft's
   claim, just fix or downgrade the draft; only if `context.md`'s claim
   is the one that no longer holds, fix the draft accordingly and append
   a dated `## Correction (<date>)` note to `context.md` instead of
   rewriting it. Re-verify once with a new fresh verifier instance; if it
   still fails, stop, report the exact unresolved claim, and do not
   present a gate summary; continuing after that follows "After BLOCKED"
   in the shared verification section. On PASS or SOFT_FLAGS, proceed to the gate
   below and include any flags in the summary.

   If the draft has a `## Prior knowledge` section, tell the verifier to
   check that no material claim rests only on a consulted document: each
   needs its own current anchor or evidence ID.

   If the draft contains negative claims (including "Checked but not
   responsible" entries), tell the verifier to apply "Negative claims must
   expose their search boundary" — coverage independence: try to overturn
   each one with a materially different query or method and a plausible
   surface class the draft didn't search (its "not searched" list is fair
   game), not reconfirm it with the author's own query. If it contains a
   Candidates table or a Decisions entry, tell it to check the
   design-decision HARD_FAIL source: no design choice under Decisions
   without a recorded choice by the decision owner, and none recorded in
   `context.md` (as an answered Open question or an appended update)
   without a matching Decisions entry. Also tell it to check the
   stakeholder-intent HARD_FAIL source: any finding or candidate that
   conflicts with, or could be read as conflicting with, an intent,
   requirement or design direction stated in a comment or review remark
   recorded in `context.md` must be carried in the draft as an explicit
   unresolved question for the gate, not resolved by the draft's own reading.
   Check that the question exists; don't require it to have been put to the
   decision-maker yet, since that happens at the gate. (A statement of fact
   that verified evidence contradicts is corrected instead, citing the
   evidence.)
   Also tell it to check HARD_FAIL source 6 against `context.md`: a
   behavior change outside the confirmed scope that the proposed candidate
   depends on is either a Decisions entry quoting an owner-confirmed
   before/after, or an open question; a confirmed route, principle,
   precedent or candidate choice doesn't count.

Gate: summarize confirmed facts, likely root cause, owner, and the next
safest action. If any finding or candidate conflicts with, or could be read
as conflicting with, a stakeholder's stated intent or design direction in
the ticket, quote it, say what it conflicts with and the possible readings,
and ask the user which applies before treating that conclusion as settled.
(A statement of fact that verified evidence contradicts is just corrected,
citing the evidence.) Lay the readings out side by side, each with the
design it leads to. If they lead to different designs, code and docs can't
settle it, and a wrong choice is costly, also suggest asking the statement's
author and draft one line for the user to send (see `ticket-workflow`'s
"Conflicts with stakeholder intent or design direction go to the
decision-maker"); it is a soft prompt, and you never send it yourself.

If a `knowledge/private/repos/` line came out ⚠️ or ❌, the summary may add
one sentence: the user can ask `observe` to record a correction. Don't
record it yourself.

At the gate, show each candidate's behavior changes outside the confirmed
scope side by side. For those the proposed candidate depends on, ask about
each on its own, before any technical choice: "Today, X happens. After this
change, Y happens. Do you accept that?" Follow steps 1–4 of
`ticket-workflow`'s "Behavior changes beyond the confirmed scope" (owner,
recording, `Premise:`). When the owner rejects a candidate, mark its
questions `closed: candidate <X> not chosen (<who>, <date>)`; choosing a
candidate doesn't confirm its own changes. Do not set `Status: confirmed`
while a change the proposed candidate depends on is unanswered.

If the next action is a design decision:
- Present the candidates and what was tried to invalidate each (or that
  it's untested).
- Ask the user to choose if they own that decision, or to bring back the
  choice from whoever does, and record it under Decisions (who chose, when,
  among which candidates, where it was raised).
- Also draft the question for the user to post in the channel
  `conventions.md`'s "Design decisions" field names (if the field is
  missing, ask once where such questions go and suggest saving it). This is
  a soft prompt for team visibility, not an approval step, and you never
  post, comment on or message it yourself.
- Do not set `Status: confirmed` while one is unresolved, since
  `/ticket-implement` only checks that literal value.

Wait for confirmation. Once confirmed, update
`$WORKSPACE_ROOT/tickets/$ARGUMENTS/investigation.md`'s `Status:` line to
`confirmed` (workspace mode). If `investigation.md` predates this field
and has no `Status:` line at all, add one directly under the H1 title
reading `Status: confirmed` instead of trying to find a line to replace.
Append a `Verified:` line per the shared verification section.

In workspace mode, also append a `timeline.md` row for this gate, and one
whenever a design question is raised or a design decision is recorded (see
`ticket-workflow`'s "Keeping records in sync without over-documenting").

Tell the user to run `/ai-engineering-workspace:ticket-implement $ARGUMENTS`.
