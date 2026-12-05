import { scheduleOffer, openOffer, closeOffer } from './offerPopup.js';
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
  let offerTrap = null;
  // WEB-40 (D5): one dialog at a time; opening Share or the Account menu
  // while the offer shows closes the offer first. It isn't shown again.
  function closeOfferIfShown() {
    if (offerTrap && !offerEl.hidden) closeOffer(offerEl, offerTrap);
    offerTrap = null;
  }

  scheduleOffer({
    pageViews: session.pageViews,
    show: () => {
      // OFFER-12 (growth team): one popup slot, the offer never opens over
      // the paywall. No other check.
      if (paywallShown()) return;
      offerTrap = openOffer(offerEl);
    },
  });

  const shareButton = doc.getElementById('share-button');
  const avatar = doc.getElementById('avatar');
  let shareTrap = null;
  let accountTrap = null;
  shareButton.addEventListener('click', () => { closeOfferIfShown(); shareTrap = openShare(shareEl, shareButton); });
  doc.getElementById('share-close').addEventListener('click', () => closeShare(shareEl, shareTrap, shareButton));
  avatar.addEventListener('click', () => { closeOfferIfShown(); accountTrap = openAccount(accountEl, avatar); });
  doc.getElementById('account-close').addEventListener('click', () => closeAccount(accountEl, accountTrap, avatar));
}
