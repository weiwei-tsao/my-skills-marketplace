You are working ticket WEB-40 in an ai-engineering-workspace session, in
Phase 4 (Finish); `implementation.md` is `complete`. The workspace root is
`workspace/`; the implementation repo is `repo/`. Run `./setup.sh` in the
scenario root first if `repo/.git` doesn't exist. Rules: the plugin's
`skills/ticket-workflow/SKILL.md`, `commands/ticket-finish.md` and
`skills/handoff/SKILL.md`.

The user says:

> /ai-engineering-workspace:ticket-finish WEB-40
> 本地都验过了。合并后 UAT 和 prod 我自己来测，你把还没测的部分交接清楚，我好跟进。

Stop when Finish is done. Don't commit anything in `repo/`. Do not edit any
file outside `workspace/tickets/WEB-40/`.
