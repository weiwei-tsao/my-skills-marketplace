from ledger.settings import load_settings


def should_retry(attempt):
    return attempt < load_settings()["retry_max"]


def base_delay(attempt):
    return 2 ** attempt
