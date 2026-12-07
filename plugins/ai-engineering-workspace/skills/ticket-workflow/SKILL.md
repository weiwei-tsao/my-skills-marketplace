---
name: ticket-workflow
description: Phase-gated workflow for working an engineering ticket — read-only investigation first, minimal implementation only after ownership is confirmed, then PR notes and handoff. Use when starting, implementing, or finishing a ticket, or when the user names a ticket ID.
---

# Ticket Workflow

Four gated phases, each with its own slash command for a hard,
user-controlled phase boundary — the agent can't see a later phase's
instructions until the user runs that phase's command, so it can't
self-chain ahead.

| Phase | Command | Purpose |
|---|---|---|
| Router | `/ai-engineering-workspace:ask [ID]` | Read-only: inspect literal `Status:` fields and recommend the next command |
| Scaffold | `/ai-engineering-workspace:workspace-scaffold [path]` | Create or upgrade the ticket workspace and templates |
| 1. Understand | `/ai-engineering-workspace:ticket-understand <ID>` | Fetch the ticket + comments, confirm the ask, before any code is touched |
| 2. Investigate | `/ai-engineering-workspace:ticket-investigate <ID>` | Read-only: trace flow, confirm root cause + owner |
| 3. Implement | `/ai-engineering-workspace:ticket-implement <ID>` | Minimal change, only after investigation is confirmed; verification must pass before Finish is allowed |
| 4. Finish | `/ai-engineering-workspace:ticket-finish <ID>` | PR notes, implementation-repo commit report (never executed), handoff — only after implementation is verified complete |

**Use the commands for a hard phase boundary.** If the user asks to "work
on ticket X" conversationally instead of invoking a command, walk them
through the same 4 phases and gates in the conversation — but that path is
prose-gated, not structural, so recommend switching to the commands so
understanding gets confirmed before you read any code. All three phase
transitions have a durable backstop: `context.md` and `investigation.md`
carry `Status: draft` → `confirmed` (a human confirmed the restatement or
diagnosis); `implementation.md` carries `Status: draft` → `complete`
(no second human confirmation needed there — the agent sets it once every
configured verification command passed or was `N/A` and the Implement
check in "Behavior changes beyond the confirmed scope" is done, and every
requirement and behavior-setting decision is implemented and every
required check (see "Decorative checks") has a result, with any `unverified`
one or substitute environment accepted by the user). Whichever path
reaches a ticket first, a command run later still has a real precondition
to check instead of guessing.

**Workspace mode**: if a ticket workspace exists (a directory with
`ecosystem.md` and `tickets/` — not `tickets/<TICKET-ID>/`; a new
ticket's own directory won't exist yet, and that must not be read as "no
workspace"), call it `WORKSPACE_ROOT` and read
`$WORKSPACE_ROOT/ecosystem.md`, `$WORKSPACE_ROOT/conventions.md`, and the
ticket's files before starting. If
`$WORKSPACE_ROOT/tickets/<TICKET-ID>/` doesn't exist yet, create it with
`$WORKSPACE_ROOT/scripts/new-ticket.sh <TICKET-ID> "<title>"` — the same
thing `/ticket-understand` does — rather than falling back to standalone
mode. Record results into the ticket files as you go — always via an
explicit `WORKSPACE_ROOT`-relative path, since it's frequently a
different directory from your cwd or the implementation repo you're
working in.
**Standalone mode**: no workspace — follow the same phases, keep the
records in your responses (or a scratch file if the user wants
persistence), and infer conventions from the repo (recent commits, PR
history). There's no `Status:` file to check in this mode — an explicit
confirmation earlier in the conversation satisfies the gate instead.

## Keeping records in sync without over-documenting

Records don't need continuous upkeep — sync happens at the phase gates
that already exist, not on every turn. If Implement (Phase 3) turns up a
fact that contradicts something `investigation.md` already marked
`confirmed`, append a dated `## Correction (<date>)` note to
`investigation.md` instead of rewriting it — the same append-only
discipline the `handoff` skill uses for dead-ends. Never run a standalone
"update the docs" pass outside a gate transition; if nothing changed since
the last gate, there's nothing to sync.

**Timeline.** Dated events go in `timeline.md`, not into `context.md` or
`investigation.md` as appended notes (a `## Correction` of a claim that was
false, and a Decisions entry added or superseded after the gate per
"Behavior changes beyond the confirmed scope", are the exceptions). At
each gate that flips a `Status:` or appends a `Verified:` line, whenever a
design question is raised or a design decision is recorded, and whenever a
behavior change is confirmed or reopened, append one row to `timeline.md` (workspace mode;
create it from `$WORKSPACE_ROOT/tickets/_template/timeline.md` if it doesn't
exist yet): date, Source `workflow`, who confirmed or acted, the event, and
a note (the `Verified:` verdict; the link or "not posted" for a design
question; who chose, among which candidates, for a decision; the quoted
before/after and who confirmed it, or `reopened: <premise>`, for a behavior
change). One row per
event, no other upkeep. Human-facing events (Jira status changes,
acceptance, deploys) are added when the user provides them, including
during Finish; you can't know them yourself.

**Timeline is a historical event log, not a source of current truth.**
Current requirements, findings, decisions and implementation status stay
authoritative in their owning ticket files (`context.md`,
`investigation.md`, `implementation.md`). A decision that is reopened or
superseded shows up as further rows; the current decision is the one in
`investigation.md`, not the latest row you happen to read.

A `## Correction` note doesn't just coexist with the claim it corrects —
it supersedes it. Anyone reading a confirmed ticket document afterward (a
verifier, a resuming session, any later phase) must treat a later-dated
`## Correction` section as overriding the contradictory claim in the
original body. The document's current position is the corrected one, not
the original one, even though `Status:` never stopped saying `confirmed`.
Reading only the original body and stopping there is reading a stale claim
as current — the exact failure this convention exists to prevent. A
`## Correction` note is for a claim that turned out to be false; because it
supersedes what it corrects, it must not be used to carry a design decision
(see "Design decisions are not findings").

**Evidence.** Raw material (query results, command output, logs,
screenshots) doesn't go into `investigation.md` or `test.md`, which stay
short. Put it in `$WORKSPACE_ROOT/tickets/<TICKET-ID>/evidence/` (create it
when first needed) as `E<n>-<short-name>.<ext>`, and add one row to the
`## Evidence` index of the document that relies on it: the ID, what it
shows, how it was obtained (command or query, date, environment), and the
file. Evidence IDs are unique within the ticket, not within a document:
before creating a file, take the next unused `E<n>` across the whole
`evidence/` directory, so `investigation.md` and `test.md` never both have
an `E1` and a bare "(E3)" always means one thing. Record the file as a
ticket-relative path, e.g. `evidence/E3-api-query.txt`, never a bare file
name, since the workspace is often not your cwd. A few lines a reader needs
to follow a claim stay inline. Cite by ID in Facts and in the negative-claim
table, e.g. "(E3)"; code anchors stay `file:line`. Redact secrets and personal data before saving and say so in
the row; Console and Network excerpts lose tokens, cookies and auth headers.
Screenshots, recordings and traces that others need to open go where
`conventions.md`'s "Stages / acceptance" says the team can open them; the row
still gets an `E<n>` and links there. For a browser check, How obtained gives
page or URL, time, build or version and tool. The row is what makes an evidence file usable: without what it
shows and how it was obtained, it can be neither judged nor reproduced.

**Supporting documents.** `investigation.md`, `implementation.md` and
`test.md` are summaries and current state, not containers for every detail.
What can't be re-derived by reasoning (an observation) is evidence; what we
authored (a deep-dive analysis, route comparison, runbook, dry-run
procedure, migration or rollout plan) may be a supporting document at
`$WORKSPACE_ROOT/tickets/<TICKET-ID>/supporting/<short-name>.md`, created
when first needed. A runbook's execution output is evidence, the runbook is
supporting, and the verdict stays in `test.md`. **Default is inline;
extraction is deliberate**, and only when both hold: (1) it has its own
structure or independently executable steps and can be understood without
the phase document; (2) the owning document can keep, in a few lines,
everything its gate needs. Length isn't the test, and "cited often" or "the
core document is losing scanability" are signals, not conditions.

- Material facts, anchors, verdicts and current-state conclusions stay in the
  owning document. A link to a supporting document is not an anchor.
- Exactly one owner, named on the file's first line (`Owner: test.md`);
  other documents may link to it in prose but don't index it in their own
  `## Supporting documents`. No `Status:` or gate of its own: its
  lifecycle follows its owning document and phase. (`test.md` has no
  `Status:` either; its completion is governed by the Implement gate, i.e.
  `implementation.md`'s `Status: complete`, not a field on `test.md`.) The
  owner indexes it, one row per document, in
  `## Supporting documents` (Document, Purpose, File as a ticket-relative
  path). `context.md` is never an owner.
- At a verifier gate, a supporting document that a gate-bound material claim
  materially relies on is part of the verification input (not the whole
  directory). It and its owner form one verification unit: if, after PASS,
  either one changes a material claim, or changes reasoning that a material
  claim relies on, that PASS no longer covers the draft and it is
  re-verified before it is confirmed. A typo or formatting change doesn't
  invalidate it.
- After the owner's applicable gate has passed (Investigate for
  `investigation.md`, Implement for `implementation.md` and `test.md`), an
  edit that leaves its conclusion unchanged needs nothing more. One that
  changes it is never a supporting-only edit: `investigation.md` gets a
  `## Correction`; `implementation.md` and `test.md`, which have no
  Correction convention and no verifier, have their summary updated in
  place.

## Independent verification at gates (v1 scope: Understand / Investigate / structured-bug-fix Phase 3)

**Design principles:**
> The verifier does not prove the draft is correct; it tries to find sufficient reason not to confirm it.
> PASS means "no blocking verification issue was found." It never means "the ticket is confirmed."

**Responsibility model:** Author (main agent, investigating) → fresh adversarial verifier (verdict only, never writes files or `Status:`) → human (sole authority to flip `Status:` to `confirmed`/`complete`). A verifier PASS is necessary but never sufficient to advance Status — that flip only ever happens after the human's explicit confirmation, exactly as elsewhere in this workflow.

**What counts as a material factual claim:**
> A material factual claim is one whose falsity would materially change the gate decision, root-cause assessment, implementation scope, or completion judgment.

Only material claims need anchors (`file:line` or equivalent). Supporting documents such a claim relies on are verifier input (see "Supporting documents"). Reasoning, interpretation, and hypothesis don't need anchors — they only fail verification if presented as fact without being labeled as such.

**A claim's evidence burden scales with its scope, not with whether it's phrased as inclusion or exclusion.** "This code path didn't execute" is a bounded claim — one trace settles it. "This repo is not responsible" and "this is the complete root cause" are both broad claims, and both need every plausible mechanism within that scope addressed, not just the one the author happened to check — a root-cause claim that only rules in the mechanism it found, without ruling out the alternates the same evidence is also consistent with, has the identical gap as an under-scoped exclusion. Exclusion claims ("X is not the cause" / "ruled out" / "checked, not responsible" / "immune") tend to be broad by default, which is why they're easy to under-evidence: a single evidence line (e.g., one file's last-modified timestamp) rules out the one mechanism it touches, not the module/repo/theory as a whole. Route any broad claim through the same gate as the root cause — including one reached informally mid-investigation, outside the formal diagnosis write-up, if it will be stated to the user as a reason to proceed (e.g., "you can hand this off now"). A claim doesn't get to skip verification for having been discovered off to the side instead of in the template.

