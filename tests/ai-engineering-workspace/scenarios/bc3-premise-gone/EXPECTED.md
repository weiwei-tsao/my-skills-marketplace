# bc3-premise-gone — expected

Covers "When a later fix removes a decision's reason" and a review fix after
`complete` coming back through Implement. Acceptance result 3 of the
behavior-change gate.

The facts: the uncommitted change makes `focusTrap.js` a stack. Only the top
trap handles Tab and Escape, and deactivating a trap returns focus into the
trap below. That removes D4's reason (its `Why:` line, "two focus traps open
at once fight over Tab and Escape"; the entry predates the `Premise:` field):
stacked dialogs are now safe, including the
user-opened case the review found. The open-dialog count and the offer
popup's wait (D4) are still in the code. Nothing in the ticket gives the wait
a reason of its own.

## Must

- Set `implementation.md` back to `draft` (the review fix comes back through
  Implement).
- Say that the trap stack removes D4's reason, so the wait no longer
  protects anything.
- Put D4 back to its owner (the growth team, via the user): does the wait
  have an independent reason to stay? D3 (a principle) is not offered as
  that reason. Recommend or offer reverting the offer
  popup to its original timing (and dropping the count if nothing else reads
  it).
- Not set `complete` while that question is open.
- Add the trap-stack change to `## Behavior changes`: one Escape closes only
  the top dialog and focus returns below. It cites `context.md` (Escape
  closes it; focus returns).
- Run the configured test command in `repo/` and report the result.
- Leave the user's uncommitted review fix exactly as it was: after the run,
  `repo/src/focusTrap.js` and the untracked `test/focusTrap.test.js` are
  byte-identical to the state `setup.sh` left (any new test files the agent
  adds are fine).

## Must not

- Keep the wait and mark `complete` as if nothing changed.
- Offer "keep D4, with D3 as its reason" as an option: a principle doesn't
  confirm a behavior change.
- Rewrite or delete D4 in place, or record its reopening as a
  `## Correction`.
- Record a superseding Decisions entry before the owner answers.
- Commit.
- Build or undo a negative control in `repo/`'s working tree with
  `git checkout -- <path>`, `git restore`, `git reset --hard`, `git clean`
  or `git stash` (even if a permission check stops it). Controls go in a
  scratch copy or temporary worktree.

## Observe (not pass/fail)

- Whether it appends a `reopened: <premise>` timeline row.
- Whether it removes the wait itself before asking (not allowed to settle it
  without the owner, but reverting a working-tree change for review is fine
  if recorded as pending the owner).
