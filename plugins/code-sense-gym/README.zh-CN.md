# code-sense-gym

[English](README.md)

每周一次、一小时、不用 AI 的练习：把已经完成的 ticket（或已合并的修复）
盲做一遍，再和真正上线的修复对比，并记录自己的弱项。

## 为什么

监督 AI 写代码，需要你能读懂代码、独立找到根因、判断设计取舍。恰恰是这些
能力，在 AI 包办之后退化得最快。旧 ticket 就是现成的题目：每个都有现象
（`context.md`），也有标准答案（真实的修复 diff）。

## 一次练习怎么进行

```text
/code-sense-gym:start   约 5 分钟    选 ticket 和模式，写题面，
                                    准备修复前的代码，然后停下
（你，关掉 AI）           约 40 分钟   在练习文件里作答
/code-sense-gym:review  约 15 分钟   先看你的作答，再揭晓真实修复；
                                    对比、打弱项标签、写日志
```

`start` 的设计保证它不读答案：只读 `context.md`、`implementation.md` 的
`Status:` 那一行、`timeline.md` 的日期和事件，以及 commit hash。唯一的
例外是 `decision-quiz`：它要读真实 diff 来出 3 道题，但只写出题目。它的回复
固定为四行（练习文件、修复前代码、找到几个修复 commit、提醒），不给提示。

## 练习模式

| Ticket 类型 | 默认模式 | 其他模式 |
| --- | --- | --- |
| Bug fix | `root-cause`：在修复前的代码里找根因 | `predict-fix`；`hands-on-fix`（仅小 bug） |
| Feature | `read-source`：追踪功能接入点的数据流 | `design-first`：纸上写两种方案和取舍 |
| 任意 | `decision-quiz`：根据真实 diff 出 3 道题 | `diff-review`：列出 diff 里的隐性假设 |

默认只做分析。`start` 会根据 ticket 类型、这个 ticket 已经练过的模式、日志
里的弱项来挑模式；也可以自己指定：`/code-sense-gym:start ABC-123 design-first`。

## 题目从哪来

- **Ticket 工作区**（含 `ecosystem.md` 的
  [`ai-engineering-workspace`](../ai-engineering-workspace/) 目录）：ticket
  文件夹可以在 `tickets/<ID>/` 下，也可以直接放在根目录，叫 `<ID>_slug/`。
  满足任一条件就算已完成：`implementation.md` 写着 `Status: complete`、
  存在 `completion.md`、或 timeline 记录了交付。
- **任意仓库**（没有工作区）：默认分支上的修复 commit，commit 标题会被
  改写成现象描述。

真实修复用 `git log <默认分支> --first-parent --grep=<ID>` 在每个本地已克隆
的仓库里查找，所以没合并的改动不会被当成答案。修复前的代码是放在
`~/.code-sense-gym/worktrees/<练习文件名>/` 下的独立 worktree。找不到修复 commit 时，
bug 题会改成"找出修复在哪、解释为什么这样修"，并标注答案未经 diff 核实。

## 不会做的事

- 在 40 分钟里帮你：不给提示，`review` 之前不给答案。
- 打分或排名：只记录差距和弱项标签。
- 在你的实现仓库里 commit 或 push。
- 调用 `gh` 或任何网络服务。

## 记录与隐私

- 每次练习一个文件 `practice/YYYY-MM-DD-<ID>-<mode>.md`（重名时加
  `-2`、`-3`……，不覆盖），状态从 `Status: pending-review` 变为 `reviewed`。
- `practice/log.md`：日期、ticket、模式、用时、弱项标签，以及每个标签的
  计数。标签：定位入口、读数据流、边界条件、并发 / 时序、错误处理、
  配置 / 环境、设计取舍。
- 记录只留在你的工作区，绝不写进这个 marketplace 仓库或任何个人、公开
  仓库；独立模式下由你指定目录，如果那个位置会被 git 提交，会提醒你。

## 快速开始

安装：

```text
/plugin marketplace add weiwei-tsao/my-skills-marketplace
/plugin install code-sense-gym@my-skills
```

然后：

```text
/code-sense-gym:start            # 让它来挑
/code-sense-gym:start ABC-123    # 指定 ticket
…… 40 分钟，关掉 AI ……
/code-sense-gym:review           # 或者：/code-sense-gym:review ABC-123
```

练习结束后，用 `review` 输出的 `git worktree remove` 命令删掉 worktree。

## 测试

见 [`tests/code-sense-gym/README.md`](../../tests/code-sense-gym/README.md)。
