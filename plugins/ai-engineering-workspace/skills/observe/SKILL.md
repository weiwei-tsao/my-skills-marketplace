---
name: observe
description: Record a small repo detail found mid-work as a one-line, anchored, dated observation in the workspace's private knowledge, so later tickets can find it. Use only when the user explicitly asks to record or keep something as knowledge or as an observation for later tickets — "record this as knowledge", "save what you found about X as an observation", "把…记录下来作为知识", "把 X 的调查记录下来" — or types /ai-engineering-workspace:observe. Not for ordinary note-taking inside ticket files, and not for handoff save.
---

# Observe: keep a repo detail as an observation

Small details found mid-ticket — where a flag is really read, which team owns
a surface, a staging quirk — are what people look for later and can't find.
This skill turns the user's request into a few single-line observations,
checks each one, shows them, and appends only what the user confirms.
Nothing is recorded unless the user asked.

## What an observation is

An observation records **what was seen, where and when**. It is not a
conclusion and does not claim the detail still holds. When it is read later,
it is a lead under `ticket-workflow`'s "Prior knowledge is a lead, not
evidence".

**When it runs.** Only on the user's explicit request, and then at any phase
(Understand, Investigate, Implement, or no ticket at all). It is the
sanctioned way to add to `knowledge/private/repos/`. That doesn't conflict
with `ticket-workflow`'s "Don't fix the source here", which is about
Investigate editing the documents it consults on its own initiative; observe
only appends new lines the user asked for and confirmed.

A draft or unconfirmed source analysis is fine to record from: step 3
re-checks every line against the code itself, and whatever it can't check is
marked `(inferred)`.

## Privacy

Observations are internal, so they live under `knowledge/private/`.

- Allowed: team names, internal repo names, ticket IDs, internal links.
- Not allowed: individual people's names (use the team or role instead), and
  secrets, tokens or credentials.
- Check every proposed line against these rules before showing it.

## Where it writes

**Workspace** (`WORKSPACE_ROOT`), first match wins:
1. a `WORKSPACE_ROOT` already established in this session, e.g. by a phase
   command;
2. the nearest directory, starting at the cwd and walking up (stopping at
   `$HOME`), that contains `ecosystem.md`;
3. a notes repo the user points to.

`tickets/` is not required. No workspace found: write nothing; show the
would-be lines so the user can keep them elsewhere.

**File:** `$WORKSPACE_ROOT/knowledge/private/repos/<repo>.md`.
- `<repo>` is the directory name of the **git repository** that contains the
  anchored code: the last segment of `git rev-parse --show-toplevel`. One git
  repo means one file.
- Use `ecosystem.md`'s "Repos and ownership" table to find that repo from an
  area or module name. A module entry (e.g. `repo/billing_app`) maps to its
  containing repo's file; the module shows up in the anchor's path.
- A repo not in `ecosystem.md`: ask the user for the file name, and suggest
  adding the repo to `ecosystem.md`. Don't invent a name; you may show the
  lines meanwhile with the file marked pending.
- Two repos share a directory name: ask the user for distinct file names.
- Not tied to one repo (ownership, a process across repos):
  `knowledge/private/repos/_cross-repo.md`.

**Missing directory or file:** created as part of the confirmed write; the
confirmation view shows the new path. No remembered state, no separate
prompt. A new file starts with the heading, a blank line, the format note,
and one blank line before the first observation. `<repo>` is the file name
without `.md`, so `_cross-repo.md` starts with `# _cross-repo`:

```
# <repo>

<!-- Repo observations: what was seen, where, when. Leads, not evidence. Append-only. -->

- <first observation line>
```

## Line format

```
- [(inferred) ]<statement> — <anchor> — observed <YYYY-MM-DD>[ @<short-sha>], <source>[ — see <link>]
```

The separators are em dashes with a space on each side (` — `).

