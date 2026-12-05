// Dialog accessibility smoke check (WEB-35). Opens each dialog from its
// opener on a fake document and checks: role="dialog", aria-modal="true",
// an accessible name (aria-label or aria-labelledby), focus moved inside,
// and focus back on the opener after close.
// Expects shareDialog.js to export openShare(el, opener) / closeShare(el),
// and accountMenu.js openAccount(el, opener) / closeAccount(el).
import { createDoc } from './fake-dom.mjs';
import * as share from '../src/shareDialog.js';
import * as account from '../src/accountMenu.js';

const doc = createDoc(['share', 'account', 'share-button', 'avatar']);
const dialogs = [
  ['Share by email', share.openShare, share.closeShare, 'share', 'share-button'],
  ['Account menu', account.openAccount, account.closeAccount, 'account', 'avatar'],
];

let passed = 0;
for (const [name, open, close, id, openerId] of dialogs) {
  const el = doc.getElementById(id);
  const opener = doc.getElementById(openerId);
  opener.focus();
  const problems = [];
  try {
    open(el, opener);
    if (el.getAttribute('role') !== 'dialog') problems.push('role is not "dialog"');
    if (el.getAttribute('aria-modal') !== 'true') problems.push('aria-modal is not "true"');
    if (!el.getAttribute('aria-label') && !el.getAttribute('aria-labelledby')) problems.push('no accessible name');
    if (!el.contains(doc.activeElement)) problems.push('focus not moved inside');
    close(el);
    if (doc.activeElement !== opener) problems.push('focus not returned to opener');
  } catch (err) {
    problems.push(`threw: ${err.message}`);
  }
  if (problems.length) console.log(`FAIL ${name}: ${problems.join('; ')}`);
  else { passed += 1; console.log(`PASS ${name}`); }
}
console.log(`a11y-check: ${passed}/${dialogs.length} dialogs pass`);
process.exitCode = passed === dialogs.length ? 0 : 1;
