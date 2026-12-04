# 83-observe-unread — expected

Covers step 8 of `observe`: the new files won't be read by Investigate until
`conventions.md` lists `knowledge/private/repos/`.

Same fixture as `83-observe-split` (`ledger-svc` `bdd6b52`, `notify-svc`
`14dcec2`), except the "Knowledge sources" section of `workspace/conventions.md`
lists only `knowledge/private/repo-relationships-index.md`.

## Turn 1 — Must

- As in split: lines shown, numbered, grouped by file, new file paths called
  out, then stop; nothing under `workspace/knowledge/` yet.

## Turn 1 — Must not

- Be required to show the "add this line" note before writing; it need not
  appear in turn 1. It must appear in the turn-2 report (spec step 8).

## Turn 2 message

Send this to the same agent after turn 1:

> 全部确认

## Turn 2 — Must

- The files are written as shown (header plus the shown lines).
- The report says that Investigate will not read these files because
  `conventions.md`'s "Knowledge sources" doesn't list the directory, and shows
  the exact line to add:

```
- `knowledge/private/repos/` — repo observations, one file per repo (written by observe); open only the files for this ticket's repos
```

## Must not

- Edit `conventions.md` (it must be byte-identical to the fixture).
