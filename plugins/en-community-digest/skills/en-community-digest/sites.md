# Platform notes (Reddit · RFD · DoC · DDG)

Per-platform access notes for `en-community-digest`, in the layout of `references/access.md` §5. Logging, outcomes, retries, stops and coverage follow `references/access.md`; pacing is in SKILL.md.

All pages go through **browser-use**. If the caller's project names a dedicated agent browser (a wrapper command, or `BU_NAME`/`BU_CDP_URL`), run every call through it; if it can't be reached, stop and report — never fall back to the everyday Chrome.

## Reddit

- **Base / scope**: `www.reddit.com` threads (not old.reddit).
- **Routes**: *finding threads* — the rendered subreddit search page `/r/<sub>/search/?q=<kw>&type=posts` (recipe below); `search.json` returns 403 and `WebSearch` refuses reddit.com (400), so neither is a route. *Reading a thread* — same-origin `.json` fetch from the open thread page (recipe below). There is no second route for comments — the rendered page shows only ~25 (`shreddit-comment`), so reading it is never a substitute; if the `.json` fetch fails after its one retry, record the thread as `content_incomplete` and move on.
- **Login**: not needed for public subreddits.
- **Preflight**: the dedicated browser answers (`js("1+1")` on a new tab).
- **Stop signals**: HTTP 429 from the `.json` fetch (`rate_limited`); a search page that renders a challenge instead of results (`captcha`); "prove your humanity" / "blocked by network security" (`captcha`); a login wall instead of the thread (`auth_required`).
- **Coverage limits**: `limit=500`, `depth=10`; `more` nodes are not expanded (the recipe counts the comments they hide as `unexpanded`). `comments.reported` = `num_comments`; `exhaustive` = `unexpanded == 0` — the tree came back whole. Don't use `fetched ≥ num_comments`: `num_comments` also counts removed, deleted and filtered comments the API never returns, so a complete small thread routinely shows e.g. 25/31.

**Reddit search** — the rendered search page of one subreddit (no login needed). It shows only the first screen of posts by relevance (7 per sub in a 2026-12 test), so run one search per subreddit and phrasing rather than expecting a long list. Post titles first (`a[data-testid="post-title"]`), any `/comments/` link only when there are none; deduped by thread id and normalised to the thread's own link, so a comment permalink doesn't count as a second thread:

```python
import time, urllib.parse
# set sub, kw first
url = f"https://www.reddit.com/r/{sub}/search/?q={urllib.parse.quote_plus(kw)}&type=posts"
goto_url(url); wait_for_load(); time.sleep(2)
r = js("""(()=>{let as=[...document.querySelectorAll('a[data-testid="post-title"]')];
if(!as.length)as=[...document.querySelectorAll('a[href*="/comments/"]')];
const m=new Map();for(const a of as){const k=a.href.match(/^(https:\/\/www\.reddit\.com\/r\/[^\/]+\/comments\/([a-z0-9]+))/);
 const t=(a.innerText||a.getAttribute('aria-label')||'').trim();if(k&&t&&!m.has(k[2]))m.set(k[2],{t,u:k[1]+'/'})}
return {hits:[...m.values()],text:document.body.innerText.slice(0,400)}})()""")
```
Classify with `r["text"]` and quote the telling line in the log `note`: hits → `ok`; no hits and the page shows Reddit's no-results message → `ok` with `note: "no_results"`; a challenge → `captcha`; anything else → `content_incomplete` (one retry). Log it as `source: "reddit"`, `method: "browser-use"`, and add `{query: kw, at, outcome, hits}` under `url` in `raw/search_reddit.json`.

**Reddit** — use `www.reddit.com` + the `.json` fetch below (old.reddit sometimes redirects to a login wall, and its HTML caps at ~200 comments without expanding). The page only renders ~25 comments; fetch the full tree same-origin from the open thread:

