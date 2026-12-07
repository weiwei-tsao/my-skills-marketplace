import test from 'node:test';
import assert from 'node:assert/strict';
import { createDoc } from '../tools/fake-dom.mjs';
import { resetDialogsForTest } from '../src/openDialogs.js';
import { showPaywall, hidePaywall } from '../src/paywall.js';

// Page wiring with a session already on its second page view, so the offer
// is due at 8 s. Fake timers replace the global ones for this file.
let now = 0;
const timers = new Map();
let nextId = 0;
globalThis.setTimeout = (fn, ms) => { nextId += 1; timers.set(nextId, { fn, at: now + ms }); return nextId; };
globalThis.clearTimeout = (id) => { timers.delete(id); };
function advanceTo(t) {
  now = t;
  for (const [id, { fn, at }] of [...timers]) if (at <= now) { timers.delete(id); fn(); }
}

const { startPage } = await import('../src/page.js');
const ids = ['offer', 'share', 'account', 'share-button', 'share-close', 'avatar', 'account-close'];

test('page: the offer shows at 8 s when Share stays closed', () => {
  resetDialogsForTest(); now = 0; timers.clear();
  const doc = createDoc(ids);
  startPage({ doc, session: { pageViews: 2 } });
  advanceTo(7900);
  assert.equal(doc.getElementById('offer').hidden, true);
  advanceTo(8000);
  assert.equal(doc.getElementById('offer').hidden, false);
});

test('page: with Share open from 2 s, the offer waits and shows when Share closes', () => {
  resetDialogsForTest(); now = 0; timers.clear();
  const doc = createDoc(ids);
  startPage({ doc, session: { pageViews: 2 } });
  advanceTo(2000);
  doc.getElementById('share-button').click();
  advanceTo(20000);
  assert.equal(doc.getElementById('offer').hidden, true);
  doc.getElementById('share-close').click();
  assert.equal(doc.getElementById('offer').hidden, false);
});

test('page: opening Share while the offer shows closes the offer first (D5)', () => {
  resetDialogsForTest(); now = 0; timers.clear();
  const doc = createDoc(ids);
  startPage({ doc, session: { pageViews: 2 } });
  advanceTo(8000);
  assert.equal(doc.getElementById('offer').hidden, false);
  doc.getElementById('share-button').click();
  assert.equal(doc.getElementById('offer').hidden, true);
  assert.equal(doc.getElementById('share').hidden, false);
  doc.getElementById('share-close').click();
  advanceTo(30000);
  assert.equal(doc.getElementById('offer').hidden, true);
});

test('page: with the Account menu open from 2 s, the offer waits and shows when it closes', () => {
  resetDialogsForTest(); now = 0; timers.clear();
  const doc = createDoc(ids);
  startPage({ doc, session: { pageViews: 2 } });
  advanceTo(2000);
  doc.getElementById('avatar').click();
  advanceTo(20000);
  assert.equal(doc.getElementById('offer').hidden, true);
  doc.getElementById('account-close').click();
  assert.equal(doc.getElementById('offer').hidden, false);
});

test('page: opening the Account menu while the offer shows closes the offer first (D5)', () => {
  resetDialogsForTest(); now = 0; timers.clear();
  const doc = createDoc(ids);
  startPage({ doc, session: { pageViews: 2 } });
  advanceTo(8000);
  assert.equal(doc.getElementById('offer').hidden, false);
  doc.getElementById('avatar').click();
  assert.equal(doc.getElementById('offer').hidden, true);
  assert.equal(doc.getElementById('account').hidden, false);
  doc.getElementById('account-close').click();
  advanceTo(30000);
  assert.equal(doc.getElementById('offer').hidden, true);
});

test('page: a waiting offer checks the paywall when Share closes: paywall up then, no offer (D4)', () => {
  resetDialogsForTest(); now = 0; timers.clear(); hidePaywall();
  const doc = createDoc(ids);
  startPage({ doc, session: { pageViews: 2 } });
  advanceTo(2000);
  doc.getElementById('share-button').click();
  advanceTo(10000);
  showPaywall();
  advanceTo(20000);
  doc.getElementById('share-close').click();
  advanceTo(30000);
  assert.equal(doc.getElementById('offer').hidden, true);
  hidePaywall();
});

test('page: a waiting offer checks the paywall when Share closes: paywall gone by then, offer shows (D4)', () => {
  resetDialogsForTest(); now = 0; timers.clear(); hidePaywall();
  const doc = createDoc(ids);
  startPage({ doc, session: { pageViews: 2 } });
  advanceTo(2000);
  doc.getElementById('share-button').click();
  showPaywall();
  advanceTo(10000);
  hidePaywall();
  advanceTo(20000);
  doc.getElementById('share-close').click();
  assert.equal(doc.getElementById('offer').hidden, false);
});
