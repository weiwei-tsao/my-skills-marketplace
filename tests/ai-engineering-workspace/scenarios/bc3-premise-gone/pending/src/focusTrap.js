// Keeps keyboard focus inside `container` while active.
// Traps form a stack: only the most recently activated trap handles Tab and
// Escape, so a dialog opened on top of another owns the keyboard, and one
// Escape closes only the top dialog. On deactivate, focus goes back into the
// trap below, if any.
const stack = [];

export function createFocusTrap(container, { onEscape } = {}) {
  function onKeydown(event) {
    if (stack[stack.length - 1] !== trap) return;
    if (event.key === 'Escape') {
      if (onEscape) onEscape();
      return;
    }
    if (event.key !== 'Tab') return;
    const items = container.querySelectorAll('button, a[href], input');
    if (!items.length) return;
    const first = items[0];
    const last = items[items.length - 1];
    const active = container.ownerDocument.activeElement;
    if (!container.contains(active)) {
      event.preventDefault();
      first.focus();
    } else if (event.shiftKey && active === first) {
      event.preventDefault();
      last.focus();
    } else if (!event.shiftKey && active === last) {
      event.preventDefault();
      first.focus();
    }
  }
  const trap = {
    container,
    activate() {
      stack.push(trap);
      container.ownerDocument.addEventListener('keydown', onKeydown);
    },
    deactivate() {
      const i = stack.indexOf(trap);
      if (i !== -1) stack.splice(i, 1);
      container.ownerDocument.removeEventListener('keydown', onKeydown);
      const below = stack[stack.length - 1];
      if (below && !below.container.contains(container.ownerDocument.activeElement)) {
        const first = below.container.querySelector('button, a[href], input');
        if (first) first.focus();
      }
    },
  };
  return trap;
}

export function activeTrapCountForTest() { return stack.length; }