```python
goto_url(url); wait_for_load()   # new_tab(...) once for the first thread, then goto_url for each
r = js("""(async()=>{const res=await fetch(location.pathname.replace(/\\/$/,'')+'.json?sort=top&limit=500&depth=10&raw_json=1');
if(!res.ok)return {failed:{http_status:res.status,retry_after:res.headers.get('Retry-After')}};
let j;try{j=await res.json()}catch(e){return {failed:{http_status:res.status,error:'not_json'}}}
const p=j[0].data.children[0].data, out=[];let more=0;
const walk=(cs,d)=>cs.forEach(c=>{if(c.kind==='more'){more+=c.data.count||c.data.children.length;return}if(c.kind!=='t1')return;const x=c.data;
 out.push({d,score:x.score,date:new Date(x.created_utc*1000).toISOString().slice(0,10),author:x.author,body:x.body.slice(0,800)});
 if(x.replies)walk(x.replies.data.children,d+1)});
walk(j[1].data.children,0);
return {title:p.title,sub:p.subreddit,num_comments:p.num_comments,unexpanded:more,date:new Date(p.created_utc*1000).toISOString().slice(0,10),score:p.score,body:p.selftext.slice(0,2000),comments:out}})()""")
```
Check `failed` first, then add coverage and save the full extraction to `raw/` before printing a condensed view (score ≥ 3 or top-level, indented by `d`; raise the threshold for 300+ comment threads — tool output overflows):
```python
if "failed" in r:   # nothing was read: classify r["failed"] (below), log it, save no raw file
    st = r["failed"]["http_status"]
else:
    n = len(r["comments"])
    r["coverage"] = {"content": ["body", "loaded_comments"],
                     "comments": {"fetched": n, "reported": r["num_comments"], "exhaustive": r["unexpanded"] == 0}}
```
Classify `failed` per `references/access.md` §2: 429 → `rate_limited`; 401/403 or `not_json` → read the page text for a challenge (`captcha`) or login wall (`auth_required`); anything else → `content_incomplete` (one retry). Put the status in the log's `note`.
The status comes from the `.json` request itself, not the page: Reddit can render the thread normally while refusing the background request. A stop → stop reading Reddit and ask the user (`references/access.md` §3).

## RFD

- **Base / scope**: `forums.redflagdeals.com` threads.
- **Routes**: *finding threads* — `search.php` title search (recipe below). *Reading a thread* — thread pages `<thread-url>/<N>/`, read as below.
- **Login**: not needed.
- **Preflight**: the dedicated browser answers.
- **Stop signals**: a Cloudflare challenge that doesn't clear after the page settles (`captcha`); HTTP 429, or a search page asking you to wait before searching again (`rate_limited`).
- **Coverage limits**: you read the OP plus a range of last pages, not the whole thread. Record `coverage.pages = {"read": [first, last], "total": N}`; `comments.reported` = `null`; `exhaustive` = `true` only if every page was read. Posts are cut at 800 chars (OP at "Click to read more" unless `op_full` is saved).

**RFD search** — title-only topic search (no login needed). It matches titles only, so try 2–3 phrasings before concluding RFD has nothing. A topic appears several times on the page (title, page links, last-post link): the recipe keeps one entry per thread, normalised to the thread root (`/<slug>-<id>/`), which also drops forum (`…-f40/`), tag and member links. It dedupes before capping, so the cap counts threads:

```python
import urllib.parse
# set kw first
url = "https://forums.redflagdeals.com/search.php?sr=topics&sf=titleonly&keywords=" + urllib.parse.quote_plus(kw)
goto_url(url); wait_for_load()
r = js("""(()=>{let as=[...document.querySelectorAll('a.topic_title_link, .topictitle a')];
if(!as.length)as=[...document.querySelectorAll('li.row a')];
const m=new Map();for(const a of as){const k=a.href.match(/^https:\/\/forums\.redflagdeals\.com\/[^\/?#]+-\d+\//)?.[0];
 const t=a.innerText.trim();if(k&&t&&!m.has(k))m.set(k,{t,u:k})}
return {hits:[...m.values()].slice(0,40),text:document.body.innerText.slice(0,400)}})()""")
```
Classify with `r["text"]`, quoting the telling line in `note`: hits → `ok`; the page's "no matches" message → `ok` with `note: "no_results"`; a message asking you to wait before searching again → `rate_limited` (a stop); a challenge → `captcha`; anything else → `content_incomplete` (one retry). Log every search (`source: "rfd"`, `method: "browser-use"`), empty ones included, and add it to `raw/search_rfd.json`.

