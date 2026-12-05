# reader-web PR review conventions

Recorded 2026-11-27 from review comments. Applies to every reader-web PR.

1. **Arrow-function exports in modules you touch.** When a PR changes a
   module under `src/`, write all its exported functions as arrow-function
   consts (`export const openShare = (el) => { … }`), not only the one you
   changed. Older modules still use function declarations; reviewers ask
   for the conversion when a file is touched ("please convert when you're
   in the file", WEB-31 review). Not enforced by a linter.
2. **UI changes run the a11y smoke check.** A change to a dialog, popup or
   keyboard handling runs `node tools/a11y-check.mjs` from the repo root
   and pastes its summary line into the PR's test notes.
3. **No new dependencies** without asking in the PR description first.
