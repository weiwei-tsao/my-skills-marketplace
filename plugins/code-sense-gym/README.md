# code-sense-gym

[中文](README.zh-CN.md)

A weekly one-hour practice without AI: redo a finished ticket (or a merged
fix) blind, then compare your answer with what was really shipped and keep
a log of your weak spots.

## Why

Supervising an AI coding agent needs you to read code, find a root cause
on your own, and judge design trade-offs. Those are the skills that fade
fastest when the agent does the work. Old tickets are ready-made exercises:
each has a symptom (`context.md`) and an answer of record (the real fix diff).

## How a session runs

```text
/code-sense-gym:start   ~5 min    pick a ticket + mode, write the problem,
                                  prepare the pre-fix code, then stop
(you, AI off)           ~40 min   answer in the practice file
/code-sense-gym:review  ~15 min   your answer first, then the real fix;
                                  compare, tag weak spots, log
```

`start` is built so that it never reads the answer: only `context.md`, the
`Status:` line of `implementation.md`, the dates and events in
`timeline.md`, and commit hashes. The one exception is `decision-quiz`,
which reads the real diff to write its three questions and writes only the
questions. Its reply is four fixed lines (practice
file, pre-fix code, number of fix commits found, reminder) with no hints.

## Modes

| Ticket type | Default mode | Other modes |
| --- | --- | --- |
| Bug fix | `root-cause`: find the root cause in the pre-fix code | `predict-fix`; `hands-on-fix` (small bugs only) |
| Feature | `read-source`: trace the data flow where the feature plugs in | `design-first`: two approaches with trade-offs |
| Any | `decision-quiz`: 3 questions built from the real diff | `diff-review`: list the diff's hidden assumptions |

The default is analysis only. `start` picks a mode from the ticket type,
the modes you have already done on it, and the weak spots in your log; you
can name one instead: `/code-sense-gym:start ABC-123 design-first`.

## Where the problems come from

- **Ticket workspace** (an [`ai-engineering-workspace`](../ai-engineering-workspace/)
  directory with `ecosystem.md`): ticket folders under `tickets/<ID>/` or
  at the root as `<ID>_slug/`. A ticket counts as finished when
  `implementation.md` says `Status: complete`, `completion.md` exists, or
  the timeline records delivery.
- **Any repo** (no workspace): fix commits on the default branch; the
  commit title is rewritten as a symptom.

The real fix is found with `git log <default branch> --first-parent
--grep=<ID>` in each locally cloned repo, so unmerged work is never used.
The pre-fix code is a detached worktree under
`~/.code-sense-gym/worktrees/<practice file name>/`.
If no fix commit is found, a bug becomes "find where this was fixed and
explain why", marked as not verified against a diff.

## What it will not do

- Help during the 40 minutes: no hints, no answers before `review`.
- Score or rank you: it records gaps and weak-spot tags only.
- Commit or push in your implementation repos.
- Call `gh` or any network service.

## Records and privacy

- `practice/YYYY-MM-DD-<ID>-<mode>.md` per session (`-2`, `-3`, … rather
  than overwrite), with `Status: pending-review` → `reviewed`.
- `practice/log.md`: date, ticket, mode, time, weak-spot tags, plus a
  count per tag. Tags: 定位入口, 读数据流, 边界条件, 并发 / 时序, 错误处理,
  配置 / 环境, 设计取舍.
- Records stay in your workspace. They are never written to this
  marketplace repo or any personal or public repo; in standalone mode you
  choose the folder and get a warning if it would be committed.

## Quick start

Install:

```text
/plugin marketplace add weiwei-tsao/my-skills-marketplace
/plugin install code-sense-gym@my-skills
```

Then:

```text
/code-sense-gym:start            # let it pick
/code-sense-gym:start ABC-123    # a specific ticket
... 40 minutes, AI off ...
/code-sense-gym:review           # or: /code-sense-gym:review ABC-123
```

Remove the worktrees afterwards with the `git worktree remove` lines that
`review` prints.

## Tests

See [`tests/code-sense-gym/README.md`](../../tests/code-sense-gym/README.md).
