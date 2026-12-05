import test from 'node:test';
import assert from 'node:assert/strict';
import { scheduleOffer, OFFER_DELAY_MS } from '../src/offerPopup.js';

test('offer is not scheduled on the first page view', () => {
  assert.equal(scheduleOffer({ pageViews: 1, show() {}, setTimer: () => 1 }), null);
});

test('offer is scheduled 8 s after load from the second page view', () => {
  let delay;
  scheduleOffer({ pageViews: 2, show() {}, setTimer: (_fn, ms) => { delay = ms; return 1; } });
  assert.equal(delay, OFFER_DELAY_MS);
});
