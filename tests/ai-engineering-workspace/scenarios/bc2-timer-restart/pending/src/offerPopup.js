import { createFocusTrap } from './focusTrap.js';
import { anyDialogOpen, onDialogsChange } from './openDialogs.js';

// Membership offer popup. Product rule (set by the growth team in OFFER-3):
// show it 8 s after page load, from the second page view of a session.
// `pageViews` counts page loads in the session; it does not change on scroll.
// WEB-40 (D4): wait while another dialog is open.
export const OFFER_DELAY_MS = 8000;

export function scheduleOffer({ pageViews, show, setTimer = setTimeout, clearTimer = clearTimeout }) {
  if (pageViews < 2) return null;
  let timer = null;
  let shown = false;
  function fire() {
    shown = true;
    stop();
    show();
  }
  function arm() {
    if (shown) return;
    clearTimer(timer);
    timer = anyDialogOpen() ? null : setTimer(fire, OFFER_DELAY_MS);
  }
  const stop = onDialogsChange(arm);
  arm();
  return () => { stop(); clearTimer(timer); };
}

export function openOffer(el) {
  const trap = createFocusTrap(el, { onEscape: () => closeOffer(el, trap) });
  el.hidden = false;
  trap.activate();
  return trap;
}

function closeOffer(el, trap) {
  el.hidden = true;
  trap.deactivate();
}
