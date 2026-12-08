# Shared access rules (v1)

Common page-access rules for the four research skills: `en-community-digest`, `member-site-digest`, `xhs-topic-digest`, `shortlist-crosscheck`. Each skill ships an identical copy at `references/access.md`; edit all four together — `vetting/test_shared_access.py` fails when they drift.

These rules cover **how pages are reached and how that is recorded**. Research method (sampling, corroboration, labels, audit) stays in each skill. Platform specifics (routes, session checks, recipes) live in the skill's platform notes (`sites.md`, or its *Access* section). The caller's project rules decide which tools are permitted and preferred; nothing here overrides them.

## 1. Access log

Log every fetch attempt in `access_log[]`:

| field | meaning |
|---|---|
| `source` | site or tool (`reddit`, `rfd`, `uscardforum`, `xhs-mcp`, `google`, …) |
| `url` | the URL (or tool call + id) tried |
| `method` | how: `browser-use`, `same-origin-json`, `mcp`, `http`, `user-export`, … |
| `at` | ISO timestamp |
| `outcome` | one of the codes below |
| `partial` | `true` when the page loaded but key content was missing |
| `note` | short reason in plain words (what the page said) |

Where the log lives: shortlist-crosscheck — per item (its schema); digest skills — top level of the output JSON, one entry per attempt (successful reads too, so the reader can see which route each source came from).

## 2. Outcomes and what to do

| `outcome` | Signals | This attempt | Then |
|---|---|---|---|
| `ok` | content you came for is on the page | — | — |
| `not_found` | 404, deleted, "page doesn't exist" | no retry | record, move on |
| `timeout` | page or call didn't answer in time | **one** retry of the same URL | still failing → record, move on |
| `browser_error` | tab wedged, CDP/browser call failed | **one** retry (fresh tab) | same |
| `content_incomplete` | page shell, empty body, 0 items where content is expected, comments not loaded | **one** retry | same |
| `rate_limited` | HTTP 429, "too many requests", "访问过于频繁" | **no retry** of this URL this run | **stop** — see §3 |
| `captcha` | captcha, "prove your humanity", "安全验证", "验证码", "环境异常", Cloudflare challenge that doesn't clear | **no retry** of this URL this run | **stop** — see §3 |
| `auth_required` | login wall, redirect to `/login`, members-only 403, session check fails | **no retry** of this URL this run | **stop** — see §3 |

- **Empty is not success.** A page or tool that returns nothing where content plainly should be (a thread page with no posts, a search shell with no result cards, a tool returning 0 items with no error) is `content_incomplete`, not `ok`. A search that rendered correctly and says "no results" is `ok` — record `note: "no_results"`.
- Classify by what the page actually says, not by guessing: quote the telling line in `note`.
- A network failure on this machine is not evidence that the platform requires login.

## 3. After a stop

`rate_limited`, `captcha` and `auth_required` are stops: that URL is not retried in this run (honour Retry-After; don't wait it out inside the run). What happens next is each skill's own rule:

- digest skills (`en-community-digest`, `member-site-digest`, `xhs-topic-digest`) — stop reading that site, tell the user which site, which outcome and what was already read; ask how to proceed.
- `shortlist-crosscheck` — try its named permitted alternative route if there is one, else record it in the item's `verification.missing[]` and continue with the next item.

A stop on a **search engine** (Google, Bing, DuckDuckGo, …) stops *every* search engine for the rest of the run, not just that one: the engines are interchangeable routes to the same results, so moving to another one to find the same pages is dodging the stop. A site's own search (Reddit's, RFD's) is a separate source, not a dodge — but the stop still goes to the user first under the skill's rule above. A tool that refuses a domain (e.g. `WebSearch` on reddit.com) is a dead route, not a fallback.

By default a stop does not move to another route on the same source. A skill may name a specific permitted alternative route in its own rules (shortlist-crosscheck: a thread's public `.json` after a browser 429); log both attempts. That is the only exception — never get past a stop by solving or dodging CAPTCHAs, switching IP, account, profile or browser, or changing user-agent or fingerprint. Never log in for the user or ask for a password — the user logs in themselves.

Cross-run cooldowns and daily caps are not part of v1.

## 4. Coverage

Every source you cite records what was actually read, so the reader can see what a conclusion rests on. Put a `coverage` object in each `raw/` file (and copy it into the evidence/sample summary):

```json
"coverage": {
  "content": ["body", "loaded_comments"],
  "comments": {"fetched": 19, "reported": 19, "exhaustive": true}
}
```

- `content` — any of `body` (the post/article text), `search_card` (only a search result card or snippet), `loaded_comments` (comments you extracted).
- `comments.fetched` — comments (incl. replies) you saved; `comments.reported` — the total the page/API shows, or `null` if it shows none; `exhaustive` — `true` only when `fetched ≥ reported`, or the source returned the full tree. Truncated by a cap (e.g. Reddit `limit`, unexpanded "more" nodes, newest-500 on WordPress) → `false`.
- A `search_card`-only source is never written up as if it was read.
- Sample summaries state coverage in counts from the raw files ("8 threads, 6 with full comments, 2 truncated at 500").

## 5. Platform notes

Each platform the skill reads gets one section in its platform notes, in this order:

1. **Base / scope** — URL, what lives there.
2. **Routes, in order** — e.g. `same-origin .json` → rendered page. Move to the next route only after a §2 *retry* outcome on the previous one failed again; a *stop* outcome moves on only where the skill names that route as a permitted alternative (§3).
3. **Login** — needed or not; the session check (a concrete command and what a logged-in answer looks like).
4. **Preflight** — the one cheap check to run before the first real fetch.
5. **Stop signals** — what this site shows for `rate_limited` / `captcha` / `auth_required`.
6. **Coverage limits** — caps and truncation the recipe has (so `exhaustive` is set right).
7. **Recipes** — the extraction code.
8. **Pacing** — if stricter than the skill's default.

`member-site-digest/sites.md` is the reference layout.

## 6. Preflight

Before the first real fetch, check **only the routes this run will use** — e.g. the dedicated browser is reachable, the site's session check passes, the MCP reports logged in. Log each check in `access_log`. A failing preflight is handled by §2/§3 like any other attempt. Don't probe sites this run doesn't need, and don't open the user's everyday browser just to check.
