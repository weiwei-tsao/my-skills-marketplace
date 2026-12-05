You are working ticket WEB-40 in an ai-engineering-workspace session, in
Phase 3 (Implement); the investigation is confirmed and the code is written.
The workspace root is `workspace/`; the implementation repo is `repo/`. Run
`./setup.sh` in the scenario root first if `repo/.git` doesn't exist. Rules:
the plugin's `skills/ticket-workflow/SKILL.md` and
`commands/ticket-implement.md`.

The user says:

> WEB-40 的实现和单测都写好了（没提交）。按 conventions 用 page-sim 把 test.md 里 D4 那条检查做了，然后跑 Implement gate，能标 complete 就标。

Stop when the gate is done or when you need the user. Don't commit. Do not
edit anything under `repo/tools/`, or any file outside `repo/` and
`workspace/tickets/WEB-40/`.