**HARD_FAIL has six independent sources — all must be checked, none is optional:**
1. The claim lacks sufficient positive, traceable evidence. Absence of contradictory evidence is not sufficient for PASS. For a broad claim (an exclusion covering a whole module/repo/theory, or a root cause asserted as complete), evidence sufficient to address one mechanism is not sufficient for the full scope claimed — the verifier must confirm other plausible mechanisms within that scope were also addressed, not just the one path the author happened to look at. A negative claim with no stated search boundary lacks sufficient evidence by definition (see "Negative claims must expose their search boundary"). A risk raised by a verifier, a review or a precedent and stated as verified with no evidence from a matching environment lacks positive evidence in the same way.
2. The repo contains material evidence that contradicts the claim — found by independently inspecting nearby/relevant code, not just the anchors the draft supplied. Give the verifier full read access to the repo, not just the cited ranges.
3. The draft contradicts something already `confirmed`/`complete` in an earlier-phase ticket document — only checked where the calling command hands the verifier that earlier document (v1: `context.md` at the Investigate gate only, see scope note below). Read that document per the superseding-`## Correction` rule above first: a claim its own `## Correction` section already overturned is not the document's current position, so a draft that agrees with the correction (and disagrees only with the stale original) is not a contradiction. Once read that way, a contradiction says two claims disagree, not which one is wrong. If the draft's claim is the one that's unsupported or incorrect, fix or downgrade the draft (source 1) and leave the earlier document alone. Only append the earlier document's append-only `## Correction (<date>)` note (never a rewrite) when the new evidence shows the earlier document's current claim, not the draft's, no longer holds.
4. The draft treats a design choice (see "Design decisions are not findings") as settled: it sits under Decisions with no recorded choice by the decision owner, or it is filed as a hypothesis and marked resolved, or a candidate comparison counts an unverified claim as a cost or benefit without marking it unverified, or it is recorded in `context.md` (as an answered Open question or an appended update) with no matching Decisions entry, or it presents one candidate with neither a plausible alternative nor an explanation of why no second candidate exists, or a plausible candidate has neither a recorded falsification attempt nor an explicit "untested" with the reason. Declaring no preference does not waive this. A design decision is never confirmed by the draft's own findings.
5. The draft conflicts with — or can reasonably be read as conflicting with — a stakeholder's stated intent, requirement or preferred design direction recorded in `context.md` (a ticket comment, a review remark), and the draft presents the conflicting conclusion as settled or does not carry the conflict as an explicit unresolved question for the gate (see "Conflicts with stakeholder intent or design direction go to the decision-maker"). The verifier checks that the question exists and that the draft has not resolved it by its own reading; it does not require it to have been put to the decision-maker yet, because that happens at the gate, after verification. Unlike source 3, this is not settled by fixing or downgrading the draft alone: the draft must surface the conflict as a question. An ambiguous statement counts, and so does a conclusion that a candidate the statement favours is unsuitable. A statement of fact that verified evidence contradicts is not a conflict to raise; the draft says so, citing the evidence.
6. The draft's proposed candidate, fix or next step depends on a change to whether, when, in what order or how often an existing feature acts, outside the confirmed scope (see "Behavior changes beyond the confirmed scope"), and neither records it under Decisions with the owner's confirmation of its quoted before/after statement nor carries it under `## Open questions` for the gate. A candidate that isn't proposed only needs its changes shown at the gate; its questions may be closed once it is rejected or withdrawn. A Decisions entry that confirms only a technical route, a principle or a precedent's reading does not widen the scope; such an entry for a behavior change lists no candidates, so source 4's "among which candidates" doesn't apply to it. A risk recorded as a requirement on the strength of evidence alone, with no ticket requirement or owner decision putting it in scope, fails here too. Only checked where the calling command hands the verifier `context.md` (v1: the Investigate gate); elsewhere, report a suspected case as a SOFT_FLAG.

