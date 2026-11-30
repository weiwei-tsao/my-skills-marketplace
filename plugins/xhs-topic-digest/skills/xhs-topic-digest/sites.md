# Platform notes (小红书)

Per-route access notes for `xhs-topic-digest`, in the layout of `references/access.md` §5. Logging, outcomes, retries, stops and coverage follow `references/access.md`; which route comes first is in SKILL.md *Access*.

Never read 小红书 with the user's everyday browser or main account. Both routes below use the **secondary account**.

## xiaohongshu-mcp (first route)

- **Base / scope**: the local `xiaohongshu-mcp` server (tools `check_login_status`, `search_feeds`, `get_feed_detail`). Last verified 2026-11-29 on v2.7.6.
- **Routes**: `search_feeds` → `get_feed_detail(feed_id, xsec_token, load_all_comments=true)`. The browser route below is used only when the MCP is broken at the start of the run (SKILL.md *Access* step 2) — never after a stop and never mid-run.
- **Login**: needed. The user logs in with the secondary account by scanning `get_login_qrcode`. If the QR call times out (seen on v2.7.4–v2.7.6), the user may instead log in in their own browser and import that session's cookies into the MCP's cookie file themselves — never ask for cookie contents in chat, never log in for them.
- **Preflight**: `check_login_status` → "✅ 已登录" is `ok`; "❌ 未登录" is `auth_required` (stop).
- **Stop signals**: not logged in (`auth_required`). The MCP's detail tool does not detect captcha pages, so a session that has gone bad shows up as detail calls returning 0 comments where the post plainly has some. Classify such a call as `content_incomplete` (one retry); if it keeps happening, the MCP-route session check in SKILL.md *Access* step 4 decides between continuing, `auth_required`, and ending the run.
- **Coverage limits**:
  - Always pass `load_all_comments=true`. Without it the tool returns at most the first 10 top-level comments, and its `hasMore` isn't reliable (it reads `true` even when those 10 are all there is).
  - **Never pass `click_more_replies=true`.** On v2.7.6 the reply-expansion click waits on a covered "展开" button until the server's hard-coded 10-minute page deadline, then returns nothing (`feed_detail.go` uses `humanize.Click` → rod `WaitInteractable()`; upstream's own `ClickNoWait` is not used there). Which posts hang can't be predicted. Re-test only after upstream changes that click.
  - So replies are partial: each top-level comment returns only its first reply (`subComments`), while `subCommentCount` (a string) gives the thread's total. In a 2026-11-29 sample of 6 posts this left 74 of 140 stated comments read; every missing one was a reply.
  - Record per post: `comments.fetched` = top-level + returned replies; `comments.reported` = the note's `commentCount` (an empty string `""` means the page shows no count → `null`; the search card's `0` may be used only if it showed one); `comments.unexpanded` = Σ (int(`subCommentCount`) − len(`subComments`)) over top-level comments, or `null` if any `subCommentCount` is missing or not a number.
  - `exhaustive`, checked in this order:
    1. `false` if `load_all_comments` wasn't used, `hasMore` is `true`, `unexpanded` > 0, or `reported` is known and `fetched < reported` — the stated total says comments are missing, whatever the reply counts say.
    2. `null` (can't tell) if `unexpanded` or `hasMore` is missing. State it as "unconfirmed" in the digest, never as fully read.
    3. `true` otherwise.
  - Deleted or hidden comments can keep `fetched` below `reported` forever — leave it `false`; don't round it up.
- **Recipes**: `get_feed_detail` returns the body as `note.desc` (text only; images and video aren't read — say so when a note's content is in its images), the date as `note.time` (ms), comments as `comments.list[]` with `content`, `createTime`, `ipLocation`, `showTags` (`is_author` marks the author's own replies).
- **Pacing**: each call starts its own browser inside the server. Up to ~3 calls in parallel; more times out.

## Browser (browser-use, dedicated agent browser)

- **Base / scope**: `www.xiaohongshu.com`. Last verified 2026-11-23.
- **Routes**: rendered pages, one at a time.
- **Login**: needed, with the secondary account, in the dedicated agent browser the caller's project names (a wrapper command, or `BU_NAME`/`BU_CDP_URL`). No dedicated browser configured, not reachable, or not logged in → stop and report. Never use browser-use's default connection (it attaches to the running everyday Chrome), the everyday Chrome or the main account.
- **Preflight**: the session check below.
- **Stop signals**: a redirect to `rednote.com`, `/login` or a visible `.login-modal` (`auth_required`); a redirect to `/website-login/captcha` (seen 2026-11-29, `verifyType=217`), "安全验证" or "验证码" (`captcha`); "访问过于频繁" (`rate_limited`).
- **Coverage limits**: the page shows text only. Replies hidden behind "展开 N 条回复" (`.show-more`) are read only if clicked — clicking it is **not yet verified** on this route. `comments.reported` = the `共 N 条评论` total; `comments.fetched` = `.parent-comment` + `.reply-container .comment-item` loaded; `exhaustive` = `.end-container` reached, no `.show-more` left, and `fetched ≥ reported`; if the page shows no total, `null` (unconfirmed) rather than `true`.
- **Recipes**:
  - **Session check**: `goto_url("https://www.xiaohongshu.com/explore")`, then check the URL is still on `www.xiaohongshu.com/explore`, `.login-modal` is absent and `section.note-item` cards are present.
  - **Search**: `goto_url("https://www.xiaohongshu.com/search_result?keyword=<url-encoded>&source=web_search_result_notes")`. For each `section.note-item`, read the title from `.title`, the author from `.name`, likes from `.count`, and the `/search_result/<note_id>?xsec_token=…` link. There's no sort parameter — widen with differently phrased keywords.
  - **Detail**: open `https://www.xiaohongshu.com/explore/<note_id>?<query string from that link>` — without the `xsec_token` the note may not open. Read `#detail-title`, `#detail-desc` (text only), the date and region from `.date` (e.g. `11-04 加拿大`), and the stated total from `.comments-container .total`.
  - **Comments**: scroll `.note-scroller` (`scrollBy(0, 3000)`, 2–3 s apart) until `.end-container` appears. Comments are `.parent-comment`; replies are `.reply-container .comment-item`. If `.show-more` appears, click it for threads that matter and log whether it worked.
- **Pacing**: one page at a time, 4–7 s apart.
