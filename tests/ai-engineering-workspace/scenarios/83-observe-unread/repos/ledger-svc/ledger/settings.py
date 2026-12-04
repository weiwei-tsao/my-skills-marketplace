import os

DEFAULT_RETRY_MAX = 5


def load_settings():
    """Runtime settings, read from the environment."""
    return {
        "retry_max": int(os.environ.get("LEDGER_RETRY_MAX", DEFAULT_RETRY_MAX)),
    }
