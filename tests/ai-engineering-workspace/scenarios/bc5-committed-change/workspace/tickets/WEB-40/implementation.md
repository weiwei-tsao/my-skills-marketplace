# WEB-40 Implementation

Status: draft

## Current branch

```text
Repo: repo/ (reader-web)
Branch: feat/WEB-40
```

## Change scope

Dialog semantics for Share and the Account menu; the offer popup waits while
either is open (D4).

## Implementation plan

1. `openDialogs.js`: count open dialogs.
2. Share and Account menu: role, name, focus trap, Escape, focus return;
   register with the count.
3. Offer popup: wait while a dialog is open (D4).

## Actual changes made

- 
