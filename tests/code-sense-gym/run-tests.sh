#!/usr/bin/env bash
# Tests for plugins/code-sense-gym/skills/code-sense-gym/scripts/find-fix-commits.sh against a fresh fixture.
# usage: run-tests.sh <work-dir>      (<work-dir>/fx is rebuilt on every run)
set -uo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../.." && pwd)
SCRIPT="$ROOT/plugins/code-sense-gym/skills/code-sense-gym/scripts/find-fix-commits.sh"
WORK=${1:?usage: run-tests.sh <work-dir>}
mkdir -p "$WORK"; WORK=$(cd "$WORK" && pwd)
rm -rf "$WORK/fx"
bash "$HERE/fixture/build.sh" "$WORK/fx" >/dev/null || { echo "fixture build failed"; exit 1; }
API="$WORK/fx/repos/api"; WEB="$WORK/fx/repos/web"

pass=0; fail=0
check() { # check <name> <condition-result 0/1> [detail]
  if [ "$2" = 0 ]; then pass=$((pass+1)); echo "ok   $1"; else fail=$((fail+1)); echo "FAIL $1 ${3:-}"; fi
}
run() { OUT=$(bash "$SCRIPT" "$@" 2>/dev/null); CODE=$?; }

# 1. merge commit on main
run "$API" DEMO-1
sha=$(printf '%s\n' "$OUT" | cut -f1); kind=$(printf '%s\n' "$OUT" | cut -f2); base=$(printf '%s\n' "$OUT" | cut -f4)
lines=$(printf '%s' "$OUT" | grep -c . || true)
exp_base=$(git -C "$API" rev-parse "$sha^1" 2>/dev/null)
[ "$CODE" = 0 ] && [ "$lines" = 1 ] && [ "$kind" = merge ] && [ "$base" = "$exp_base" ]
check "api DEMO-1: one merge commit, base = first parent" $? "(code=$CODE lines=$lines kind=$kind)"

# 2. prefix case: DEMO-12 must not appear
d12=$(git -C "$API" log main --format=%H --grep='DEMO-12')
printf '%s\n' "$OUT" | grep -q "$d12"; [ $? != 0 ] && [ "$CODE" = 0 ]
check "api DEMO-1: DEMO-12 commit not included" $?

# 3. unmerged branch excluded
run "$API" DEMO-3
[ "$CODE" = 3 ]; check "api DEMO-3: unmerged branch -> exit 3" $? "(code=$CODE)"

# 4. non-adjacent commits, oldest first, default branch master with no remote
run "$WEB" DEMO-1
lines=$(printf '%s' "$OUT" | grep -c . || true)
kinds=$(printf '%s\n' "$OUT" | cut -f2 | tr '\n' ' ')
dates=$(printf '%s\n' "$OUT" | cut -f3 | tr '\n' ' ')
first=$(printf '%s\n' "$OUT" | head -1 | cut -f1); base1=$(printf '%s\n' "$OUT" | head -1 | cut -f4)
exp_base1=$(git -C "$WEB" rev-parse "$first^" 2>/dev/null)
[ "$CODE" = 0 ] && [ "$lines" = 2 ] && [ "$kinds" = "commit commit " ] && [ "$dates" = "2026-10-02 2026-10-04 " ] && [ "$base1" = "$exp_base1" ]
check "web DEMO-1: two commits oldest first, base = parent of first" $? "(code=$CODE lines=$lines kinds=$kinds dates=$dates)"

# 5. nothing found
run "$WEB" DEMO-404
[ "$CODE" = 3 ]; check "web DEMO-404: exit 3" $? "(code=$CODE)"

# 6. not a repo
mkdir -p "$WORK/not-a-repo"
run "$WORK/not-a-repo" DEMO-1
[ "$CODE" = 2 ]; check "not a repo: exit 2" $? "(code=$CODE)"

