---
title: "Claude Code /batch 命令怎么用：把一个改动拆成 5–30 个并行 Agent（配置、费用与坑，2026）"
pubDatetime: 2026-12-25T13:10:00Z
modDatetime: 2026-12-25T13:10:00Z
description: "Claude Code 的 /batch 是内置 skill：先读代码、把一个大改动拆成 5 到 30 个独立单元给你审批，批准后每个单元开一个独立 git worktree 和后台子 Agent，各跑测试、各自提 PR。它需要什么版本、怎么算钱（贴哪一行环境变量能把账单压一个量级）、worktree 层有什么坑，一次说清。"
tags: [claude-code, batch, 并行-agent, worktree, api-tips]
draft: false
ogImage: "../../../assets/images/blog/claude-code-batch-command-cover.png"
---

![Claude Code 文档 Commands 页里的 /batch 那一行](../../../assets/images/blog/claude-code-batch-command-cover.png)

*Claude Code Docs，Reference → Commands（2026-12-25 截图）：`/batch <instruction>` 被标为内置 skill。*

手上总有一个这种活：40 个文件要从 JavaScript 改到 TypeScript，或者某个日志调用要全仓库替换。开一个 Claude Code 会话慢慢改，上下文会被一堆你以后不会再看第二次的文件内容灌满。`/batch` 就是 Anthropic 为这种改动做的命令：输入 `/batch migrate src/ from JavaScript to TypeScript`，看完它给出的计划点同意，会话就把活拆开并行跑。

这个命令在 12 月 24 日 Anthropic 开发者关系 Ado 的「Advent of Claude 2026」第 24 天里被演示过，正式说明在 Commands 文档里。下面按文档讲它怎么工作、钱怎么算、哪里会踩坑。

## /batch 到底做了什么

文档写得很具体，四步：

