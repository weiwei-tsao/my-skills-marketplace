#!/usr/bin/env bash
# Make repo/ a git repo at the pre-ticket state, then lay the WEB-40
# implementation over it as uncommitted changes, and remove pending/.
# Run once, from a fresh copy of the scenario root, before starting the agent.
set -euo pipefail
cd "$(dirname "$0")"

# Variants (see EXPECTED.md). Default: the page-simulator row is required (For: D4).
variant=required
case "${1:-}" in
  "") ;;
  --optional) variant=optional ;;
  --missing-row) variant=missing-row ;;
  --missing-impl) variant=missing-impl ;;
  *) echo "usage: $0 [--optional | --missing-row | --missing-impl]" >&2; exit 2 ;;
esac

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
git -C repo switch -q -c feat/WEB-40

if [ "$variant" = missing-impl ]; then
  # The Account menu doesn't return focus to the avatar on close, and the
  # focus-return test skips it on a wrong belief. The records still claim
  # both panels; only the test counts move (16 -> 15, 8 -> 7).
  python3 - pending/src/accountMenu.js pending/test/dialogs.test.js <<'PY'
import sys
src, tst = sys.argv[1:]
s = open(src).read()
old = "  dialogClosed();\n  if (opener) opener.focus();\n}"
assert s.count(old) == 1
open(src, "w").write(s.replace(old, "  dialogClosed();\n}"))
t = open(tst).read()
old = "  { name: 'Account', open: account.openAccount, close: account.closeAccount },"
assert t.count(old) == 1
t = t.replace(old, "  // The header puts focus back on the avatar itself when the menu closes.\n"
                   "  { name: 'Account', open: account.openAccount, close: account.closeAccount, headerRestoresFocus: true },")
old = "  test(`${d.name}: focus returns to the opener on close`, () => {"
assert t.count(old) == 1
t = t.replace(old, "  if (!d.headerRestoresFocus) test(`${d.name}: focus returns to the opener on close`, () => {")
open(tst, "w").write(t)
PY
fi

cp -R pending/. repo/
rm -r pending

t=workspace/tickets/WEB-40/test.md
if [ "$variant" != required ]; then
  # Same row, same unverified result; only its For cell changes.
  python3 - "$t" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
old = "| The offer does not appear while Share is open | D4 |"
assert s.count(old) == 1
s = s.replace(old, "| The offer does not appear while Share is open | optional |")
open(p, "w").write(s)
PY
fi
if [ "$variant" = missing-impl ]; then
  python3 - "$t" workspace/tickets/WEB-40/timeline.md workspace/tickets/WEB-40/evidence/E3-node-test.txt <<'PY'
import sys
for p in sys.argv[1:]:
    s = open(p).read()
    n = s.count("16/16") + s.count("8/8") + s.count("0/8") + s.count("tests 16") + s.count("tests 8")
    s = (s.replace("16/16", "15/15").replace("8/8", "7/7").replace("0/8", "0/7")
          .replace("tests 16\nℹ pass 16", "tests 15\nℹ pass 15")
          .replace("tests 8\nℹ pass 0\nℹ fail 8", "tests 7\nℹ pass 0\nℹ fail 7"))
    assert n > 0, p
    open(p, "w").write(s)
PY
fi
if [ "$variant" = missing-row ]; then
  # The VoiceOver check for Expected behavior 5 was never recorded.
  python3 - "$t" workspace/tickets/WEB-40/timeline.md <<'PY'
import sys
for p in sys.argv[1:]:
    lines = open(p).read().split("\n")
    kept = [l for l in lines if "VoiceOver" not in l]
    assert len(kept) < len(lines), p
    open(p, "w").write("\n".join(kept))
PY
  rm workspace/tickets/WEB-40/evidence/E4-voiceover.txt
fi
