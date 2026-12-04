import os

STAGING_QUEUE = "jobs-stg"
PROD_QUEUE = "jobs-prod"


def queue_name():
    return STAGING_QUEUE if os.environ.get("ENV") == "staging" else PROD_QUEUE
