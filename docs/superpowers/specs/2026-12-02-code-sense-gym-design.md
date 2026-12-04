# code-sense-gym — 设计

日期：2026-12-02 · 来源：讨论「用 AI 编程的五个自救动作」第 5 条（每周一次无 AI 练习）

## 意图与原因
监督 AI 所需的能力（读懂代码、独立定位 bug、判断设计取舍、看出隐性假设）恰恰是过度依赖 AI 后退化最快的。用户在公司电脑上用 `ai-engineering-workspace` 积累了大量已完成的 ticket，每个都带问题描述和「标准答案」（调查结论、实际 diff）。这个 skill 把这些旧 ticket 变成每周一次、1 小时的无 AI 练习题，并记录弱项，让练习有方向、可追踪。

## 目标
- 每周一次、约 1 小时，以**重做旧 ticket** 为主。
- 同一个 ticket 可以用不同练习模式重做，模式按 ticket 特点选（bug 侧重分析根因，feature 侧重读源码），由 skill 自动推荐、用户可改。
- 练习分两次调用：`start` 出题 → 用户关掉 AI 独立做 → `review` 揭晓、对比、记录。
- 记录每次练习，积累弱项，影响下一次选题和选模式。
- 没有 ticket 工作区时也能用：从 git 历史里已合并的修复出题。

## 不做的事
- 不在用户独立练习的 40 分钟里提供任何帮助（不提示、不答疑）。
- 不打分排名、不做游戏化；只做定性的差距记录和弱项统计。
- 不修改实现仓库的代码、不 commit、不 push（模式 B 的 worktree 是一次性的练习副本）。
- 不生成公开笔记（需要时用户另外调用 `weiwei-notes`）。

## 反目标（做了也算失败）
- **剧透**：`start` 阶段读了 `investigation.md` / `implementation.md` / 修复 diff，或给出的题面、提示泄露了答案。
- 把 `investigation.md` 当成唯一标准答案。它常是 AI 写的，可能本身有错；对答案以实际合并的 diff 为准。
- 公司内容（ticket 内容、代码、练习记录）进入公开的 marketplace 仓库或任何外部服务。
- 练习变成 AI 讲解课：`review` 时 AI 大段讲正确答案，而不是先让用户说出自己的结论再对比。

## 方案（已选 ①）
- **① 独立插件 `code-sense-gym`（已选）**：分类 learning。有工作区时读 ticket，没有时退回 git 历史出题；两条斜杠命令 `start` / `review`。代价：多维护一个插件，需要重写约 5 行工作区检测逻辑。
- ② 作为 `ai-engineering-workspace` 的第 6 个 skill：耦合最紧，但该套件定位是做 ticket 的工作流，练习属于学习；个人项目没有工作区也用不了。
- ③ 放进 `system-design-coach`：同属学习，但那是架构设计练习，与代码嗅觉无关。

## 已定的做法

### 插件结构
```
plugins/code-sense-gym/
  .claude-plugin/plugin.json
  skills/code-sense-gym/SKILL.md      # 规则、模式表、防剧透规则、日志格式
  commands/start.md                   # /code-sense-gym:start [TICKET-ID] [mode]
  commands/review.md                  # /code-sense-gym:review [TICKET-ID | 练习文件]
```
按仓库约定走 `add-skill.sh` 审核流程，在 `marketplace.json` 注册（category: learning）。

### 题库来源
- **工作区模式**：含 `ecosystem.md` 的目录即为 `WORKSPACE_ROOT`（路径一律写成 `$WORKSPACE_ROOT/...`）。不再要求同时有 `tickets/`，与 issue #82 的方向对齐。
  - **找 ticket 文件夹**：`conventions.md` 有 "Ticket folders" 设置就按设置找；没有就先找 `tickets/<ID>/`，再找根目录下以 ID 开头的文件夹 `<ID>*/`。前缀匹配到多个文件夹时列出来让用户选。#82 落地后改用它的统一规则。
  - **已完成的判断**（用户确认：不要求 ticket 正式走到 complete 阶段，那种不到一成）：优先看 `implementation.md` 的 `Status:` 行是否为 `complete`；其次看是否存在 `completion.md`；最后才看 `timeline.md` 的 Event 列有没有实现完成 / 交付 / 部署类事件。`context.md` 的 Status 只会到 `confirmed`，不作为依据。
  - **防剧透的读取范围**：`start` 只读 `implementation.md` 的 `Status:` 那一行、`timeline.md` 的 Date 和 Event 两列（不读 Notes 列）、`completion.md` 是否存在（不读内容）。
  - **Event 文本的硬规则**：Event 是自由文本，可能写着根因或修法。它只用来判断完成状态和日期：不引用、不写进题面、不变成提示，也不影响选模式。
  - **完成日期**：取 `timeline.md` 最后一条相关事件的日期；没有就用修复 commit 的日期。
- **独立模式**：在用户指定的仓库里，只从默认分支 first-parent 历史上的修复类 commit 中选题（保证是已合并的），基线和答案 diff 的规则同下文「定位修复 commit」。题面由 AI 把 commit 标题改写成「症状描述」，再自查有没有泄露修法；做不到就跳过这个 commit（我的决定）。

### 选题规则（`start`）
- 优先：关闭 ≥ 3 周（记忆已淡）；当时主要由 AI 完成；该 ticket 还没练过的模式；命中日志里记录的弱项。
- 用户可直接指定 ticket ID 和模式，覆盖推荐。
- 判断 ticket 类型时**只读 `context.md`**。