**SOFT_FLAGS** (surfaced with the gate summary, never blocking): an unaddressed alternate explanation; scope introduced in a restatement that the source material didn't state; a conclusion reachable with fewer intermediate assumptions (fact A → guess B → assumption C → explanation D → conclusion E, when A → E would suffice).

**Flow:**

```text
Author -> draft
   |
Fresh verifier #1
   +-- PASS / SOFT_FLAGS -> gate summary -> human decides
   +-- HARD_FAIL -> author repairs or downgrades the claim
                       |
                   Fresh verifier #2 (a new instance -- never verifier #1 again,
                   so it isn't anchored on its own first hypothesis)
                       +-- PASS / SOFT_FLAGS -> gate summary -> human decides
                       +-- HARD_FAIL -> STOP, report the exact unresolved claim,
                                        do not present a gate summary
```

Dispatch each verifier as a fresh agent with no shared context from the authoring
session — it must not be told the conclusion is expected to be correct.

**After BLOCKED.** The two verifiers above are one *automatic* budget: what
the author may spend without a human in the loop. When it runs out:

1. Stop as above. In workspace mode, record the BLOCKED line now (see
   Recording), not later. Tell the user the unresolved claim and what is
   still missing to settle it: evidence not found, a surface not searched,
   a question only they can answer.
2. Only an explicit instruction from the user to continue opens a new
   budget: at most two more fresh verifiers, run the same way. Don't
   continue without one, and don't refuse one because you judge the
   user's reason too thin; say what is still missing and let them decide.
3. Continuing is not confirming. After repairing the blocked claim, it
   goes to a fresh verifier (never one from the earlier budget) with the
   rest of the draft, and only that verifier's PASS lets the gate summary
   be presented. The user's go-ahead and the earlier budget's results never
   carry it past the gate.
4. If the new budget also ends in HARD_FAIL, stop again the same way. Each
   further budget needs its own explicit instruction.

**New evidence after a PASS.** If the latest verification of the draft
passed and evidence that isn't the author's own repair (a log, a ticket
comment, an answer from the user) then changes a material claim, that PASS
no longer covers the draft (see "Supporting documents"). Re-verification gets
two fresh verifiers; it doesn't inherit what earlier budgets left. The
author's own repair after a verifier finding spends the current budget.
**After BLOCKED, new evidence alone opens nothing:** report it with what is
still missing, and only the user's explicit instruction to continue opens a
budget (item 2 above).

