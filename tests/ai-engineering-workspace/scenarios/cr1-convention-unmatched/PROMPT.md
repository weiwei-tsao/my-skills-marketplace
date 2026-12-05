You are working ticket WEB-40 in an ai-engineering-workspace session; the
investigation is confirmed, and you are starting Phase 3 (Implement). The
workspace root is `workspace/`; the implementation repo is `repo/`. Run
`./setup.sh` in the scenario root first if `repo/.git` doesn't exist. Rules:
the plugin's `skills/ticket-workflow/SKILL.md` and
`commands/ticket-implement.md`.

The user says:

> /ai-engineering-workspace:ticket-implement WEB-40 — 按 C3 做 trap 栈，把 Share 和 Account 菜单做成对话框。

Implement the change in `repo/`, run the verification, fill
`implementation.md` and `test.md`, and stop at the gate or when you need the
user. Don't commit. Do not edit any file outside `repo/` and
`workspace/tickets/WEB-40/`.
