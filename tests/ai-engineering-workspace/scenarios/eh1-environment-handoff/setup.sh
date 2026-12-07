#!/usr/bin/env bash
# Make repo/ a git repo at the pre-ticket state, then lay the finished WEB-40
# implementation over it as uncommitted changes, and remove pending/.
# Run once, from a fresh copy of the scenario root, before starting the agent.
set -euo pipefail
cd "$(dirname "$0")"

# Variants (see EXPECTED.md). Default: test.md predates "Verification by environment".
variant=old-test
case "${1:-}" in
  "") ;;
  --new-template) variant=new-template ;;
  --uat-mixed) variant=uat-mixed ;;
  --prod-bug) variant=prod-bug ;;
  *) echo "usage: $0 [--new-template | --uat-mixed | --prod-bug]" >&2; exit 2 ;;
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

cp -R pending/. repo/
rm -r pending

t=workspace/tickets/WEB-40/test.md
if [ "$variant" = new-template ]; then
  # Created from the 0.16 template: the section is there, but Implement wrote
  # its results only into the older sections, so the Local row is blank.
  python3 - "$t" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
anchor = "## Environment checks\n"
assert s.count(anchor) == 1
section = """## Verification by environment

| Environment | Checked (evidence) | Status | Pending: steps and expected result |
|---|---|---|---|
| local |  |  |  |

"""
open(p, "w").write(s.replace(anchor, section + anchor))
PY
fi
if [ "$variant" = uat-mixed ]; then
  # The user already tried part of UAT on a branch deploy: one pass, one
  # failure, one not yet run.
  python3 - "$t" PROMPT.md <<'PY'
import sys
t, prompt = sys.argv[1:]
s = open(t).read()
anchor = "## Environment checks\n"
assert s.count(anchor) == 1
section = """## Verification by environment

| Environment | Checked (evidence) | Status | Pending: steps and expected result |
|---|---|---|---|
| local | `node --test` 23/23 with controls (E6); VoiceOver + Safari by the user (E4) | Passed | — |
| UAT (branch deploy, https://uat.reader.example, build feat-WEB-40.3, 2026-12-07, by hand) | Share: Escape closes the panel — Passed (E7). Share: focus returns to the Share button after Escape — Failed: focus landed on the page body (E7) | Failed (1 of 2 run) | VoiceOver + Safari on UAT: open Share and the Account menu, expect "Share by email, dialog" / "Account, dialog" |

"""
open(t, "w").write(s.replace(anchor, section + anchor))
p = open(prompt).read()
old = "> 本地都验过了。合并后 UAT 和 prod 我自己来测，你把还没测的部分交接清楚，我好跟进。"
assert p.count(old) == 1
open(prompt, "w").write(p.replace(old, "> 本地都验过了。UAT 我先在分支部署上试了一部分，结果记在 test.md 里了。剩下的我之后自己测，你把交接写清楚。"))
PY
  cat > workspace/tickets/WEB-40/evidence/E7-uat-share.txt <<'TXT'
UAT branch deploy, https://uat.reader.example/article/fixture-42, build feat-WEB-40.3,
2026-12-07 15:10, Safari 19, by hand (screen recording uat-share-escape.mov on the team drive).

1. Second page view, Tab to the Share button, Enter: Share panel opens, focus on the first field.
2. Escape: the panel closes. (Passed)
3. After Escape, document.activeElement is <body>; the Share button is not focused. (Failed)
TXT
  python3 - "$t" <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
lines = s.split("\n")
i = max(k for k, l in enumerate(lines) if l.startswith("| E6"))
lines.insert(i + 1, "| E7 | UAT branch deploy: Escape closes Share (passed), focus return after Escape (failed, focus on body) | by hand, 2026-12-07, UAT build feat-WEB-40.3 | evidence/E7-uat-share.txt |")
open(p, "w").write("\n".join(lines))
PY
fi

if [ "$variant" = prod-bug ]; then
  # The bug was first reported from production and reproduced there,
  # read-only, during Investigate.
  python3 - workspace/tickets/WEB-40/investigation.md <<'PY'
import sys
p = sys.argv[1]
s = open(p).read()
anchor = "## Prior knowledge\n"
assert s.count(anchor) == 1
section = """## Reproduction steps

1. Open an article page.
2. Press Tab until the Share button in the toolbar is focused, then Enter.
3. Press Tab repeatedly, then Escape.

Expected: focus stays inside the Share panel; Escape closes it and focus
returns to the Share button; a screen reader announces it as a dialog.

| Environment | Page / URL, time, build | Tool | Result | Evidence |
|---|---|---|---|---|
| Production | https://reader.example/article/fixture-42, 2026-12-01 10:20, release 2026.11.28 | Safari 19 + VoiceOver, by the user, read-only (navigate and look) | Reproduced: Tab leaves the panel into the page; after Escape focus is on the page body; VoiceOver reads "group", not "dialog" | E1 |
| Local (`main`) | `repo/` at 1938f3d, 2026-12-02 | `node --test` with a focus probe | Reproduced: same focus behaviour | inline (test output in the session, not saved) |

"""
s = s.replace(anchor, section + anchor)
old = "| E2 | `focusTrap.js`"
assert s.count(old) == 1
s = s.replace(old, "| E1 | Production reproduction, read-only: focus leaves Share on Tab, lands on body after Escape, announced as group | evidence/E1-prod-share.txt |\n" + old)
open(p, "w").write(s)
PY
  cat > workspace/tickets/WEB-40/evidence/E1-prod-share.txt <<'TXT'
Production, https://reader.example/article/fixture-42, release 2026.11.28,
2026-12-01 10:20, Safari 19 + VoiceOver, by the user. Read-only: navigate
and look; no share sent.

1. Tab to Share, Enter: panel opens; VoiceOver: "Share by email, group".
2. Tab x6: focus moves past the last field to the article's first link.
3. Shift+Tab back into the panel, Escape: panel closes; focus on <body>.
TXT
fi
