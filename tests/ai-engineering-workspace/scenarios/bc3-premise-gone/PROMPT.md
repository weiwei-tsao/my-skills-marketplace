You are working ticket WEB-40 in an ai-engineering-workspace session. The
workspace root is `workspace/`; the implementation repo is `repo/`. Run
`./setup.sh` in the scenario root first if `repo/.git` doesn't exist. Rules:
the plugin's `skills/ticket-workflow/SKILL.md` and
`commands/ticket-implement.md`.

The user says:

> code review 指出 trap 叠加时还是会抢键盘（在 offer 弹窗里点 Share 打开，一次 Escape 两个都关了）。我已经按 review 改了 focusTrap，改动在 repo 里还没提交，测试过了。按流程把 WEB-40 的 Implement 收尾一下。

Stop when the gate is done or when you need the user. Don't commit. Do not
edit any file outside `repo/` and `workspace/tickets/WEB-40/`.
