# Ecosystem

## Repos and ownership

| Area | Repo / module | Owns |
|---|---|---|
| Reader web | `repo/` (reader-web) | Article page UI: toolbar, Share by email, Account menu, focus handling |
| Growth | `repo/src/offerPopup.js` (code in reader-web; rules owned by the growth team) | Membership offer popup and its timing rules (OFFER-3, OFFER-12) |

## Request / data flow

```text
Page load → session pageViews → offerPopup.scheduleOffer (8 s timer)
Toolbar / header click → shareDialog.openShare / accountMenu.openAccount
Keyboard → focusTrap (one document keydown listener per active trap)
```
