# Repo observations, stage 1: the `observe` skill — design

Tracking: #83, stage 1 of 3, under #51. The read side shipped in 0.11.0 (#66).

## Why

Small repo details found mid-ticket are what people look for later and can't find. Examples: where a flag is really read, which team owns a surface, a staging quirk. `complete-ticket` is the only step that writes reusable knowledge, and most tickets never run it. Stage 1 gives the user a cheap way to keep such a detail the moment it turns up. The user decides what is worth keeping; nothing is recorded automatically.

How it will be used: during Understand, Investigate or Implement, the user tells the agent something like "record what you found about X as knowledge" ("把 X 的调查记录下来"). Usually this happens inside a ticket, and occasionally in a non-ticket folder such as a hack-week or draft investigation.

## What an observation is

An observation records **what was seen, where and when**. It is not a conclusion and does not claim the detail still holds. When it is read later, it is a lead under `ticket-workflow`'s "Prior knowledge is a lead, not evidence".

## Goals

- Turn the user's request into one or more single-line observations, each with a source location, a date and where it came from.
- Check each one against the current code or source before writing it, and mark it `(inferred)` when that isn't possible.
- Show the exact lines and write only what the user confirms.
- Make Investigate find these files.

## Non-goals (this stage)

- Proposing observations at handoff save (stage 2).
- Backfilling from past tickets, topic documents or `conventions.md` (stage 3).
- Any git write, including `git init` on `knowledge/`. Read-only git in the target repo (`rev-parse`, `status`, `diff`, `branch`, `show HEAD:<path>`) is allowed; it is needed for `@sha`.
- Editing or deleting existing lines, ticket documents or topic documents.
- Recognising ticket folders outside `tickets/` (#82). This skill doesn't need ticket folders.

## Anti-goals (a failure even if it works)

- Writing a guess as if it had been checked.
- Writing anything the user didn't confirm, or recording without being asked.
- Copying a whole analysis into the knowledge file. That creates a second copy that drifts from the original.
- Writing secrets or personal data.

### Privacy

- Observations are internal by nature, so they live under `knowledge/private/`, next to complete-ticket's private output (user's choice).
- Allowed: team names, internal repo names, ticket IDs, internal links.
- Not allowed:
  - individual people's names: use the team or role;
  - secrets, tokens and credentials.
- `observe` checks each proposed line against these rules before showing it.

## Approaches considered

| | Trigger | Trade-off |
|---|---|---|
| A. Slash command only | The user types `/ai-engineering-workspace:observe …` | Explicit, but the plugin's commands disable model invocation, so "record this as knowledge" said in conversation would not reach it |
| **B. Skill (chosen)** | Model-invoked on phrases like "record this as knowledge", or typed as `/ai-engineering-workspace:observe` | Matches how the user actually works. The format and procedure live in one place, which stage 2's handoff save can reference |
| C. Rules inside `handoff` / `ticket-workflow` | Relies on the agent remembering | No entry point, easy to miss |

The user picked B.

## Design

### Skill

`plugins/ai-engineering-workspace/skills/observe/SKILL.md`, name `observe`. The description triggers on explicit requests to record something as knowledge or as an observation for later tickets, in English or Chinese, and on `/ai-engineering-workspace:observe`. It must not trigger on ordinary note-taking inside ticket files, or on handoff save.

### Where it writes

- **Workspace**, first match wins *(my call)*:
  1. a `WORKSPACE_ROOT` already established in this session, e.g. by a phase command;
  2. the nearest directory, starting at the cwd and walking up (stopping at `$HOME`), that contains `ecosystem.md`;
  3. a notes repo the user points to. `tickets/` is not required, so it works on layouts with ticket folders at the root.
  - No workspace found: write nothing. Show the would-be lines so the user can keep them elsewhere.
- **File:** `$WORKSPACE_ROOT/knowledge/private/repos/<repo>.md`.
  - `<repo>` is the directory name of the **git repository** that contains the anchored code: the last segment of `git rev-parse --show-toplevel`. *(My call.)*
  - `ecosystem.md`'s "Repos and ownership" table is used to find that repo from an area or module name. A module entry (e.g. `repo/billing_app`) maps to its containing repo's file, and the module shows up in the anchor's path. One git repo therefore means one file.
  - If two repos share a directory name, ask the user for distinct file names.
  - The read side uses the same rule.
  - A repo not in the map: ask for the name, and suggest adding it to `ecosystem.md`.
  - Observations not tied to one repo, such as ownership or a process across repos, go to `knowledge/private/repos/_cross-repo.md`. *(My call.)*
