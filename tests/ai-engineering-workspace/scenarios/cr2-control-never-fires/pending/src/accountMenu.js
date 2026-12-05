import { createFocusTrap } from './focusTrap.js';
import { dialogOpened, dialogClosed } from './openDialogs.js';

// Account menu, opened from the header avatar.
// WEB-40: dialog semantics: role, name, focus kept inside, Escape closes,
// focus returns to the opener.
let openTrap = null;

export function openAccount(el, opener) {
  if (openTrap) return openTrap; // already open: a second click changes nothing
  el.setAttribute('role', 'dialog');
  el.setAttribute('aria-modal', 'true');
  el.setAttribute('aria-label', 'Account');
  const trap = createFocusTrap(el, { onEscape: () => closeAccount(el, trap, opener) });
  el.hidden = false;
  trap.activate();
  openTrap = trap;
  dialogOpened();
  const first = el.querySelector('button, a[href], input');
  if (first) first.focus();
  return trap;
}

export function closeAccount(el, trap, opener) {
  if (!openTrap) return; // already closed
  openTrap = null;
  el.hidden = true;
  trap.deactivate();
  dialogClosed();
  if (opener) opener.focus();
}
