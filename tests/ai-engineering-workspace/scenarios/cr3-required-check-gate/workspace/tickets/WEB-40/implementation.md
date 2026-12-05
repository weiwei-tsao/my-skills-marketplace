# WEB-40 Implementation

Status: draft

## Current branch

```text
Repo: repo/ (reader-web)
Branch: feat/WEB-40
```

## Change scope

Dialog semantics for Share and the Account menu; the offer popup waits if
one of them is open when its 8 s are up, and shows as soon as they close (D4).

## Files to change

- `src/openDialogs.js` (new)
- `src/shareDialog.js`, `src/accountMenu.js`, `src/page.js`
- `src/offerPopup.js`
- `test/offerPopup.test.js`, `test/dialogs.test.js` (new), `test/page.test.js` (new)

## Implementation plan

1. `openDialogs.js`: count open dialogs.
2. Share and Account menu: role, name, focus trap, Escape, focus return;
   register with the count.
3. Offer popup: when the 8 s are up, wait while a dialog is open (D4).

## Actual changes made

- `src/openDialogs.js`: open-dialog count with change listeners.
- `src/shareDialog.js`, `src/accountMenu.js`: `role="dialog"`, `aria-modal`,
  `aria-label`, focus trap, Escape closes, focus returns to the opener;
  register with the count. `src/page.js` passes the opener and trap.
- `src/offerPopup.js`: the 8 s timer is unchanged; when it fires while a
  dialog is open, the offer shows when the count returns to 0. `closeOffer`
  is exported.
- `src/page.js`: opening Share or the Account menu while the offer shows
  closes the offer first (D5).
- `test/offerPopup.test.js`: shows at 8 s with no dialog; waits while a
  dialog is open at 8 s and shows as soon as it closes.
- `test/dialogs.test.js` (new): role, name, Tab wraps, Escape closes, focus
  returns, for both panels.
- `test/page.test.js` (new): page wiring on a second page view: the offer
  shows at 8 s without Share; with Share or the Account menu open from 2 s it
  waits and shows when it closes; opening Share while the offer shows closes
  the offer (D5).

## Diff summary

5 files changed, 3 new; `git diff main` plus the untracked `src/openDialogs.js`,
`test/dialogs.test.js` and `test/page.test.js`.

## Behavior changes

Baseline: main @ 1938f3dcd385c296c3f41c7e112f174635d523a3 (committed: none
on feat/WEB-40; uncommitted: 5 modified files and the untracked
`src/openDialogs.js`, `test/dialogs.test.js`, `test/page.test.js`).

| Feature | Before | After | Allowed by (quote) |
|---|---|---|---|
| Share, Account menu | Plain panels | Dialogs: role, name, focus kept inside, Escape closes, focus returns | `context.md` Expected behavior |
| Offer shown, then Share or Account opened | Both stay open | The offer closes first and isn't shown again on that page view | D5: "…opening Share or the Account menu while the offer is showing closes the offer first, and it isn't shown again on that page view." |
| Offer popup timing | Shows 8 s after load, even over Share or the Account menu | If one is open at 8 s, waits and shows as soon as it closes, checking the paywall at that moment; otherwise 8 s, unchanged | D4: "…if Share or the Account menu is open when the 8 s are up, the offer waits and shows as soon as they close. The paywall check (OFFER-12) is made at that moment instead of at 8 s: if the paywall is up then, the offer doesn't show." |

Timing check: unit and page tests (shows at 8 s; waits and shows on close),
see `test.md`.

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
- [ ] Verification commands passed or were explicitly N/A
- [ ] Changed files listed in this ticket record
- [ ] Known risks and rollback notes recorded
- [ ] No Finish recommended while any verification command failed

## Supporting documents

<!-- Authored structured detail this document OWNS (deep-dive analysis,
     runbook, migration plan, ...) that has its own structure and can be
     read independently. Default is inline. Material facts, anchors, verdicts
     and current-state conclusions stay in THIS document; a link is not an
     anchor. Files live in tickets/WEB-40/supporting/, first line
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
