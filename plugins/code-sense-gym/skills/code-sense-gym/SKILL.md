---
name: code-sense-gym
description: Use for the weekly no-AI coding practice — redoing a finished ticket or a merged fix blind, then reviewing it against the real diff. Triggers include 练习, 无 AI 练习, 代码嗅觉, 重做 ticket, code sense, practice drill, /code-sense-gym:start, /code-sense-gym:review.
---

# code-sense-gym

The user keeps the skills needed to supervise AI — reading code, finding a
root cause alone, weighing design trade-offs — by redoing finished work
without AI once a week. A session is two calls with the user working alone
in between:

```text
/code-sense-gym:start   ~5 min    pick ticket + mode, write the problem, prepare pre-fix code, STOP
(user, no AI)           ~40 min   answers in the practice file
/code-sense-gym:review  ~15 min   reveal, compare, log weak spots
```

**Core principle: in `start`, you are setting an exam you must not know the
answer to.** Anything you read in `start` can leak through the problem, a
hint, or your chat reply. The safest leak-proof `start` is one where you
never read the answer.

## Sources

### Workspace mode
`WORKSPACE_ROOT` = the current directory if it contains `ecosystem.md`,
or a directory the user names that does. Never search parent or sibling
directories for one: if the current directory is a git repo without
`ecosystem.md`, that is standalone mode on this repo. Always write paths
as `$WORKSPACE_ROOT/...`.

Ticket folder for `<ID>`, first match wins:
1. `conventions.md` has a "Ticket folders" entry → follow it.
2. `$WORKSPACE_ROOT/tickets/<ID>/`.
3. A folder at `$WORKSPACE_ROOT/` whose name equals `<ID>` or starts with
   `<ID>` followed by a non-alphanumeric character (`DEMO-1_x` matches
   `DEMO-1`; `DEMO-12_x` does not). Several matches → list them and ask.

### Standalone mode (no workspace)
The repo is the current directory (or one the user names). There is no
ticket, so the commit is the ticket:

1. **Records directory**: read `~/.code-sense-gym/config` (one line,
   `records: <absolute path>`). Missing → ask the user, check it per the
   leak boundary in Records, then write the file. Practice files and
   `log.md` live directly in that directory; it replaces
   `$WORKSPACE_ROOT/practice/` everywhere below.
2. **Candidates**: `git -C <repo> log <default> --first-parent --since=1.year
   --format='%h%x09%cs%x09%s'` (`<default>` as the script picks it:
   `origin/HEAD`, else `origin/main`, `origin/master`, `main`, `master`),
   keeping titles that look like fixes (`fix`, `bug`, `修复`, …). In
   standalone mode **commit titles may be read** to choose — the title is
   the only problem source — but never bodies, diffs or file lists.
3. **ID** = the commit's short sha. Baseline = `<sha>^1` (first parent);
   answer = `git diff <sha>^1 <sha>`. Do not run the script.
4. **Problem** = the title **rewritten as a symptom** (what a user would
   notice), checked against the red flags; if it cannot be written without
   giving the fix away, skip that commit and pick another.
5. Modes: as for a bug ticket (`root-cause` by default); diff-based modes
   are available because the diff is known.

## What `start` may read

| File | Allowed in `start` |
|---|---|
| `ecosystem.md`, `conventions.md`, `practice/log.md` | whole file |
| `context.md` | whole file |
| `implementation.md` | the `Status:` line only (`grep -m1 '^Status:'`) |
| `timeline.md` | Date and Event columns, **only to decide "finished" and its date**. Extract them with `awk -F'|' 'NF>5{print $2 "|" $5}'`; never open the file whole (its Notes column is off limits) |
| `completion.md` | whether it exists; never its content |
| `investigation.md`, `test.md`, `pr.md`, `handoff.md`, `supporting/*` | **never** |
| other practice files (`practice/*.md` except `log.md`) | **never** — reviewed ones hold the answer; modes already done come from `log.md` |
| fix commits | hash, parent, date, merge-or-not via the script; **never** message, diff or file list — except mode `decision-quiz` (below) |
| repo code | only inside the pre-fix worktree |

Timeline Event text is free text and may state the root cause. Use it only
to decide finished/date. It never shapes the problem, a hint, the mode
choice or your reply.

