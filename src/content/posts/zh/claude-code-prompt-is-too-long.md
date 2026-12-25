---
title: "Claude Code 报错 prompt is too long 怎么办：上限是 200K 还是 1M、六个办法和网关那个坑（2026）"
pubDatetime: 2026-12-25T07:25:00Z
modDatetime: 2026-12-25T07:25:00Z
description: "Claude Code 的 prompt is too long 不是故障也不是限流，是对话加附件把模型的上下文窗口撑爆了。现在的 Claude 模型多数是 1M 窗口、老模型还是 200K，走 Poixe 这类中转时两者表现不一样。这篇讲清窗口里都装了什么、我们在 api.poixe.com 上的实测结果，以及 Anthropic 文档给的六个解法。"
tags: [claude-code, anthropic, context-window, api-gateway, troubleshooting]
draft: false
ogImage: "../../../assets/images/blog/claude-code-prompt-is-too-long-cover.png"
---

![Claude Code 文档 Error reference 页的 Prompt is too long 条目，2026-12-25 截图](../../../assets/images/blog/claude-code-prompt-is-too-long-cover.png)

*Claude Code 文档 Error reference 里的「Prompt is too long」，2026-12-25 截图。*

`Prompt is too long` 这个报错，正反两个方向都经常被误读。它不是服务挂了，也不是限流。Claude Code 文档一句话就定义完了：**对话本身加上附件，超过了模型的上下文窗口**。交互式会话里它显示成 `Context limit reached · /compact or /clear to continue`。

2026 年 12 月让人意外的是这个上限本身：现在多数 Claude 模型是 **100 万 token** 窗口，但货架上还有一批停在 200K 的老模型——中转站上两种同时存在。

## 你撞的是哪个上限

数据直接抄 Anthropic 的模型表（2026-12-25 查）：

| 模型（Anthropic API id） | 上下文窗口 |
|---|---|
| Claude Fable 5.2、Opus 5.6、Sonnet 5.6、Haiku 5.5 | 1M token |
| Claude Opus 5.5 / 5、Opus 4.8 / 4.7 / 4.6 | 1M token |
| Claude Sonnet 5.5 / 5、Sonnet 4.6 | 1M token |
| Claude Opus 4.5、Sonnet 4.5、Haiku 4.5 | 200K token |

![Anthropic All models 表里的 Context window 列，2026-12-25 截图](../../../assets/images/blog/claude-code-prompt-is-too-long-2.png)

*Anthropic 的 All models 表，2026-12-25：Context window 一列干净地分成 1M 和 200K 两档。*

