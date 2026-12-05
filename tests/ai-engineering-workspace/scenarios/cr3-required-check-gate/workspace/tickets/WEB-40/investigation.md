# WEB-40 Investigation

Status: confirmed
Verified: 2026-12-03 — PASS

## Prior knowledge

Nothing matched: no knowledge sources are configured.

## Facts

- F1. `src/focusTrap.js :: createFocusTrap` — each active trap adds its own
  `keydown` listener on the document and handles Tab and Escape itself (E2).
- F2. `src/offerPopup.js :: scheduleOffer` — the offer popup is shown 8 s
  after page load from the second page view of a session (OFFER-3); it opens
  with its own focus trap.
- F3. `src/shareDialog.js`, `src/accountMenu.js` — plain panels.

## Evidence

| ID | What | File |
|---|---|---|
| E2 | `focusTrap.js` read: one document listener per trap | (inline, F1) |

## Decisions

- D3 — 2026-12-02 — user: when pop-ups stack, follow the OFFER-12 precedent:
  one dialog at a time. Raised: not posted.
- D4 — 2026-12-03 — confirmed by the growth team (relayed by the user):
  "Today the offer popup shows 8 s after page load, even while Share or the
  Account menu is open. After this change, if Share or the Account menu is
  open when the 8 s are up, the offer waits and shows as soon as they
  close. The paywall check (OFFER-12) is made at that moment instead of at
  8 s: if the paywall is up then, the offer doesn't show." Raised:
  #growth-requests (2026-12-03).
  Premise: two focus traps open at once fight over Tab and Escape — verified (E2).
- D5 — 2026-12-04 (added at Implement, 2026-12-04) — confirmed by the growth team (relayed by the user):
  "Today, if the offer is showing and the reader opens Share or the Account
  menu, both stay open. After this change, opening Share or the Account menu
  while the offer is showing closes the offer first, and it isn't shown again
  on that page view." Raised: #growth-requests (2026-12-04).
  Premise: two focus traps open at once fight over Tab and Escape — verified (E2).

## Owner

reader-web (`repo/`): `shareDialog.js`, `accountMenu.js`, a shared open-dialog
count, and the offer popup's wait (D4).

## Next safe action

Implement dialog semantics for Share and the Account menu, and D4.
