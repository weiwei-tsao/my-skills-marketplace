# WEB-40 Investigation

Status: draft
Verified: 2026-12-03 — PASS

## Prior knowledge

Nothing matched: no knowledge sources are configured.

## Facts

- F1. `src/focusTrap.js :: createFocusTrap` — each active trap adds its own
  `keydown` listener on the document and handles Tab and Escape itself.
  Two active traps both handle one Escape (E1).
- F2. `src/page.js :: startPage` — the offer opens 8 s after `startPage`
  from the second page view; the `show` callback's only check is the
  OFFER-12 paywall check. If it skips, the offer is dropped for that page
  view.
- F3. `src/page.js` — the offer card has no backdrop: Share and the Account
  menu can be opened while it shows, and it can open over them (E2).
- F4. `src/shareDialog.js`, `src/accountMenu.js` — plain panels: no role, no
  focus handling, no Escape.

## Evidence

| ID | What | File |
|---|---|---|
| E1 | Two traps on a fake document: one Escape fires both handlers | evidence/E1-stacked-traps.txt |
| E2 | Offer timer fires while Share is open; Share opens over the offer | evidence/E2-stacking-orders.txt |

## Candidates

| Candidate | Why it could work | What I tried to invalidate it | Result |
|---|---|---|---|
| C1 — extend the OFFER-12 check in `page.js`: skip the offer while Share or the Account menu is open | Reuses the existing "one popup slot" check | Checked both orders (E2): it doesn't cover Share opened over the offer | Partial; changes offer behavior (BC1) |
| C2 — suppress the offer through site config | Keeps code out of reader-web | No config mechanism in `repo/` (searched all of `repo/src`; host page and remote config not searched) | Untested; changes offer behavior (BC1) |
| C3 — make `focusTrap.js` a stack: only the top trap handles Tab and Escape; on close, focus returns to the trap below | Fixes the conflict in the shared mechanism, for both orders; offer timing unchanged | Prototype on a fake page (E1 setup): both orders behave; the offer's Escape behavior changes (BC2) | Works; changes which Escape closes the offer (BC2) |

## Decisions

- D3 — 2026-12-02 — user: when pop-ups stack, follow the OFFER-12 precedent
  ("one popup slot"). Reading confirmed by the user: one dialog at a time.
  Raised: not posted. (A principle; it confirms no before/after.)

## Open questions

- BC1 (C1, C2) — for the growth team: "Today the offer shows 8 s after page
  load from the second page view, even while Share or the Account menu is
  open. After this change, if Share or the Account menu is open at 8 s, the
  offer is not shown on this page view, and it doesn't come back when they
  close."
- BC2 (C3) — for the growth team: "Today, when the offer card is showing and
  the user opens Share, Escape closes the offer. After this change, Escape
  closes Share first; the offer stays until a second Escape, and focus goes
  back into the offer when Share closes."
- Q1 — which candidate: C1, C2 or C3? Recommendation: C3 (covers both
  orders, keeps the offer's timing). Not a decision.

## Owner

reader-web (`repo/`): `shareDialog.js`, `accountMenu.js`, and `focusTrap.js`
or `page.js` depending on Q1.

## Next steps

- Q1 and the behavior questions its answer depends on, then the gate.
