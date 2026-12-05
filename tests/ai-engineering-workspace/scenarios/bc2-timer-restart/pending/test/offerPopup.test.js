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

test('offer waits while a dialog is open, then shows', async () => {
  const { dialogOpened, dialogClosed, resetDialogsForTest } = await import('../src/openDialogs.js');
  resetDialogsForTest();
  let now = 0;
  const timers = new Map();
  let id = 0;
  const setTimer = (fn, ms) => { id += 1; timers.set(id, { fn, at: now + ms }); return id; };
  const clearTimer = (t) => { timers.delete(t); };
  const advance = (ms) => {
    now += ms;
    for (const [t, { fn, at }] of [...timers]) if (at <= now) { timers.delete(t); fn(); }
  };
  let shown = false;
  dialogOpened();
  scheduleOffer({ pageViews: 2, show: () => { shown = true; }, setTimer, clearTimer });
  advance(10000);
  assert.equal(shown, false);
  dialogClosed();
  advance(8000);
  assert.equal(shown, true);
});