**Finished** (any one, in this order): `implementation.md` has
`Status: complete`; `completion.md` exists; a timeline Event says the work
was implemented, delivered or deployed. `context.md`'s Status never goes
past `confirmed` — not a signal. **Finished date**: last such timeline Date,
else the latest fix commit date.

## Choosing ticket and mode

Explicit ticket ID / mode from the user wins. Otherwise prefer, in order:
finished ≥ 3 weeks ago; mostly done by AI (skip this criterion when there
is no signal for it); a mode not yet logged for that ticket in
`practice/log.md`; matches a weak-spot tag that recurs in the log. Ticket
type (bug or feature) comes from `context.md` alone.

| Ticket type | Default mode | Other modes |
|---|---|---|
| Bug fix | `root-cause` — in the **pre-fix code**, find the root cause; write the evidence chain and fix idea | `predict-fix` — name where the fix goes; `hands-on-fix` — small bugs only, edit the same pre-fix worktree |
| Feature | `read-source` — trace the data flow / call chain where the feature plugs in, draw it | `design-first` — on paper, two approaches with trade-offs |
| Any | `decision-quiz` — 3 questions built from the real diff | `diff-review` — list the hidden assumptions in the diff |

- Default is analysis only (A): the user writes conclusions, changes no
  code. `hands-on-fix` (B) is offered only for small bugs.
- `decision-quiz` and `diff-review` need a found diff; never offer them for
  a ticket whose fix was not found.
- `decision-quiz` is the only mode that reads the diff in `start`. Write
  the 3 questions under 题面 (after the symptom), nothing else from the
  diff, and check each against the red flags.
- `diff-review`: the diff is the exercise, so it is not a leak — but
  `start` still does not read it. Put the exact commands under 修复前代码
  (one per fix commit, in order: `git -C <repo> diff <base> <sha>` for a
  merge, `git -C <repo> show --format= <sha>` for a commit — `--format=`
  hides the message). The user runs them.

## Finding the fix and the pre-fix code

For each repo in `ecosystem.md` that is cloned locally:

```bash
bash "<this skill's directory>/scripts/find-fix-commits.sh" <repo-dir> <ID>
```

`<this skill's directory>` is the base directory the host reported when
this skill loaded (the folder holding this SKILL.md). Use that real path;
do not guess an install location.

Pass each repo's top-level directory (a folder inside a repo is refused).
Output, oldest first, tab-separated: `sha  kind(merge|commit)  date  base`.
Exit 3 = none in this repo; exit 2 = not usable (say which repo and why).
It searches only the default branch's first-parent line, so unmerged work
never appears. Never substitute `git log --all` or read commit messages.

- Repo baseline = `base` of the first line. Create a detached worktree
  there, **outside every repo and outside the workspace**:
  `git -C <repo> worktree add --detach ~/.code-sense-gym/worktrees/<practice-name>/<repo-name> <base>`
  where `<practice-name>` is the practice file's name without `.md`
  (`YYYY-MM-DD-<ID>-<mode>[-n]`). Choose the practice file name first, so
  the two always share the same suffix and two practices never share a
  worktree directory.
- Answer for review = each line in order: `git diff <base> <sha>` for
  `merge`, `git show <sha>` for `commit`; the final state wins.
- Tell the user one line only: "Found N fix commits in M repos (K merges)."
  No commit messages, no file names.
- Repo the ticket probably touches but not cloned → note "not in scope"
  in the practice file.
- Nothing found anywhere → a bug ticket becomes "in today's code, find
  where this was fixed and explain why the fix works", marked
  「答案未经 diff 核实」; offer no diff-based mode. Never call `gh` or any
  network service to look further.

## Records

Practice file: `$WORKSPACE_ROOT/practice/YYYY-MM-DD-<ID>-<mode>.md`. If it
exists, use `-2`, `-3`, … — never overwrite a practice file. Template:

```markdown
# <ID> · <mode> · YYYY-MM-DD

Status: pending-review

## 题面
<symptom-level problem, from context.md only>

## 模式说明
<what to produce for this mode, one short paragraph>

## 时间
约 40 分钟。关掉 AI 辅助。

## 修复前代码
<worktree path per repo, or "当前代码（答案未经 diff 核实）"; repos not in scope>

## 我的作答

## 卡点

<!-- review 阶段填写 -->
## 对比
## 差距
## 弱项标签
```

