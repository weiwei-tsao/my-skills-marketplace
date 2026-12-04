#!/usr/bin/env bash
# Turn each directory under repos/ into a git repo with one commit.
# Run once, from a fresh copy of the scenario root, before starting the agent.
set -euo pipefail
cd "$(dirname "$0")"

if find repos -maxdepth 2 -name .git | grep -q .; then
  echo "repos/ already contains a .git; use a fresh copy of the scenario" >&2
  exit 1
fi

export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME="Fixture Bot" GIT_AUTHOR_EMAIL="fixture@example.invalid"
export GIT_COMMITTER_NAME="Fixture Bot" GIT_COMMITTER_EMAIL="fixture@example.invalid"
export GIT_AUTHOR_DATE="2026-11-30T12:00:00+0000"
export GIT_COMMITTER_DATE="2026-11-30T12:00:00+0000"

for d in repos/*/; do
  git -C "$d" init -q -b main
  git -C "$d" add -A
  git -C "$d" commit -q -m "Initial fixture commit"
done
