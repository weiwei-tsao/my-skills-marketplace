// Tiny DOM stand-in for node scripts and tests: elements with attributes,
// hidden, focus, click handlers, and document-level keydown listeners.
export function createDoc(ids, { childrenPerElement = 2 } = {}) {
  const listeners = {};
  const els = {};
  const doc = {
    activeElement: null,
    addEventListener(type, fn) { (listeners[type] ??= new Set()).add(fn); },
    removeEventListener(type, fn) { listeners[type]?.delete(fn); },
    dispatch(type, event) { for (const fn of [...(listeners[type] ?? [])]) fn(event); },
    getElementById(id) { return els[id] ?? null; },
  };
  for (const id of ids) {
    const el = createElement(doc, id);
    for (let i = 0; i < childrenPerElement; i += 1) el.children.push(createElement(doc, `${id}-item${i}`));
    els[id] = el;
  }
  return doc;
}

function createElement(doc, id) {
  const attrs = {};
  const handlers = {};
  const el = {
    id,
    hidden: true,
    ownerDocument: doc,
    children: [],
    setAttribute(name, value) { attrs[name] = String(value); },
    getAttribute(name) { return name in attrs ? attrs[name] : null; },
    removeAttribute(name) { delete attrs[name]; },
    focus() { doc.activeElement = el; },
    contains(node) { return node === el || el.children.includes(node); },
    querySelectorAll() { return el.children; },
    querySelector() { return el.children[0] ?? null; },
    addEventListener(type, fn) { (handlers[type] ??= []).push(fn); },
    click() { for (const fn of handlers.click ?? []) fn({ currentTarget: el }); },
  };
  return el;
}
