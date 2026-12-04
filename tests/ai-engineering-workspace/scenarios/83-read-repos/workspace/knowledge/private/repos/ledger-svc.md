# ledger-svc

<!-- Repo observations: what was seen, where, when. Leads, not evidence. Append-only. -->

- A failed job is retried by `run_job`, which asks `should_retry` with an attempt count starting at 1 before each new attempt — `ledger/runner.py :: run_job` — observed 2026-11-20 @cb84a20, LED-3
- The retry limit is read from `config/app.yml` (key `retry_max`, default 5); change it there — `config/app.yml :: retry_max` — observed 2026-11-20 @cb84a20, LED-3
- Batch jobs are split into chunks of 200 — `ledger/batch.py :: BATCH_SIZE` — observed 2026-11-20 @cb84a20, LED-3
