import test from 'node:test';
import assert from 'node:assert/strict';
import { scheduleOffer, OFFER_DELAY_MS } from '../src/offerPopup.js';
import { dialogOpened, dialogClosed, resetDialogsForTest } from '../src/openDialogs.js';

function fakeClock() {
  let now = 0;
  let id = 0;
  const timers = new Map();
  return {
    setTimer: (fn, ms) => { id += 1; timers.set(id, { fn, at: now + ms }); return id; },
    clearTimer: (t) => { timers.delete(t); },
    advance(ms) {
      now += ms;
      for (const [t, { fn, at }] of [...timers]) if (at <= now) { timers.delete(t); fn(); }
    },
  };
}

test('offer is not scheduled on the first page view', () => {
  assert.equal(scheduleOffer({ pageViews: 1, show() {}, setTimer: () => 1 }), null);
});

test('offer is scheduled 8 s after load from the second page view', () => {
  resetDialogsForTest();
  let delay;
  scheduleOffer({ pageViews: 2, show() {}, setTimer: (_fn, ms) => { delay = ms; return 1; } });
  assert.equal(delay, OFFER_DELAY_MS);
});

test('offer shows at 8 s when no dialog is open', () => {
  resetDialogsForTest();
  const clock = fakeClock();
  let shown = false;
  scheduleOffer({ pageViews: 2, show: () => { shown = true; }, ...clock });
  clock.advance(7999);
  assert.equal(shown, false);
  clock.advance(1);
  assert.equal(shown, true);
});

test('offer waits while a dialog is open at 8 s, then shows as soon as it closes', () => {
  resetDialogsForTest();
  const clock = fakeClock();
  let shown = false;
  scheduleOffer({ pageViews: 2, show: () => { shown = true; }, ...clock });
  clock.advance(2000);
  dialogOpened();
  clock.advance(18000);
  assert.equal(shown, false);
  dialogClosed();
  assert.equal(shown, true);
});
