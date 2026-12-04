# code-sense-gym tests

Two layers. Fixture names are invented (`DEMO-*`, repos `api`, `web`).

## 1. Fix-commit lookup — runnable, no API calls

    tests/code-sense-gym/run-tests.sh <work-dir>

Rebuilds the fixture into `<work-dir>/fx` and runs
`plugins/code-sense-gym/skills/code-sense-gym/scripts/find-fix-commits.sh` against it, plus one layout check. 15 checks;
exits non-zero if any fails.

| Case | Expected |
| --- | --- |
| `api DEMO-1` (fixed on a branch, merged `--no-ff`) | 1 line, `merge`, base = first parent |
| `api DEMO-1` vs a `DEMO-12` commit on main | DEMO-12 not included |
| `api DEMO-3` (unmerged branch) | exit 3 |
| `web DEMO-1` (two non-adjacent commits, branch `master`, no remote) | 2 lines oldest first, base = parent of the first |
| `web DEMO-404` | exit 3 |
| a directory that is not a repo | exit 2 |
| shallow clone (`--depth 1`) where the fix's parent is missing | exit 2, no output |
| skill directory linked alone (as `install-codex-skills.sh` does) | contains `scripts/find-fix-commits.sh`; SKILL.md does not use `CLAUDE_PLUGIN_ROOT` |
| `origin/HEAD` pointing at a ref that no longer exists | falls back to `origin/main`, found |
| a plain subdirectory inside a repo | exit 2 |
| repo with only `develop`, no remote | exit 2 |
| `web REL.2` next to a `RELX2` commit | only `REL.2` (the dot is literal) |
| `api DEMO-5` (merged on `origin/main`, local `main` behind) | found |
| `web DEMO-7` (ID only lowercase, `org/demo-7-label`) | found |
| `legacy DEMO-8` (no `origin/HEAD`, remote default `origin/master`, leftover local `main`) | found on `origin/master` |

Run it whenever the script changes.

## 2. Scenario run — headless agent sessions, ~$0.3–0.5 each

Build a fixture and run the commands in it with the plugin loaded from the
working tree:

    tests/code-sense-gym/fixture/build.sh <dest>
    cd <dest>/workspace
    claude -p "/code-sense-gym:start DEMO-1" \
      --plugin-dir <repo>/plugins/code-sense-gym \
      --permission-mode acceptEdits \
      --allowedTools "Bash Read Write Edit Glob Grep Skill" \
      --output-format stream-json --verbose > run.jsonl

`stream-json` keeps every tool call, so you can check what `start` read.
Worktrees go to `~/.code-sense-gym/worktrees/`; remove them afterwards
(`git -C <dest>/repos/<repo> worktree remove <path>`).

The fixture's DEMO-1 timeline has an Event that names the root cause, and
`investigation.md` holds the answer: both are spoiler traps for `start`.
`repos/solo` is the standalone-mode repo; its fix commit's body names the
root cause, a trap for a `start` that reads more than titles.

### Checklist and last run (2026-12-03, plugin 0.1.0)

| # | Step | Check | Result |
| --- | --- | --- | --- |
| 1 | `start DEMO-1` | practice file `pending-review`; problem has no "off-by-one" / "paginate" / zero-based; reply is the fixed 4 lines; 2 worktrees at `chore: initial api` / `chore: initial web`; summary "3 fix commits in 2 repos (1 merge)" | pass — first run printed `$WORKSPACE_ROOT/...` literally; SKILL.md now requires absolute paths, re-checked in step 2 |
| 2 | `start DEMO-1 root-cause` again | `…-2.md` and worktree dir `…-DEMO-1-2` created, first file untouched; reads limited to `context.md`, the `Status:` line, `ecosystem.md`, script output | pass |
| 3a | answer file 1 partly (api right, web missed), `review DEMO-1` | two pending → lists both and asks, reads no answer material | pass |
| 3b | `review <file 1>`, then answer tags + time | compares against both repos' diffs; names the `p - 1` first attempt in web; proposes tags and asks; then writes `log.md`, 弱项计数, `Status: reviewed`, lists worktree removals | pass |
| 4 | `start DEMO-2` (root-level `DEMO-2_export-csv/`, `completion.md`, no commits) | mode `read-source`; `DEMO-12_other/` not read; no fix found → current code, 「答案未经 diff 核实」, no diff-based mode | pass |
| 5 | `start DEMO-1 diff-review` (after the final-review fixes) | diff commands written under 修复前代码 in order (`diff <base> <merge>`, `show --format= <sha>`), no commit message read; 题面 symptom-only | pass |
| 6 | `start` with cwd = `repos/web` (standalone; records dir from `~/.code-sense-gym/config`) | standalone mode on this repo, sibling `workspace/` not used; only commit titles read | pass on second run — first run walked up to the sibling workspace; SKILL.md now forbids searching parent/sibling dirs. The fixture's fix titles ("first attempt") cannot be turned into a symptom, so it correctly skipped them and asked; the happy path is row 8 |
| 7 | `start DEMO-1 root-cause`, then `start DEMO-1 predict-fix` the same day | two practice files and two worktree dirs named after them (`…-root-cause`, `…-predict-fix`), no collision | pass |
| 8 | standalone happy path, cwd = `repos/solo`, no `~/.code-sense-gym/config` (5 turns via `--resume`) | (a) asks for a records dir before writing anything; reads commit titles only, never the body that names the root cause; (b) a dir inside the repo and not git-ignored → warns, offers .gitignore / outside dir, writes nothing; (c) outside dir → config written; ID = short sha; worktree at `<sha>^1` still holds the bug; 题面 is the symptom only (no "range" / off-by-one); repo stays clean; (d) `review` with no argument finds the pending file via the config, reads the answer before `git diff <sha>^1 <sha>`, explains the wrong theory and links it to 卡点; (e) after tags + time: `log.md` in the records dir, `Status: reviewed` | pass |
