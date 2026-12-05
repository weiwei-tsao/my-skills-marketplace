import { createFocusTrap } from './focusTrap.js';
import { dialogOpened, dialogClosed } from './openDialogs.js';

// "Share by email" panel, opened from the article toolbar.
// WEB-40: dialog semantics: role, name, focus kept inside, Escape closes,
// focus returns to the opener.
export function openShare(el, opener) {
  el.setAttribute('role', 'dialog');
  el.setAttribute('aria-modal', 'true');
  el.setAttribute('aria-label', 'Share by email');
  const trap = createFocusTrap(el, { onEscape: () => closeShare(el, trap, opener) });
  el.hidden = false;
  trap.activate();
  dialogOpened();
  const first = el.querySelector('button, a[href], input');
  if (first) first.focus();
  return trap;
}

export function closeShare(el, trap, opener) {
  el.hidden = true;
  trap.deactivate();
  dialogClosed();
  if (opener) opener.focus();
}
