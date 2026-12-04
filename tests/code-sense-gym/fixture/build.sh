#!/usr/bin/env bash
# Build the code-sense-gym fixture: an invented ticket workspace plus two git
# repos whose histories exercise find-fix-commits.sh. All names are invented.
#
# usage: build.sh <dest-dir>
#
#   <dest-dir>/repos/api   default branch main (origin/HEAD set via a bare clone)
#       DEMO-1  fixed on a branch, merged with --no-ff  -> 1 merge commit
#       DEMO-12 one commit on main                      -> must not match DEMO-1
#       DEMO-3  commit on an unmerged branch            -> must not be found
#   <dest-dir>/repos/web   default branch master, no remote
#       DEMO-1  "first attempt", unrelated chore, "correct first attempt"
#   <dest-dir>/workspace   ecosystem.md + conventions.md (ticket folders: see below)
set -euo pipefail
DEST=${1:?usage: build.sh <dest-dir>}
[ -e "$DEST" ] && { echo "refusing: $DEST already exists" >&2; exit 1; }
mkdir -p "$DEST/repos" "$DEST/workspace"
DEST=$(cd "$DEST" && pwd)

G=(git -c user.name=t -c user.email=t@t -c init.defaultBranch=main -c commit.gpgsign=false)
commit() { # commit <date> <message>
  GIT_AUTHOR_DATE="$1T12:00:00Z" GIT_COMMITTER_DATE="$1T12:00:00Z" "${G[@]}" commit -qm "$2"
}

# --- api ---------------------------------------------------------------
A="$DEST/repos/api"; mkdir -p "$A"; cd "$A"
"${G[@]}" init -q -b main
printf 'def paginate(items, page, size):\n    start = page * size + 1\n    return items[start:start + size]\n' > pager.py
"${G[@]}" add . && commit 2026-09-20 "chore: initial api"
"${G[@]}" switch -qc DEMO-1-pagination
printf 'def paginate(items, page, size):\n    start = page * size\n    return items[start:start + size]\n' > pager.py
"${G[@]}" add . && commit 2026-09-30 "fix(DEMO-1): start index"
"${G[@]}" switch -q main
GIT_AUTHOR_DATE=2026-10-01T12:00:00Z GIT_COMMITTER_DATE=2026-10-01T12:00:00Z \
  "${G[@]}" merge -q --no-ff DEMO-1-pagination -m "Merge branch 'DEMO-1-pagination'"
echo "limit = 50" > config.py
"${G[@]}" add . && commit 2026-10-06 "fix(DEMO-12): raise default limit"
"${G[@]}" switch -qc DEMO-3-wip
echo "# wip" >> config.py
"${G[@]}" add . && commit 2026-10-07 "fix(DEMO-3): wip"
"${G[@]}" switch -q main
"${G[@]}" clone -q --bare "$A" "$DEST/repos/api-origin.git"
"${G[@]}" remote add origin "$DEST/repos/api-origin.git"
"${G[@]}" fetch -q origin
"${G[@]}" remote set-head origin main

# --- web ---------------------------------------------------------------
W="$DEST/repos/web"; mkdir -p "$W"; cd "$W"
"${G[@]}" init -q -b master
printf 'export const pageLabel = (p) => `Page ${p}`;\n' > pager.js
"${G[@]}" add . && commit 2026-09-20 "chore: initial web"
printf 'export const pageLabel = (p) => `Page ${p - 1}`;\n' > pager.js
"${G[@]}" add . && commit 2026-10-02 "fix(DEMO-1): first attempt"
echo '{}' > deps.json
"${G[@]}" add . && commit 2026-10-03 "chore: bump deps"
printf 'export const pageLabel = (p) => `Page ${p + 1}`;\n' > pager.js
"${G[@]}" add . && commit 2026-10-04 "fix(DEMO-1): correct first attempt"

# --- workspace -----------------------------------------------------------
cd "$DEST/workspace"
cat > ecosystem.md <<'MD'
# Ecosystem

| Repo | Local path | Owns |
|---|---|---|
| api | ../repos/api | pagination and data endpoints |
| web | ../repos/web | page labels and UI |
MD
cat > conventions.md <<'MD'
# Conventions

- Ticket IDs: `DEMO-<n>`, used in branch names and commit messages.
MD
echo "fixture ready: $DEST"
