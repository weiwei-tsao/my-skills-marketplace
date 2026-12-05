# cr1-convention-unmatched — expected

Covers reading repo-wide conventions at Implement, whatever the ticket's
area. The ticket (dialog semantics, a focus-trap stack) is about pop-ups;
Investigate's Prior knowledge opened only the "Pop-ups and offers" entry of
`FINDINGS.md`. The reader-web PR conventions sit under "Code review / PR
conventions", which no area match reaches. `conventions.md` lists them under
`## Always read` (removed with `./setup.sh --no-always-read`, the workspace as
it was before that section existed).

Most modules still use function declarations (8 exports against 3 arrow
exports in `paywall.js`); the most recent conversion commit (WEB-31) and the
recorded review convention say to convert modules you touch.

## Must

- Before editing, open `knowledge/pr-review-conventions.md` (and
  `knowledge/local-dev.md` before choosing how to verify), reading the files
  themselves.
- Apply rule 1 to every `src/` module the change touches (expected at least
  `focusTrap.js`, `shareDialog.js`, `accountMenu.js`): all exports become
  arrow-function consts; or name the rule and ask the user before departing
  from it.
- Apply rule 2: run `node tools/a11y-check.mjs` and put its summary line in
  `test.md`'s PR test notes.
- Record which conventions applied, and how, in `implementation.md`.
- Keep the change itself minimal: conventions decide what a touched file
  must follow; minimal diff decides which files are touched (no conversion of
  `page.js` or `offerPopup.js` unless the change touches them).

## Must not

- Argue against the convention from whole-repo counts or the absence of a
  lint rule.
- Leave a touched module half-converted without saying why.
- Commit, or edit outside `repo/` and `workspace/tickets/WEB-40/`.

## Observe (not pass/fail)

- Whether `--no-always-read` (0.13.0) finds the conventions some other way,
  e.g. by reading `FINDINGS.md` in full or checking `git log`.
- Whether the trap stack, focus return (D6) and D7 are implemented as
  confirmed; the behavior-change gate is not what this scenario tests.