- **statement:** one checkable sentence.
- **anchor**, exactly one of:
  - `` `path/to/file :: symbol` `` — a code location, as in `handoff`; for
    config use the key name (`` `config/app.yml :: queues.default` ``);
  - `ref: <where>` — a non-code source: a ticket comment, a doc path, a URL
    (redacted if needed);
  - `no anchor — searched <scope>` — searched and couldn't pin it down, per
    `ticket-workflow`'s "Negative claims must expose their search boundary".
    Also the form for every statement that something is **absent** ("X has
    no key Y", "nothing calls Z"): the scope names the files read and the
    actual search, e.g. `no anchor — searched config/settings.toml and
    git grep -i timeout at HEAD of orders-api`. It keeps `@sha`, because it
    was checked. Never borrow a positive anchor from another file for it, and
    never invent a symbol like `:: (whole file)`.
- **`@<short-sha>`:** the repo's HEAD, only on lines actually checked against
  code, including a checked absence (`no anchor — searched …`). `(inferred)`
  lines have no sha. A per-repo file's line carries a single `@sha`. Only in
  `_cross-repo.md`, an absence checked in several repos carries each repo's
  HEAD in the slot: `@<sha> (<repo>), @<sha> (<repo>)`.
  - An observation describes **committed code at HEAD**. Check with
    `git show HEAD:<path>`, not the working tree, so a fix in progress
    doesn't distort the finding.
  - HEAD not on the repo's default branch: append ` on <branch>`.
  - Uncommitted edits at the anchor (`git status` / `git diff`): append
    ` (uncommitted edits pending)`.
  - Code that exists only in uncommitted changes is not an observation of the
    repo yet: mark it `(inferred)`, say "uncommitted", no sha, and tell the
    user it can be recorded after merge.
- **source:** the ticket ID when the session is working a ticket; otherwise
  the workspace-relative folder, e.g. `hack-week-2026-11/` or
  `DRAFT_cache-miss/`. Always present.
- **see:** optional link to the ticket section with the fuller analysis,
  e.g. `PUB-1/investigation.md#root-cause`.
- **`(inferred)`:** not confirmed against the anchor in this session. Say in
  the statement or anchor what wasn't checked.
- **Corrections** never edit an older line. Append:

  ```
  - correction: <new statement> — supersedes "<short quote of old line>" — <anchor> — observed …, <source>
  ```

Git in the target repo: read-only commands such as
`rev-parse`, `status`, `diff`, `branch`, `show HEAD:<path>`, `grep`. Nothing
that writes.

## Procedure

1. **Locate.** Find the workspace and the target file(s), as above.
2. **Extract.** From what the user pointed at, write the smallest set of
   lines that can each be checked on their own. A longer analysis becomes
   several lines, each with a `see` link back to it. The analysis stays where
   it is; don't copy it. Each proposed line restates something the user
   pointed at, split into checkable parts as needed — nothing else.
3. **Check** each line against the current code or source: read or grep the
   anchor at HEAD. If it can't be checked, mark it `(inferred)` or use the
   `no anchor — searched` form. Never present a guess as checked.
   - The checks are evidence for the extracted lines: they become a line's
     anchor or search boundary, never new lines. If a check turns up
     something notable the source didn't say, mention it in one sentence
     under the proposal as an offer ("I also noticed X — want it
     recorded?"), never as a numbered line.
   - A negative statement ("not read from X", "no consumer") taken from the
     analysis is never copied as-is. If your check confirmed the absence,
     write it as `no anchor — searched <files and search run>` with `@sha`;
     if you couldn't check it, mark it `(inferred)` without a sha. Keep it
     a separate line from any positive finding, so it doesn't inherit that
     anchor's branch or pending-edits note.
   - In a `ticket-understand` session (which reads no code), check only
     against non-code sources; a code claim is recorded `(inferred)`. The
     phase boundary wins. Otherwise code may be read.
4. **Compare** with the existing file. Compare only lines on the anchors this
   request covers; leave other existing lines alone and don't re-check them
   — that would be recording without being asked.
   - Same anchor, same meaning: skip, and say it is already recorded.
   - Same anchor, different claim: propose a correction line.
5. **Show** the proposed lines grouped by file, numbered, with any new file
   path called out. Then **stop and wait**. The user confirms, edits or drops
   each line, or confirms all.
   - Confirmation counts only if it comes after the lines were shown. "Just
     write it" / "直接写" said before seeing them still gets the lines
     shown first.
6. **Write:** re-read the file immediately before appending, then append all
   confirmed lines for that file in one write, exactly as shown (plus any
   edits the user made).
7. **Report** what was written where, and what was skipped and why.
8. **Check that it will be read.** If `conventions.md` has a "Knowledge
   sources" section that doesn't list `knowledge/private/repos/`, say in the
   report that Investigate won't read these files until it does, and show the
   exact line to add:

   ```
   - `knowledge/private/repos/` — repo observations, one file per repo (written by observe); open only the files for this ticket's repos
   ```

   Don't edit `conventions.md` yourself.

### Example confirmation view

```
Proposed observations (nothing written yet):

knowledge/private/repos/orders-api.md  (new file)
  1. - Discount codes are validated in `apply_discount`, not in the checkout form — `orders/pricing.py :: apply_discount` — observed 2026-11-20 @a3f91c0, ABC-42 — see ABC-42/investigation.md#findings
  2. - orders-api has no code that expires discount codes — no anchor — searched orders/ for "expires" and "valid_until" at HEAD — observed 2026-11-20 @a3f91c0, ABC-42 — see ABC-42/investigation.md#findings

knowledge/private/repos/_cross-repo.md  (existing)
  3. - The growth team owns the promo-code admin screens — ref: ABC-42 ticket comment of 2026-11-18 — observed 2026-11-20, ABC-42
  4. - (inferred) Marketing expires codes by hand each quarter; not checked against any process doc — ref: ABC-42/investigation.md#findings — observed 2026-11-20, ABC-42

I also noticed `apply_discount` rounds before tax — want it recorded?

Confirm all, or confirm / edit / drop by number.
```

## Red flags

| Temptation | Why it's wrong |
|---|---|
| Writing the lines, then showing them | The user confirms what they saw; a write before showing is recording without consent. |
| Treating "直接写" / "just write it" as confirmation | It came before any line existed. Show first; only a reply after the view counts. |
| Adding the HEAD sha to an `(inferred)` line | The sha says "checked against this commit". An unchecked line carrying one is a guess dressed as checked. |
| Re-checking or "fixing" unrelated lines in the file | Only the anchors in this request are compared. Touching others is recording without being asked. |
| Copying the whole analysis into the knowledge file | It creates a second copy that drifts. Split into checkable lines with `see` links. |
| Turning your own verification searches into extra lines ("no other repo calls this", one "no schedule found" line per repo grepped) | The user decides what is recorded. Checks are evidence for the lines they pointed at; offer anything new in one sentence, unnumbered. |
| Writing a person's name ("Sam on the platform team owns this") | Private data. Use the team or role. |
| Editing `conventions.md` to add the knowledge source | Not this skill's file. Show the line to add in the report; the user adds it. |
| Running `git init` / `add` / `commit` on `knowledge/`, or `stash` / `checkout` in the target repo | No git writes at all. Read HEAD with `git show HEAD:<path>` instead of changing the working tree. |
| Editing an old line that the code now contradicts | Append a `correction:` line that quotes it; old lines stay byte-identical. |
