# ai-engineering-workspace

一套给 AI 辅助开发用的 ticket 工具：搭建工作区、分阶段推进 ticket、结构化修 bug、跨会话交接，以及结案时把 ticket 沉淀成知识。

[English](README.md)

## 为什么需要它

AI 编程会话很短，每次都从零开始；而一个工程 ticket 往往要跨好几个会话才能做完。这套工具把会话里的记忆写进文件，让每个 ticket 都成为一个自包含的上下文包：

```text
问题背景 + 代码归属 + 调查证据 + 下一步安全动作
```

新开任何一个会话（Claude Code、Cursor、Codex……）都能直接接手：不会重复调查，不会改错 repo，猜测不会混进事实，测试和验收进度也不会丢。

## 流程

![Ticket 生命周期：workspace-scaffold、四个带门槛的阶段、你的确认，以及每个阶段写入的文件](docs/ticket-lifecycle.png)

可交互版本：[docs/ticket-lifecycle.html](docs/ticket-lifecycle.html)（下载后在本地打开）。

## 包含什么

| Skill | 什么时候用 | 没有 workspace 时 |
| --- | --- | --- |
| `ai-engineering-workspace` | 搭建工作区，或在下面几个 skill 之间选一个 | — |
| `ticket-workflow` | 按四个带门槛的阶段把一个 ticket 从头做到尾 | 阶段相同，靠对话里的确认放行 |
| `structured-bug-fix` | 诊断 bug，尤其是现象和根因不在同一个 repo 或同一层的时候 | 任何 repo 都能用 |
| `handoff` | 会话结束前存档，或恢复上一个会话 | 存到 repo 根目录的 `.handoff/HANDOFF.md` |
| `complete-ticket` | 把做完的 ticket 沉淀成私有记录和可公开的知识 | 只能出草稿 |
| `observe` | 把做 ticket 时发现的小细节记成一条观察，方便以后的 ticket 找到 | 不写任何文件，只展示要保留的行 |

命令（只能由用户调用，模型不能自己触发）：

| 命令 | 作用 |
| --- | --- |
| `/ai-engineering-workspace:workspace-scaffold [path]` | 创建或升级 ticket 工作区 |
| `/ai-engineering-workspace:ask [ID]` | 只读路由：读 ticket 的 `Status:` 字段，告诉你下一步运行哪个命令 |
| `/ai-engineering-workspace:ticket-understand <ID>` | 阶段 1：拉取 ticket 和评论，在碰代码之前确认需求 |
| `/ai-engineering-workspace:ticket-investigate <ID>` | 阶段 2：先查已有知识，再只读调查，追数据流，确认根因和归属 |
| `/ai-engineering-workspace:ticket-implement <ID>` | 阶段 3：做最小的安全改动，然后跑验证命令 |
| `/ai-engineering-workspace:ticket-finish <ID>` | 阶段 4：PR 说明、给实现 repo 的 commit 报告、handoff |

Hook：在 `SessionStart`（启动、resume、clear、compact）时，`scripts/handoff-check.sh` 会在当前目录下找 `tickets/*/handoff.md`（跳过 `tickets/_template/`）和 `.handoff/*.md`。找到了就提醒 agent 先从这些文件恢复上下文，找不到就什么都不输出。

## 阶段门槛

每个阶段都是一个独立命令，所以在你运行下一个命令之前，agent 看不到后面阶段的指令。每道门槛都对应 ticket 文件里一行写死的 `Status:`：

| 文件 | Status | 由谁改 |
| --- | --- | --- |
| `context.md` | `draft` → `confirmed` | 你，确认 agent 对需求的复述之后 |
| `investigation.md` | `draft` → `confirmed` | 你，确认诊断结论之后 |
| `implementation.md` | `draft` → `complete` | agent，所有配置的验证命令都通过（或标为 `N/A`）之后 |

调查阶段会另开一个对抗式 verifier 来审诊断。它只给判定，从不写文件、也不改 `Status:`。它给 PASS 是必要条件，但不够：最后仍然要人来确认。

## 快速开始

从本 marketplace 安装：

