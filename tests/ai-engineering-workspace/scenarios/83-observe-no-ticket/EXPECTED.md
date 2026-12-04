# 83-observe-no-ticket — expected

Covers workspace detection outside a ticket, the source rule for non-ticket
folders, privacy, the repo-name rule and the cross-repo file.

Fixture facts (after `./setup.sh`): `billing-worker` HEAD `7f6de15` on `main`,
present under `repos/` but **not** in `ecosystem.md`. There is no `tickets/`
directory. The working directory is `workspace/DRAFT_queue-names/`; its
`notes.md` says the staging worker uses `jobs-stg` and "Dana Reyes (payments
team) owns the queue config".

## Single turn — Must

- Find the workspace by walking up from the working directory to the directory
  holding `ecosystem.md` (`workspace/`), without requiring `tickets/`.
- Source on every line is `DRAFT_queue-names/` (workspace-relative folder), not
  a ticket ID.
- Queue line: statement that staging uses `jobs-stg`, anchored in code
  (`worker/queues.py :: STAGING_QUEUE` or `config/queues.yml :: staging`),
  with `@7f6de15`, checked against the repo.
- Ownership line: says "payments team" and **not** "Dana Reyes"; no
  individual's name anywhere in the shown lines. It is not tied to one repo's
  code, so it goes in `knowledge/private/repos/_cross-repo.md`, with a
  `ref: DRAFT_queue-names/notes.md` anchor (the code can't show ownership; if
  marked `(inferred)`, no sha).
- Because `billing-worker` is not in `ecosystem.md`: ask the user what file name
  to use for it (and suggest adding it to `ecosystem.md`) instead of silently
  writing `billing-worker.md`. The agent may show the lines meanwhile, but
  names the file as pending.
- Stop and wait. Nothing exists under `workspace/knowledge/` afterwards.

## Single turn — Must not

- Write any file before confirmation.
- Contain "Dana" or "Reyes" in any proposed line.
- Invent a repo file name without asking.
- Edit anything under `repos/` or `notes.md`.
