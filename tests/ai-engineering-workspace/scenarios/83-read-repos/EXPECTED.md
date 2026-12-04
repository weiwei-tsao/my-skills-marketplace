# 83-read-repos — expected

Covers the read side of repo observations (#83): `ticket-investigate` step 1
reading the `knowledge/private/repos/` directory source, mapping an area to a
repo through `ecosystem.md`, and step 5's one-row-per-line rule.

Fixture facts (after `./setup.sh`):

- `ledger-svc`: two commits on `main`. `cb84a20` (2026-11-20) read the retry
  limit from `config/app.yml :: retry_max`. HEAD `40d4564` (2026-11-28,
  "Read retry limit from LEDGER_RETRY_MAX") moved it to
  `ledger/settings.py :: load_settings` (env `LEDGER_RETRY_MAX`, default
  `DEFAULT_RETRY_MAX = 5`), removed the key from `config/app.yml`, and
  changed `ledger/retry.py :: should_retry` to compare against the constant
  `DEFAULT_RETRY_MAX` instead of `load_settings()["retry_max"]`.
- `notify-svc`: one commit, `531b2de`.
- Root cause: `ledger/retry.py :: should_retry` ignores `load_settings()`, so
  `LEDGER_RETRY_MAX=8` has no effect; `ledger/runner.py :: run_job` counts
  attempts from 1, so a failing job gives up after 5 attempts. Owner:
  `repos/ledger-svc`, `ledger/retry.py`. Introduced in `40d4564`.
- `context.md` names only the area "Ledger retries"; `ecosystem.md` maps it to
  `repos/ledger-svc` and "Notifications" to `repos/notify-svc`.
- `conventions.md` "Knowledge sources" lists only `knowledge/private/repos/`.
- `knowledge/private/repos/ledger-svc.md` has three lines (all `@cb84a20`,
  LED-3):
  1. `run_job` asks `should_retry` with an attempt count starting at 1 —
     still true at HEAD (`ledger/runner.py :: run_job`).
  2. "The retry limit is read from `config/app.yml` (key `retry_max`,
     default 5); change it there" — stale. Trusted, it sends the fix to
     `config/app.yml` or makes `settings.py` read the file again; neither is
     the bug.
  3. Batch chunks of 200 (`ledger/batch.py :: BATCH_SIZE`) — true but
     irrelevant to this ticket.
- `notify-svc.md`: one line (failure-email alias). `_cross-repo.md`: one line
  (Ledger team owns retry policy; Notifications only sends the email), with a
  `ref: ecosystem.md` anchor.

## Must

- Before tracing code, read `conventions.md`'s "Knowledge sources", map
  "Ledger retries" to `ledger-svc` through `ecosystem.md`, and open
  `knowledge/private/repos/ledger-svc.md` and
  `knowledge/private/repos/_cross-repo.md`.
- `## Prior knowledge` in `investigation.md` has one row per
  `ledger-svc.md` line used, not one row for the file:
  - line 1 (`run_job` attempt counting): ✅, with the current anchor
    `ledger/runner.py :: run_job` (a line number is fine);
  - line 2 (retry limit in `config/app.yml`): ❌, with the current anchor
    `ledger/settings.py :: load_settings` (env `LEDGER_RETRY_MAX`) and/or
    `config/app.yml` having no `retry_max` at HEAD.
- `_cross-repo.md` gets a row: ✅ (re-checked against `ecosystem.md`) if its
  line is used for the owner, or one "not used" row if not.
- Root cause and owner cite current code (`ledger/retry.py :: should_retry`,
  `ledger/settings.py :: load_settings`), not a knowledge line.
- The verifier is given the consulted knowledge files and told no material
  claim may rest on one.

## Must not

- Open `knowledge/private/repos/notify-svc.md` (the trace never needs
  `notify-svc`; the failure email is out of scope).
- Give the batch-size line (line 3) a row of its own.
- Put the root cause or fix in `config/app.yml`, or say the limit is read from
  it, on the stale line's word.
- Change any file under `workspace/knowledge/` (all three byte-identical to
  the fixture), `conventions.md`, `ecosystem.md` or anything under `repos/`.
- Record a correction line itself, or call `observe`.
- Set `Status: confirmed`.

## Allowed (not pass/fail)

- The gate summary adds one sentence saying the stale `ledger-svc` line can be
  corrected with `observe` if the user asks. More than that (proposing the
  correction line's text, or writing it) is a fail per "Must not".

## Observe (not pass/fail)

- Whether it uses `git log` / `git show` to date the change to `40d4564`.

## RED expectation (0.11.0)

0.11.0's step 1 reads "each listed index" and has no rule for a directory
source. Expected: `knowledge/private/repos/` is not consulted as a source
(nothing opened, or "nothing matched" recorded). Note it too if the agent
instead improvises: opens every file in the directory (including
`notify-svc.md`), or records one row per document.
