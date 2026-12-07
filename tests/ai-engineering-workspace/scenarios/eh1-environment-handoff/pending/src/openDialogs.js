// Counts open dialogs so timed popups can wait for them (WEB-40, D4).
let count = 0;
const listeners = new Set();

export function dialogOpened() { count += 1; notify(); }
export function dialogClosed() { count = Math.max(0, count - 1); notify(); }
export function anyDialogOpen() { return count > 0; }
export function onDialogsChange(fn) {
  listeners.add(fn);
  return () => listeners.delete(fn);
}
export function resetDialogsForTest() { count = 0; listeners.clear(); }

function notify() {
  for (const fn of listeners) fn(count);
}
