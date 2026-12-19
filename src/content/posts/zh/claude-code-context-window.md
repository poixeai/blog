---
title: "Claude Code 上下文窗口怎么用：/context、自动压缩阈值与 1M 上下文设置（2026）"
pubDatetime: 2026-12-19T01:10:00Z
modDatetime: 2026-12-19T01:10:00Z
description: "Claude Code 的上下文窗口在你打字之前就已经装了不少东西：系统提示、CLAUDE.md、自动记忆、技能描述和 MCP 工具名。本文讲清 /context 看什么、自动压缩阈值怎么算（原生 1M 模型 auto 为 400K，/autocompact 1M 到约 967K 才压）、压缩后哪些内容会回来、哪些模型有 1M，以及在中转站后面窗口对不上时该设哪个环境变量。"
tags: [claude-code, context-window, api-tips, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-context-window-cover.png"
---

![Claude Code 官方文档：Explore the context window 交互模拟器](../../../assets/images/blog/claude-code-context-window-cover.png)

*Claude Code 官方文档「Explore the context window」，2026-12-19 截取：官方做的会话模拟器，按顺序展示什么内容、在什么时候进入上下文，每次读文件又加多少 Token。*

搜「Claude Code 上下文窗口」的人，多半是在撞上 `Context limit reached · /compact or /clear to continue` 之前或之后。上下文窗口装着 Claude 对这个会话的全部认知：你的指令、它读过的文件、它自己的回答，还有很多根本不会出现在终端里的内容。它在你发出第一条消息之前就开始装了；而且 2026 年的默认值变了：最新 Claude 模型窗口是 100 万 Token，但 Claude Code 默认在 40 万左右就自动压缩，除非你自己改。

## 打字之前，窗口里已经有什么

官方文档给了一份典型会话的示意数字：

| 首次提示之前就加载的内容 | 示意 Token 数 |
|---|---:|
| 系统提示（System prompt） | 4,200 |
| 自动记忆（`MEMORY.md`） | 680 |
| 环境信息 | 280 |
| MCP 工具名 | 120 |
| 技能描述（Skills） | 450 |
| `~/.claude/CLAUDE.md` | 320 |
| 项目 `CLAUDE.md` | 1,800 |
| 你的第一条提示 | 45 |

`AGENTS.md` 可以代替 `CLAUDE.md` 加载，output style 或 `--append-system-prompt` 还会再往上加。之后每次读文件、命中带路径规则的说明、hook 的输出，都记进同一个窗口；subagent 用独立的窗口干活，只把摘要带回来。文档示例里，`/compact` 之前是 22,225 Token，压缩后是 10,195——「打字之前」那几行保留下来，对话被压成一段 1,725 Token 的摘要。

## 看自己这个会话

敲 `/context` 会按类别给出实时占用和优化建议，还能看到实际加载了哪些 `CLAUDE.md` 和自动记忆文件。全屏模式下 `/context all` 能看到逐文件列表；`/memory` 可直接编辑那些文件；`/autocompact` 不带参数则会显示当前会话的自动压缩窗口。

## 自动压缩：现在的 auto 是多少

自动压缩窗口（auto-compact window）指的是上下文装到多满时，Claude Code 会把对话压缩成摘要。如果你不设置，它就在模型的上下文上限压缩——但文档列了几个例外：

- **原生 1M 的当前模型**（Fable 系列、Sonnet 5 及以后、Haiku 5.5、Opus 4.7 及以后）默认用 `auto`，也就是 **400K**，实际在约 **367K** 时触发压缩。
- 想跑满：`/autocompact 1M` 把窗口提到 1M，压缩发生在约 **967K**。
- Sonnet 4.6 和 Opus 4.6 不开扩展上下文时，在 **200K** 边界压缩。
- 设置了 `CLAUDE_CODE_DISABLE_1M_CONTEXT=1` 时，原本默认 1M 的模型按 200K 对待，也在该边界压缩。

![Claude Code 官方文档：Compaction near 400K on a 1M model](../../../assets/images/blog/claude-code-context-window-2.png)

*Claude Code 官方文档 Model configuration，2026-12-19 截取：原生 1M 模型的 `auto` 窗口是 400K，`/autocompact 1M` 是退出 auto 的方式。*

设置窗口有五个入口，优先级从低到高：当前模型用 `/autocompact 500k`（记在该模型的 `modelSettings` 里）；`~/.claude/settings.json` 里写 `"autoCompactWindow": 200000` 对全部模型生效；单次启动加 `--autocompact 500k`；脚本里用 `CLAUDE_CODE_AUTO_COMPACT_WINDOW=200000` 环境变量；以及为单个 subagent 单独设置。取值支持纯 Token 数、`k`/`M` 后缀，或者 100 到 1000 的裸数字（表示千）——所以 `/autocompact 200` 是 200,000，但 `CLAUDE_CODE_AUTO_COMPACT_WINDOW=200` 会被当成 200 Token。无论哪种方式，窗口都不会超过模型自身的上下文上限；`/autocompact auto` 可以恢复调优后的默认值。

## 压缩之后什么能回来

压缩会把整段对话替换成结构化摘要，文档列了各机制的恢复情况：

| 机制 | 压缩之后 |
|---|---|
| 系统提示和 output style | 都继续生效 |
| 项目根 `CLAUDE.md`、无路径规则、自动记忆 | 从磁盘重新加载 |
| 技能描述 | 重新构建并加载（v2.1.304+） |
| plan 模式下写的计划 | 从磁盘重新加载 |
| Git 状态快照 | 如果会话开始时带快照，会重新读一份 |
| 带路径的规则、子目录 `CLAUDE.md` | 触发文件被读写时按需重新加载 |
| Claude 读过或改过的文件 | v2.1.345+ 会拿到最近改动的最多 5 个文件路径——只有路径 |
| 后台命令和后台 subagent | 继续运行 |
| 之前由 hook 注入的上下文 | 跟其余对话一起被摘要 |

如果压缩后你看到 `Referenced file` 字样，说明 Claude 只知道那个路径、可以重新读，手里并没有内容。想按自己的意思压缩，可以 `/compact focus on the auth bug fix`，或用 `/rewind` 选「Summarize from here / Summarize up to here」。切换不相关任务时 `/clear` 依然是最省钱的做法：旧对话每条消息都会被重新读取、重新计费。

## 哪些模型有 1M，什么时候更贵

Fable 系列、Sonnet 5 及以后、Haiku 5.5、Opus 4.7 及以后默认就是 1M 窗口，不需要 `[1m]` 后缀。Opus 4.6 和 Sonnet 4.6 只能通过 `[1m]` 变体达到 1M，能否使用看套餐：Max、Ultra、Team、Enterprise 的 Opus 4.6 1M 包含在订阅内；Sonnet 4.6 1M 在所有套餐上都需要 usage credits；Pro 上两者都需要 usage credits。按量付费的 API Key 则完全可用。

在 Anthropic API 上，1M 请求按标准单价计费，超过 200K 不加价——只有 **Haiku 5.5** 例外：输入超过 100,000 Token 的请求单价变成 5 倍（每百万 Token $0.10/$0.50 涨到 $0.50/$2.50）。Claude Code 只在直连 Anthropic 时检查这些套餐资格；走网关时 `/model` 里 `[1m]` 选项照样在，由网关决定请求是否成功。

## 走中转时：Claude Code 会假设多大的窗口

把 `ANTHROPIC_BASE_URL` 指向中转站（比如 Poixe AI）后，Claude Code 会给它认识的模型 ID 与 Anthropic API 相同的窗口：`claude-sonnet-5-5`、`claude-opus-5-5`、`claude-haiku-5-5`、`claude-fable-5-2` 默认都是 1M，而 `claude-opus-4-6` 不带 `[1m]` 时仍是 200K。Claude Code 做不到的是探测上游更低的限制。如果网关拒绝超过 200K 的请求，就在启动 Claude Code 的环境里设 `CLAUDE_CODE_AUTO_COMPACT_WINDOW=200000`，会话会在那条线自动压缩。

另一类坑是自定义别名。模型 ID 不被识别时会弹警告 `Model "..." isn't recognized · context assumed to be 1m tokens`，Claude Code 会按这个猜测管理会话。解决办法：用 `modelOverrides` 把别名映射回已知 ID（例如 `"claude-sonnet-5-5": "my-gateway-sonnet"`）；确实有 1M 就给别名加 `[1m]`；或者用 `CLAUDE_CODE_MAX_CONTEXT_TOKENS=400000` 直接声明窗口大小。注意带 `[1m]` 的未知 ID 会被一律按 1M 处理，想让更小的声明生效还需要同时设 `CLAUDE_CODE_DISABLE_1M_CONTEXT=1`。

把 Claude Code 接到 Poixe 是三行环境变量（Anthropic Messages 的 Base URL 不带 `/v1`）：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-5
```

官方美元价与平台 **8.0 折**（省 20%），按 2026-12-19 快照取整：

| 模型 ID | 上下文 | 官方 输入 / 输出（每百万 Token） | 8.0 折后 |
|---|---|---|---|
| claude-haiku-5-5 | 1M（输入 >100K 更贵） | $0.10 / $0.50 → $0.50 / $2.50 | $0.08 / $0.40 → $0.40 / $2.00 |
| claude-sonnet-5-5 | 1M | $2.00 / $10.00 | $1.60 / $8.00 |
| claude-opus-5-5 | 1M | $4.00 / $20.00 | $3.20 / $16.00 |
| claude-fable-5-2 | 1M | $8.00 / $40.00 | $6.40 / $32.00 |

2026-12-19 当天平台共列出 185 个模型，约 106 个可免费调用，最低 $5 起充。要注意 1M 窗口只是容量上限，不是价格套餐：窗口里的每个 Token 都要按量付费，长会话能省钱靠的是 prompt caching——换模型会让缓存失效，`/compact` 也要把整段对话重新读一遍、付一次费。

## 一句话总结

1. 用 `/context` 看窗口实际被什么占着，用 `/memory` 改指令文件。
2. 原生 1M 模型默认 `auto` 在 400K（约 367K 压缩）；真需要才 `/autocompact 1M`，留下的 Token 越多，每次请求越贵。
3. 走中转：已知的 Claude 模型 ID 保持真实窗口；网关限制更低就设 `CLAUDE_CODE_AUTO_COMPACT_WINDOW`，自定义别名用 `modelOverrides` 或 `CLAUDE_CODE_MAX_CONTEXT_TOKENS`。
4. 压缩后只会带回最近读过的文件路径——重要文件重读一遍，或者压缩时指定重点。

## 参考来源

- Claude Code 文档，Explore the context window — https://code.claude.com/docs/en/context-window
- Claude Code 文档，Model configuration：扩展上下文、自动压缩、网关窗口 — https://code.claude.com/docs/en/model-config#context-window-and-auto-compaction
- Claude Code 文档，Error reference：上下文超限提示 — https://code.claude.com/docs/en/errors#prompt-is-too-long
- Claude Code 文档，Prompt caching — https://code.claude.com/docs/en/prompt-caching
- Poixe AI 文档，Claude Code 接入 — https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI 定价（折扣与模型列表，2026-12-19 核对）— https://poixe.com/pricing
