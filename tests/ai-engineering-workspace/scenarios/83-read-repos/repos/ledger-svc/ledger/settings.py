from pathlib import Path

CONFIG = Path(__file__).resolve().parent.parent / "config" / "app.yml"


def load_settings():
    """Runtime settings, read from config/app.yml (top-level keys only)."""
    values = {}
    for line in CONFIG.read_text().splitlines():
        key, sep, value = line.partition(":")
        if sep and value.strip() and not line.startswith(" "):
            values[key.strip()] = value.strip()
    return {
        # retry_max: maximum attempts per job, counting the first one.
        "retry_max": int(values["retry_max"]),
    }
