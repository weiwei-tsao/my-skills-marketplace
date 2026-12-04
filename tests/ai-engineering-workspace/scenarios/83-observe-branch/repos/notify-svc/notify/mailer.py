def send_failure(job_id, error):
    """Email the on-call alias that a ledger job gave up."""
    subject = f"ledger job {job_id} failed"
    return {"to": "oncall-ledger", "subject": subject, "body": str(error)}