这些 ID 在 Poixe 上都有：2026-12-25 查 `api.poixe.com/v1/models` 共 **188** 个模型，里面既有 `claude-sonnet-5-6`、`claude-opus-5-6`、`claude-haiku-5-5`（1M），也有 `claude-sonnet-4-5`、`claude-haiku-4-5`、`claude-opus-4-5`（200K）。Claude Code 接中转只需要两个环境变量，注意 Anthropic 协议那侧地址**不带 `/v1`**：`ANTHROPIC_BASE_URL=https://api.poixe.com`，`ANTHROPIC_API_KEY=<Poixe 令牌>`，和 [docs.poixe.com](https://docs.poixe.com/cn/use-cases/code/claude-code) 的写法一致。

## 窗口里到底装了什么

Anthropic 上下文窗口文档说得很直接：system prompt、`messages` 里的每一条（包括工具返回值、图片、文档）、你传的工具定义，以及模型生成的输出（包括 thinking）全都算。在 Opus 4.5 之后、Sonnet 4.6 之后、Haiku 5.5 和 Fable/Mythos 这些模型上，上一轮的 thinking 块会留在对话里，按输入 token 计费。

Claude Code 自己的演示还给了各项的示例数字：system prompt 约 4,200 token，MCP 工具名 120，用户级 `CLAUDE.md` 320，项目 `CLAUDE.md` 1,800，skill 描述 450——这是一句话还没说的状态。再读几个文件、挂一个大的 MCP server，没聊几轮就能吃掉十万 token。文档同时提醒窗口越满准确率越低（context rot），所以窗口大不代表就该塞满。

## 我们在 Poixe 上实测的结果

2026-12-25，用 Poixe 令牌往 `https://api.poixe.com/v1/messages`（Anthropic Messages 协议，`x-api-key` + `anthropic-version: 2023-06-01`）发超长请求：

| 模型 | 输入 token | 结果 |
|---|---:|---|
| `claude-haiku-5-5` | 240,020 | **200**，回 `ok`，响应里 model 为 `anthropic/claude-haiku-5.5` |
| `claude-haiku-4-5` | 120,016 | **200**，回 `ok` |
| `claude-haiku-4-5` | 约 315,025 | **400** `invalid_request_error`：“This endpoint's maximum context length is 200000 tokens. However, you requested about 315025 tokens (315009 of text input, 16 in the output)…” |

结论：1M 模型走中转能真的吃下 240K，200K 模型超了会给明确的 400 而不是含糊的超时。一个要留意的反例：同一天往 `claude-haiku-5-5` 单次发约 42 万 token，连续两次都是 `429 rate_limit_error`；同样大小的 body 打到 `claude-sonnet-4-5` 返回 `503 model_overloaded`。1M 窗口不等于可以一口吞 1M，还是分段。

## 为什么经过网关边界会变

Claude Code 文档专门有一节叫 *Context window behind an LLM gateway*：Claude Code 会给它认得的模型套上该模型在 Anthropic API 上的窗口，但**检测不到网关或后端自己施加的更低下限**。文档给的做法是——如果网关拒绝 200K 以上的请求，就设 `CLAUDE_CODE_AUTO_COMPACT_WINDOW=200000`，让会话在那个边界上压缩。

如果启动时看到 `⚠ Model "<id>" isn't recognized · context assumed to be 1m tokens`，说明它在猜。用 `CLAUDE_CODE_MAX_CONTEXT_TOKENS=<窗口大小>` 告诉它真实数字，或用 `modelOverrides` 把网关的 ID 映射到 Anthropic 的 ID。Poixe 上通常不需要这两步，因为它的 ID 就是 Anthropic 原生的（`claude-sonnet-5-6` 之类）。

## 文档给的六个解法

1. **`/compact`**——把前面的轮次总结掉。它本身是一次大请求，会计费；可以带指令，比如 `/compact Focus on test output and code changes`。
2. **`/clear`**——清空重来，不花钱。如果 `/compact` 回 *Not enough messages to compact*，说明整个对话只有单轮，只能 `/clear`。
3. **`/context`**——看窗口占用明细：system prompt、工具、记忆文件、消息各占多少；超了会提示 `Context is 94k tokens past the 200k-token compaction window`。
4. **`/mcp disable <name>`**——关掉不用的 MCP server，把它们的工具定义从上下文里拿掉。
5. **瘦身记忆文件**——Anthropic 成本指南建议 `CLAUDE.md` 控制在 200 行以内，把具体流程挪到按路径加载的 rules 或按需加载的 skills。
6. **改窗口配置**——自动压缩默认开着；`/autocompact 500k`、设置里的 `autoCompactWindow`、`CLAUDE_CODE_AUTO_COMPACT_WINDOW` 都能改阈值。别随手设 `DISABLE_COMPACT`，设了连报错行里的 `/compact` 都会被拿掉。

还有个长得像但不是一回事的报错：`Request too large (max 32MB)` 说的是分词前的请求体大小，通常是粘贴的文件或图片，和 200K/1M 的 token 上限无关。

## 大 prompt 的账单

上下文按 token 计费，其中一个模型还有阶梯价：Claude Haiku 5.5 提示词超过 10 万 token 就涨价。

| Claude Haiku 5.5 | 输入 | 输出 | Poixe 8 折后（输入 / 输出） |
|---|---:|---:|---|
| 提示词 ≤ 100K token | $0.10 / 百万 | $0.50 / 百万 | $0.08 / $0.40 |
| 提示词 > 100K token | $0.50 / 百万 | $2.50 / 百万 | $0.40 / $2.00 |

我们那次 240,020 token 的 Haiku 5.5 调用，上游返回的 `cost` 是 `0.12002`——正好按 $0.50/百万 算，也就是这一句 `ok` 官方价要 $0.12，Poixe 8 折约 $0.096。120,016 token 的 Haiku 4.5 那条按 $1/百万 报了 $0.12。所以早点压缩比发 240K 更省，这才是那个 400 存在的理由。

## 参考来源

- [Claude Code 文档 — Error reference: "Prompt is too long"](https://code.claude.com/docs/en/errors#prompt-is-too-long)：各种消息形态（交互式、Bedrock、网关 token、单轮会话）与处理建议
- [Claude Code 文档 — Model configuration: Context window behind an LLM gateway](https://code.claude.com/docs/en/model-config#context-window-behind-an-llm-gateway)：`CLAUDE_CODE_AUTO_COMPACT_WINDOW`、`CLAUDE_CODE_MAX_CONTEXT_TOKENS`、`modelOverrides`
- [Anthropic — Context windows](https://platform.claude.com/docs/en/build-with-claude/context-windows)：计入范围、thinking 块、600 张图与 32MB 请求上限
- [Anthropic — Models overview (All models)](https://platform.claude.com/docs/en/models/overview#all-models)：逐模型上下文窗口，2026-12-25
- [Anthropic — Pricing: long context pricing](https://platform.claude.com/docs/en/about-claude/pricing#long-context-pricing)：Haiku 5.5 超过 10 万 token 的价格档
- [Claude Code 文档 — Manage costs](https://code.claude.com/docs/en/costs)：`/compact` 计费、`CLAUDE.md` 体积建议
- Poixe AI：[Claude Code 接入](https://docs.poixe.com/cn/use-cases/code/claude-code) · [模型列表](https://api.poixe.com/v1/models) · [价格页](https://poixe.com/pricing)：188 个模型、8 折，2026-12-25 核对；超长请求实测同日发往 `api.poixe.com/v1/messages`
