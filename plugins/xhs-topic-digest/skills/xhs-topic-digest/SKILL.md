---
name: xhs-topic-digest
description: Use when the user wants a xiaohongshu (小红书) keyword or topic understood and summarized as real content — what posts and comments actually say (recommendations, places, tips, consensus, disagreements) — rather than an engagement/growth-metrics or content-strategy analysis. Triggers include "内容分析", "内容理解", "大家怎么说", "值不值得", "推荐", "避坑", "攻略", "评价". Distinct from requests about which formats/themes get more likes or how to grow an account, which belong to a content-strategy skill instead.
---

# XHS Topic Digest

## Overview

This is not a summary of "what the popular posts said" — it's a lightweight UGC qualitative research pipeline: search → diversify → inspect → corroborate → reach saturation → synthesize, extracting consensus, disagreement, recommendations, warnings, and recent changes from a representative sample of post bodies *and* comments. The key insight from testing this workflow: high-value practical information (corrections, price/hours updates, "don't bother" warnings) lives in comment threads, not post bodies, which skew toward selling the place/product/idea.

Access — the access log, failure outcomes, stops and coverage — follows the shared rules in `references/access.md`. The 小红书 routes are in *Access* below; the caller's project rules still decide which tools are permitted.

## When to use

- Default to this skill whenever the request names a xiaohongshu keyword/topic and asks what people say, whether something's worth it, recommendations, or 避坑/攻略/评价 — treat these as content-digest requests without asking which kind of report is wanted.
- Route to a content-strategy skill instead when the request is about which formats/themes get more engagement, growing an account, or "什么内容爆款" — signals: 爆款/点赞/互动/涨粉/怎么做账号.
- Only ask which is wanted when both sets of signals are clearly and strongly present in the same request.

## Access

Never read xiaohongshu with the user's everyday browser or their main account — automated reading there puts the account they actually use at risk of rate limits, verification or a ban.

1. **xiaohongshu-mcp first.** Call `check_login_status`. Logged in → confirm it's the secondary account (`sites.md` *Account check*) before the first search. Not logged in (`auth_required`) → stop and ask the user to log in themselves with their **secondary account** (scan `get_login_qrcode`, or the cookie import in `sites.md`); never log in for them, and don't switch to the browser for it.
2. **Browser only when the MCP is broken at the start** — decided once, before the first search, from a tool or service failure rather than an answer from 小红书: the MCP tools aren't available in this session, the server can't be reached, or the opening `check_login_status` / `get_login_qrcode` errors or times out. Mid-run failures never switch routes (step 4). Then use the **browser-use** skill, but only through a dedicated agent browser the caller's project names (a wrapper command, or `BU_NAME`/`BU_CDP_URL`), logged in with the secondary account and confirmed as it (`sites.md` *Account check*). This is the skill's named alternative route (`access.md` §3); log both attempts.
3. **Otherwise stop and report**:
   - No dedicated browser configured, it can't be reached, or it isn't logged in → stop. Never use browser-use's default connection, the everyday Chrome or the main account.
   - On either route: logged in, but not as the confirmed secondary account, or the account can't be confirmed → `auth_required` (`note: "wrong_account"` / `"account_unconfirmed"`); stop and tell the user. Never read on with it, and don't switch to the other route — a wrong account is the user's session, not a broken MCP.
   - `rate_limited`, `captcha` or `auth_required` on either route → end 小红书 access for this run and ask the user. These are answers from 小红书, not tool failures, so they never trigger the browser route. No captcha solving or workaround.
4. **Mid-run failures**:
   - Only `timeout`, `browser_error` and `content_incomplete` (`access.md` §2) are retryable, at most once per call — and only when that post covers an angle no other sampled post covers. If the same point is covered elsewhere (three posts on the same cash-back question, one times out), skip it and use the others.
   - A post that ends failed — skipped without retry, or failed again after its retry — counts toward consecutive failures. After two in a row (two in the same parallel batch count) on the **MCP route**, run `check_login_status` once: "✅ 已登录" as the confirmed secondary account (`sites.md` *Account check*) → continue, but if the next post fails too, end the run and report as for an error below; "✅ 已登录" under another name or with no name shown → `auth_required` (`note: "wrong_account"` / `"account_unconfirmed"`); "❌ 未登录" → `auth_required`; an error, timeout or unclear answer → end 小红书 access for this run and report what was read and that the cause (MCP service or platform) is unconfirmed. None of these switch to the browser.
   - On the **browser route**, a bad session shows as the stop signals in `sites.md` (login redirect, captcha page); two failed posts in a row with no stop signal → end the run and report the same way.

Per-route login checks, stop signals, coverage limits and recipes are in `sites.md` — read it before the first call.

State in the digest which route was used (MCP or browser) and, per sampled post, what was actually read: body, loaded comments (how many of the stated total), or search-card text only — recorded as `access_log` and `coverage` per `references/access.md`.

## Workflow

The steps below name the MCP tools; on the browser route, use the matching recipe step in `sites.md` and trace evidence by note id instead of `feed_id`.

