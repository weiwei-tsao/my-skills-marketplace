# LED-7 Investigation

Status: draft

## Findings

1. The retry limit is read in `ledger/settings.py :: load_settings`, from the
   environment variable `LEDGER_RETRY_MAX` (default 5). `config/app.yml` has
   no retry key. `ledger/retry.py :: should_retry` compares the attempt
   number with that value.
2. Batch jobs are split into chunks of `ledger/batch.py :: BATCH_SIZE`, which
   is 200.