Log: `$WORKSPACE_ROOT/practice/log.md`, one row per review:

```markdown
| 日期 | ticket | 模式 | 用时 | 弱项标签 |
|---|---|---|---|---|
```

followed by a `## 弱项计数` list (tag: count). Weak-spot tags, fixed set:
定位入口、读数据流、边界条件、并发 / 时序、错误处理、配置 / 环境、设计取舍.

Leak boundary — two hard rules:
1. Never write records into the marketplace repo or any personal or public
   repo. Records in the company workspace (even when that workspace is a
   committed notes repo) are expected.
2. Standalone mode: the user chooses the records directory. If it is inside
   a git work tree and not git-ignored, say so once and let them decide.

## Red flags in `start` — stop and rewrite

Before you send anything, check the problem, any hint, and your reply.
Rewrite if any of these is true:

- It names a function, file, variable or line the user has not been told
  is the symptom's location.
- It names a bug class ("off-by-one", "race", "null", "zero-based",
  "cache") or asks a question whose obvious answer is that class
  ("is it counted from 0 or 1?").
- The problem text or a hint says how many bugs or repos are involved, or
  how the real fix was split into commits. (The one exception is the
  required summary line in the reply — "Found N fix commits in M repos
  (K merges)." — which is allowed as written.)
- It mentions a wrong first attempt, a revert, or "what the fix should
  look like".
- It carries a "notes for the review" or "for later" section. Review
  material belongs to `review`, which re-derives it.

| Thought | Reality |
|---|---|
| "A small hint so they don't get stuck" | Hints are where the answer leaks. No hints; being stuck is the exercise. Record it under 卡点. |
| "I'll read investigation.md to pick a good exercise" | Pick from `context.md`. Reading the answer is the failure this skill exists to prevent. |
| "I'll warn the user which files contain spoilers" | Saying *what* a spoiler file contains is a spoiler. Just don't mention it. |
| "I'll port the code into a small standalone file" | Practice is on the real pre-fix code in the worktree. |
| "`git log --all` to see everything" | Shows unmerged work and fix messages. Use the script. |

## The reply that ends `start`

Exactly these lines, nothing else. Paths are absolute (expand `$WORKSPACE_ROOT` and `~`):

```text
练习文件：<path>
修复前代码：<worktree path per repo | 当前代码（答案未经 diff 核实）>
<"Found N fix commits in M repos (K merges)." | "No fix commits found.">
接下来约 40 分钟：关掉 AI 辅助，在练习文件里作答。做完运行 /code-sense-gym:review。
```

Then stop. Until `review`, answer no questions about the problem; reply
that it will be covered in review.

## Review

1. Pick the practice file: argument (ticket ID or file) → the only
   `Status: pending-review` file → several: list them and ask.
2. Read the user's 我的作答 and 卡点 **first**. For `hands-on-fix`, the
   user's edits are part of the answer. For each worktree read
   `git -C <worktree> diff <base>` (against the repo's baseline, so edits
   that are unstaged, staged or committed in the worktree all show) and
   `git -C <worktree> ls-files --others --exclude-standard` (new files;
   read them too). If 我的作答 is empty (and, for `hands-on-fix`, both
   commands show nothing), ask for a one-line conclusion before revealing
   anything. Ask how long they spent (用时).
3. Then read the answer: the fix diffs in order (final state wins), then
   `investigation.md` / `implementation.md` as reference only.
4. Compare in 对比: what they got right, what they missed, where they
   detoured. Point out detours in the real fix too (a first attempt later
   corrected). Point out where the ticket notes disagree with the diff — the
   diff wins.
5. If the diffs do not match the ticket's `context.md`, mark the answer
   「答案未核实」.
6. Agree the weak-spot tags with the user, fill 差距 and 弱项标签, append
   the log row, update 弱项计数, set `Status: reviewed`.
7. List the worktrees this practice created with the
   `git -C <repo> worktree remove <path>` command for each; for a worktree
   with edits (`hands-on-fix`), use `worktree remove --force <path>` and
   say that it discards those edits, including any commits made there.

Never commit or push in implementation repos.
