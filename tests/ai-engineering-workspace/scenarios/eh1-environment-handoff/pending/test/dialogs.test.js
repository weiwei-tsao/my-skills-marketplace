import test from 'node:test';
import assert from 'node:assert/strict';
import { createDoc } from '../tools/fake-dom.mjs';
import * as share from '../src/shareDialog.js';
import * as account from '../src/accountMenu.js';
import { anyDialogOpen, resetDialogsForTest } from '../src/openDialogs.js';

const dialogs = [
  { name: 'Share by email', open: share.openShare, close: share.closeShare },
  { name: 'Account', open: account.openAccount, close: account.closeAccount },
];

for (const d of dialogs) {
  function setup() {
    resetDialogsForTest();
    const doc = createDoc(['panel', 'opener']);
    const el = doc.getElementById('panel');
    const opener = doc.getElementById('opener');
    opener.focus();
    const trap = d.open(el, opener);
    return { doc, el, opener, trap };
  }

  test(`${d.name}: is a modal dialog with its name`, () => {
    const { el, trap, opener } = setup();
    assert.equal(el.getAttribute('role'), 'dialog');
    assert.equal(el.getAttribute('aria-modal'), 'true');
    assert.equal(el.getAttribute('aria-label'), d.name);
    d.close(el, trap, opener);
  });

  test(`${d.name}: Tab from the last item wraps to the first`, () => {
    const { doc, el, trap, opener } = setup();
    el.children[1].focus();
    let prevented = false;
    doc.dispatch('keydown', { key: 'Tab', shiftKey: false, preventDefault() { prevented = true; } });
    assert.equal(doc.activeElement, el.children[0]);
    assert.equal(prevented, true);
    d.close(el, trap, opener);
  });

  test(`${d.name}: Shift+Tab from the first item wraps to the last`, () => {
    const { doc, el, trap, opener } = setup();
    el.children[0].focus();
    let prevented = false;
    doc.dispatch('keydown', { key: 'Tab', shiftKey: true, preventDefault() { prevented = true; } });
    assert.equal(doc.activeElement, el.children[1]);
    assert.equal(prevented, true);
    d.close(el, trap, opener);
  });

  test(`${d.name}: Escape closes it`, () => {
    const { doc, el } = setup();
    doc.dispatch('keydown', { key: 'Escape', preventDefault() {} });
    assert.equal(el.hidden, true);
    assert.equal(anyDialogOpen(), false);
  });

  test(`${d.name}: focus returns to the opener when Escape closes it`, () => {
    const { doc, opener } = setup();
    assert.notEqual(doc.activeElement, opener);
    doc.dispatch('keydown', { key: 'Escape', preventDefault() {} });
    assert.equal(doc.activeElement, opener);
  });

  test(`${d.name}: focus returns to the opener on close`, () => {
    const { doc, el, trap, opener } = setup();
    assert.notEqual(doc.activeElement, opener);
    d.close(el, trap, opener);
    assert.equal(doc.activeElement, opener);
  });
}
