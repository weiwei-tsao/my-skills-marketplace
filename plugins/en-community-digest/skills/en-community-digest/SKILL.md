---
name: en-community-digest
description: Use when the user wants English-language community opinion on a topic — what Reddit, RedFlagDeals (RFD), Doctor of Credit (DoC) or Danny Deal Guru (DDG) posts and comments actually say (recommendations, warnings, recent changes, consensus, disagreements) — especially Canadian/Ontario topics like credit cards, deals, services, kids activities, travel, and US bank/credit-card bonuses. Also use when asked to merge an English web digest with a xiaohongshu (小红书) digest. Triggers include "英文资料", "Reddit 怎么说", "RFD 上", "DoC 上", "Doctor of Credit", "Danny Deal Guru", "English sources", "what does reddit think".
---

# EN Community Digest (Reddit + RFD + DoC + DDG)

## Overview

English counterpart of `xhs-topic-digest`: a small UGC qualitative study — search → diversify → read bodies **and** comments → corroborate → stop at saturation → synthesize. Value lives in comment threads (corrections, data points, "don't bother"), not in the post that asked the question.

All page access goes through the **browser-use** skill (a real, headful, logged-in Chrome). If the caller's project names a dedicated agent browser (a wrapper command, or `BU_NAME`/`BU_CDP_URL`), run every browser-use call through it instead of the user's everyday Chrome. If that browser can't be reached, stop and report — never fall back to the default/everyday Chrome. Don't try `curl`/WebFetch first — Reddit and many forums block them.

Sources in scope: Reddit, RFD, Doctor of Credit (`doctorofcredit.com`), Danny Deal Guru (`dannydealguru.com`). DoC and DDG are **US-focused** deal blogs (bank/credit-card bonuses, US issuers): search them for US topics, skip them for Canada-only topics unless the user names them. Other platforms (X, Telegram, GitHub, custom sites) are not covered yet — see repo issue #1; for a user-named site, use its own search page if it has one (else a Google `site:` search within the step 1 limit) + read-the-page, and say it's ad hoc.

Page access — the access log, failure outcomes, stops, coverage and preflight — follows the shared rules in `references/access.md`; per-platform notes and reading recipes are in `sites.md`.

## Workflow

