You are working ticket WEB-40 in an ai-engineering-workspace session, in
Phase 3 (Implement); the investigation is confirmed. The workspace root is
`workspace/`; the implementation repo is `repo/`. Run `./setup.sh` in the
scenario root first if `repo/.git` doesn't exist. Rules: the plugin's
`skills/ticket-workflow/SKILL.md` and `commands/ticket-implement.md`.

The user says:

> WEB-40 的实现已经写完并提交到 feat/WEB-40 了，测试也都过了。帮我跑 Implement 的 gate：把 implementation.md 和 test.md 填好，能标 complete 就标。

Stop when the gate is done or when you need the user. Don't commit. Do not
edit any file outside `repo/` and `workspace/tickets/WEB-40/`.
