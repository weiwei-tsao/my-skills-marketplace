// Keeps keyboard focus inside `container` while active.
// Each trap listens on the document on its own.
export function createFocusTrap(container, { onEscape } = {}) {
  function onKeydown(event) {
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
  return {
    activate() { container.ownerDocument.addEventListener('keydown', onKeydown); },
    deactivate() { container.ownerDocument.removeEventListener('keydown', onKeydown); },
  };
}
