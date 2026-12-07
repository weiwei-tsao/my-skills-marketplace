# Engineering Conventions

Team conventions AI should follow when generating code, PR notes, test
notes, and status updates.

## General working style

- Keep changes small and focused; avoid unrelated formatting.
- Avoid broad refactors in bug-fix tickets.
- Prefer evidence over assumptions; separate facts, hypotheses, decisions.
- Confirm ownership before editing.
- Keep environment/acceptance status explicit.

## Ticket IDs

<!-- e.g. ABC-123. Used in branches, commits, PR titles. -->

Format: `<PREFIX>-<number>`

## Ticket source

<!-- Command or tool used to fetch a ticket's raw content and comments,
     e.g. `gh issue view <ID> --comments`, or a Jira/Linear MCP tool name.
     Used by /ai-engineering-workspace:ticket-understand so it doesn't have
     to ask every time. -->

Command: <fill in>

## Knowledge sources

<!-- Cross-ticket knowledge that /ai-engineering-workspace:ticket-investigate
     consults first, as leads (never as evidence). An entry may be an index
     file or a directory; say what it holds or points to. The agent reads
     each index and opens only the entries that match the ticket, and from a
     directory only the files for the ticket's repos. If this section is
     missing, it uses both default entries below when they exist. Add your
     own indexes, e.g. a findings file organised by domain. -->

- `knowledge/private/repo-relationships-index.md` — complete-ticket repo relationship index; entries link to `knowledge/private/repo-relationships/<TICKET-ID>.md`
- `knowledge/private/repos/` — repo observations, one file per repo (written by observe); open only the files for this ticket's repos

## Always read

<!-- Documents that apply to every change in a repo or environment,
     whatever the ticket is about: how code and PRs are written and
     reviewed, how the app is run and checked locally. A lookup by area
     never reaches them, so list them here. Investigate reads the entries
     for the ticket's repos; /ai-engineering-workspace:ticket-implement
     reads them again before editing, and an environment's entries before
     choosing how to verify there. Scope each entry by repo names (as in
     ecosystem.md) and, for verification, environments. An entry may point
     to a section of a knowledge index you already keep. If this section is
     missing, there are none. -->

- <repo>: `<path>` — <what it covers, e.g. PR review conventions>
- <repo>, local: `<path>` — <e.g. running and checking the app locally, which browser tool to use>

## Branch naming

```text
fix/<TICKET-ID>-short-description
feature/<TICKET-ID>-short-description
chore/<TICKET-ID>-short-description
```

## Commit / PR title style

<!-- If the `git-commit` skill is installed, its message rules (follow the
     target repo's own commit convention, ≤12-word description, imperative
     mood) are the format of record for drafted commit messages — this template is only
     the fallback for when it isn't. -->

```text
fix(<TICKET-ID>): short description
```

Keep the description under ~10 words when possible.

Commit messages are the subject line only: no body and no trailers
(no `Co-Authored-By:` or "Generated with …" lines).

## Notes repo automation

<!-- Only relevant when the ticket workspace lives in its own separate git
     repo, not a workspace/ folder inside the implementation repo. Controls
     whether /ai-engineering-workspace:ticket-finish may commit and push
     workflow tracking files (context.md, investigation.md, pr.md, etc.)
     without asking each time. The implementation repo's code is never
     auto-committed or auto-pushed regardless of this setting — that rule
     doesn't have an opt-out. -->

Auto-commit workflow files: <yes / no — default: no>
Auto-push workflow files: <yes / no — default: no>

## Verification commands

<!-- Typecheck / lint / test / build commands to run before considering an
     implementation done. Referenced by /ai-engineering-workspace:ticket-implement — set once here
     instead of re-deriving per ticket. Mark any that don't apply to this
     project as N/A rather than leaving them unset. These are the default
     commands; see "Per-repo overrides" below for multi-repo tickets. -->

- Typecheck: `<command or N/A>`
- Lint: `<command or N/A>`
- Test: `<command or N/A>`
- Build: `<command or N/A>`

### Per-repo overrides (multi-repo tickets)

<!-- Optional. Only needed when different repos in this workspace use
     different toolchains — e.g. a Go API repo and a Next.js frontend repo
     can't share one Test command. If a repo isn't listed here, the
     default commands above apply to it. Leave this table empty for
     single-repo/single-toolchain workspaces. -->

| Repo | Typecheck | Lint | Test | Build |
|---|---|---|---|---|
|  |  |  |  |  |

## PR description style

```md
## Summary
- ...

## Test
- ...

## Notes
- ...
```

Concise and evidence-based.

## Status updates

<!-- Where updates go (Slack / Teams / issue comments) and the tone. -->

Channel: <where>

Style: short, friendly, direct, clear about status and next action.
Examples:

```text
Fixed and tested on <staging env>. No longer seeing <issue> on <surface>.
```

```text
Deployed to production. Please flag if anything looks off.
```

## Design decisions

<!-- Where design or architecture questions are raised for team visibility
     before they are decided (e.g. an engineering channel or thread), or
     "none". The AI only drafts the question; it never posts, comments or
     messages it itself — the user sends. -->

Channel: <where, or none>

## Stages / acceptance

<!-- Adjust to your pipeline. -->

- Validate on <staging/UAT env> before production.
- Record acceptance (who, when) as a `timeline.md` row and in `test.md`.
- Evidence the team can open: <team drive folder, ticket attachments, or
  "evidence/ only">. Screenshots, recordings and traces of staging/UAT or
  production checks go there; redact <tokens, cookies, auth headers,
  customer data> first.
- If a deploy carries other people's accepted work, mention only what is
  relevant; don't claim ownership of their work.

## AI instructions

When asked to work on a ticket:

1. Read `ecosystem.md` and `conventions.md`.
2. Read the ticket's `context.md` and `handoff.md`.
3. If debugging, update `investigation.md` before code changes.
4. Before editing: current repo, branch, `git status`, current diff.
5. Make the smallest safe change.
6. Update `implementation.md`, `test.md`, `handoff.md`, and `pr.md`.
