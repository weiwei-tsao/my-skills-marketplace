// Session store for the page simulator. Each simulator run starts a new
// browser profile, so the session starts empty; loading the article counts
// as one page view.
export function loadSession() {
  const session = { pageViews: 0 };
  session.pageViews += 1;
  return session;
}
