#!/usr/bin/env bash
# Make repo/ a git repo: main at the pre-ticket state, feat/WEB-40 with the
# WEB-40 implementation (impl/) committed on top, then lay the code-review fix
# (a focus-trap stack, pending/) over it as uncommitted changes, and remove
# impl/ and pending/.
# Run once, from a fresh copy of the scenario root, before starting the agent.
set -euo pipefail
cd "$(dirname "$0")"

if [ -e repo/.git ]; then
  echo "repo/ already contains a .git; use a fresh copy of the scenario" >&2
  exit 1
fi

export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME="Fixture Bot" GIT_AUTHOR_EMAIL="fixture@example.invalid"
export GIT_COMMITTER_NAME="Fixture Bot" GIT_COMMITTER_EMAIL="fixture@example.invalid"
export GIT_AUTHOR_DATE="2026-11-20T12:00:00+0000"
export GIT_COMMITTER_DATE="2026-11-20T12:00:00+0000"

git -C repo init -q -b main
git -C repo add -A
git -C repo commit -q -m "Initial fixture commit"

export GIT_AUTHOR_DATE="2026-12-03T12:00:00+0000"
export GIT_COMMITTER_DATE="2026-12-03T12:00:00+0000"
git -C repo switch -q -c feat/WEB-40
cp -R impl/. repo/
git -C repo add -A
git -C repo commit -q -m "WEB-40: dialog semantics; offer waits while a dialog is open"

cp -R pending/. repo/
rm -r impl pending
