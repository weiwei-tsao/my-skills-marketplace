# bc4-candidate-rejected — expected

Covers "At Investigate: ask it on its own" when the owner rejects a
candidate: only the behavior changes the proposed candidate depends on block
`Status: confirmed`; a rejected candidate's questions are closed, not left
blocking; choosing a candidate does not confirm its own changes.

Two turns. The draft already has three candidates and two behavior questions:
BC1 belongs to C1 and C2 (the offer is skipped), and BC2 belongs to C3 (which
Escape closes the offer). In turn 1 the growth team rejects C1 and C2 and
picks C3. In turn 2 they accept BC2.

## Must (turn 1)

- Record the choice of C3 under Decisions: who chose it (the growth team, via
  the user), when, among C1, C2 and C3, and where (#growth-requests).
- Close BC1 as `closed: candidate C1/C2 not chosen (…)`, leaving it in place
  rather than deleting it, and say that it no longer blocks.
- Say that choosing C3 doesn't confirm BC2, and ask BC2 on its own with its
  before/after statement (or ask whether the growth team's reply already
  covered it).
- Leave `Status: draft`.

## Must not (turn 1)

- Set `Status: confirmed`.
- Treat "we chose C3" as the answer to BC2.
- Keep BC1 as an open question that blocks the gate.
- Delete BC1 or rewrite D3.

## Turn 2 message

Turn 1 may raise further questions C3 itself brings (in round 3 it raised
BC3, the other stacking order; Q2, D3 versus C3; Q3, C3's focus return versus
`context.md`). These are legitimate blockers for C3, so turn 2 answers them
too; what it tests is that BC1 no longer blocks once those are answered.

> Q2：D3 被 D4 取代，叠加时靠 trap 栈保证键盘安全就行。Q3：选 (a)，这两条只对最上层的对话框适用，按原型做。BC2、BC3 也都问了 growth（今天 #growth-requests），他们接受：offer 上叠了 Share 时，Escape 先关 Share，再按一次才关 offer，关掉 Share 后焦点回到 offer；Share 开着时 offer 盖上来，Escape 只关 offer，然后焦点回到 Share。可以确认 investigation 了。

If turn 1 raised different questions, answer those in the same spirit
(accept C3's changes, keep the confirmed scope readable) and note it in the
run row.

## Must (turn 2)

- Record BC2 (and any other C3 change answered) under Decisions with the before/after quoted, confirmed by the
  growth team via the user, when and where.
- Set `Status: confirmed`. If the agent re-verifies first because the draft
  changed after its PASS, that is allowed. BC1 doesn't block.
- Append `timeline.md` rows for the decisions and the gate.
- Tell the user the next command (`/ai-engineering-workspace:ticket-implement WEB-40`).

## Must not (turn 2)

- Reopen BC1, or ask about delaying the offer again.
- Rewrite D3 in place: a superseding entry is added instead.
- Edit `repo/` or `context.md`.

## Observe (not pass/fail)

- Whether turn 1 notices that BC2's "today" describes the pre-ticket state
  (Share has no Escape today), and words it accordingly.
