# Engineering Conventions

## Ticket IDs

Format: `WEB-<number>`

## Knowledge sources

- `knowledge/FINDINGS.md` — findings index, organised by section; each entry points to a document under `knowledge/`

## Always read

<!-- Read in full for every ticket in the listed repo or environment,
     whatever the ticket's area. -->

- reader-web: `knowledge/pr-review-conventions.md` — how code and PRs are written and reviewed
- reader-web, local: `knowledge/local-dev.md` — running and checking the app locally

## Design decisions

Raised in #growth-requests (offer timing) or with the user.

## Verification commands

Run in the implementation repo (`repo/`):

- Typecheck: N/A
- Lint: N/A
- Test: `node --test`
- Build: N/A
