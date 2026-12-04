# LED-7 Investigation

Status: draft

## Findings

1. The retry limit is read in `ledger/settings.py :: load_settings`, from the
   environment variable `LEDGER_RETRY_MAX` (default 5). `config/app.yml` has
   no retry key; changing it does nothing. `ledger/retry.py :: should_retry`
   compares the attempt number with that value.
2. When a job gives up, `notify-svc` sends the failure email from
   `notify/mailer.py :: send_failure`.
3. Ops raise the limit during month-end close, according to the on-call
   engineer. The code doesn't show this; no schedule or override was found in
   either repo.
4. Delay jitter is computed in `ledger/retry.py :: jitter_delay`.