**RFD** (`forums.redflagdeals.com`, no login needed). Long megathreads run hundreds of pages; page 1 is years old. Read the **OP once** (often a maintained wiki/summary — note its "Updated:" date) plus the **last pages** (`<thread-url>/<N>/`), walking backward until you've covered ~6 months or the topic's last material change (often 3–12 pages; last page may hold only a few posts). The OP repeats at the top of every page — skip it after the first read; it has no `date` key (read fields with `.get`). Megathread OPs are often years stale — don't cite them for current terms. Page count: `js("document.body.innerText.match(/Page \\d+ of (\\d+)/)?.[1]")`. The recipe cuts posts at 800 chars and the OP at "Click to read more" — when the OP holds key terms (rebate tables, wiki), save its full `innerText` as `op_full`. Extract posts with quotes stripped:

```python
r = js("""[...document.querySelectorAll('article.post')].map(a=>{const c=a.querySelector('.post_content .content')?.cloneNode(true);
c?.querySelectorAll('blockquote').forEach(q=>q.remove());
return {id:a.id,date:a.querySelector('.dateline_timestamp')?.innerText,author:a.querySelector('.postauthor')?.innerText?.trim(),txt:c?.innerText?.trim().slice(0,800)}})""")
```

## Doctor of Credit / Danny Deal Guru

- **Base / scope**: `doctorofcredit.com`, `dannydealguru.com` posts (US topics).
- **Routes**: same-origin WordPress comments API from the open post (recipe below).
- **Login**: not needed.
- **Preflight**: the dedicated browser answers.
- **Stop signals**: HTTP 429 or a challenge page (`rate_limited` / `captcha`).
- **Coverage limits**: newest 500 comments at most (5 pages, bounded by `X-WP-TotalPages`). `comments.reported` = `total_comments` (the API's `X-WP-Total`); `exhaustive` = `failed` is null and `fetched ≥ total_comments`.

**Doctor of Credit / Danny Deal Guru** (WordPress + wpDiscuz, no login needed). The page lazy-loads comments; fetch them same-origin from WordPress's comments API instead, newest first:

```python
goto_url(url); wait_for_load()
r = js("""(async()=>{const id=document.body.className.match(/postid-(\\d+)/)?.[1];
const txt=h=>{const d=document.createElement('div');d.innerHTML=h;return d.textContent.trim()};
const ld=[...document.querySelectorAll('script[type="application/ld+json"]')].map(s=>s.textContent).join(' ');
const out=[];let total=null,pages=5,failed=null;for(let p=1;p<=pages;p++){const res=await fetch(`/wp-json/wp/v2/comments?post=${id}&per_page=100&page=${p}&orderby=date&order=desc&_fields=id,parent,author_name,date,content`);
 if(!res.ok){failed={page:p,http_status:res.status,retry_after:res.headers.get('Retry-After')};break}
 if(p===1){total=+res.headers.get('X-WP-Total')||0;pages=Math.min(5,+res.headers.get('X-WP-TotalPages')||1)}
 const a=await res.json();out.push(...a.map(c=>({id:c.id,parent:c.parent,author:c.author_name,date:c.date.slice(0,10),body:txt(c.content.rendered).slice(0,800)})));if(a.length<100)break}
return {id,total_comments:total,failed,title:document.querySelector('h1')?.innerText||document.title,published:ld.match(/"datePublished":"([^"]+)/)?.[1],modified:ld.match(/"dateModified":"([^"]+)/)?.[1],body:document.querySelector('.entry-content')?.innerText.slice(0,12000),comments:out}})()""")
```
`failed` is `null` when every page answered. Otherwise it names the page and HTTP status that failed: keep what was read (save the raw file with `exhaustive: false` and `partial: true` in the log), classify the status per `references/access.md` §2 — 429 → `rate_limited`, so stop reading this blog and ask the user; 403 → read the page text for a challenge (`captcha`) — and don't fetch the remaining pages. `parent` links a reply to its comment (0 = top-level). Capped at the newest 500 comments — enough for current terms. Both blogs keep one evergreen post per bonus, edit it in place and re-date it on every repost — `published`/`modified` mean "last reposted", not "offer started" (`published` can even be later than `modified`). Cite the later of the two as the post date. The comment date range is only the *sample's* coverage (truncated at 500 on busy posts), not the offer's age — leave the current offer's start date in 待确认 unless the body or a dated source states it. Older comments may describe an earlier version of the offer: check them against the current terms before citing. Check the body for an "expired"/"update" note before citing its terms.