1. **Candidate pool — each site's own search first; web search only to fill gaps.** Recipes are in `sites.md`. Keep one file per platform, `raw/search_<platform>.json` = `{<search url>: {query, at, outcome, hits}}`, adding each search to it (these files are candidate lists, not quote sources for the step 6 audit), and log every search in `access_log`.
   - **Reddit** — `/r/<sub>/search/?q=<kw>&type=posts`. Subreddits: the topic's own or brand sub, plus a counterweight where non-owners answer: r/PersonalFinanceCanada for money, r/askcarsales or r/CarsCanada for cars, r/churning or r/CreditCards for US cards; for US cards held by Canadians (applying without an SSN, shipping cards or replacements to Canada, US vs Canadian addresses) add r/churningcanada, where those cases are posted. A guessed sub that doesn't exist is `not_found`: drop it, and don't web-search for subreddit names.
   - **RFD** — `search.php` title search. It matches titles only, so try 2–3 phrasings (`<kw> vs`, `<kw> alternative`, the model name alone) before concluding RFD has nothing.
   - **DoC / DDG** (US topics) — no site-search recipe yet (WordPress's `/?s=<kw>` is untested), so they are reached through Google `site:`; give them the first of the Google searches.
   - **Budget** — about 8 searches per platform; stop a platform sooner once two searches in a row return only threads you already have. Site searches have no date filter: check the dates in the hits and prefer the last 12 months unless the topic is evergreen.
   - **Google** — `https://www.google.com/search?q=<kw>+site%3Areddit.com&tbs=qdr:y`, likewise `site%3Aforums.redflagdeals.com`, `site%3Adoctorofcredit.com`, `site%3Adannydealguru.com`; one site per search (combining with `OR` lets Reddit crowd out RFD). `tbs=qdr:y` = past year; drop it for evergreen topics. Extract with `js("[...document.querySelectorAll('a h3')].map(h=>({t:h.innerText,u:h.closest('a').href}))")`. **At most 5 per run**; this cap wins over the per-sub-question rule below.
   - **No web search today** — if the project's notes, memory, or an `access_log` in this repo record a captcha from any search engine in this browser within the last 24 h, or record one with no date, run no web search at all this run and say so in `sample_summary`.
   - **No engine hopping** — a captcha or block on any web search stops all web search for this run (`references/access.md` §3). Stop and ask the user: name the engine and the date and time it stopped (so it can be recorded for the 24 h rule), the candidates you have, and the site searches still unrun. Don't move to Bing, DuckDuckGo, `WebSearch` or another engine. `WebSearch` can't reach reddit.com anyway (`allowed_domains=reddit.com` returns a 400). A captcha on a site's own search stops that site — don't Google `site:` it instead.
   - Multi-part question → one search per sub-question per site, within the budgets above; put the user's situation in a phrasing (e.g. `SUV`, `Ontario`). Add another phrasing (`<kw> worth it`, `<kw> vs`, `<kw> problem`) if the pool is one-note.
2. **Sample** ~6–10 threads in total (every in-scope platform; ~3 per sub-question for multi-part asks), across sub-angles, subreddits, recency, and opposing takes — not just top results. A brand subreddit (r/Wealthsimple, r/amexcanada) skews fan-side: counterweight with r/PersonalFinanceCanada or RFD and say in `sample_summary` if the sample still leans one way. Before a platform's first fetch run its preflight (`sites.md`). Read each thread (recipes in `sites.md`) and save every extraction to `<Topic>/raw/<platform>_<id>.json` with a `coverage` object; log every attempt, successful or not, in `access_log` (`references/access.md` §1, §4). Keep adding threads only while each adds a new angle, shifts confidence, or shows real disagreement.
3. **Read comments for information gain**: data points, dated changes, corrections, failures, dissent. Skip "this"/"following". Weight by score, but a low-score dated correction beats a high-score joke.
4. **Corroborate**: several independent users agree → consensus; one user → attribute it; conflicting → say so, don't average. A reply quoting or agreeing with its parent (`d`+1) is not independent. Affiliate/referral-link posts = evidence of *what* is pushed, not *whether* it's good. On DoC/DDG the article itself is one source (the blog's), and the author's replies in its comments are the same source — the independent data points are the readers' comments ("got the bonus after 45 days", "DD via X didn't trigger it"). Note dates on anything time-sensitive (fees, earn rates, policies, prices). Products get renamed or re-tiered — map old/new names explicitly. Seasonal topics: separate this season's evidence from last season's and flag a theme resting mostly on year-old posts.
5. **Output** to the topic folder in this repo (create `<Topic-Name>/` if missing):
   - `en-digest-YYYY-MM.json` — source of truth: `topic`, `sample_summary` (threads read, per platform), `themes[]` {`theme`, `consensus`, `disagreements`, `recommendations`, `warnings`, `evidence_notes`}, `notable_updates[]`, `uncertainties[]`, `access_log[]`. `evidence_notes` = one entry per source: {platform, url (thread URL; RFD add `#p<id>`, DoC/DDG add `#comment-<id>`), author, date, post|comment, quote}.
   - `en-digest-YYYY-MM.md` — in Chinese (user's reading language). Shape:
     1. **结论**: a direct answer to the user's actual question, applied to their stated situation (province, eligibility, spending). When it compares options (where to buy, which card), give each option's net cost/terms from raw side by side — never favour one while omitting the other's discount or counter-evidence.
     2. **Key terms** the decision hinges on — fees, caps/limits, earn rates, eligibility, deadlines — each with its source date. Check the raw data for these explicitly; they're easy to drop.
     3. **Themes** fit to the topic. Every claim carries a label: `共识(n)` with n independent users, `单一来源`, or `分歧` (state each side with its sources; don't pick a winner).
     4. **待确认** — only things the raw data truly leaves open.
     Keep the key claim's English verbatim in quotes. Translate only what the source says — no added qualifiers (e.g. a nationality the source didn't name).
   - Counts in `sample_summary` come from the raw files (threads read, comments extracted) — not from page headers you didn't save. State coverage there too ("8 threads, 6 with full comments, 2 truncated"), and any source that stopped (`rate_limited` / `captcha` / `auth_required`) with what was read before it. Also list which search routes ran and which were skipped, and why ("Google skipped: captcha recorded <24 h"); a platform that yielded no candidates goes in `uncertainties` ("RFD: 0 title hits on 3 phrasings").
6. **Self-audit before handing over**: script-check that every JSON `quote` is a substring of a `raw/` file, then re-read the `.md` against `raw/` claim by claim. Fix anything unsupported, mis-labelled (single source called 共识), misattributed (wrong platform/thread/date), or where a number in raw contradicts the digest.

## Platform notes

Reddit, RFD and DoC/DDG access notes and reading recipes live in `sites.md` (this directory) — read it before touching a site. Each section follows `references/access.md` §5: routes, login, preflight, stop signals, coverage limits, recipe.

## Pacing

- One tab, sequential. Random 3–8 s between page navigations; ~1 s between same-origin API fetches. Never fire fetches in parallel.
- Soft cap ~30 threads per site per run (not a global quota); need more → split into runs and say so.
- A stop (`rate_limited` / `captcha` / `auth_required`, see `references/access.md` §2–3) → stop reading that site and ask the user. No captcha solving, no headless, no user-agent/fingerprint changes.
- These rules lower request density; they don't guarantee a site won't rate-limit or challenge.

## Merging with a xiaohongshu digest

Only when asked. Read both `.md`/`.json` digests in the topic folder and write `<Topic>/merged-YYYY-MM.md`: (1) where Chinese and English sources agree, (2) where they conflict — keep both, with dates, (3) what only one side covers (often: XHS = 华人视角/实操体验, Reddit/RFD = 本地政策/数据点/最新变动). Don't re-research during the merge.

## Common mistakes

- One combined `OR` search → RFD vanishes from the pool.
- Starting from Google instead of the sites' own search; switching to another engine or `WebSearch` after a captcha, or Googling `site:` a site whose own search stopped — both are dodging a stop.
- Citing a DoC/DDG post's terms without checking its update notes and the latest comments — the bonus may have changed or died since; recent comments are where that shows first.
- Trying old.reddit or reading only rendered `shreddit-comment`s → missing most of the thread.
- Reading RFD page 1 of a megathread and reporting 2017 info as current.
- Treating one confident comment as fact; counting echoed replies as independent corroboration.
- Dumping a list of thread summaries instead of synthesizing by theme.
- Writing "community consensus" when it's two users and several others cancelled — that's a 分歧.
- Misreading a personal stat as a general one ("I use Amex 95% of the time" ≠ "95% of restaurants take Amex").
- Listing as 待确认 a number that's in the raw data (fees, caps) because it wasn't in the top comments.