1. `search_feeds(keyword, sort_by=...)` returns a **candidate pool** of ~20-30 posts, not the final sample. Sorting by 最多点赞 alone skews toward one popular sub-angle — e.g. "西安亲子游" sorted by likes returns famous landmarks, not stroller access, kid-friendly hotels, or queue avoidance. If the pool looks narrow or one-note, run a second search with a different `sort_by` (综合 / 最新) to widen it.
2. From the pool, select a sample covering different sub-angles, recency, and (where visible) differing opinions — not just the top N by likes. Call `get_feed_detail(feed_id, xsec_token, load_all_comments=true)` for each selected post — required, not optional. Never pass `click_more_replies=true` (it can hang for 10 minutes; see `sites.md`).
   - `get_feed_detail` is the expensive step — don't detail the whole pool. Aim for roughly 8-12 detailed posts for a normal-breadth topic; fewer for a narrow one, more only if viewpoints stay under-covered.
   - Stop condition (saturation): keep adding detailed posts only while each new one introduces a new sub-angle, materially shifts confidence in an existing claim, or reveals a real disagreement. Stop once additional posts mostly repeat what's already covered.
   - Batch ~3 in parallel; the tool times out under higher concurrency.
   - For each detailed post record `coverage` (`references/access.md` §4): `content` is `body` plus `loaded_comments` when comments came back; `fetched`, `reported`, `unexpanded` and `exhaustive` are computed as in `sites.md` *Coverage limits*; posts known only from `search_feeds` are `search_card`. Log every call in `access_log`.
   - Replies come back partial on the MCP route (first reply per thread). When a thread with many unexpanded replies carries a claim the digest relies on, say in the digest that its replies weren't read rather than treating the thread as settled.
   - Failed calls follow *Access* step 4: retry once only for a retryable failure on a post with an angle no other sampled post covers; otherwise skip it — either way a post that ends failed counts toward the consecutive-failure check.
3. Read comments for **information gain over the post body** — corrections, updated prices/hours, wait times, closures, alternatives, failed attempts, dissenting opinions, and the author's own replies. Comments like "求链接/好漂亮/收藏了" carry nothing — skip them, don't process every comment equally.
4. Weigh every claim by how it's corroborated, not by how confidently it's stated:
   - multiple independent posts/comments agree → state as consensus. "Independent" means separately-arrived-at reports, not the same wording repeated, repost-like content, a templated marketing script, or several comments echoing one original claim — ten comments agreeing sounds like consensus, ten comments copying each other isn't.
   - one post/comment says it → attribute it to that source, don't generalize it
   - sources conflict (e.g. differing ticket prices) → say so explicitly; don't average or silently pick one
   - treat clearly promotional/affiliate-style posts (探店/美妆/酒店合作 are common cases) as good evidence for *what* is being recommended, but weaker evidence for *whether* it's actually good — being recommended isn't the same as being reliably good
   - for anything time-sensitive (price, hours, opening/closure, construction, queue length), note the post/comment date. Prefer newer reports, but "newer" isn't automatically "correct" — if reports still disagree after checking dates, flag it as an open conflict rather than resolving it yourself
5. Synthesize into categories that fit the actual topic — don't force a fixed template. Travel: 必去景点/小众地点/吃什么避坑/实用提示/参考路线. Product roundup: 推荐单品/避雷单品/价格区间. Let the content decide the shape.
6. Produce two outputs:
   - A structured JSON as the source of truth. Conceptual fields, not a fixed schema — adapt names to the topic, but cover: `topic`, `sample_summary`, `themes[]` (each with `theme`, `consensus`, `disagreements`, `recommendations`, `warnings`, `evidence_notes`), `notable_updates[]`, `uncertainties[]`, `access_log[]`; `sample_summary` states coverage ("10 posts detailed, 7 with all comments loaded") and any stop (`rate_limited` / `captcha` / `auth_required`) with what was read before it. Keep `evidence_notes` traceable to specific `feed_id`(s) and whether each came from the post body or a comment — a claim that can't be traced back to which post said it shouldn't be in the digest.
   - A Markdown digest built from that JSON, written so the user could act on it directly.
7. Only if the user asks for a shareable or visual version, create an Artifact styled as a reference document (sections, cards, tips) — not an engagement dashboard. Don't default to bar charts of likes/collects unless growth analysis was actually asked for.

## Common mistakes

- Defaulting to an engagement-metrics dashboard (average likes/collect-ratio by content theme) when the user asked for content understanding — same surface request, different data needs (comments + body vs. just `search_feeds` fields), and produces a report the user can't act on.
- Treating a single comment as verified fact (e.g. writing "the cable car is now free for kids" into the digest as settled because one comment said so) — weigh it per step 4 instead.
- Taking `search_feeds`' top-N-by-likes as the sample instead of a candidate pool — this silently drops entire sub-angles of the topic.
- Detailing the entire candidate pool, or stopping at 2-3 posts regardless of coverage — use the saturation rule in step 2, not a fixed count.
- Counting repeated/templated/copy-paste comments as independent corroboration.
