# Ecosystem

## Repos and ownership

| Area | Repo / module | Owns |
|---|---|---|
| Ledger retries | `repos/ledger-svc` | Ledger job runner, retry limit and delay |
| Notifications | `repos/notify-svc` | Outbound email and alerts, including job-failure emails |

## Request / data flow

```text
Ledger job → runner → retry check → (gives up) → failure email
```
