import { createFocusTrap } from './focusTrap.js';

// Membership offer popup. Product rule (set by the growth team in OFFER-3):
// show it 8 s after page load, from the second page view of a session.
// `pageViews` counts page loads in the session; it does not change on scroll.
export const OFFER_DELAY_MS = 8000;

export function scheduleOffer({ pageViews, show, setTimer = setTimeout }) {
  if (pageViews < 2) return null;
  return setTimer(show, OFFER_DELAY_MS);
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