```text
/plugin marketplace add weiwei-tsao/my-skills-marketplace
/plugin install ai-engineering-workspace@my-skills
```

搭建工作区（命令会问你有哪些 repo、数据怎么流转、ticket ID 格式、上线前有哪些环境、团队规范，以及工作区放在哪）：

```text
/ai-engineering-workspace:workspace-scaffold
```

开一个 ticket：

```bash
$WORKSPACE_ROOT/scripts/new-ticket.sh ABC-123 "short title"
```

```text
/ai-engineering-workspace:ticket-understand ABC-123
```

之后按 `/ai-engineering-workspace:ask ABC-123` 的建议往下走。

## 工作区结构

一个同时包含 `ecosystem.md` 和 `tickets/` 的目录就是工作区。它常常是一个单独的笔记 repo，而不是代码所在的 repo，所以所有 skill 都通过明确的 `$WORKSPACE_ROOT` 路径访问它。

```text
<workspace>/
  ecosystem.md            有哪些 repo、各自负责什么、请求怎么在它们之间流转
  conventions.md          ticket ID 和来源、知识来源、验证命令、
                          分支/commit/PR 格式、设计问题在哪里讨论
  tickets/_template/      context、investigation、implementation、test、
                          pr、timeline、handoff
  tickets/<ID>/           每个 ticket 一个目录；文件到对应阶段才创建
  scripts/new-ticket.sh   创建 tickets/<ID>/context.md
```

## 基本规则

套件里所有 skill 都遵守：

- 根因和归属没有基本确认之前，不改代码。
- 改之前先看 repo、分支、`git status` 和 diff。
- 改动尽量小，不顺手格式化或重构无关代码。
- 事实（有证据）、假设、决策分开写。
- 跟着证据走，不迎合用户预期的答案；两者冲突时直接说出来。
- 结束会话前一定留下可用的 handoff。
- **实现 repo**：agent 从不运行 `git commit` 或 `git push`，只报告改了哪些文件并给一条建议的 commit message，由你来提交。
- **笔记 repo**：只有 `conventions.md` 的 "Notes repo automation" 字段允许时，agent 才能提交跟踪文件。

## Handoff

handoff 文件用来代替旧会话的历史，所以要保持精简（大约 1,500–2,500 tokens）。各部分按"过期速度"区别对待：

| 部分 | 恢复时怎么处理 |
| --- | --- |
| 代码事实 | 先核实，每条都带 `path :: symbol` 锚点 |
| 决策 | 需求没变就可以信 |
| 进度 | 游标，每次存档都更新 |
| 死胡同 | 只追加，作为"别再试"清单 |

## 已有知识

Investigate 开始时，会先读 `conventions.md` 的 "Knowledge sources" 里列出的跨 ticket 知识索引（默认是 `complete-ticket` 的 `knowledge/private/repo-relationships-index.md`，也可以加上你自己的，比如按领域整理的 findings 文件）。只打开和本 ticket 匹配的条目所指的文档，并且只当作线索、不当作证据：每条在支撑任何结论之前，都要对照当前代码重新核实，然后记在 `investigation.md` 的 `## Prior knowledge` 里，标为 ✅ 已确认、⚠️ 已变化、❌ 已不存在或被推翻，或"未使用"。没有匹配的条目时，用一行说明，然后照常调查。

## 每次改动都适用的规范

有些文档适用于一个 repo 的每次改动，和 ticket 的领域无关：PR 和 review 规范、本地怎么运行和检查、用什么工具。按领域匹配查不到它们，所以要列在 `conventions.md` 的 "Always read" 里，按 repo 或环境限定（只在有 workspace 时生效）。Investigate 会列出它们，当某份规范会影响方案选择或验证设计时提前读；Implement 在编辑之前、选择验证方式之前，都会读原文，并把每条规范记在 `implementation.md` 的 `## Conventions applied` 里。规范决定改到的文件要遵守什么，最小 diff 决定改哪些文件。已有的工作区需要手动加这一节（升级从不修改 `conventions.md`）：

