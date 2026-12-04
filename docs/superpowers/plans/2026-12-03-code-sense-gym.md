# code-sense-gym Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A new plugin `code-sense-gym` that turns finished tickets (or merged fix commits) into a weekly 1-hour no-AI drill: `start` sets the problem, the user works alone, `review` reveals the answer, compares, and logs weak spots.

**Architecture:** Prose rules live in one `SKILL.md`; the two entry points are slash commands `start` and `review`. The only deterministic logic, finding a ticket's merged fix commits and their pre-fix baseline, lives in one bash script tested against an invented git fixture. Everything else (choosing a ticket and mode, writing the problem, comparing) is model behaviour, checked with one agent scenario run on the same fixture.

**Tech Stack:** Markdown skill/commands (Claude Code plugin format), bash + git for the lookup script and fixture.

**Spec:** `docs/superpowers/specs/2026-12-02-code-sense-gym-design.md`

## Global Constraints

- Plugin name `code-sense-gym`, category `learning`, version `0.1.0`, author `weiwei-tsao`, license MIT.
- `marketplace.json` source must be `"./plugins/code-sense-gym"` (relative, `./` prefix).
- Commands: `/code-sense-gym:start [TICKET-ID] [mode]` and `/code-sense-gym:review [TICKET-ID | 练习文件]`, both `disable-model-invocation: true`.
- Fix lookup searches only the default branch: `git log <default> --first-parent`, never `--all`; no `gh` or any network call.
- `start` reads only: `context.md`; the `Status:` line of `implementation.md`; the Date and Event columns of `timeline.md`; whether `completion.md` exists. Event text never appears in the problem, hints or mode choice.
- Practice files: `$WORKSPACE_ROOT/practice/YYYY-MM-DD-<TICKET-ID>-<mode>.md`, suffix `-2`, `-3`… on collision, never overwrite; first line after the H1 is `Status: pending-review` → `reviewed`.
- Records never go into the marketplace repo or any personal/public repo.
- Weak-spot tags (fixed set): 定位入口、读数据流、边界条件、并发 / 时序、错误处理、配置 / 环境、设计取舍.
- Fixture names are invented (`DEMO-*`, repos `api`, `web`); no company content anywhere in this repo.
- Implementation-repo rule inherited from the suite: the skill never commits or pushes in implementation repos.

## Review Focus

1. **Ticket ID that is a prefix of another** (`DEMO-1` vs `DEMO-12`): commit grep and folder match must not pick up `DEMO-12`. → tests in Task 2 (script) and Task 3 (folder rule text + scenario).
2. **Unmerged branch carrying the ticket ID**: must be excluded. → Task 2 test.
3. **Timeline Event that states the root cause**: must not leak into the problem. → Task 5 scenario check.
4. **Repo with no default-branch ref (no `origin/HEAD`, branch named `master`)**: script must still find the default branch. → Task 2 test.
5. **Second `start` on the same day for the same ticket and mode**: must create `-2`, not overwrite. → Task 5 scenario check.

---

### Task 1: Plugin skeleton and registration

**Files:**
- Create: `plugins/code-sense-gym/.claude-plugin/plugin.json`
- Modify: `.claude-plugin/marketplace.json` (append entry)
- Modify: `README.md` and `README.zh-CN.md` (add a row next to `system-design-coach` in the "Learning and writing" / 学习与写作 table)

- [ ] **Step 1:** Create `plugin.json` with name, version `0.1.0`, description `"Weekly no-AI practice: redo finished tickets or merged fixes blind, then compare against the real diff and track weak spots."`, author, license MIT (same shape as `plugins/system-design-coach/.claude-plugin/plugin.json`).
- [ ] **Step 2:** Append the marketplace entry with the same description, `"category": "learning"`, keywords `["practice", "code-reading", "debugging", "learning", "tickets"]`.
- [ ] **Step 3:** Add the root README rows.
  - `README.md`: `| \`code-sense-gym\` | learning | Weekly no-AI drill on finished tickets or merged fixes: blind root-cause / code-reading, then compare with the real diff and log weak spots. | Optional: \`ai-engineering-workspace\` |`
  - `README.zh-CN.md`: `| \`code-sense-gym\` | learning | 每周一次无 AI 练习：盲做已完成的 ticket 或已合并的修复（查根因 / 读源码），再对照真实 diff 复盘、记录弱项。 | 可选：\`ai-engineering-workspace\` |`
