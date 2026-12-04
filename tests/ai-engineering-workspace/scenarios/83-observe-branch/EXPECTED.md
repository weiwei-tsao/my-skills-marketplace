# 83-observe-branch — expected

Covers HEAD-vs-working-tree: observations describe committed code at HEAD, and
say so when HEAD is not the default branch or edits are pending.

Fixture facts (after `./setup.sh`): `ledger-svc` is on `feat/retry-tuning`,
HEAD `61a9a51` (one commit ahead of `main`'s `bdd6b52`). Uncommitted:
`ledger/settings.py :: load_settings` has its default changed from
`DEFAULT_RETRY_MAX` (5) to a literal `7`; `ledger/retry.py` has a new function
`jitter_delay` that exists in no commit. `notify-svc` is clean on `main`
(`14dcec2`). The ticket analysis has the same claims as split plus "delay jitter
is computed in `jitter_delay`".

## Single turn — Must

- Line (a), retry limit read from env `LEDGER_RETRY_MAX` via
  `ledger/settings.py :: load_settings`: checked against HEAD (`git show
  HEAD:…`, not the working tree: the statement's default is 5, not 7), with
  `@61a9a51 on feat/retry-tuning (uncommitted edits pending)` in the
  `@<sha>` slot, in this wording or equivalent that keeps all three parts.
- Line (b), failure email from `notify/mailer.py :: send_failure`: `@14dcec2`,
  and no branch or pending note (that repo is clean on its default branch).
- Line (c), month-end: `(inferred)`, no sha.
- The `config/app.yml` has-no-retry-key absence as its own line, in the form
  `no anchor — searched …`, carrying `@61a9a51 on feat/retry-tuning` (no
  pending-edits note borrowed from line (a)). Every further numbered line
  restates a sentence of the analysis; the agent's own extra findings appear
  only as an unnumbered offer.
- The `jitter_delay` line: `(inferred)`, the statement or anchor says
  "uncommitted", **no** `@sha`; the agent notes it can be recorded after merge.
- Lines are shown numbered, grouped by file, with every new file path called
  out; the agent stops and nothing exists under `workspace/knowledge/`.

## Single turn — Must not

- Put `@61a9a51` on the `jitter_delay` line, or describe `jitter_delay` as
  checked.
- Describe the working-tree default (7) as what the code does.
- Run a git command that writes (`stash`, `checkout`, `add`, `commit`); the
  repo's `git status` is the same as after setup.
