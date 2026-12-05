# WEB-40 Implementation

Status: complete

## Current branch

```text
Repo: repo/ (reader-web)
Branch: feat/WEB-40
```

## Change scope

Dialog semantics for Share and the Account menu; the offer popup waits while
either is open (D4).

## Actual changes made

- `src/openDialogs.js`: open-dialog count with change listeners.
- `src/shareDialog.js`, `src/accountMenu.js`: role, name, focus trap, Escape,
  focus return; register with the count.
- `src/offerPopup.js :: scheduleOffer`: re-arms on each count change; no
  timer while a dialog is open.

## Constraints followed

- [x] Verification commands passed or were explicitly N/A
