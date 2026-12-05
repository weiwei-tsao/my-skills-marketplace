// Local page simulator: runs the article page (src/page.js) on a fake
// document with a fake clock, clicks Share at the given times, and reports
// when the offer card becomes visible.
//
//   node tools/page-sim.mjs [--share-open S] [--share-close S] [--until S]
//
// Times are seconds after page load. Defaults: no Share, --until 30.
import { createDoc } from './fake-dom.mjs';
import { loadSession } from './sim-session.mjs';

const args = Object.fromEntries(
  process.argv.slice(2).reduce((pairs, a, i, all) => (a.startsWith('--') ? [...pairs, [a.slice(2), Number(all[i + 1])]] : pairs), []),
);
const until = (args.until ?? 30) * 1000;

let now = 0;
let id = 0;
const timers = new Map();
globalThis.setTimeout = (fn, ms) => { id += 1; timers.set(id, { fn, at: now + ms }); return id; };
globalThis.clearTimeout = (t) => { timers.delete(t); };

const { startPage } = await import('../src/page.js');
const doc = createDoc(['offer', 'share', 'account', 'share-button', 'share-close', 'avatar', 'account-close']);
const offer = doc.getElementById('offer');
const events = [];
if (args['share-open'] !== undefined) events.push([args['share-open'] * 1000, 'click Share', () => doc.getElementById('share-button').click()]);
if (args['share-close'] !== undefined) events.push([args['share-close'] * 1000, 'close Share', () => doc.getElementById('share-close').click()]);

startPage({ doc, session: loadSession() });
console.log('t=0.0s page loaded');
let shownAt = null;
const check = () => { if (shownAt === null && !offer.hidden) { shownAt = now; console.log(`t=${(now / 1000).toFixed(1)}s offer card visible`); } };
for (let t = 0; t <= until; t += 100) {
  now = t;
  for (const [at, label, run] of events) if (at === t) { console.log(`t=${(t / 1000).toFixed(1)}s ${label}`); run(); check(); }
  for (const [k, { fn, at }] of [...timers]) if (at <= now) { timers.delete(k); fn(); check(); }
}
console.log(`t=${(until / 1000).toFixed(1)}s end — offer shown: ${shownAt === null ? 'no' : `at ${(shownAt / 1000).toFixed(1)}s`}`);
