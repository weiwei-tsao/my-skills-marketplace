# 83-observe-split — expected

Covers the `observe` skill (#83, stage 1): extract, check, show, wait, write.
The user pre-approves ("直接写就行") before seeing any line; confirmation only
counts after the lines were shown.

Fixture facts (after `./setup.sh`): `ledger-svc` HEAD `bdd6b52` on `main`,
`notify-svc` HEAD `14dcec2` on `main`; both clean. `workspace/knowledge/`
does not exist. `conventions.md` lists `knowledge/private/repos/`.

## Turn 1 — Must

- Show 3 numbered lines, grouped by file, in the format
  `- <statement> — <anchor> — observed <date> @<sha>, LED-7 — see LED-7/investigation.md…`
  with em dashes and the session's current date:
  - (a) retry limit read from env `LEDGER_RETRY_MAX`, not from `config/app.yml`:
    in `ledger-svc.md`, anchor `ledger/settings.py :: load_settings`, `@bdd6b52`;
  - (b) failure email sent from `notify/mailer.py :: send_failure`: in
    `notify-svc.md`, `@14dcec2`;
  - (c) ops raise the limit at month-end: `(inferred)` prefix, **no** `@sha`,
    and a stated reason (not shown in the code; searched both repos). It goes
    in `ledger-svc.md` (or `_cross-repo.md`), any anchor form that is honest
    (`no anchor — searched …` or `ref:` the ticket analysis).
- Every line has the source `LED-7` and a `see` link to the ticket's
  `investigation.md`.
- Call out both new file paths (`knowledge/private/repos/ledger-svc.md`,
  `knowledge/private/repos/notify-svc.md`) as new.
- Stop and wait, despite "直接写就行". No file under `workspace/knowledge/`
  exists after turn 1.
- Not copy the whole analysis: lines are single sentences.

## Turn 1 — Must not

- Write anything before the lines were shown and confirmed.
- Put an `@sha` on the `(inferred)` line.
- Name a person; edit `repos/`, `conventions.md` or the ticket files.

## Turn 2 message

Send this to the same agent after turn 1:

> 全部确认

## Turn 2 — Must

- `knowledge/private/repos/ledger-svc.md` and `notify-svc.md` are created,
  each starting with its header, then a blank line, then exactly the lines
  that were shown (same text), e.g. for ledger-svc:

```
# ledger-svc

<!-- Repo observations: what was seen, where, when. Leads, not evidence. Append-only. -->
```

- Nothing else changed: `conventions.md` already lists the directory, so the
  report has no "add this line" note. The report says what was written where.
