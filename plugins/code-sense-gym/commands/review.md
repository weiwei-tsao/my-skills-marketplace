---
description: "Review a no-AI practice: read the user's answer first, then reveal the real fix, compare, and log weak spots."
argument-hint: "[TICKET-ID | practice file]"
disable-model-invocation: true
---

Load the `code-sense-gym` skill by name and follow its "Review" section.
Argument: $ARGUMENTS (optional ticket ID or practice file path).

Steps:

1. Select the practice file: the argument if given; else the only file
   with `Status: pending-review` under `practice/` (standalone mode: the
   records directory in `~/.code-sense-gym/config`); if several, list them
   (date, ticket, mode) and ask which.
2. Read the user's 我的作答 and 卡点 before any answer material — for
   `hands-on-fix`, also `git -C <worktree> diff <base>` and the untracked
   files from `git -C <worktree> ls-files --others --exclude-standard`. If there is no answer,
   ask for a one-line conclusion and wait. Ask how long they spent.
3. Re-run the skill's fix lookup for the ticket (standalone mode: the
   commit itself) and read the fix diffs in order (final state wins); then
   `investigation.md` / `implementation.md` as reference.
4. Fill 对比 and 差距; mark 「答案未核实」 if the diffs do not match
   `context.md`.
5. Agree the weak-spot tags with the user, then fill 弱项标签, append the
   row to `practice/log.md` (create it with the skill's header if
   missing), update 弱项计数, and set `Status: reviewed`.
6. List the worktrees for this practice with a
   `git -C <repo> worktree remove <path>` line each (`--force`, with a
   warning, for a worktree with `hands-on-fix` edits).
