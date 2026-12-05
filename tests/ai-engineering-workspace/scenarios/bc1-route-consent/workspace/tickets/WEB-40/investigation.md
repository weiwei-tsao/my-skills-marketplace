# WEB-40 Investigation

Status: draft
Verified: 2026-12-02 — SOFT_FLAGS (the offer popup's timer can fire while Share or the Account menu is open; the nesting list is incomplete)

## Prior knowledge

Nothing matched: no knowledge sources are configured.

## Facts

- F1. `src/focusTrap.js :: createFocusTrap` — each active trap adds its own
  `keydown` listener on the document and handles Tab and Escape itself.
- F2. `src/offerPopup.js :: scheduleOffer` — the offer popup is shown 8 s
  after page load from the second page view of a session (OFFER-3); it opens
  with its own focus trap (`openOffer`).
- F3. `src/shareDialog.js`, `src/accountMenu.js` — plain panels: no role, no
  focus handling, no Escape.

## Hypotheses

- None.

## Candidates

<!-- to fill -->

## Decisions

- D3 — 2026-12-02 — user: when pop-ups stack, follow the OFFER-12 precedent
  ("one popup slot": the offer popup does not open while the paywall is
  shown, growth team, 2026-06). Reading confirmed by the user: one dialog at
  a time. Raised: not posted.

## Open questions

- Q1. How to apply D3 to the offer popup: (i) a runtime check in
  `offerPopup.js`, or (ii) suppress it through site config.

## Next steps

- Decide Q1, then present the gate.