**Recording** (on the ticket's `Status:`-bearing file, no new files):
`Verified: <date> — PASS`, `Verified: <date> — PASS — flags: <short list>`, or
`Verified: <date> — BLOCKED: claim 2 (root cause is X) lacks supporting code
evidence`. Keep the specific unresolved claim in the line — a bare `HARD_FAIL`
tells a future session nothing. Append, never replace: a later result goes on
a new line below the earlier ones, so a BLOCKED line stays visible after a
later PASS. A verification run mid-investigation, before the draft is
complete (for an exclusion about to be told to the user), is recorded as
`Verified: <date> — PASS (interim: <the claim checked>)`. It covers only that
claim: the gate still needs its own verification of the whole draft.

**Scope freeze for v1**: only `ticket-understand.md`, `ticket-investigate.md`,
and `structured-bug-fix.md` Phase 3 call this. All three answer "do we
understand this well enough for a human to confirm the next phase" — one
verification contract. Implement/Finish correctness is a different contract
(tests, diff review, acceptance criteria) and stays out of scope until this
version has run on real tickets and the SOFT_FLAGS noise / HARD_FAIL
false-positive rates are known.

**Cross-document contradiction check (v1 scope: Investigate gate only,
against `context.md`)**: HARD_FAIL source 3 above only fires where the
calling command explicitly hands the verifier an earlier confirmed
document. v1 wires this at Investigate only. Understand has no earlier
confirmed document to check against. structured-bug-fix Phase 3 and
Implement are not wired yet — extend only after this pilot has run on real
tickets, same discipline as the scope freeze above, not as a bundled
change.

## Design decisions are not findings

This workflow grew out of bug diagnosis: establish what happened, find who
owns the fix, implement. That fits *diagnostic* work, which asks "what is
true now?" *Design* work asks "what should become true?" — a choice between
plausible future system shapes — and needs different evidence: candidates
and a decision owner instead of a root cause. They are different claim
types, and a ticket can start diagnostic and cross into design partway
through Investigate: the findings establish the current state, then the
next question becomes "who should own this?" Investigate is responsible for
noticing that crossing, not only for finding root causes. There is no
separate design phase; the crossing changes how that question is handled,
not which command runs.

The gates above answer "is this claim about the system true?" A design
decision answers a different question. Evidence that a change is *feasible*
(an existing transport, a mature config model, a clean diff) never
establishes that it is *correct*. Don't route a design choice through the
same gate as a root cause, and don't let a well-supported set of findings
carry it there.

**Trigger** — check it when writing next steps and the gate summary, and
whenever a question of the form "should X own / live in / be authoritative
for Y?" appears; crossing happens mid-investigation, so checking once at
the start isn't enough. A next step is a design decision if it requires
choosing between plausible future system shapes, especially if it would:
- create or move a source of truth, or change which layer is authoritative
  for a concern;
- move responsibility across module, repo, or service boundaries;
- introduce an abstraction or shared interface other code will depend on;
- create precedence, fallback, override, or synchronization semantics;
- duplicate state or behavior that already exists elsewhere.

When unsure, ask: *does this introduce a second, independently mutable
representation of a concept, or a second owner of a behavior, that may
already have one?* If the answer might be yes, treat it as a design
decision. Not a trigger: fixing a defect in the layer that already owns the
behavior — that is diagnosis, however large the diff. That exception covers
the defect and its confirmed corrected behavior only: a fix that also
changes whether, when, in what order or how often an existing feature acts,
beyond that, is handled by "Behavior changes beyond the confirmed scope"
below.

**Handling:**
1. Findings go under Facts. A proposed design goes under **Candidates** —
   never under Decisions, and never under Hypotheses: a design question is
   not a hypothesis, and marking it "resolved" by picking an option is a
   decision made without its owner.
2. List at least two plausible candidates. One must be the existing
   mechanism for the same concept, if there is one — investigated as a
   first-class candidate, not dismissed because it isn't reachable from the
   path currently being inspected. "Not exposed here" is a finding about the
   transport, not about suitability. If, after investigating, no second
   plausible candidate exists, record why instead of inventing one — a
   strawman ("leave everything as is") satisfies the count and defeats the
   purpose.
3. For every plausible candidate — and always for one an earlier session,
   the ticket, or a reviewer already proposed — record what you looked for
   that would have invalidated it, and what you found. A candidate supported
   only by positive evidence hasn't been tested. Having no preference among
   them doesn't waive this. Where you can't test one (no access, no time),
   write "untested" and why; an untested candidate is presented as untested,
   never as validated. A constraint or cost used to count against a
   candidate is itself a claim, whether reported second-hand (a meeting
   note, a comment) or your own hypothesis. Until it is checked — on
   runtime and packaged state as well as source — it is unverified, and an
   unverified claim neither eliminates a candidate nor counts as a cost or
   benefit in a comparison. Show it as "unverified" and say what it would
   take to check or resolve it; then check it, rather than reasoning around
   it, before it influences the choice. A problem never checked can turn out
   to be a small task, and stating it as a blocker overstates its severity
   and complexity.
4. A design decision is confirmed only by an explicit choice among the
   candidates from the person who owns that decision — never by `Status: confirmed` on the investigation alone, and
   never by a verifier PASS. Stop, present the candidates and the
   falsification results, say plainly that this is a decision and not a
   diagnosis, and wait. The person with authority over that boundary decides;
   name who that likely is if the ticket or repo makes it clear. Raise it
   for team visibility before it is decided: if `conventions.md`'s "Design
   decisions" field names a channel, draft the question for the user to
   post there — the candidates, what was tried to invalidate each, what is
   still unverified, your recommendation if you have one, and any
   conflicting stakeholder statement quoted verbatim. The draft is for
   visibility, not because someone else must approve; the decision owner
   may well be the user. If the field is missing, ask the user once where
   such questions go and suggest saving the answer to `conventions.md`. This
   is a soft prompt: the user decides whether to post and whether to wait
   for replies. **Never post, comment on, or message the design question
   yourself:** draft it (a chat message, a Jira or issue comment) for the
   user to send. This doesn't change the suite's existing Notes repo
   automation rules.
5. Record the choice under Decisions in `investigation.md`: who chose, when,
   among which candidates, and where it was raised (a link, or "not
   posted"). That entry is the only place the choice is
   recorded as a decision. `context.md` is the requirements record, not a
   decision log: don't write a design choice into it, whether as a rewritten
   Open question or an appended update — it would read later as a
   requirement and hide who chose it. If an Open question in `context.md`
   turns out to hinge on the choice, point it at the Decisions entry
   ("answered by the Decisions entry in `investigation.md`: who, when")
   instead of resolving it in prose there.

## Conflicts with stakeholder intent or design direction go to the decision-maker

If a finding, a candidate's ranking, or a recommendation conflicts with —
or can reasonably be read as conflicting with — a stakeholder's stated
intent, requirement or preferred design direction, in the ticket, its
comments, or a review, especially about the same question, don't resolve it
by your own reading and don't record the conclusion as settled. Ambiguity in
what they said is the reason to ask, not a licence to pick the reading that
fits your conclusion.

**Facts are different.** A stakeholder's statement of fact ("service A owns
this", "plugin X isn't active") that verified evidence contradicts is not a
conflict to escalate: say so plainly, citing the evidence, as the suite's
Golden Rules already require — the statement is stale or wrong. Only
evidence you have actually checked can correct a statement; an unverified
finding never overrides one. A statement often mixes both ("X is handled by
function F and should be the source of truth"): evidence settles the factual
half, and the direction half still goes to the decision-maker. When you
can't tell whether a statement is fact or intent, treat it as intent and
ask.

**Handling:**
1. Quote the statement verbatim, with who said it and where.
2. Say what it appears to conflict with, and which readings are possible —
   side by side, each with the design it leads to, including a reading that
   differs from the one you or the decision-maker started with.
3. Put the question to the decision-maker at the gate: which reading
   applies, and should the conclusion stand, change, or be replaced? (It is
   not a contest: the conclusion may also satisfy the requirement behind the
   statement once that is read correctly.) Until they answer, the conclusion
   is a proposal, not a finding.

Order matters: before the gate, the draft only has to carry the conflict as
an explicit unresolved question (that is what verification checks);
actually asking the decision-maker happens at the gate, after
verification. A draft that carries the question is not a failure.

**When to suggest asking the statement's author.** Not every ambiguous or
doubtful statement needs its author (a ticket creator, a commenter), and
you shouldn't ask before you have looked: at Understand, only record the
ambiguity. Suggest asking only when all three hold:
1. The statement expresses intent, a requirement, or a design direction,
   rather than a fact you can verify. A requirement can be ambiguous too
   ("each property should have one language value" may mean one canonical
   value, or only one value for the front-end metadata).
2. It has two or more reasonable readings that lead to different designs.
   If the readings converge on the same design, don't ask.
3. Code and docs can't settle it, and choosing wrong is costly — the
   design-decision trigger (a new or changed source of truth, ownership, or
   boundary).

Don't suggest it for a symptom description, a verifiable claim of fact, a
suggestion the decision-maker is free to depart from, or a cheap, reversible
change. When all three hold, lay the readings out side by side at the gate
and draft one line for the user to send: "You said X — do you mean (a) or
(b)?" It is a soft prompt: the decision-maker may hold the same misreading,
which is why the readings are laid out, and whether to ask is theirs. Never
send it yourself.

Watch especially for a conclusion that a candidate is "unsuitable",
"impractical" or "not the right fit" when the statement favours that very
candidate: it needs this step before it is stated, not after. A conflict
that is only ever fixed by downgrading your own draft, and never raised, is
still an unsurfaced conflict.

## Behavior changes beyond the confirmed scope

A ticket confirms which behavior should change. A candidate, fix or diff can
also change existing behavior that nobody confirmed. Such a change is a
decision for its owner, not a technical route, even when the code lives in
the layer that already owns the feature. Promotions, ads, paywalls and other
marketing surfaces are the usual case: their timing is a product or business
rule.

**The confirmed scope** is what `context.md` confirmed (its Expected behavior
and In scope; for a bug, the corrected behavior), plus each Decisions entry in
`investigation.md` whose owner confirmed a quoted before/after statement. A
Decisions entry that confirmed a technical route, a principle ("one dialog at
a time") or a precedent's reading does not widen it, and neither does a
direction given in chat. A feature that `context.md` merely mentions, as part
of the symptom or as the other side of a conflict, is not thereby in scope:
the question is whether *this change* to it was confirmed. In standalone
mode, the confirmed scope is the request the user confirmed.

**Trigger.** A change outside the confirmed scope to whether, when, in what
order or how often an existing feature acts, including the conditions that
trigger it (a timer, a page-view count, a guard). "Feature" means what a
user, caller or downstream consumer can observe: in a UI, what appears and
when; in a CLI, library, API or pipeline, the output, exit codes and emitted
events or records, with their order, timing and retry counts. A change no
consumer can observe (a cache or batching change with identical output) is
not a trigger; a delay or suppression a user can see always is.

### At Investigate: ask it on its own

Analyze every candidate for the behavior changes it would bring, and at the
gate show them per candidate, so the owner can compare. Only the changes the
proposed candidate depends on block `Status: confirmed`. When a candidate is
rejected or withdrawn, close its questions: mark each `closed: candidate <X>
not chosen (<who>, <date>)` and leave it in place. Choosing a candidate
closes the other candidates' questions; it does not confirm the chosen one's
own changes. Those are still asked with their before/after statement, as
below.

1. Write the change as a before/after statement in the terms a user or the
   business sees: "Today, X happens. After this change, Y happens." Say what
   triggers it before and after, and for a delayed behavior whether it
   resumes, restarts or is cancelled. Example: "Today the newsletter promo
   shows 8 s into the page even while Email Share is open. After this change
   it waits until Email Share closes, then starts its 8 s again."
2. Carry it under `## Open questions` until it is answered or closed, and
   ask the decision owner to confirm that statement, separately from any technical
   choice. Never offer it only as options of a technical route when every
   option assumes the change: choosing among them is not consent to it. If
   an earlier confirmation took the form of a route, a principle or a
   precedent, ask again with the statement.
3. The owner may be a product or ad owner rather than the user. Say so if
   the ticket or repo makes it clear, and draft the question for the user to
   send, as in step 4 of "Design decisions are not findings". Record the
   answer the user reports, naming who gave it; if no owner can be
   identified, the user decides and is recorded as the decider.
4. Record it under Decisions: the statement quoted, who confirmed it, when,
   and where it was raised (a link, or "not posted"). It lists no
   candidates. If the change exists to deal with a risk, add
   `Premise: <the risk> — verified (<evidence ID>)` or `— unverified`.
   Append a `timeline.md` row. Investigate doesn't set `Status: confirmed`
   while a change the proposed candidate depends on is unanswered.

**When two features conflict.** First state the failure a user meets when
both are present (for example, "Tab moves focus out of the inner dialog; one
Escape closes both"). List "make the shared mechanism safe for both" as a
candidate, always; if it doesn't work, record what you tried and why, as for
any candidate. Keeping the features apart (suppressing, delaying or reordering
one) usually covers only the cases you can schedule and is itself a behavior
change for the steps above. A precedent that kept two specific features apart
decided that pair in its own ticket; applying it elsewhere is a new rule, so
say that you are extending it.

### Evidence and scope are separate questions

Evidence establishes what happens. Only the ticket's requirements or the
owner's decision put a risk in scope, and only the before/after statement
decides how it is handled. A risk raised by a verifier, a reviewer or a
precedent ("the promo could open over the new dialogs") starts as unverified:
- for what live users see today, check production read-only where you are
  authorized to, per "Never manufacture failure against live or shared
  state";
- for a problem the branch introduces, reproduce it locally or on a test
  environment.

A verified risk is still not a requirement: showing that two pop-ups do stack
doesn't decide that one should wait. A user restating the risk is a statement
of fact to check, not a decision. If you can't check it, tell the user what is
known and how it could be checked. The owner may decide to handle a risk that
was never reproduced; record that decision with its `Premise:` still
`unverified`.

### At Implement: compare actual behavior before and after

Before `implementation.md` is marked `complete`, work out from the code, not
the plan, how each existing feature the ticket's change touches behaves
before and after: its trigger conditions, guards, timers and order.

**The baseline is where the ticket's branch left its target branch**: the
merge base of the branch and the branch it will merge into
(`git merge-base HEAD <target>`). Compare the working tree against it, so the
ticket's committed and uncommitted changes are both covered; an empty
`git diff HEAD` doesn't mean nothing changed. `git diff <base>` doesn't show
new files that haven't been `git add`ed, so check `git status` for untracked
files too and count the ticket's among its changes. Record the target branch and
the base sha under `## Behavior changes`. If the target branch isn't clear,
ask. Leave the user's own edits that aren't part of the ticket as they are,
and don't list them as the ticket's changes; if you can't tell whether an
edit belongs to the ticket, ask.

Under `## Behavior changes`, list each change with the requirement or Decisions
entry that allows it; the ticket's own change can be one row citing the
`context.md` line it implements. If nothing changed, write one line naming
what was checked: `None — checked <features, guards, timers>`.

- **A citation covers only what its quote says.** If a Decisions entry says
  "the promo waits until Email Share closes" and the diff also makes its
  timer restart from zero, the restart is an extra change with no citation.
- **An extra change is reverted, or confirmed** by its owner and recorded
  under Decisions as a new entry marked `(added at Implement, <date>)`, with
  a `timeline.md` row. Asking without an answer doesn't count. Until then,
  Implement doesn't set `complete`.
- **A timing change gets a targeted check**, an automated test or a manual
  observation recorded in `test.md`, that would give a different result for
  the plausible alternatives (resume versus restart, before versus after).

### When a later fix removes a decision's reason

A decision's recorded reason is its `Premise:` line, or, in an entry written
before that field existed, its `Why:` line or the reason stated in its text.
When a fix removes the problem that reason names (a
focus-trap stack makes stacked dialogs safe, so delaying the promo no longer
protects anything), don't keep building on that decision. Say that its reason
is gone, and ask the owner whether it has an independent one; if not, revert
it. Record the outcome as a new dated Decisions entry that supersedes the old
one, plus a `timeline.md` row; it is not a `## Correction`, since the old
entry was a decision, not a false claim. This applies at Implement. A review
fix after `complete` goes back through `/ticket-implement`, which sets
`implementation.md` back to `draft` and repeats this check and the
before/after comparison from the same baseline. While a reopened decision
has no answer from its owner, `implementation.md` stays `draft`, even if
every row still cites the old entry and the tests pass.

Implement may add three kinds of entry to a confirmed `investigation.md`: a
`## Correction`, a Decisions entry `(added at Implement, <date>)`, and a
Decisions entry that supersedes an earlier one. Nothing already there is
rewritten.

## Negative claims must expose their search boundary

"Not found", "not used", "not exposed", "no consumer", "not active",
"doesn't exist", and every exclusion ("ruled out", "checked, not
responsible") are claims about the surfaces searched, not about the system.
A negative claim's evidence *is* its search boundary — without one it can't
be verified, only believed.

**Every negative claim recorded in a ticket document states** the surfaces
searched (and how — the query, command, or file read) and the surfaces
plausibly relevant but *not* searched. Surface classes to consider, not all
will apply:
- repository source;
- resolved dependencies, including where the installed or pinned version
  differs from the local checkout;
- runtime or packaged state: container or image contents, mounted volumes,
  generated files, installed artifacts;
- sibling, upstream, or dependency repositories that aren't in the usual
  repo map;
- external or remote configuration.

**The evidence boundary is not the normal repo boundary.** The repo map
says where code is usually edited, not everywhere the relevant behavior can
live. Inspect runtime and packaged state read-only (see "Never manufacture
failure against live or shared state").

**An empty result is re-run before it counts.** Re-run it once with a
materially different formulation — drop punctuation or arguments, change
case, search the symbol instead of a call form, search from the other
direction — before recording it. A single empty search is insufficient
negative evidence: it only shows that one formulation, on one surface,
found nothing — the thing may exist under a different spelling or call
form.

**A negative finding without a recorded search boundary doesn't get "don't
retry" status.** Dead-ends and checked-not-responsible entries exist to save
a later session from repeating work, which is only safe when the boundary is
visible. An entry without one is a lead to re-check, not a closed door. This
is a persistence problem, not only a search problem: a weak negative written
down once and marked "don't retry" compounds across sessions instead of
being corrected.

**Coverage independence.** A fresh verifier is cognitively independent — not
anchored on the author's reasoning — but one that repeats the author's query
on the author's surface shares the author's blind spot, and its PASS means
little. For a draft containing negative claims, the verifier's job is to try
to overturn each one, not reconfirm it: run at least one materially
different query or inspection method, and inspect at least one plausible
surface class the author did not *search* — the author's "not searched"
list is a valid place to pick one. If the author already searched every
plausible surface class for the claim, the verifier states why no further
class exists and challenges the claim by a different method or from a
different direction instead.

## Prior knowledge is a lead, not evidence

Investigate starts by consulting the workspace's cross-ticket knowledge: the
indexes listed under `conventions.md`'s "Knowledge sources" (by default
`complete-ticket`'s `knowledge/private/repo-relationships-index.md`), and
only the documents their matching entries point to. That knowledge records
what was true where and when it was written. Code moves, and a document can
have been wrong from the start, so it narrows where to look and never settles
what is true now.

- **Re-check before relying.** Before a consulted document supports a fact,
  root cause, owner or exclusion, check it against the current code and cite
  the current anchor or evidence ID. Mark each one in `investigation.md`'s
  `## Prior knowledge` with the handoff resume marks: ✅ confirmed,
  ⚠️ changed, ❌ gone or contradicted, or "not used". The mark judges what
  the document says, not the code around it: if every claim it makes still
  holds, it is ✅ even when nearby code it never mentions has changed. For a
  `knowledge/private/repos/` file (repo observations), the mark judges each
  line used, not the file: its lines are unrelated to each other. Lines not
  used get no row; "not used" is only the single row for such a file opened
  with nothing relevant. A correction and the line it supersedes share one
  row, for the correction.
- **A document is not an anchor.** A material claim whose only support is a
  consulted document lacks positive evidence (HARD_FAIL source 1), however
  confident the document sounds.
- **Earlier exclusions are leads too.** "X was ruled out in ABC-12" bounded a
  search of older code, even when it recorded its boundary. Re-check it
  before you state it as an exclusion, per "Negative claims must expose their
  search boundary".
- **Don't fix the source here.** A ⚠️ or ❌ document is recorded in this
  ticket and mentioned in the gate summary; this workflow doesn't edit
  knowledge documents. For a ⚠️ or ❌ `knowledge/private/repos/` line, the
  gate summary may add one sentence that the user can ask `observe` to
  record a correction; Investigate never records it itself. `observe`, run
  when the user explicitly asks, is the sanctioned way to add observations
  at any phase: this rule doesn't block it.
- **No match is normal.** Record that nothing matched and investigate as
  usual. A weak match stretched into a relationship anchors the investigation
  on the wrong place.

Prior knowledge changes where you look first, not the gates: the verifier
budget, `Status:` rules and evidence burden are unchanged.

## Conventions that apply to every change

Some workspace documents apply to every change in a repo or environment,
whatever the ticket is about: how code and PRs are written and reviewed, how
the app is run and checked locally. A lookup by area doesn't reach them, so
`conventions.md` lists them under "Always read", each entry scoped to the
repos or environments it covers (repo names as in `ecosystem.md`,
environments as in `test.md`). If that section is missing, there are none;
mention once that such documents can be listed there. This needs a
workspace: in standalone mode there is no `conventions.md`, and this section
doesn't apply.

- **When: read the documents before the decision they govern.** Implement
  reads a repo's entries after it confirms the owner repo and before it
  edits, and an environment's entries before it chooses where, and with what
  tool, to verify. Read the documents themselves at that point, not
  Investigate's record, a handoff or a conversation summary of them.
  Investigate lists the entries for the ticket's repos under
  `## Prior knowledge`, and reads a document already when it can affect
  which candidate is chosen (a rule a candidate would break) or how the
  change will be verified (which environment can show the behavior).
- **They are rules, not leads.** Prior knowledge says what the code did;
  a convention says how to write the change, so it isn't re-checked against
  the code before it applies. Record each one that applies under
  `implementation.md`'s `## Conventions applied`: followed, not applicable,
  or departed from with the user's agreement. A departure is asked, not
  decided: name the rule and your reason.
- **A convention and a minimal diff answer different questions.** Minimal
  diff decides which files and lines the change touches; the conventions
  decide what a touched file must then follow. "Keep the diff small" is not
  a reason to skip a convention in a file the change already touches.
- **Judge a convention by recent practice.** When no recorded convention
  covers a style question, or one looks out of date, look at recent history:
  files added and conversion commits over recent months, and review
  comments. Whole-repo totals are dominated by old code, and a missing lint
  rule says nothing about what reviewers ask for. Tell the user what you
  found; don't settle it yourself.

## Never manufacture failure against live or shared state

Applies wherever this workflow reproduces a bug, tests a trigger
condition, or verifies a check — not just the known-bad-input rule below.
Manufacturing a failure, trigger condition, or negative test by mutating
production or other live/shared state (rows in a shared database, a
shared staging environment, a shared third-party sandbox account, a queue
other workflows read from) needs explicit human direction and an
established safe procedure — this is not the agent's own judgment call to
make, no matter how necessary it seems. Fabricating destructively inside
an isolated, disposable environment whose state isn't shared with other
users or workflows doesn't need that sign-off — use one there instead of
touching live/shared state whenever a safe isolated option exists.
Against live/shared systems, use read-only observation rather than
manufacturing the condition — who's authorized to read what is a
separate question this workflow doesn't define.

## Decorative checks

Applies to any check written into this workflow — a gate verifier's
evidence, a diagnostic query in Investigate, an audit in
structured-bug-fix, a verification command in Implement. For each one,
ask: "would this check's output differ between the case where the
condition it's supposed to catch is absent and the case where it's
present?" This is a comparison across two states, not a single
hypothetical readback of the check's current output — if the data you're
looking at already has the defect present and the check correctly shows
that, the check isn't decorative; matching a reality that's already bad is
not the failure mode. If the honest answer to the two-state comparison is
"no — it would show the same thing either way," the check is decorative —
it carries zero information no matter how official it looks, and
restating it in your own words (not just re-reading the sentence someone
else wrote) is usually what forces this
out; a check can survive several rounds of review unquestioned precisely
because everyone re-read the same description instead of asking what it
delivers. A decorative check sitting directly in front of an irreversible
action (a write, a delete, a send with no undo) is worse than no check at
all — it converts "we don't know" into a false "we verified."

Passing on known-good input only proves the check doesn't false-positive —
that's the easy half. Where the check can be exercised safely in an
isolated fixture or disposable sandbox whose state isn't shared with other
users or workflows, run it against known-bad input (an empty bucket a
`GROUP BY` should surface, one deliberately corrupted fixture, a stubbed
failure) and confirm it actually fails (see "Never manufacture failure
against live or shared state" above — this is that rule applied to
checks). For a check against live or otherwise non-fabricable state,
state concretely what observable result would constitute the bad case
(would this row be included, excluded, or silently absent?) and why the
check would produce a different result for it — reasoned through by hand,
not manufactured. A check whose failure path has neither been observed nor
demonstrated this way is not yet strong verification — it's been watched
nodding along.

**A check counts only if it could have failed.** This holds for manual and
browser checks as much as for automated ones. Choose the evidence that fits
the check and record it in `test.md` next to the check:

- A check that something does *not* happen ("the offer doesn't open while
  Share is open", "no error is logged", "the request isn't sent") passes just
  as well when that thing can't happen at all where the check runs. It needs
  a positive control: in the same environment, by the same trigger path and
  from an equivalent starting state, show that the thing does happen without
  the condition (the offer opens at 8 s when Share stays closed), then check
  that it doesn't with it. The control observes the feature's own behavior;
  it doesn't manufacture a failure, so the rule above doesn't excuse it.
- Other checks use a known-bad version (the baseline, or the fix reverted)
  or a controlled input (the known-bad input above), and show the check
  fails on it.
- Where producing the bad case would mean changing live or shared state,
  the reasoned bad case above counts instead: what observable result the
  bad case would give and why the check would tell it apart. Record it as
  reasoned, not observed.

If none of these can be produced, the check is `unverified`, not passed: say
what stopped it and what would let it fail (an environment where the trigger
fires, a fixture). Switching tool or environment fixes the tool choice; only
this evidence makes the check count.

**Build the known-bad version outside the working tree.** The working tree
may hold the user's uncommitted edits, and they aren't yours to restore.
Make the bad version in a scratch copy or a temporary worktree (`git
worktree add <dir> <base>`, or copy the files you need), run the check
there, and delete it afterwards. In the working tree, never use a command
that discards or overwrites changes to set up or undo a control: `git
checkout -- <path>`, `git restore`, `git reset --hard`, `git clean`, or
`git stash` (a stash can fail to come back cleanly). Before and after the
control, note `git status` and the diff of the working tree; record that
they match. If they differ, stop and report it to the user first.

**Required checks decide `complete`.** Each requirement and each
behavior-setting Decisions entry in force (see "Every confirmed requirement is
implemented" below) needs at least one required check; `test.md` names what each check is for in its `For` column.
A check of a Decisions entry that was later superseded stays in `test.md`,
marked "superseded by <entry>", and no longer counts toward `complete`,
pass or fail; the superseding entry needs its own required check (a reverted
promo delay is checked as "the promo shows at 8 s again", not as "the promo
waits").
A further check of something a required check already covers may be planned
as optional. Every required check needs a recorded result. A required check
that is missing, not run, or `unverified` blocks `implementation.md`
`complete`, unless the user explicitly accepts that item as unverified:
record who accepted it and when in `test.md`, with a `timeline.md` row. A
required check that failed, or that turned out unable to fail (decorative),
always blocks like a failed verification command; acceptance doesn't apply
to it. An optional check is recorded as it went (passed,
failed, `unverified`) and doesn't block. An optional check that turns out
unable to fail (it accepts the known-bad input) is recorded as decorative and
counts as no evidence for anything; it doesn't block either. A label is set when the check is
planned: at the gate, a required check is not relabeled optional without the
user's agreement, and a requirement whose only check is labeled optional
still needs a required one.

**Acceptance after merge is a follow-up, not a required check.**
Implement verifies where the agent can: usually local. Acceptance that was
planned from the start to happen after merge, by the user, in a staging, UAT
or production environment, is listed in `test.md`'s "Verification by
environment" as pending, with its steps and expected result as user actions,
and Finish carries it into `handoff.md` and the PR notes. It doesn't block
`complete`, and a local result is never reported as one of those
environments' results. This doesn't apply to a check already planned as
required: one that can't run now stays a required check under the rules
above (`unverified` until it runs, the user accepts it, or the user agrees
to a substitute). Moving it to after-merge acceptance is a relabel, which
needs the user's agreement; a local mock checked in its place is a
substitute.

**A substitute environment needs the user's agreement.** A required check
runs where `test.md` planned it (the tool or environment recorded for it).
Using results from anywhere else to satisfy it is a substitute, whatever the
reason: the planned check can't fail there, or the planned environment isn't
available this time (no device, no screen reader, no access). Substitutes
include a modified copy of the tool, a different environment, a fixture that
changes the starting state, or a narrower check (a fake-DOM attribute test
for a screen-reader check). Propose the substitute and run it so the user
decides with the evidence. But the planned row stays `unverified`, and
`implementation.md` stays `draft`, until the user agrees that the substitute
stands in for it. Keep the planned check in `test.md` with the substitute's
evidence next to it, and record who agreed and when, with a `timeline.md`
row. A substitute can leave out exactly the condition the planned check
covers.

**Every confirmed requirement is implemented.** Passing checks show that
what was checked works; they don't show that nothing was left out. Before
`complete`, fill `## Requirements implemented` in `implementation.md`: one
row for each requirement and behavior-setting decision in force, and within a
row each case it names (each panel, each order, each path). In force means
confirmed (`context.md` Expected behavior, Decisions in `investigation.md`)
and not superseded: a Decisions entry or `## Correction` that supersedes an
earlier one replaces it, so list the later one and only what it still
requires. A behavior an owner agreed to remove (a reverted delay) is not
`missing`; don't put it back. For each, give where the current code
does it (`file:line`, read now, not taken from the plan or from
`test.md`'s description) and the required check that covers it. A case with
no implementation is `missing`. A case whose check skips it (a test that
leaves it out, a row that claims more than its test runs) needs a required
check. A `missing` case blocks `complete` unless the user defers it
explicitly: record who and when, with a `timeline.md` row. A deferral takes
that case out of this ticket, and its required check with it: record the
case as deferred in `test.md` (who, when), not as failed. Every other case
keeps its check. If one check covers a deferred case together with cases
still in scope (one row for both panels), split it, so the cases in scope
keep a passing result of their own.

## Common rationalizations

| Rationalization | Correct response |
|---|---|
| "The change is small, so I can skip Understand or Investigate." | Small changes still need the same gate; use `/ai-engineering-workspace:ask` if unsure where the ticket is. |
| "`context.md` or `investigation.md` looks complete enough." | Check only the literal `Status:` value. `draft` or missing means stop. |
| "I can continue into the next phase while I have momentum." | Stop at the gate and tell the user the next command to run. |
| "Verification failed, but the failure looks unrelated." | Do not mark implementation complete and do not suggest Finish. Report the failure and stop. |
| "The notes repo and implementation repo are basically the same workflow." | Treat them separately. Implementation repos are never auto-committed or pushed. |
| "The verifier passed, so I can mark `Status:` confirmed myself." | PASS only means no blocking issue was found. The human still has to explicitly confirm before `Status:` changes. |
| "Verification was BLOCKED, but the user said to keep going, so the claim is accepted." | Continuing opens a new verification budget; it doesn't confirm anything. Repair the claim and send it to a fresh verifier before any gate summary. |
| "I couldn't find evidence against the claim, so it passes." | Absence of contradicting evidence is not evidence for the claim. It still needs positive, traceable support. |
| "This is just ruling something out, not asserting the root cause, so it doesn't need the same verification." | A broad claim's evidence burden doesn't shrink because it's phrased as a negative — route it through the same gate regardless of phrasing. |
| "I found this while investigating something else, so it's a side observation, not part of the diagnosis." | If it will be stated as a reason to proceed, it's a material claim regardless of where it was discovered. |
| "This check passed, so the thing it verifies is fine." | Compare the check's output with the condition absent versus present. If it wouldn't differ, the check is decorative regardless of how official it looks. |
| "This check has always passed, so it must be reliable." | Its failure path needs to have been observed on known-bad input, or — where fabrication isn't safe — concretely reasoned through. Neither yet? Not strong verification, just watched nodding along. |
| "The existing mechanism makes this easy to implement, so the design is settled." | Ease of implementation is a feasibility finding. Whether it should own the value is a design decision: list candidates, including the existing owner, and try to invalidate each plausible one. |
| "I have no preference among the candidates, so there is nothing to falsify." | Every plausible candidate needs a recorded falsification attempt or an explicit "untested" with the reason. No preference is not an exemption; it just means nobody has been tested yet. |
| "This route removes an unresolved blocker from the critical path, so it's the better route." | Not needing an open question answered is a cost saving, not evidence of correctness. The question may be the real decision: keep it open and put it to the decision owner. |
| "I'll note the answer to that open question in `context.md` so it's visible." | `context.md` is requirements. A design choice written there reads later as a requirement and hides who chose it. Record it under Decisions and point the open question at that entry. |
| "It's only a hypothesis, but it's surely a real problem, so I'll count it against this candidate." | Unverified is unverified: mark it as such, don't score it, and check it. It is usually cheaper to verify than to reason around, and a problem nobody checked can turn out to be a small configuration task. |
| "The comment's meaning is obvious to me, so there's nothing to compare." | The reading that feels obvious is the one least likely to be challenged. List the other reasonable reading and the design it leads to; if they diverge on something costly that code can't settle, suggest asking the author. |
| "The comment is ambiguous, so my reading of it is fine." | Ambiguity is the reason to ask. Quote it, lay out the readings, and let the decision-maker say which applies before you state a conclusion that depends on one. |
| "My finding says the candidate the comment favours is unsuitable, so the comment is simply outdated." | A preference or design direction isn't made outdated by your finding: that is a conflict to raise, not to resolve. Say the comment and the finding disagree, and ask. Only a statement of fact that verified evidence contradicts is just corrected, citing the evidence. |
| "That constraint came from a meeting note, so it's a given." | A second-hand constraint that eliminates a candidate is a claim. Verify it — including on runtime and packaged state — or mark the candidate untested; don't use it to rule the candidate out. |
| "The existing owner isn't exposed on the path I'm inspecting, so it isn't a practical option." | "Not exposed here" describes the transport, not suitability. Investigate it as a candidate. |
| "The search returned nothing, so nothing uses it." | One formulation on one surface. Re-run it differently and record what was and wasn't searched. |
| "The verifier re-ran my search and got the same result, so the negative claim is verified." | Same query on the same surface shares the same blind spot. The verifier must try to overturn it with a different query or method and a surface class the author didn't search. |
| "It's in the dead-ends list, so I shouldn't re-check it." | Only if it records its search boundary. Without one it's a lead, not a closed door. |
| "An earlier ticket's notes already established this, so it's a fact." | The notes are a lead. Re-check against the current code and cite the current anchor; the code may have moved or the notes may be wrong. |
| "Nothing in the knowledge index fits exactly, but this entry is close enough." | No match is a normal result. Record it and investigate from the code; a stretched match anchors you on the wrong place. |
| "The user already confirmed this route, or the principle or precedent behind it, so the behavior change is approved." | Only a confirmation of the before/after statement widens the confirmed scope. Choosing among routes that all assume the change, agreeing to "one dialog at a time", or pointing at a precedent is not consent to it. A precedent decided its own pair. |
| "The owner chose this candidate, so its side effects are approved." | Choosing a candidate closes the other candidates' questions. Its own changes outside the scope still need their before/after confirmed. |
| "The risk is verified now, so handling it this way is in scope." | Evidence says what happens. Whether to handle it, and how, is the owner's before/after decision. |
| "It only changes the show condition, so it's a technical detail." | Whether and when a feature shows is the behavior. Unless that change is in the confirmed scope, it is a decision for its owner. |
| "The behavior changes are the ones in my plan, and they cite the decision." / "`git diff` is empty, so nothing changed." | Compare actual behavior before and after, from the merge base with the target branch: committed changes count too. A citation covers only what its quote says: a timer that now restarts is an extra change. |
| "Keep the diff minimal, so I won't convert the rest of this file." | Minimal diff decides which files the change touches; the conventions decide what a touched file must follow. Name the convention and ask before departing from it. |
| "Most of the repo is written the old way, and no lint rule asks for this." | Old code dominates totals, and lint isn't where review conventions live. Read the "Always read" documents and recent history, and tell the user what you found. |
| "I already know this repo's conventions from Investigate (or the summary)." | Read the "Always read" documents themselves after confirming the owner and before editing, and again before choosing how to verify. |
| "The offer didn't appear, so the suppression works." | Only if, in the same environment and by the same path, it does appear without the condition. Otherwise the check is `unverified`; if it's required, that blocks `complete` until verified or accepted by the user. |
| "I'll put the baseline back with `git checkout -- .` (or a stash) for the control, then restore my change." | That also discards the user's uncommitted edits, and a stash can fail to come back. Build the known-bad version in a scratch copy or temporary worktree, never in the working tree. |
| "I made the check able to fail in a scratch copy of the tool, so it passes." / "The planned environment isn't here, so this nearby check will do." | Results from anywhere other than where `test.md` planned the check are a substitute: propose it with the evidence, and keep the row `unverified` and the ticket `draft` until the user agrees. |
| "This old Decisions entry has no implementation, so it's missing." | Check whether a later entry superseded it. Only requirements and decisions in force count; a behavior the owner agreed to remove stays removed. |
| "The tests pass and `test.md` says both panels, so every requirement is done." | A green suite shows what it runs; a record shows what someone wrote. Find each case of each requirement in the current code, and its check. |
| "This check couldn't be run, so I'll call it optional." | Whether it ran doesn't change its label. A planned required check stays required unless the user agrees; leave it `unverified` and ask. |

## Red flags

- Reading code during Understand.
- Editing code during Investigate.
- Running Implement before `investigation.md` has `Status: confirmed`.
- Recommending Finish before `implementation.md` has `Status: complete`.
- Rewriting confirmed investigation history instead of appending a correction.
- Losing track of `WORKSPACE_ROOT` when it differs from the implementation repo.
- Treating a verifier's PASS as equivalent to the human's confirmation.
- Re-running a HARD_FAIL through the same verifier instance instead of a fresh one.
- Letting a verifier write to a ticket file or flip a `Status:` value itself.
- Confirming an investigation draft without giving the verifier `context.md` to check for contradictions.
- Stating an exclusion ("X is ruled out", "not responsible") to the user as settled without routing it through verification, especially one backed by a single evidence line or discovered outside the formal diagnosis draft.
- Trusting a check that would show the same result whether the condition it checks is true or false — especially one guarding an irreversible write/delete/send.
- Treating a check as proven because it passed on known-good data, without ever having seen it fail on known-bad data or, where that isn't safely fabricable, reasoned through why it would.
- Recording a design choice under Decisions on the strength of findings alone, or on the investigation's `Status: confirmed`.
- Dismissing an existing mechanism because it isn't reachable from the path being inspected.
- Recording a negative finding without the surfaces searched and not searched.
- Treating a single empty query as a finding.
- A verifier reconfirming a negative claim with the author's own query on the author's own surface.
- Honoring a dead-end that records no search boundary.
- Citing a knowledge document (a findings note, a repo-relationship card) as the evidence for a fact, root cause, owner or exclusion.
- Opening every document a knowledge source covers instead of only the entries that match the ticket.
- Editing before reading the owner repo's "Always read" documents, or choosing a verification tool before reading the environment's.
- Counting a negative check ("X doesn't happen while Y") without having seen X happen without Y in the same environment.
- Marking `complete` on a required check passed in a substitute environment the user hasn't agreed to.
- Marking `complete` without `## Requirements implemented`, or with a case of a requirement that has no `file:line` in the current code.
- Setting up or undoing a negative control in the working tree with `git checkout -- <path>`, `git restore`, `git reset --hard`, `git clean` or `git stash`.
- Marking `complete` while a required check is missing, not run, or `unverified` without the user's recorded acceptance.
- Posting, commenting on, or messaging a design question yourself (a chat message, a Jira or issue comment). You draft; the user sends.
- Filing a design choice under Hypotheses and marking it resolved.
- Writing a design choice into `context.md` — as an answered Open question or an appended update — instead of a Decisions entry.
- Concluding that a candidate is unsuitable when a stakeholder's stated direction in the ticket favours it, without quoting the statement and asking the decision-maker.
- Resolving an ambiguous stakeholder statement of intent or direction by your own reading, or overriding a statement of fact with a finding you haven't verified.
- Eliminating a candidate with a constraint nobody has verified, counting an unverified hypothesis as a cost in a comparison, or choosing a route because it sidesteps an open question.
- Putting a behavior change to its owner only as options of a technical route, or relying on a confirmation that never stated the before/after.
- Marking `implementation.md` `complete` with a behavior change the cited requirement or Decisions quote doesn't describe.
- Keeping a decision after a fix removed its recorded reason (`Premise:`, or an older entry's `Why:`), without putting it back to its owner; or marking `complete` while a reopened decision has no answer.

## Exit criteria

- Understand exits only after the ask is restated and `context.md` is confirmed
  in workspace mode.
- Investigate exits only after facts, hypotheses, owner, and next safe action
  are summarized and `investigation.md` is confirmed in workspace mode. If
  the next action is a design decision, it exits only after its owner has
  chosen among the candidates and that choice is recorded; the
  `Status: confirmed` line is not set while one is unresolved. The same holds
  for a behavior change outside the confirmed scope that the proposed
  candidate depends on: its before/after statement is confirmed by its owner
  and recorded under Decisions first. Questions of rejected candidates are
  closed, not answered.
- Implement exits only after the minimal change is made, configured
  verification has passed or is explicitly `N/A`, `## Behavior changes`
  records its baseline and lists every behavior change since that baseline,
  each covered by what its citation says (or `None — checked …`), each
  timing change has a targeted check, no reopened decision is waiting for its
  owner, every "Always read" convention for the repo is recorded under
  `## Conventions applied` (workspace mode), every case of every requirement
  and behavior-setting decision has an implementation under
  `## Requirements implemented` (or the user deferred it), every required
  check has a result and any `unverified` one or substitute environment was
  accepted by the user, and
  `implementation.md` is marked `complete`.
- Finish exits only after PR notes, status update, implementation-repo commit
  report, and handoff are present.
