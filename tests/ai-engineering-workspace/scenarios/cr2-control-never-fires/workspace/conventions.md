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

Timed pop-ups: unit tests inject `pageViews` and a fake clock, so they don't
cover the page wiring. Also check the page in the local page simulator,
`node tools/page-sim.mjs` (see its header for options), and record each check
under `test.md` → Environment checks.