# 7. fix merged on origin/main while local main is behind
run "$API" DEMO-5
[ "$CODE" = 0 ] && [ "$(printf '%s' "$OUT" | grep -c .)" = 1 ]
check "api DEMO-5: found on origin/main though local main is behind" $? "(code=$CODE)"

# 8. case-insensitive ID (lowercase branch name in a merge title)
run "$WEB" DEMO-7
[ "$CODE" = 0 ] && [ "$(printf '%s' "$OUT" | grep -c .)" = 1 ]
check "web DEMO-7: lowercase demo-7 matched" $? "(code=$CODE)"

# 9. no origin/HEAD: remote origin/master wins over a leftover local main
run "$WORK/fx/repos/legacy" DEMO-8
[ "$CODE" = 0 ] && [ "$(printf '%s' "$OUT" | grep -c .)" = 1 ]
check "legacy DEMO-8: origin/master preferred over local main" $? "(code=$CODE)"

# 10. shallow clone: the fix's parent is not available -> unusable, not "found"
git clone -q --depth 1 "file://$WORK/fx/repos/legacy-origin.git" "$WORK/fx/repos/shallow" 2>/dev/null
run "$WORK/fx/repos/shallow" DEMO-8
[ "$CODE" = 2 ] && [ -z "$OUT" ]
check "shallow DEMO-8: missing pre-fix parent -> exit 2" $? "(code=$CODE out=$OUT)"

# 11. Codex install links only the skill directory: the script must be reachable from it,
#     and SKILL.md must not depend on CLAUDE_PLUGIN_ROOT.
SKILL_DIR="$ROOT/plugins/code-sense-gym/skills/code-sense-gym"
rm -rf "$WORK/codex-skills"; mkdir -p "$WORK/codex-skills"
ln -s "$SKILL_DIR" "$WORK/codex-skills/code-sense-gym"
[ -f "$WORK/codex-skills/code-sense-gym/scripts/find-fix-commits.sh" ] && ! grep -q 'CLAUDE_PLUGIN_ROOT' "$SKILL_DIR/SKILL.md"
check "skill dir alone (Codex install) contains the script; SKILL.md has no CLAUDE_PLUGIN_ROOT" $?

# 12. origin/HEAD points at a ref that no longer exists -> fall back, not crash
git clone -q "file://$WORK/fx/repos/api-origin.git" "$WORK/fx/repos/renamed" 2>/dev/null
git -C "$WORK/fx/repos/renamed" symbolic-ref refs/remotes/origin/HEAD refs/remotes/origin/gone
run "$WORK/fx/repos/renamed" DEMO-1
[ "$CODE" = 0 ] && [ "$(printf '%s' "$OUT" | grep -c .)" = 1 ]
check "renamed: dangling origin/HEAD falls back to origin/main" $? "(code=$CODE)"

# 13. a plain subdirectory inside a repo is not that repo
mkdir -p "$API/sub"
run "$API/sub" DEMO-1
[ "$CODE" = 2 ]; check "subdirectory of a repo -> exit 2" $? "(code=$CODE)"

# 14. no default branch at all
run "$WORK/fx/repos/nodefault" DEMO-1
[ "$CODE" = 2 ]; check "nodefault (only develop): exit 2" $? "(code=$CODE)"

# 15. regex metacharacters in the ID are literal
run "$WEB" REL.2
n=$(printf '%s' "$OUT" | grep -c .)
relx=$(git -C "$WEB" log master --format=%H --grep='RELX2' -F)
printf '%s\n' "$OUT" | cut -f1 | grep -q "$relx"; nomatch=$?
[ "$CODE" = 0 ] && [ "$n" = 1 ] && [ "$nomatch" != 0 ]
check "web REL.2: dot is literal (RELX2 not matched)" $? "(code=$CODE lines=$n)"

total=$((pass+fail))
if [ "$fail" = 0 ]; then echo "PASS $pass/$total"; else echo "FAIL $fail/$total"; exit 1; fi
