# ledger-svc

<!-- Repo observations: what was seen, where, when. Leads, not evidence. Append-only. -->

- Batch jobs are split into chunks of 200 — `ledger/batch.py :: BATCH_SIZE` — observed 2026-11-20 @9f3c1ab, LED-3
- The retry limit is read from `config/app.yml` — `config/app.yml :: retry_max` — observed 2026-11-20 @9f3c1ab, LED-3