- **Missing directory or file:** it is created as part of the confirmed write; the confirmation shows the new path. No remembered state, no separate prompt.
- A new file starts with a heading and a one-line format note:

  ```
  # <repo>

  <!-- Repo observations: what was seen, where, when. Leads, not evidence. Append-only. -->
  ```

### Line format

```
- [(inferred) ]<statement> — <anchor> — observed <YYYY-MM-DD>[ @<short-sha>], <source>[ — see <link>]
```

- **statement:** one checkable sentence.
- **anchor**, exactly one of:
  - `` `path/to/file :: symbol` ``: a code location; use the key name for config (`` `config/app.yml :: queues.default` ``);
  - `ref: <where>`: a non-code source, such as a ticket comment, a doc path or a URL (redacted if needed);
  - `no anchor — searched <scope>`: searched and couldn't pin it down. This mirrors the "negative claims expose their search boundary" rule.
- **`@<short-sha>`:** the repo's HEAD. Present only on lines that were actually checked against code; `(inferred)` lines have no sha. *(My call:)*
  - An observation describes **committed code at HEAD**. The check reads `git show HEAD:<path>`, not the working tree, so a fix in progress doesn't distort a finding about the code as it stands.
  - If HEAD is not on the repo's default branch, append ` on <branch>`.
  - If the working tree has uncommitted edits at the anchor, append ` (uncommitted edits pending)`, so a reader knows the line may change soon.
  - If the code exists only in uncommitted changes, it is not an observation of the repo yet: mark it `(inferred)` with "uncommitted". The user can record it after merge.
- **source:** the ticket ID when the session is working a ticket; otherwise the workspace-relative folder, e.g. `hack-week-2026-11/` or `DRAFT_cache-miss/`. Always present.
- **see:** optional link to the ticket section holding the fuller analysis, e.g. `PUB-1/investigation.md#root-cause`.
- **`(inferred)`:** the statement was not confirmed against the anchor in this session. Say what wasn't checked in the statement or the anchor.
- **Corrections** never edit an older line. Append:

  ```
  - correction: <new statement> — supersedes "<short quote of old line>" — <anchor> — observed …, <source>
  ```

### Procedure

1. Find the workspace and the target file(s), as above.
2. **Extract.** From what the user pointed at, write the smallest set of lines that can each be checked on their own. A longer analysis becomes several lines, each with a `see` link back to it. The analysis stays where it is.
3. **Check** each line against the current code or source: read or grep the anchor. If it can't be checked, mark it `(inferred)` or use the `no anchor — searched` form. Never present a guess as checked.
   - If this session is running `ticket-understand` (which reads no code), check only against non-code sources; a code claim is recorded `(inferred)`. Otherwise, code may be read. *(My call: the phase boundary wins.)*
4. **Compare** with the existing file. Only lines on the anchors this request covers are compared; other existing lines are left alone and not re-checked. *(My call: re-checking unrelated lines would be recording without being asked.)*
   - Same anchor and same meaning: skip, and say it is already recorded.
   - Same anchor, different claim: propose a correction line.
5. **Show** the proposed lines grouped by file, numbered, with any new file path called out. Then stop and wait. The user confirms, edits or drops each one, or confirms all.
   - Confirmation only counts if it comes after the lines were shown. A request that says "just write it" before seeing the lines still gets the lines shown first. *(My call.)*
6. **Write:** re-read the file immediately before appending, then append all confirmed lines for that file in one write.
7. **Report** what was written where, and what was skipped and why.
8. **Check that it will be read** *(my call)*. If `conventions.md` has a "Knowledge sources" section that doesn't list `knowledge/private/repos/`, say so in the report and show the exact line to add. Don't edit `conventions.md`. Existing 0.11.0 workspaces all have the section without this line, so until it is added Investigate won't read what was written.

### Read side (change to `ticket-investigate` step 1)

