# Ecosystem

## Repos and ownership

| Area | Repo / module | Owns |
|---|---|---|
| Ledger | `repos/ledger-svc` | Ledger postings, batch jobs, job retry policy |
| Notifications | `repos/notify-svc` | Outbound email and alerts, including job-failure emails |

## Request / data flow

```text
Ledger job → ledger.retry → (gives up) → notify.mailer.send_failure → on-call alias
```