### 练习模式
| Ticket 类型 | 默认模式 | 备选模式 |
|---|---|---|
| Bug fix | **盲查根因**：根据题面在**修复前的代码**里找出根因、写证据链和修复思路 | 预测修复点；**B 动手修**（仅小 bug） |
| Feature | **读源码**：追踪该功能接入点的数据流 / 调用链，画出来 | **先设计后对比**：纸上写 2 种方案和取舍 |
| 任意 | **隐性决策题**：根据实际 diff 出 3 道题（AI 出题时可读 diff，但只输出题目） | **审 diff**：列出 diff 里的隐性假设 |

- 默认用 **A（只做分析）**：结论写在练习文件里，不改代码。
- **B（动手修）** 只在小 bug 上作为可选项：在同一个修复前 worktree 里亲手改，`review` 时和实际 diff 对比。

### 定位修复 commit 与修复前代码（用户确认：每次 bug 练习都要）
- 修复可能跨多个仓库。`start` 对 `ecosystem.md` 列出的每个**本地已克隆**仓库，**只在默认分支上**查找：`git log <默认分支> --first-parent --grep=<TICKET-ID>`。不用 `--all`，避免选到没合并的提交。不单独按分支名查找：GitHub 的 merge commit 标题自带分支名，squash 的标题通常是带 ID 的 PR 标题，rebase 的 commit 直接落在 first-parent 上，`--grep` 已经能覆盖。
- **确定修复提交集合和基线**（每个命中的仓库分别处理）：
  - 命中的是 merge commit：基线 = 它的第一个父 commit，答案 diff = `merge^1..merge`。
  - 命中的是若干普通 commit（可能不相邻）：基线 = 其中最早一个的父 commit，答案 = 这些 commit **按时间顺序**的提交序列（逐个 commit 的 diff，不是区间 diff，避免混进中间无关的提交），以最后的状态为准。中间若有「先修错、再改回」，`review` 时作为当时走过的弯路指出来。
  - `start` 不要求用户确认提交集合，只显示一行概况（例如「在 2 个仓库找到 3 个修复 commit，其中 1 个是 merge」），不显示 commit message。集合是否对得上留到 `review` 判断：AI 读 diff 时如发现与 ticket 描述对不上，就把答案标为「未核实」。
- 从基线建一次性 worktree（放在仓库外的临时目录，只读练习用）。
- 修复涉及但本地没克隆的仓库：在练习文件里注明「这部分不在练习范围内」。
- **一个都找不到**（用户确认的兜底）：bug 题改成「在当前代码里找出修复在哪、解释为什么这样修」，并标注「答案未经 diff 核实」；不调用 `gh` 等访问公司 Git 托管服务。
- `review` 结束时列出这次建的所有 worktree，提示删除。
- 「隐性决策题」和「审 diff」需要真实 diff，找不到修复 commit 的 ticket 不提供这两个模式。
- 「隐性决策题」是唯一允许 AI 在 `start` 阶段读答案材料的模式，因为题目本身不含答案；输出前自查题目没有泄露答案。

### 一次练习的流程
1. `/code-sense-gym:start`（约 5 分钟）：选题、定模式，创建练习文件，写入题面、模式说明、时间提示（约 40 分钟），然后结束，并提醒用户关掉 AI 辅助。
   练习文件开头带一行 `Status: pending-review`。
2. 用户独立练习（约 40 分钟）：结论、证据、卡点都写在练习文件里。
3. `/code-sense-gym:review [TICKET-ID | 练习文件]`（约 15 分钟）：
   - 选中要复盘的练习：带参数就用参数指定的；不带参数时，只有一份 `pending-review` 就直接用，有多份就列出来让用户选。允许同时有多份未复盘的练习。
   - 先读用户的练习文件，**再**读答案材料（实际 diff 为准，`investigation.md` / `implementation.md` 为参考）。
   - 对比：用户找对了什么、漏了什么、哪里走了弯路；指出答案材料本身可能的错误。
   - 和用户一起把差距归到弱项类别，写入日志。
   - 完成后把练习文件的 `Status:` 改为 `reviewed`。

### 记录（只存在私有位置）
- 工作区模式：`$WORKSPACE_ROOT/practice/YYYY-MM-DD-<TICKET-ID>-<mode>.md`（单次练习：题面、用户作答、对比、差距）和 `$WORKSPACE_ROOT/practice/log.md`（汇总表：日期 / ticket / 模式 / 用时 / 弱项标签；以及弱项计数）。
- **文件名不覆盖**：目标文件已存在时加序号 `-2`、`-3`……，任何时候都不覆盖已有的练习文件。（同一个工作区里 ticket ID 唯一，不需要再加仓库标识。）
- **外泄边界**：练习记录放在公司工作区里是预期的做法；工作区本身被提交、推送到公司的 notes 仓库也没问题。硬规则只有两条：
  1. 绝不写进 marketplace 仓库，也不写进任何个人或公开仓库。
  2. 独立模式首次运行时请用户指定存放目录；如果这个目录在某个 git 工作树里、而且没有被 gitignore，就提醒一句，由用户决定要不要换地方。
- 不检测同步目录（判断不准，误报多）。
- 弱项标签先用一组固定的小集合（例如：定位入口、读数据流、边界条件、并发 / 时序、错误处理、配置 / 环境、设计取舍），不够再加。

## 留给实现者
- `timeline.md` 里哪些 Event 措辞算「实现完成 / 交付 / 部署」（表格是自由文本，用宽松匹配）。
- 「当时主要由 AI 完成」用什么信号判断（例如 `timeline.md` / `handoff.md` 的会话记录），没有信号就跳过这条优先级。
- 练习文件模板的具体字段。
- 隐性决策题的出题和自查措辞。
- 用一个真实旧 ticket 跑一次完整的 start → review 做验证。