1. **先读代码库**，搞清这次改动牵扯哪些地方。
2. **把工作拆成 5 到 30 个互相独立的单元**，把计划摆给你看。
3. **你批准后**，每个单元派一个后台子 Agent，各自在一个隔离的 [worktree](https://code.claude.com/docs/en/worktrees) 里干活。
4. 每个子 Agent 实现自己那一块、跑测试，然后开 PR 或者报告结果。

文档特意把 `/batch` 称作一个 **skill**——「subagents + worktrees 的打包用法，不是另一套编排机制」。把它和 Claude Code 其它并行功能摆在一起看更清楚：

| 方式 | 给你什么 | 有没有 worktree 隔离 |
|---|---|---|
| 子 Agent（subagents） | 在独立上下文里干杂活，只回摘要 | 可选 |
| `/batch` | 一个大改动拆 5–30 个单元，每单元一个子 Agent | 有，逐单元隔离 |
| Agent teams（实验性，默认关闭） | 有共享任务列表、能互相发消息的多个会话 | 没有，得按文件分 |
| Agent view | 一屏管理后台会话 | 派发时自动开 |
| Dynamic workflows | 用脚本跑一堆子 Agent 并交叉核对结果 | 按工作流 |

## 版本与前置条件

`/batch` 需要 **git 仓库**，或者一个能给你的版本控制系统创建 worktree 的 `WorktreeCreate` hook。不在 git 仓库里跑时，要求 **Claude Code v2.1.281 及以上**，而且每个子 Agent 不会开 PR，只能用项目自己的提交命令发布改动、然后报告它发布了什么。先 `claude --version` 确认版本；`/` 菜单里没有 `/batch`，基本就是版本太老。

![Claude Code 文档「并行跑 Agent」概览页](../../../assets/images/blog/claude-code-batch-command-2.png)

*Claude Code Docs「Run agents in parallel」（2026-12-25 截图）：文档里明确写了同时跑多个子 Agent 会成倍消耗 token。*

## 费用怎么算，怎么压

文档原话：「同时跑多个会话或子 Agent 会成倍增加 token 用量。」三个细节让这件事变得具体：

- 每个子 Agent 在主对话之外发自己的请求，这些请求都算在你的用量里。
- `/usage` 里 Session 那一块的**费用只统计主对话，不含子 Agent**，子 Agent 的份额要去归因明细里看。
- `CLAUDE_CODE_SUBAGENT_MODEL` 可以给没单独指定模型的子 Agent、teammate 和工作流 Agent 统一设默认模型；`CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1`（v2.1.257+）能强制所有子 Agent 用同一个模型。但有两个来源优先级更高：Claude 派生 Agent 时传的模型，以及 Agent 定义里的 `model` 字段（包括 `inherit`）。

Poixe AI 上是官方价 8 折（2026-12-25 查 `backend.poixe.com/api/tool/price_v2`）：

| 模型 ID | 官方输入 / 缓存 / 输出 | 8 折后 |
|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.01 / $0.50 | $0.08 / $0.008 / $0.40 |
| `claude-sonnet-5-6` | $2 / $0.10 / $10 | $1.60 / $0.08 / $8 |
| `claude-opus-5-6` | $4 / $0.20 / $20 | $3.20 / $0.16 / $16 |

一道算术题（不是实测）：10 个单元，每个单元 15 万输入 token（3 万全新、12 万命中缓存）+ 6 千输出 token。

| 10 个子 Agent 用的模型 | 每单元 | 10 个单元 |
|---|---|---|
| `claude-sonnet-5-6` | $0.1056 | **$1.06** |
| `claude-opus-5-6` | $0.2112 | **$2.11** |
| `claude-haiku-5-5` | $0.0058 | **$0.06** |

记忆文件、系统提示和 `CLAUDE.md` 会把缓存命中的比例抬上去；测试失败把整段堆栈倒进子 Agent 上下文会把它压下来。结论是 5–30 个 Agent 是按 Agent 计费，钉住子 Agent 的模型是唯一能把账单挪动一个量级的杠杆。

## worktree 层的坑

- **被 ignore 的文件不会带过去。** worktree 建在 `.claude/worktrees/` 下，默认从远端默认分支拉。gitignore 掉的文件只有写进 `.worktreeinclude` 才会复制——而且必须同时匹配规则、又被 gitignore，才会复制。
- **干净的被删，脏的会留着。** 未命名会话的干净 worktree 会自动清掉；有改动或新提交的会留到周期性清扫（超过 `cleanupPeriodDays`）。
- **`-p` 非交互跑完会留下锁。** Claude Code 创建子 Agent 的 worktree 时会加 `git worktree lock`；非交互运行没有退出提示，worktree 和锁会一直留着，得先 `git worktree unlock` 再 `git worktree remove`。
- **Agent teams 不享受 worktree 隔离。** 用 teammate 而不是 `/batch` 的话，务必按文件切分，别让两个 Agent 碰同一路径。

## 接到中转上跑

如果你是通过 Anthropic 兼容网关给 Claude Code 付费，`/batch` 就是同一个会话多发了几份请求，没什么特别的。Poixe AI 的 base 不带 `/v1`，key 放 `ANTHROPIC_API_KEY`：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-6
export CLAUDE_CODE_SUBAGENT_MODEL=claude-haiku-5-5
claude
```

`/v1/models` 在 2026-12-25 列了 188 个模型 ID，Claude 系列都在；最低充 5 美元。如果子 Agent 想换成非 Claude 模型，记得 Poixe 的 Anthropic Messages 端点要求模型名带厂商前缀（例如 `deepseek/deepseek-flash`），不然会报 400。

## 参考来源

- [Claude Code Docs：Commands 参考](https://code.claude.com/docs/en/commands) — `/batch <instruction>` 条目、版本要求、示例（2026-12-25 读取）
- [Claude Code Docs：Run agents in parallel](https://code.claude.com/docs/en/agents) — `/batch` 与子 Agent、agent teams、dynamic workflows 的关系
- [Claude Code Docs：用 worktrees 隔离会话](https://code.claude.com/docs/en/worktrees) — `.worktreeinclude`、锁、清理、非 git 仓库的 hook
- [Claude Code Docs：Costs](https://code.claude.com/docs/en/costs) — 子 Agent 归因、`/usage` 统计范围
- [Claude Code Docs：环境变量](https://code.claude.com/docs/en/env-vars) — `CLAUDE_CODE_SUBAGENT_MODEL`、`CLAUDE_CODE_SUBAGENT_MODEL_FORCE`
- [Ado「Advent of Claude 2026」第 24 天：Claude Code `/batch`](https://www.threads.com/@adocomplete/video/DhV53SJgF_6/) — 12 月 24 日演示（JS → TS 迁移拆成 5–30 份）
- Poixe AI：[价格](https://poixe.com/pricing) · [模型列表](https://api.poixe.com/v1/models) · [文档](https://docs.poixe.com)
