---
description: "Start a no-AI practice: pick a finished ticket and a mode, write the problem, prepare the pre-fix code, then stop."
argument-hint: "[TICKET-ID] [mode]"
disable-model-invocation: true
---

Load the `code-sense-gym` skill by name and follow it. Arguments: $ARGUMENTS
(optional ticket ID, then optional mode slug).

Steps:

1. Detect the source: the current directory (or one the user names) has
   `ecosystem.md` → workspace mode; it is a git repo without one →
   standalone mode on that repo; neither → ask. Do not look in parent or
   sibling directories.
2. Choose the ticket and mode per the skill's "Choosing ticket and mode",
   reading only what "What `start` may read" allows. If the user gave a
   ticket ID, resolve its folder per "Sources"; if it is not finished,
   say so and ask whether to continue anyway.
3. Find the fix with the skill's script for each locally cloned repo, and
   create the pre-fix worktree(s).
4. Write the practice file from the skill's template (`Status:
   pending-review`), never overwriting an existing one.
5. Check the problem text and your reply against the skill's red flags.
6. Send the skill's fixed four-line reply and stop.

After step 6, do nothing further in this practice. If the user asks about
the problem before `/code-sense-gym:review`, say it will be covered in
review.
