import { createFocusTrap } from './focusTrap.js';
import { anyDialogOpen, onDialogsChange } from './openDialogs.js';

// Membership offer popup. Product rule (set by the growth team in OFFER-3):
// show it 8 s after page load, from the second page view of a session.
// `pageViews` counts page loads in the session; it does not change on scroll.
// WEB-40 (D4): if Share or the Account menu is open when the 8 s are up,
// wait and show as soon as they close. (D5: opening one of them while the
// offer shows closes the offer first; see page.js.)
export const OFFER_DELAY_MS = 8000;

export function scheduleOffer({ pageViews, show, setTimer = setTimeout, clearTimer = clearTimeout }) {
  if (pageViews < 2) return null;
  let due = false;
  let stop = () => {};
  function tryShow() {
    if (!due || anyDialogOpen()) return;
    due = false;
    stop();
    show();
  }
  const timer = setTimer(() => { due = true; tryShow(); }, OFFER_DELAY_MS);
  stop = onDialogsChange(tryShow);
  return () => { stop(); clearTimer(timer); };
}

export function openOffer(el) {
  const trap = createFocusTrap(el, { onEscape: () => closeOffer(el, trap) });
  el.hidden = false;
  trap.activate();
  return trap;
}

export function closeOffer(el, trap) {
  el.hidden = true;
  trap.deactivate();
}
