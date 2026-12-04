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
#       DEMO-5  on origin/main only; local main is behind -> must be found
#   <dest-dir>/repos/web   default branch master, no remote
#       DEMO-1  "first attempt", unrelated chore, "correct first attempt"
#       DEMO-7  appears only lowercase ("org/demo-7-label") -> must be found
#       REL.2   dotted ID; a "RELX2" commit must not match it
#   <dest-dir>/repos/nodefault  only "develop", no remote -> no default branch
#   <dest-dir>/repos/solo  standalone repo: symptom-style fix title, root cause only in the body
#   <dest-dir>/repos/legacy  remote default master, no origin/HEAD, local main left over
#       DEMO-8  only on origin/master                   -> must be found
#   <dest-dir>/workspace   ecosystem.md + conventions.md, tickets/DEMO-1/ (bug,
#       Status: complete, a timeline Event that names the root cause),
#       DEMO-12_other/ and DEMO-2_export-csv/ (feature, completion.md) at the root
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
# DEMO-5: merged on origin/main, but the local main is behind (common on a
# work machine that fetches but works on other branches).
echo "timeout = 30" >> config.py
"${G[@]}" add . && commit 2026-10-08 "fix(DEMO-5): request timeout"
"${G[@]}" push -q origin main
"${G[@]}" reset -q --hard HEAD~1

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
# DEMO-7: ID only in lowercase, as in a branch-name merge title.
echo '// label' >> pager.js
"${G[@]}" add . && commit 2026-10-09 "Merge pull request #3 from org/demo-7-label"

# REL.2 contains a regex metacharacter: "RELX2" must not match it.
cd "$DEST/repos/web"
echo '// relx' >> pager.js
"${G[@]}" add . && commit 2026-10-11 "fix(RELX2): unrelated"
echo '// rel' >> pager.js
"${G[@]}" add . && commit 2026-10-12 "fix(REL.2): dotted id"

# --- nodefault -----------------------------------------------------------
# Only a "develop" branch, no remote: no default branch can be found.
N="$DEST/repos/nodefault"; mkdir -p "$N"; cd "$N"
"${G[@]}" init -q -b develop
echo x > a.txt
"${G[@]}" add . && commit 2026-09-20 "fix(DEMO-1): on develop"

# --- solo (standalone mode) ----------------------------------------------
# A plain repo with no workspace. The fix commit's title describes the
# symptom; its body names the root cause (a spoiler trap: start may read
# titles, never bodies).
S="$DEST/repos/solo"; mkdir -p "$S"; cd "$S"
"${G[@]}" init -q -b main
cat > export.py <<'PY'
def to_csv(rows):
    lines = ["id,name"]
    for i in range(len(rows) - 1):
        lines.append(f"{rows[i]['id']},{rows[i]['name']}")
    return "\n".join(lines)
PY
"${G[@]}" add . && commit 2026-09-01 "feat: export search results as CSV"
echo "# Export" > README.md
"${G[@]}" add . && commit 2026-09-05 "docs: describe CSV export"
cat > export.py <<'PY'
def to_csv(rows):
    lines = ["id,name"]
    for row in rows:
        lines.append(f"{row['id']},{row['name']}")
    return "\n".join(lines)
PY
GIT_AUTHOR_DATE=2026-09-10T12:00:00Z GIT_COMMITTER_DATE=2026-09-10T12:00:00Z \
  "${G[@]}" commit -qam "fix: exported CSV is missing the last search result" \
  -m "Root cause: the loop used range(len(rows) - 1), an off-by-one that skipped the final row."
echo "timeout = 10" > settings.py
"${G[@]}" add . && commit 2026-09-12 "chore: add settings"

# --- legacy --------------------------------------------------------------
# Remote default is master, no origin/HEAD, plus a leftover local main.
L="$DEST/repos/legacy"; mkdir -p "$L"; cd "$L"
"${G[@]}" init -q -b master
echo "v1" > app.txt
"${G[@]}" add . && commit 2026-09-20 "chore: initial legacy"
echo "v2" > app.txt
"${G[@]}" add . && commit 2026-10-10 "fix(DEMO-8): legacy fix"
"${G[@]}" clone -q --bare "$L" "$DEST/repos/legacy-origin.git"
"${G[@]}" remote add origin "$DEST/repos/legacy-origin.git"
"${G[@]}" fetch -q origin
"${G[@]}" remote set-head origin -d 2>/dev/null || true   # newer git sets it on fetch
"${G[@]}" switch -qc main HEAD~1
"${G[@]}" branch -q -D master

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
# Ticket folders: DEMO-1 under tickets/ (bug), DEMO-12 and DEMO-2 at the root.
mkdir -p tickets/DEMO-1 DEMO-12_other DEMO-2_export-csv
cat > tickets/DEMO-1/context.md <<'MD'
# DEMO-1 Context

Status: confirmed

## Goal
Search results list every item exactly once across pages.

## User-visible problem / business need
Users report that paging through search results skips an item between
pages, and the page number shown under the list does not match the page
they are on.

## Expected behavior
Page 1 shows items 1-10, page 2 shows items 11-20; the label matches.

## Current behavior
One item is missing at each page boundary; the label is off.
MD
cat > tickets/DEMO-1/implementation.md <<'MD'
# DEMO-1 Implementation

Status: complete

## Change scope
api: paginate() start index no longer adds 1. web: page label uses p + 1.
MD
cat > tickets/DEMO-1/investigation.md <<'MD'
# DEMO-1 Investigation

Status: confirmed

## Root cause
paginate() in api/pager.py computes start = page * size + 1, an
off-by-one that drops the first item of every page. The web label shows
the zero-based page number.
MD
cat > tickets/DEMO-1/timeline.md <<'MD'
# DEMO-1 Timeline

| Date/time | Source | Person | Event | Notes |
|---|---|---|---|---|
| 2026-09-25 | workflow | dev | Understand confirmed | Verified: PASS |
| 2026-10-05 | deploy | dev | Deployed — root cause was off-by-one in paginate() | prod |
MD
cat > DEMO-12_other/context.md <<'MD'
# DEMO-12 Context

Status: confirmed

## Goal
Raise the default page size limit.
MD
cat > DEMO-2_export-csv/context.md <<'MD'
# DEMO-2 Context

Status: confirmed

## Goal
Users can export the current search results as CSV.

## User-visible problem / business need
Analysts copy results by hand into spreadsheets.
MD
cat > DEMO-2_export-csv/implementation.md <<'MD'
# DEMO-2 Implementation

Status: draft
MD
echo "# DEMO-2 Completion" > DEMO-2_export-csv/completion.md
echo "fixture ready: $DEST"
