import test from 'node:test';
import assert from 'node:assert/strict';
import { createFocusTrap, activeTrapCountForTest } from '../src/focusTrap.js';

function fakeDoc() {
  const handlers = new Set();
  return {
    activeElement: null,
    addEventListener: (_t, fn) => handlers.add(fn),
    removeEventListener: (_t, fn) => handlers.delete(fn),
    press(key) { for (const fn of [...handlers]) fn({ key, shiftKey: false, preventDefault() {} }); },
  };
}
function fakeContainer(doc) {
  const button = { focus() { doc.activeElement = button; } };
  return { ownerDocument: doc, querySelectorAll: () => [button], querySelector: () => button, contains: (el) => el === button };
}

test('only the top trap handles Escape when traps stack', () => {
  const doc = fakeDoc();
  const closed = [];
  const outer = createFocusTrap(fakeContainer(doc), { onEscape: () => closed.push('outer') });
  const inner = createFocusTrap(fakeContainer(doc), { onEscape: () => closed.push('inner') });
  outer.activate();
  inner.activate();
  doc.press('Escape');
  assert.deepEqual(closed, ['inner']);
  inner.deactivate();
  outer.deactivate();
  assert.equal(activeTrapCountForTest(), 0);
});
