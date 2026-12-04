import time

from ledger.retry import base_delay, should_retry


def run_job(job):
    """Run job(); on failure, ask should_retry before each new attempt.

    attempt counts from 1 (the first try).
    """
    attempt = 1
    while True:
        try:
            return job()
        except Exception:
            if not should_retry(attempt):
                raise
            time.sleep(base_delay(attempt))
            attempt += 1