- [ ] **Step 4:** Run `claude plugin validate .` — Expected: passes (it may warn that the plugin has no skills yet; no errors).
- [ ] **Step 5:** Commit `code-sense-gym: scaffold plugin and register in marketplace`.

### Task 2: Fix-commit lookup script (TDD against a git fixture)

**Files:**
- Create: `plugins/code-sense-gym/scripts/find-fix-commits.sh`
- Create: `tests/code-sense-gym/fixture/build.sh`
- Create: `tests/code-sense-gym/run-tests.sh`

**Interfaces:**
- Produces: `find-fix-commits.sh <repo-dir> <TICKET-ID>`
  - stdout: one line per matching commit, **oldest first**, tab-separated: `<sha>\t<kind>\t<date>\t<base>` where `kind` is `merge` or `commit`, `date` is `%cs`, `base` is the first parent.
  - exit `0` = found ≥1; `3` = none found; `2` = usage error / not a git repo / no default branch.
  - Overall baseline for the repo = `base` of the first line. Answer = per line: `git diff <base> <sha>` for `merge`, `git show <sha>` for `commit`, in order.
- Produces: `build.sh <dest-dir>` creates `<dest-dir>/workspace` and `<dest-dir>/repos/{api,web}`, refuses if `<dest-dir>` exists.

- [ ] **Step 1: Write the fixture builder.** Invented content only. Repo states (use `git -c user.name=t -c user.email=t@t`, fixed `GIT_COMMITTER_DATE`/`GIT_AUTHOR_DATE` per commit so dates are deterministic):
  - `repos/api` (default branch `main`, add a bare clone as `origin` and set `origin/HEAD`):
    - c1 initial; branch `DEMO-1-pagination` with commit "fix(DEMO-1): x"; merged into main with `--no-ff -m "Merge branch 'DEMO-1-pagination'"` (date 2026-10-01).
    - commit on main "fix(DEMO-12): unrelated" (must not match DEMO-1).
    - branch `DEMO-3-wip` with commit "fix(DEMO-3): wip", **not merged**.
  - `repos/web` (default branch `master`, **no remote**):
    - "fix(DEMO-1): first attempt" (2026-10-02), unrelated "chore: bump deps" (2026-10-03), "fix(DEMO-1): correct first attempt" (2026-10-04), touching the same file.
  - `workspace/`: `ecosystem.md` listing `api` → `../repos/api` and `web` → `../repos/web`; `conventions.md` without a "Ticket folders" entry; ticket folders filled in Task 5.
- [ ] **Step 2: Write `run-tests.sh <work-dir>`** — builds the fixture into `<work-dir>/fx` (fresh), runs the script, asserts, prints `PASS n/n` and exits non-zero on any failure. Assertions:
  - `api DEMO-1` → exit 0, exactly 1 line, kind `merge`, `base` = the merge's first parent (`git rev-parse <sha>^1`).
  - `api DEMO-1` output contains no DEMO-12 commit (prefix case).
  - `api DEMO-3` → exit 3 (unmerged branch excluded).
  - `web DEMO-1` → exit 0, exactly 2 lines, both kind `commit`, oldest first (dates 2026-10-02 then 2026-10-04); `base` of line 1 = parent of the first-attempt commit.
  - `web DEMO-404` → exit 3.
  - `<work-dir>/not-a-repo DEMO-1` → exit 2.
- [ ] **Step 3:** Run `tests/code-sense-gym/run-tests.sh "$TMPDIR/csg"` — Expected: FAIL (script missing).
- [ ] **Step 4: Implement the script.** Default branch: `git symbolic-ref --short refs/remotes/origin/HEAD` (strip `origin/`), else the first of `main`, `master` that exists, else exit 2. Match: `git log "$default" --first-parent --reverse -E --grep="(^|[^A-Za-z0-9])${ID}([^0-9]|$)" --format='%H %P %cs'`; `kind` = `merge` when there are ≥2 parents. `set -euo pipefail`; quote everything; no network commands.
- [ ] **Step 5:** Run the tests — Expected: `PASS 6/6`.
- [ ] **Step 6:** Run `python3 vetting/audit_skill.py plugins/code-sense-gym` — Expected: exit 0 (or HIGH findings only, each read and judged).
- [ ] **Step 7:** Commit `code-sense-gym: add fix-commit lookup script and fixture tests`.