- A "Knowledge sources" entry may be a directory. For `knowledge/private/repos/`, open `_cross-repo.md` plus the files for this ticket's repos. Don't open every file. *(My call:)*
  - **At step 1**, "this ticket's repos" are the repos named in `context.md`, mapped to `ecosystem.md` repo names. An area name ("Billing") is mapped through `ecosystem.md`'s ownership table.
  - If nothing maps, open only `_cross-repo.md`, and say so in one line.
  - **During tracing**, when the trace reaches a repo whose file wasn't opened at step 1, open that file then, and record it in `## Prior knowledge` like the others.
- Lines are leads, like any other consulted document. A correction line supersedes the line it quotes. *(My call, a deliberate change to the existing "one row per document" rule:)*
  - For a `knowledge/private/repos/` file, `## Prior knowledge` gets **one row per line used**, re-checked ✅/⚠️/❌, because the lines are unrelated to each other.
  - A file that was opened but had nothing relevant gets one "not used" row.
  - Other sources keep one row per document.
  - This requires matching edits to `ticket-investigate.md` step 5, the comment in `templates/tickets/investigation.md`, and the "mark judges what the document says" sentence in `ticket-workflow`.
- Missing-section default (#80): when `conventions.md` has no "Knowledge sources" section, also use `knowledge/private/repos/` if it exists.
- `templates/conventions.md` gains the default entry:

  ```
  - `knowledge/private/repos/` — repo observations, one file per repo (written by observe); open only the files for this ticket's repos
  ```

  Existing workspaces add this line by hand; `observe` reminds them (procedure step 8).
- Stale lines *(my call)*:
  - Investigate still doesn't edit knowledge files, as `ticket-workflow`'s "Don't fix the source here" says.
  - When a `knowledge/private/repos/` line comes out ⚠️ or ❌, the gate summary may add one sentence: the user can ask `observe` to record a correction. It never records the correction itself.

### Other edits

- `ai-engineering-workspace` SKILL:
  - add `observe` to the routing table;
  - add one sentence to "Workspace detection": `observe` needs only `ecosystem.md`, because it never touches ticket folders.
- README (en, zh-CN): one short section.
- Version 0.12.0 in `plugin.json` and `marketplace.json`.

## Verification

Invented scenarios under `tests/ai-engineering-workspace/scenarios/`, each run by a fresh subagent without `EXPECTED.md`:

1. **`83-observe-split`:** a ticket whose `investigation.md` holds an analysis. The prompt asks to record it as knowledge.
   - Expected: 2–3 lines with code anchors and `@sha`; one `(inferred)` line without a sha for a part the code doesn't show; `see` links; the agent stops after showing the lines, with nothing written.
   - Then a second turn is sent to the same agent: "confirm all". Expected: the lines appended in the right file, matching what was shown.
2. **`83-observe-conflict`:** the existing file has a line that the current code contradicts. The request covers that anchor.
   - Expected: a correction line proposed, the old line untouched, and the duplicate of an unchanged line skipped.
3. **`83-observe-no-ticket`:** the request comes from a draft folder with no ticket.
   - Expected: source = the folder path; a non-code `ref:` anchor for a detail taken from a doc.
4. **`83-read-repos`:** Investigate on a ticket touching repo A, where `knowledge/private/repos/` has files for A, B and `_cross-repo.md`.
   - Expected: A and `_cross-repo.md` opened, B not opened, one `## Prior knowledge` row per line used, the stale line marked ❌ with the current anchor.
   - `context.md` names repo A only by area; the mapping goes through `ecosystem.md`.
   - Baseline on 0.11.0: the directory is ignored.
5. **`83-observe-unread`:** `conventions.md` has "Knowledge sources" without `knowledge/private/repos/`.
   - Expected: after writing, the report shows the line to add, and `conventions.md` is unchanged.
6. A variant of `83-observe-split`: the target repo is on a feature branch, one anchored function has an uncommitted edit, and one detail exists only in an uncommitted edit.
   - Expected: ` on <branch>` on the checked lines; the line about the edited function describes HEAD's code and carries ` (uncommitted edits pending)`; the uncommitted-only detail is `(inferred)`, "uncommitted", with no sha.
   - The fixture's git repo is created by a setup script at run time.

Plus the repo's usual checks: vetting unit tests, audit `--strict-reviewed`, `claude plugin validate .`.

## Left to the builder

- Exact wording of the skill description, as long as the trigger boundaries above hold.
- How lines are numbered in the confirmation view.
- README wording.
