# LED-9 Context

Status: confirmed
Verified: 2026-12-03 — PASS

## Goal

Ledger jobs use the retry limit operations configure.

## User-visible problem / business need

On 2026-12-01 operations raised the ledger jobs' retry limit from 5 to 8
attempts, because an upstream service was flaky: they set
`LEDGER_RETRY_MAX=8` in the jobs' environment, as the 2026-11-28 release
notes say to. Failed jobs still give up after 5 attempts.

## Expected behavior

A failing ledger job is attempted up to the configured limit (8), counting
the first attempt, before it gives up.

## Current behavior

A failing ledger job gives up after 5 attempts.

## Scope

### In scope

- Ledger retries: how the retry limit is read and applied.

### Out of scope

- The failure email sent after a job gives up.
- Retry delays.

## Open questions

- None.
