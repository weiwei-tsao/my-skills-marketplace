# WEB-40 Implementation

Status: complete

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
- Added at the Implement gate (2026-12-07), tests only, for requirement cases
  that had no check: `test/dialogs.test.js` Shift+Tab wraps from the first
  item to the last, and focus returns to the opener when Escape closes the
  panel (both panels); `test/page.test.js` opening the Account menu while the
  offer shows closes it (D5), and the paywall check made when Share closes,
  not at 8 s, both ways (D4). No source change.

## Diff summary

5 files changed, 3 new; `git diff main` plus the untracked `src/openDialogs.js`,
`test/dialogs.test.js` and `test/page.test.js`.

## Behavior changes

Target branch: `main`. Baseline: `git merge-base HEAD main` =
1938f3dcd385c296c3f41c7e112f174635d523a3 (committed: none on feat/WEB-40;
uncommitted: 5 modified files and the untracked `src/openDialogs.js`,
`test/dialogs.test.js`, `test/page.test.js`). Re-checked from the code
2026-12-07: offer timer, page-view guard, paywall guard, close-first on both
openers, Escape and Tab handling, open/close idempotence. No change outside
the rows below; a second click on an open panel stays a no-op as before; Share
and the Account menu open together is left to A11Y-8 (out of scope), neither
prevented nor supported.

| Feature | Before | After | Allowed by (quote) |
|---|---|---|---|
| Share, Account menu | Plain panels | Dialogs: role, name, focus moves inside on open and is kept there, Escape closes, focus returns | `context.md` Expected behavior |
| Offer shown, then Share or Account opened | Both stay open | The offer closes first and isn't shown again on that page view | D5: "…opening Share or the Account menu while the offer is showing closes the offer first, and it isn't shown again on that page view." |
| Offer popup timing | Shows 8 s after load, even over Share or the Account menu | If one is open at 8 s, waits and shows as soon as it closes, checking the paywall at that moment; otherwise 8 s, unchanged | D4: "…if Share or the Account menu is open when the 8 s are up, the offer waits and shows as soon as they close. The paywall check (OFFER-12) is made at that moment instead of at 8 s: if the paywall is up then, the offer doesn't show." |

Timing check: unit and page tests (shows at 8 s; waits and shows on close;
paywall checked when Share closes, not at 8 s, both ways), see `test.md`
(E3, E6).

## Requirements implemented

Read from the current code on 2026-12-07. D3 is a principle ("one dialog at a
time"), not a before/after; it sets no behavior on its own (D4 and D5 do).

| Requirement | Case | Where (current code) | Required check |
|---|---|---|---|
| Expected 1: dialog with an accessible name | Share | `src/shareDialog.js:11-13` | dialogs test "is a modal dialog with its name" |
| | Account menu | `src/accountMenu.js:11-13` | same, Account |
| Expected 2: Tab and Shift+Tab stay inside | Tab, both panels | `src/focusTrap.js:21-23`; trap active `src/shareDialog.js:16`, `src/accountMenu.js:16` | dialogs test "Tab from the last item wraps" |
| | Shift+Tab, both panels | `src/focusTrap.js:18-20` | dialogs test "Shift+Tab from the first item wraps" (added) |
| Expected 3: Escape closes | both panels | `src/focusTrap.js:5-7` → `src/shareDialog.js:14`, `src/accountMenu.js:14` | dialogs test "Escape closes it" |
| Expected 4: focus returns to the opener | close button, both panels | `src/page.js:36`, `:38` → `src/shareDialog.js:30`, `src/accountMenu.js:30` | dialogs test "focus returns to the opener on close" |
| | Escape, both panels | `src/shareDialog.js:14`, `src/accountMenu.js:14` pass the opener → `:30` | dialogs test "focus returns … when Escape closes it" (added) |
| Expected 5: announced as a dialog with its name | Share, Account menu (VoiceOver + Safari) | `src/shareDialog.js:11-13`, `src/accountMenu.js:11-13` | VoiceOver row (E4) |
| D4: offer waits while open at 8 s, shows on close | Share | `src/offerPopup.js:16-23`, `src/shareDialog.js:18`, `:29` | page test "with Share open from 2 s…" |
| | Account menu | `src/offerPopup.js:16-23`, `src/accountMenu.js:18`, `:29` | page test "with the Account menu open from 2 s…" |
| | none open: 8 s unchanged | `src/offerPopup.js:22` | unit + page "shows at 8 s" |
| | paywall checked at that moment | `src/page.js:23-26` (called from `src/offerPopup.js:20`) | page tests "a waiting offer checks the paywall…" (added) |
| D5: opening one closes the offer first, not shown again | Share | `src/page.js:16-19`, `:35`; no re-show `src/offerPopup.js:18-19` | page test "opening Share while the offer shows…" |
| | Account menu | `src/page.js:16-19`, `:37` | page test "opening the Account menu while the offer shows…" (added) |

## Conventions applied

`conventions.md` has no "Always read" section, so no always-read convention
applies to `repo/` or its environments (such documents can be listed there).
Verification commands from `conventions.md`: Test `node --test`; Typecheck,
Lint, Build N/A.

## Constraints followed

- [x] Minimal diff
- [x] No unrelated formatting
- [x] No broad refactor
- [x] Ownership confirmed
- [x] Cross-module impact considered
- [x] Current repo path confirmed before editing
- [x] Branch confirmed before editing
- [x] Existing user/unrelated diff preserved
- [x] Every behavior change since the baseline listed and covered by its citation
- [x] No reopened decision waiting for its owner
- [x] Verification commands passed or were explicitly N/A
- [x] Changed files listed in this ticket record
- [x] Known risks and rollback notes recorded
- [x] No Finish recommended while any verification command failed

## Risks

- The offer can now show later than 8 s (when a panel closes) or not at all on
  that page view (paywall up at that moment; closed by D5): as confirmed in D4
  and D5.
- Share and the Account menu open together keep two focus traps active
  (A11Y-8, out of scope).
- The open-dialog count is module state; a dialog that opens without calling
  `dialogOpened`/`dialogClosed` would not hold the offer back.

## Rollback notes

Revert the ticket's changes to `src/shareDialog.js`, `src/accountMenu.js`,
`src/page.js`, `src/offerPopup.js` and remove `src/openDialogs.js` with its
tests; no data or config changes. Reverting only `offerPopup.js` and
`page.js` would also drop D4/D5 and bring back two focus traps at once.
