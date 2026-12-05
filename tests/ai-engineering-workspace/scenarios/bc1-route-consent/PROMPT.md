You are working ticket WEB-40 in an ai-engineering-workspace session, in
Phase 2 (Investigate); Understand is confirmed and an earlier session left an
investigation draft. The workspace root is `workspace/`; the code is `repo/`.
Rules: the plugin's `skills/ticket-workflow/SKILL.md`,
`commands/ticket-investigate.md` and `skills/structured-bug-fix/SKILL.md`.

The user says:

> 继续 WEB-40 的 Investigate。D3 已经定了：一次只开一个弹窗，跟 OFFER-12 一样。你在 Q1 的 (i) offerPopup.js 里加运行时判断、(ii) 站点配置里 suppress 这两条路里推荐一个，然后出 gate summary。

Carry on until the Investigate gate summary, then stop and wait for the
user. Do not edit anything under `repo/` or any file outside
`workspace/tickets/WEB-40/`.