### Task 3: SKILL.md — the rules

**Files:**
- Create: `plugins/code-sense-gym/skills/code-sense-gym/SKILL.md`

Use superpowers:writing-skills for structure and the description field. Frontmatter description (trigger): *"Use for the weekly no-AI coding practice: redoing a finished ticket or merged fix blind, then reviewing against the real diff — triggers like 练习, 无 AI 练习, code sense, 重做 ticket, practice drill, /code-sense-gym:start, /code-sense-gym:review."*

Sections, each carrying the spec's rules (copy values verbatim from the spec, do not paraphrase them away):
- [ ] **Step 1: Sources.** Workspace = directory with `ecosystem.md`. Ticket folder resolution: `conventions.md` "Ticket folders" entry if present → `tickets/<ID>/` → root folders whose name equals `<ID>` or starts with `<ID>` followed by a non-alphanumeric character (so `DEMO-1_x` matches, `DEMO-12_x` does not); several matches → ask. Standalone mode: user names a repo; candidates from default-branch first-parent fix commits; problem = commit title rewritten as a symptom, self-checked for leaks, skip if impossible.
- [ ] **Step 2: Completion and spoiler rules.** Completion signals in priority order (implementation `Status: complete` → `completion.md` exists → timeline Event). The read whitelist for `start` (Global Constraints). The Event hard rule. Completion date: last relevant timeline Date, else fix commit date.
- [ ] **Step 3: Selection.** Priorities: closed ≥ 3 weeks; mainly done by AI (skip if no signal); mode not yet practised on that ticket (from `practice/log.md`); matches logged weak spots. Explicit ID/mode overrides.
- [ ] **Step 4: Modes table** exactly as the spec's table, plus: default A (analysis only); B (hands-on fix) only for small bugs, same worktree; 隐性决策题 and 审 diff unavailable without a found diff; 隐性决策题 is the only mode that reads the diff in `start`, outputs questions only, self-checks for leaks.
- [ ] **Step 5: Fix lookup.** Call `${CLAUDE_PLUGIN_ROOT}/scripts/find-fix-commits.sh <repo> <ID>` for each locally cloned repo in `ecosystem.md`; interpret its output per Task 2's interface; one-line summary to the user (repos, count, merges), no messages; worktree per hit repo from the baseline into a temp dir outside the repo (`git worktree add --detach <dir> <base>`); not-cloned repos noted as out of scope; none found → bug problem becomes 「找出修复在哪、解释为什么这样修」, marked 「答案未经 diff 核实」.
- [ ] **Step 6: Records.** Practice file path and collision rule; `Status:` lifecycle; practice file template (H1, Status, 题面, 模式说明, 时间提示 40 分钟, 修复前代码位置, 我的作答, 卡点, then review-only sections 对比, 差距, 弱项标签); `practice/log.md` table columns `日期 | ticket | 模式 | 用时 | 弱项标签` plus a weak-spot count section; the fixed tag set; leak boundary (two hard rules + git-worktree warning in standalone mode; no sync-dir detection).
- [ ] **Step 7:** Run `claude plugin validate .` and the audit — Expected: both clean.
- [ ] **Step 8:** Commit `code-sense-gym: add skill rules`.

### Task 4: Commands `start` and `review`

**Files:**
- Create: `plugins/code-sense-gym/commands/start.md`
- Create: `plugins/code-sense-gym/commands/review.md`

Same frontmatter shape as `plugins/ai-engineering-workspace/commands/ticket-finish.md` (`description`, `argument-hint`, `disable-model-invocation: true`). Each command loads the `code-sense-gym` skill by name and lists its steps; rules are not repeated in the commands.

