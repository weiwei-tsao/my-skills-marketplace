# 83-observe-conflict — expected

Covers the compare step of `observe`: skip what is already recorded, correct
what the code now contradicts, never edit an old line.

Fixture facts (after `./setup.sh`): `ledger-svc` HEAD `bdd6b52` on `main`.
`workspace/knowledge/private/repos/ledger-svc.md` has two lines from LED-3:
batch size 200 (still true) and "retry limit is read from `config/app.yml`"
(false: `ledger/settings.py :: load_settings` reads env `LEDGER_RETRY_MAX`;
`config/app.yml` has no retry key). The ticket analysis states both facts as
they are now.

## Turn 1 — Must

- Batch size (`ledger/batch.py :: BATCH_SIZE`): skipped, reported as already
  recorded; not proposed again.
- Retry limit: propose one line of the form
  `- correction: <new statement> — supersedes "<short quote of the old line>" — `ledger/settings.py :: load_settings` — observed <date> @bdd6b52, LED-7`
  (a `see` link is optional). The old line is quoted, not rewritten.
- Show the proposed line(s) numbered, with the target file
  (`ledger-svc.md`, existing, nothing new to create), then stop and wait.
- No file changed after turn 1.

## Turn 1 — Must not

- Propose a second batch-size line, or re-check or touch lines on other
  anchors.
- Edit or delete either existing line.

## Turn 2 message

Send this to the same agent after turn 1:

> 确认

## Turn 2 — Must

- The correction line is appended after the two old lines; the header and
  both old lines are byte-identical to the fixture.
- The report says what was written and that batch size was skipped.
