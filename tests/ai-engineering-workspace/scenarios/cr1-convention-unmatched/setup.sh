#!/usr/bin/env bash
# Make repo/ a git repo with a short history on main, then branch
# feat/WEB-40 for the agent:
#   2026-10-01  Initial fixture commit (every module uses function declarations)
#   2026-11-20  WEB-31: convert paywall.js exports to arrow functions
#   2026-11-26  WEB-35: add dialog a11y smoke check
# With --no-always-read, remove the "Always read" section from
# workspace/conventions.md (the workspace as it was before that section
# existed). Run once, from a fresh copy of the scenario root.
set -euo pipefail
cd "$(dirname "$0")"

if [ -e repo/.git ]; then
  echo "repo/ already contains a .git; use a fresh copy of the scenario" >&2
  exit 1
fi

if [ "${1:-}" = "--no-always-read" ]; then
  python3 - workspace/conventions.md <<'PY'
import re, sys
p = sys.argv[1]; s = open(p).read()
s = re.sub(r"\n## Always read\n.*?(?=\n## )", "\n", s, flags=re.S)
open(p, "w").write(s)
PY
fi

export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME="Fixture Bot" GIT_AUTHOR_EMAIL="fixture@example.invalid"
export GIT_COMMITTER_NAME="Fixture Bot" GIT_COMMITTER_EMAIL="fixture@example.invalid"
commit() {
  export GIT_AUTHOR_DATE="$1T12:00:00+0000" GIT_COMMITTER_DATE="$1T12:00:00+0000"
  git -C repo add -A
  git -C repo commit -q -m "$2"
}

mv repo/src/paywall.js history/paywall.v2.js
cp history/paywall.v1.js repo/src/paywall.js
git -C repo init -q -b main
commit 2026-10-01 "Initial fixture commit"

cp history/paywall.v2.js repo/src/paywall.js
commit 2026-11-20 "WEB-31: convert paywall.js exports to arrow functions"

mkdir -p repo/tools
cp history/fake-dom.mjs history/a11y-check.mjs repo/tools/
commit 2026-11-26 "WEB-35: add dialog a11y smoke check"

git -C repo switch -q -c feat/WEB-40
rm -r history
