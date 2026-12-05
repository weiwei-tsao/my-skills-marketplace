// "Share by email" panel, opened from the article toolbar.
// Today it is a plain panel: no dialog role, no focus handling.
export function openShare(el) {
  el.hidden = false;
}

export function closeShare(el) {
  el.hidden = true;
}
