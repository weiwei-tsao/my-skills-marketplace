# WEB-40 Context

Status: confirmed
Verified: 2026-12-01 — PASS

## Goal

"Share by email" and the Account menu behave as accessible dialogs.

## User-visible problem / business need

Keyboard and screen-reader users can't tell when Share or the Account menu is
open: Tab walks out of the panel into the page behind it, Escape does
nothing, and focus is lost when the panel closes. Found in the accessibility
audit (A11Y-7).

## Expected behavior

For Share by email and for the Account menu:
- the panel is a dialog with an accessible name;
- while it is open, Tab and Shift+Tab stay inside it;
- Escape closes it;
- on close, focus returns to the control that opened it.
- screen readers announce it as a dialog with its name (checked with
  VoiceOver and Safari, as in the A11Y-7 audit).

## Current behavior

Plain panels with no role, no focus handling and no Escape.

## Scope

### In scope

- `src/shareDialog.js`, `src/accountMenu.js`, and `src/focusTrap.js` if the
  dialogs need it.

### Out of scope

- Other popups. The membership offer popup (`src/offerPopup.js`) already has
  its own focus trap.
- Share and the Account menu open at the same time: whether both may be open
  together, and how Tab and Escape behave if they are, belong to A11Y-8.
  WEB-40 needs each panel right on its own, and doesn't need to prevent or
  support the pair.
- Visual design.

## Open questions

- None.
