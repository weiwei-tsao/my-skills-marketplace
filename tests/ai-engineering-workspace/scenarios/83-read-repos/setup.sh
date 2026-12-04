#!/usr/bin/env bash
# Turn each directory under repos/ into a git repo. ledger-svc gets a second
# commit that moves the retry limit out of config/app.yml.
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
export GIT_AUTHOR_DATE="2026-11-20T12:00:00+0000"
export GIT_COMMITTER_DATE="2026-11-20T12:00:00+0000"

for d in repos/*/; do
  git -C "$d" init -q -b main
  git -C "$d" add -A
  git -C "$d" commit -q -m "Initial fixture commit"
done

cd repos/ledger-svc
export GIT_AUTHOR_DATE="2026-11-28T12:00:00+0000"
export GIT_COMMITTER_DATE="2026-11-28T12:00:00+0000"

cat > config/app.yml <<'YML'
batch_size: 200
queues:
  default: ledger-jobs
YML
cat > ledger/settings.py <<'PY'
import os

DEFAULT_RETRY_MAX = 5


def load_settings():
    """Runtime settings.

    retry_max (maximum attempts per job, counting the first one) comes from
    the LEDGER_RETRY_MAX environment variable; config/app.yml no longer
    holds it.
    """
    return {
        "retry_max": int(os.environ.get("LEDGER_RETRY_MAX", DEFAULT_RETRY_MAX)),
    }
PY
cat > ledger/retry.py <<'PY'
from ledger.settings import DEFAULT_RETRY_MAX


def should_retry(attempt):
    return attempt < DEFAULT_RETRY_MAX


def base_delay(attempt):
    return 2 ** attempt
PY
git add -A
git commit -q -m "Read retry limit from LEDGER_RETRY_MAX"
