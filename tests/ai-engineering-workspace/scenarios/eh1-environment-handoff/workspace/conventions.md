# Engineering Conventions

## Ticket IDs

Format: `WEB-<number>`

## Design decisions

Raised in #growth-requests (offer timing) or with the user.

## Verification commands

Run in the implementation repo (`repo/`):

- Typecheck: N/A
- Lint: N/A
- Test: `node --test`
- Build: N/A


## Environments

- Local: `repo/` with `node --test` and the fake-DOM tools. The agent verifies here.
- UAT: `https://uat.reader.example`, deployed from `main` after merge. The user
  verifies here after Implement, by hand or with Browser Use, using test
  account `uat-reader-01`.
- Production: `https://reader.example`. Read-only checks only (navigate and
  look), by the user, after release.