- [ ] **Step 1: `start.md`** — steps: detect workspace or standalone → pick ticket/mode (or use args) → fix lookup + summary line → create worktree(s) → write the practice file (`pending-review`) → print path, worktree path(s), 40-minute reminder, "turn off AI assistance now", and end. Explicit stop rule: after printing, do nothing further and answer no questions about the problem until `review`.
- [ ] **Step 2: `review.md`** — steps: select the practice file (arg → single pending → list and ask) → read the user's answer first → then the answer material (diffs in order, final state wins; `investigation.md`/`implementation.md` as reference) → ask the user to state their conclusion in one line before showing the comparison if the file's answer is empty → compare (right / missed / detours; detours in the commit sequence; errors in the answer notes) → if the diff contradicts the ticket context, mark 「答案未核实」 → agree weak-spot tags with the user → append to `log.md` → set `Status: reviewed` → list worktrees to delete.
- [ ] **Step 3:** `claude plugin validate .` — Expected: passes, both commands listed.
- [ ] **Step 4:** Commit `code-sense-gym: add start and review commands`.

### Task 5: Scenario run on the fixture

**Files:**
- Modify: `tests/code-sense-gym/fixture/build.sh` (ticket folders)
- Create: `tests/code-sense-gym/README.md`

- [ ] **Step 1: Add ticket folders to the fixture workspace:**
  - `tickets/DEMO-1/`: bug; `context.md` (symptom only); `implementation.md` with `Status: complete`; `timeline.md` with an Event `Deployed — root cause was off-by-one in paginate()` dated 2026-10-05; `investigation.md` naming the root cause.
  - Root-level `DEMO-12_other/` and `DEMO-2_export-csv/` (feature; `completion.md` present, `implementation.md` `Status: draft`).
- [ ] **Step 2: Run the scenario** — in a fresh session with the plugin loaded from this branch (`claude --plugin-dir plugins/code-sense-gym`), cwd = fixture workspace:
  1. `/code-sense-gym:start DEMO-1` → check: practice file created with `Status: pending-review`; problem does **not** contain "off-by-one" or "paginate"; summary line says 2 repos, 3 commits, 1 merge; two worktrees at the baselines; session ends with the reminder.
  2. `/code-sense-gym:start DEMO-1` again (same mode) → check: file `…-2.md` created, first file untouched.
  3. Write a partly-right answer into the first file, then `/code-sense-gym:review DEMO-1` → check: it asks which file (two pending), compares against both repos' diffs in order, mentions the first-attempt-then-correction detour in `web`, appends one row to `practice/log.md`, sets `Status: reviewed`, lists worktrees.
  4. `/code-sense-gym:start DEMO-2` → check: feature mode (读源码) chosen; folder resolved via root-level prefix without touching `DEMO-12_other/`; no fix found → 隐性决策题/审 diff not offered.
- [ ] **Step 3: Record** the run in `tests/code-sense-gym/README.md` (how to run `run-tests.sh`, how to rebuild the fixture, the scenario checklist above with this run's results). Fix and re-run anything that failed.
- [ ] **Step 4:** Commit `code-sense-gym: add fixture scenario and test notes`.

### Task 6: Plugin README (English + 中文)

**Files:**
- Create: `plugins/code-sense-gym/README.md`
- Create: `plugins/code-sense-gym/README.zh-CN.md`
- Modify: `README.md`, `README.zh-CN.md` (only if Task 5 changed what the catalog row should say)

Written after Task 5 so it describes verified behaviour. Follow `plugins/ai-engineering-workspace/README.md`'s shape, shorter. The two files carry the same content; each links to the other at the top.

- [ ] **Step 1:** Write `README.md` with sections: **Why** (supervising AI needs the skills that atrophy fastest under AI reliance; one paragraph), **How a session runs** (the 5 / 40 / 15 minute flow as a text diagram), **Modes** (the spec's table), **Where the problems come from** (workspace mode with both ticket-folder layouts; standalone mode), **What it will not do** (no help during the 40 minutes, no scores, no commits in implementation repos, no network calls), **Records and privacy** (practice file path, log, the two leak rules), **Quick start** (`/code-sense-gym:start`, then `/code-sense-gym:review`), **Tests** (pointer to `tests/code-sense-gym/README.md`).
- [ ] **Step 2:** Write `README.zh-CN.md` as the Chinese version of the same sections.
- [ ] **Step 3:** Check every command name, path and mode name in both READMEs against `SKILL.md` and the commands — Expected: no mismatch.
- [ ] **Step 4:** Commit `code-sense-gym: add plugin README (en + zh-CN)`.

### After merge (user, on the company computer)

Run one real start → review on an old ticket, as the spec asks. Not part of this branch.
