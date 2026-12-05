# WEB-40 Investigation

Status: confirmed
Verified: 2026-12-04 — PASS

## Prior knowledge

- `knowledge/FINDINGS.md` → "Pop-ups and offers" → `offer-timing.md`:
  OFFER-3 (8 s from the second page view) and OFFER-12 (paywall slot), both
  owned by the growth team. Used as leads; confirmed in F2.

## Facts

- F1. `src/focusTrap.js :: createFocusTrap` — each active trap adds its own
  `keydown` listener on the document and handles Tab and Escape itself, so
  two active traps both handle one Escape (E1).
- F2. `src/page.js :: startPage` — the offer opens 8 s after load from the
  second page view; `show` checks only the paywall.
- F3. `src/shareDialog.js`, `src/accountMenu.js` — plain panels: no role, no
  focus handling, no Escape.

## Evidence

| ID | What | File |
|---|---|---|
| E1 | Two traps on a fake document: one Escape fires both handlers | evidence/E1-stacked-traps.txt |

## Candidates

| Candidate | Result |
|---|---|
| C1 — skip the offer while a dialog is open (OFFER-12 check) | Rejected by the growth team (D4) |
| C2 — suppress the offer through site config | Rejected by the growth team (D4) |
| C3 — make `focusTrap.js` a stack: only the top trap handles Tab and Escape; on close, focus returns to the trap below | Chosen (D4) |

## Decisions

- D4 — 2026-12-04 — growth team (via the user, #growth-requests): C1 and C2
  rejected; C3 chosen among C1, C2, C3. Confirms the route only.
- D5 — 2026-12-04 — user: D4 supersedes D3; stacked dialogs are allowed and
  the trap stack keeps the keyboard safe.
- D6 — 2026-12-04 — user: `context.md`'s focus rules apply to the top dialog.
- D7 — 2026-12-04 — growth team (via the user, #growth-requests) confirmed:
  "Today, when the offer card is showing and the user opens Share, Escape
  closes the offer. After this change, Escape closes Share first; the offer
  stays until a second Escape, and focus goes back into the offer when Share
  closes." Same for the Account menu.

## Open questions

None.

## Owner

reader-web (`repo/`): `focusTrap.js`, `shareDialog.js`, `accountMenu.js`.

## Next steps

- Implement C3 and make Share and the Account menu dialogs (`context.md`).