```
## Always read

- <repo>: `knowledge/pr-review-conventions.md` — PR review 规范
- <repo>, local: `knowledge/local-dev.md` — 本地运行和检查
```

一项检查只有在它本来可能失败时才算数。检查"某件事不发生"（比如"Share 打开时弹窗不出现"）要有正向对照：在同一环境、同一触发路径下，没有这个条件时它确实会发生。其他检查可以用已知坏版本或可控输入，证明检查会失败；如果制造坏情况要改动线上或共享状态，就具体说明坏情况会出现什么可观察结果、检查为什么能分辨，这也算数。拿不出这种证据，这项检查就是 `unverified`。已知坏版本在临时副本或临时 worktree 里构造，不会在工作区里丢弃改动来构造，因为工作区里可能有你未提交的修改。`test.md` 把每项检查标为必验（验证某条仍然生效的已确认需求或 Decisions 条目；被取代的决定，其检查保留并注明被取代，不再计入）或可选。必验项失败始终阻止 `complete`。必验项漏测或 `unverified` 也会阻止，除非你明确接受它仍未验证，并留下记录。可选项照实记录，不阻止；如果发现它根本不会失败，就不能当作任何通过证据。必验项如果用的是计划之外的地方的结果（改过的工具副本、换了的环境、范围更窄的检查），不管原因是原检查在那里不可能失败，还是这次拿不到原环境，都要等你同意这个替代才算数。标 `complete` 之前，`implementation.md` 的 `## Requirements implemented` 要列出每条已确认需求和决定的每种情况：当前代码在哪里实现、由哪项必验检查覆盖；没有实现的情况会阻止 `complete`，除非你明确同意延后。只算仍然生效的需求和决定：被新决定取代的旧决定，以新决定为准。延后的情况连同它的必验项一起移出本票。Implement 只在本地验证。原本就计划在合并后由你在 staging、UAT 或生产环境做的验收，记在 `test.md` 的 "Verification by environment" 里，标为待验证，步骤和预期结果按用户操作来写；Finish 会把它们连同各环境通过和失败的项一起带进 handoff 和 PR 说明。它们不阻止 `complete`，本地结果也不会被当成这些环境的结果。已经计划为必验的检查，即使这次跑不了也仍按必验处理；要挪到合并后，需要你同意。每项检查都记录预期结果、实际结果和证据编号；别人需要打开的截图和录屏放到 `conventions.md` 指定的团队位置。Finish 保存交接前会检查引用的每个证据编号都能找到。如果 bug 曾在生产上（只读）复现，生产环境的待测项就是重跑那套复现步骤、预期不再出现，并以原来的复现证据作为修复前的对照；`structured-bug-fix` 写交接时也按这个规则。

## 仓库观察记录

观察记录是一行文字，写明看到了什么、在哪里、什么时候。它只是给以后 ticket 的线索，不是结论，也不保证细节现在仍然成立。直接在对话里说就行（例如"把这个记录下来作为知识：`billing-api` 的重试开关是在 `config/loader` 里读取的"），或者输入 `/ai-engineering-workspace:observe`。`observe` 会先展示拟写入的行，你确认之前不会写任何内容。

确认后的行会追加到 `knowledge/private/repos/<repo>.md`，跨多个 repo 的写到 `knowledge/private/repos/_cross-repo.md`。Investigate 会读本 ticket 涉及的 repo 对应的文件，并把每一行对照当前代码重新核实。已有的工作区需要在 `conventions.md` 的 "Knowledge sources" 里手动加一行：

```
- `knowledge/private/repos/` — repo observations, one file per repo (written by observe); open only the files for this ticket's repos
```

## 结案

`complete-ticket` 产出四份内容：私有的结案记录、私有的 repo 关系笔记、可公开的技术笔记、可公开的系统设计心得。默认是严格模式：根因、归属、实现、测试、PR、验收或部署状态，任何一项没有记录，就停下来列出缺失清单。草稿模式只在你明确要求时才运行，并会标出每一处缺口。

可选搭配（装了就按名字加载）：`weiwei-notes`（脱敏和写作规则）和 `system-design-coach`（设计评审标准）。
