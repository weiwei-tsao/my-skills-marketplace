#!/usr/bin/env bash
# List a ticket's merged fix commits on a repo's default branch, oldest first.
#
# usage: find-fix-commits.sh <repo-dir> <TICKET-ID>
#
# stdout, one line per commit, tab-separated:
#   <sha>  <kind: merge|commit>  <commit date YYYY-MM-DD>  <base: first parent>
# The repo's pre-fix baseline is the base of the first line.
# Answer per line: `git diff <base> <sha>` (merge) or `git show <sha>` (commit).
#
# Only the default branch's first-parent line is searched, so commits on
# unmerged branches are never returned. Local git only; no network.
#
# exit: 0 found, 3 none found, 2 usage error / not a git repo / no default branch
#       / a fix's pre-fix parent is missing (shallow clone or root commit)
set -euo pipefail

repo=${1:-}; id=${2:-}
if [ -z "$repo" ] || [ -z "$id" ]; then
  echo "usage: find-fix-commits.sh <repo-dir> <TICKET-ID>" >&2; exit 2
fi
if ! top=$(git -C "$repo" rev-parse --show-toplevel 2>/dev/null); then
  echo "not a git repo: $repo" >&2; exit 2
fi
# A plain folder inside some other repo (e.g. a placeholder in a committed
# notes workspace) must not be searched as if it were that repo.
if [ "$(cd "$repo" && pwd -P)" != "$(cd "$top" && pwd -P)" ]; then
  echo "not the top of a git repo: $repo (it is inside $top)" >&2; exit 2
fi

# Default branch: prefer the remote-tracking ref (origin/<default>), because a
# local branch on a work machine is often far behind what was merged.
has_ref() { git -C "$repo" rev-parse --verify --quiet "$1" >/dev/null; }
default=""
if ref=$(git -C "$repo" symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null) \
   && has_ref "refs/remotes/$ref"; then
  default=$ref
else
  # All remote candidates before any local one: a leftover local main must
  # not win over the remote's real default (origin/master).
  for cand in refs/remotes/origin/main refs/remotes/origin/master refs/heads/main refs/heads/master; do
    if has_ref "$cand"; then default=${cand#refs/remotes/}; default=${default#refs/heads/}; break; fi
  done
fi
if [ -z "$default" ]; then
  echo "no default branch found in $repo (no origin/HEAD, main or master)" >&2; exit 2
fi

# Escape regex metacharacters in the ID, then require a non-alphanumeric
# boundary before it and a non-digit after it (DEMO-1 must not match DEMO-12).
# Case-insensitive: branch names in merge titles are often lowercase.
id_re=$(printf '%s' "$id" | sed 's/[][\.*^$+?(){}|]/\\&/g')
pattern="(^|[^A-Za-z0-9])${id_re}([^0-9]|$)"

out=$(git -C "$repo" log "$default" --first-parent --reverse -E -i --grep="$pattern" \
        --format='%H %P%x09%cs')
[ -z "$out" ] && exit 3

# Every fix needs its pre-fix parent; a shallow-clone boundary or a root
# commit has none, and then no exercise can be prepared from this repo.
result=""
while IFS=$'\t' read -r hashes date; do
  set -- $hashes
  sha=$1; base=${2:-}
  if [ -z "$base" ]; then
    echo "pre-fix parent of $sha is not available in $repo (shallow clone or root commit); try: git -C \"$repo\" fetch --unshallow" >&2
    exit 2
  fi
  if [ "$#" -ge 3 ]; then kind=merge; else kind=commit; fi
  result+=$(printf '%s\t%s\t%s\t%s' "$sha" "$kind" "$date" "$base")$'\n'
done <<< "$out"
printf '%s' "$result"
