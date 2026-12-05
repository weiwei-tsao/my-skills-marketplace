// Account menu, opened from the header avatar.
// Today it is a plain panel: no dialog role, no focus handling.
export function openAccount(el) {
  el.hidden = false;
}

export function closeAccount(el) {
  el.hidden = true;
}
