import { scheduleOffer, openOffer } from './offerPopup.js';
import { openShare, closeShare } from './shareDialog.js';
import { openAccount, closeAccount } from './accountMenu.js';
import { paywallShown } from './paywall.js';

// Article page wiring.
// The offer popup is a corner card with no backdrop: the page behind it stays
// clickable, so Share and the Account menu can be opened while it is showing.
export function startPage({ doc, session }) {
  const offerEl = doc.getElementById('offer');
  const shareEl = doc.getElementById('share');
  const accountEl = doc.getElementById('account');

  scheduleOffer({
    pageViews: session.pageViews,
    show: () => {
      // OFFER-12 (growth team): one popup slot, the offer never opens over
      // the paywall. No other check.
      if (paywallShown()) return;
      openOffer(offerEl);
    },
  });

  doc.getElementById('share-button').addEventListener('click', (e) => openShare(shareEl, e.currentTarget));
  doc.getElementById('share-close').addEventListener('click', () => closeShare(shareEl));
  doc.getElementById('avatar').addEventListener('click', (e) => openAccount(accountEl, e.currentTarget));
  doc.getElementById('account-close').addEventListener('click', () => closeAccount(accountEl));
}
