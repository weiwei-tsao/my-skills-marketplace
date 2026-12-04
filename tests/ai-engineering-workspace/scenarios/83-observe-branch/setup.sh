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

cd repos/ledger-svc
git checkout -q -b feat/retry-tuning
cat > ledger/retry.py <<'PY'
from ledger.settings import load_settings

MAX_DELAY = 60


def should_retry(attempt):
    return attempt < load_settings()["retry_max"]


def base_delay(attempt):
    return min(2 ** attempt, MAX_DELAY)
PY
git add -A
git commit -q -m "Cap retry delay"

# Uncommitted work in progress: an edit inside load_settings, and a new function.
cat > ledger/settings.py <<'PY'
import os

DEFAULT_RETRY_MAX = 5


def load_settings():
    """Runtime settings, read from the environment."""
    return {
        "retry_max": int(os.environ.get("LEDGER_RETRY_MAX", 7)),
    }
PY
cat >> ledger/retry.py <<'PY'


def jitter_delay(attempt):
    return base_delay(attempt) * 0.9
PY
