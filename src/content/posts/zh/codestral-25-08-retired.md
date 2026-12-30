---
title: "Codestral 25.08 今天退役：codestral-latest 明天会报什么错、补全和 FIM 用什么替代（2026-12-31）"
pubDatetime: 2026-12-30T20:20:00Z
modDatetime: 2026-12-30T20:20:00Z
description: "Mistral 于 2026 年 12 月 31 日退役 Codestral 25.08（codestral-2508、codestral-latest），且模型表的「替代」一栏是空的。官方生命周期文档怎么说、Mistral 给 Zed 的邮件原文、Continue 的本地 Ollama 方案、中转换用哪些模型以及 Poixe 8 折价格表，一次说清。"
tags: [mistral, codestral, api-deprecation, code-completion, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codestral-25-08-retired-cover.png"
---

![Mistral 文档「Deprecated & retired models」表格，2026-12-31 截图：Codestral 25.08，API 为 codestral-2508 与 codestral-latest，弃用 11 月 30 日，退役 12 月 31 日，Alternative 一栏是「-」](../../../assets/images/blog/codestral-25-08-retired-cover.png)

*Mistral 官方「Deprecated & retired models」表格，截图于 2026-12-31：Codestral 这一行的 Alternative（替代模型）是空的。来源：docs.mistral.ai/models。*

**Codestral 25.08 今天（2026 年 12 月 31 日）退役**，两个 API 标识一起下线：`codestral-2508` 和别名 `codestral-latest`。Mistral 在 11 月 30 日把它标为弃用，和以往每一代 Codestral 不同，这次模型表里的「替代」一栏是 **-**。如果你的编辑器 Tab 补全、Continue 配置或者某个脚本还在调 Mistral 的 fill-in-the-middle 接口，明天起它会直接撞墙。

下面把三件事说清楚：官方文档写明会发生什么、谁已经确认会挂、以及换到哪去（顺带说清楚哪些替代在中转上有、哪些没有）。

## 1 月 1 日起会发生什么

Mistral 的模型生命周期政策对「退役」的定义是：不再作为自己提供服务，请求要么转给替代模型，要么被拒绝。弃用政策那一段更具体：退役后，打到旧标识的请求要么返回 **`400 invalid_model`** 错误，要么转到「Deprecated & retired models」表里 Alternative 一栏列出的模型；如果所在套餐不包含替代模型，则返回 `403`。

Codestral 的 Alternative 是 `-`，所以请按第一种情况准备——400。对比它上下的行：Codestral 25.01 的替代是 Codestral 25.08，Codestral 24.05 的替代是 Codestral，Devstral 2 的替代是 Mistral Medium 3.5。**这是 Codestral 系列第一次没有任何后继可迁。**

一句实话：官方表格给的是日期，不是精确到分钟的开关时间。把 12 月 31 日当边界，过完这一天自己测一次接口，别假设它会在你本地时区的 0 点整准时变。

## 退役的是什么模型

下面字段来自 Mistral Codestral v25.08 模型卡（2026-12-31 读取）：

| 字段 | 值 |
| :--- | :--- |
| API 模型 ID | `codestral-2508`、`codestral-latest`（别名 `codestral-25-08`） |
| 发布 / 弃用 / 退役 | 2025-07-30 / 2026-11-30 / **2026-12-31** |
| 许可 | Premier（未公开权重） |
| 上下文窗口 | 128K tokens |
| 能力 | Fill-in-the-middle（FIM）、Chat Completions、Prefix、Structured Outputs、Function Calling、Predicted Outputs、Batching |

「Premier」许可这一点很关键：`codestral-2508` 的权重从未公开，所以没有任何第三方托管或自建服务能在 Mistral 关掉它之后继续用这个模型 ID 应答。**没有「换一家跑同权重」这条退路。**

## 谁已经确认会挂

Mistral 的退役通知邮件被引用在 Zed 仓库的 GitHub issue **#67663** 里（2026-11-30 创建，标签 `severity:S1`、`reach:many users`，已关闭），对代码补全的未来写得很直白：

> Codestral 25.08（`codestral-2508`、`codestral-latest`）→ 我们不再支持 `codestral-2508`。请迁移到 Mistral Vibe VS Code 扩展、Vibe CLI 或 Vibe Desktop 应用以获得最佳编码 Agent 体验。**我们没有继续支持代码补全的计划**，建议转向编码 Agent。

同一封邮件还说 Codestral Edit（`codestral-2602`）已于 2026 年 11 月 30 日退役，且没有直接替代。也就是说，厂商给的迁移路径是自家的 Agent 产品 Vibe，而不是一个小号的补全模型。Zed 这个 issue 说的问题正是如此：它内置的 Codestral edit prediction provider 从今天之后没有 Mistral 托管的补全模型可调。

![GitHub issue zed-industries/zed#67663，引用 Mistral 的退役邮件，2026-12-31 截图](../../../assets/images/blog/codestral-25-08-retired-2.png)

*zed-industries/zed#67663 里引用的 Mistral 邮件原文：「We have no plans to continue supporting code completion, and recommend moving to coding agents.」截图于 2026-12-31。*

Continue 的自动补全文档里至今还有一节叫「How to Set Up Autocomplete in Continue with Codestral (Recommended)」，配置是把 `apiBase` 指向 `https://api.mistral.ai/v1`、模型填 `codestral-latest`。照抄过这份配置的都在影响范围里。同一页也写了本地方案：`ollama run qwen2.5-coder:1.5b`，模型项写 `ollama/qwen2.5-coder-7b` 这类形式。

先 grep，别猜：

```bash
grep -rnE 'codestral-(latest|2508|25-08)|codestral\.mistral\.ai|/fim/completions|\.fim\.(complete|stream)' . \
  --exclude-dir=node_modules --exclude-dir=.git
```

## 只用 Codestral 聊天的话：Poixe 上换哪些模型

Mistral 现有模型不在 Poixe AI 上：2026 年 12 月 31 日查 `api.poixe.com/v1/models` 共 **188** 个 ID，里面没有任何 Mistral 模型（`codestral`、`devstral`、`ministral`、`mistral-*` 都是 0）。所以 Codestral 并不是「把 base URL 换到中转就能继续用」的情况。

能迁的是聊天/生成这类工作负载。下表价格来自 Poixe 公开价目接口（`backend.poixe.com/api/tool/price_v2`，2026-12-31 读取）：标价，以及实际结算的 8.0 折价。

| Poixe 模型 ID | 标价（输入 / 输出，每百万 Token） | 8.0 折（输入 / 输出） |
| :--- | ---: | ---: |
| `deepseek-v4-flash` | $0.2985 / $1.194 | **$0.2388 / $0.9552** |
| `claude-haiku-5-5` | $0.10 / $0.50 | **$0.08 / $0.40** |
| `gpt-6-luna` | $0.10 / $0.50 | **$0.08 / $0.40** |
| `qwen3-coder-480b-a35b-instruct` | $0.82 / $3.28 | **$0.656 / $2.624** |
| `kimi-k2.7-code` | $0.96 / $3.97 | **$0.768 / $3.176** |
| `gemini-3.8-flash` | $0.75 / $3.75 | **$0.60 / $3.00**（标价 2027-01-01 起翻倍） |

`qwen3-coder-480b-a35b-instruct` 是这份列表里最接近「代码专用」的替代，`deepseek-v4-flash` 单价最低；Gemini 那行单独列出来是因为它 1 月 1 日官方价翻倍，今天的数字不是下月的数字。

## FIM 才是难的那一半，中转帮不上

Tab 补全和 FIM 走的不是聊天接口。Mistral 以前有专门的 FIM 端点；Poixe AI 没有。2026 年 12 月 31 日我们用一个空 JSON body 实测 `POST https://api.poixe.com/v1/completions`、`https://api.poixe.com/v1/fim/completions`、`https://api.poixe.com/fim/completions`：三个都是 `404 page not found`。Poixe 文档列出的文本协议入口只有 Chat Completions（`/v1/chat/completions`）、Responses（`/v1/responses`）、Anthropic Messages（`/v1/messages`）和 Gemini Content（`/v1beta/...`）。

所以分工是这样：

- **聊天、Agent、代码评审**：换到上表任意模型，base URL 和 key 不变（OpenAI 兼容即可）。
- **Tab 补全 / FIM**：本地跑 Ollama（Continue 文档用的是 `qwen2.5-coder`），或者选一个仍然提供 FIM 端点的托管服务。迁移前先确认端点存在。
- **厂商路线**：Mistral 自己推荐的 Vibe VS Code 扩展、Vibe CLI 和 Vibe Desktop（把 Vibe 接到中转的写法我们另发过一篇）。

## 迁移清单

1. grep `codestral-latest`、`codestral-2508`、`codestral.mistral.ai`、`/fim/completions`——CI secrets、编辑器设置、`.env` 都要查。Codestral 以前用的是单独的 key 类型，一并找出来。
2. 拆分用途：补全/FIM 需要支持 FIM 的服务；聊天和生成可以换成普通聊天模型。
3. 用 Continue 的：把 Codestral 那段换成 Continue 文档里的 Ollama 配置，或者把聊天模型指向 OpenAI 兼容 base URL。
4. 自己代码里把 `400 invalid_model` 当配置错误处理——记日志并走 fallback，重试没用。
5. 趁 Codestral 还能应答的时候切换，新旧建议对比着看。

## 参考来源

- [Mistral 文档：Models — Deprecated & retired models](https://docs.mistral.ai/models#deprecated--retired-models)：Codestral 25.08 行，`codestral-2508`、`codestral-latest`，弃用 2026-11-30，退役 2026-12-31，Alternative `-`，2026-12-31 读取
- [Mistral 文档：Codestral 模型卡](https://docs.mistral.ai/models/codestral-25-08)：版本、日期、Premier 许可、128K 上下文、能力列表，2026-12-31 读取
- [Mistral 文档：Model lifecycle policy](https://docs.mistral.ai/inference/model-lifecycle)：退役行为（`400 invalid_model` 或转替代模型，套餐不含替代模型时 `403`）
- [GitHub：zed-industries/zed#67663](https://github.com/zed-industries/zed/issues/67663)：2026-11-30 引用的 Mistral 退役邮件
- [Continue 文档：Autocomplete deep dive](https://docs.continue.dev/customize/deep-dives/autocomplete)：Codestral 配置与 Ollama 本地补全配置
- [Poixe 文档：OpenAI Chat Completions 协议](https://docs.poixe.com/cn/api-reference/text-api/openai-completions/overview)、[Anthropic Messages 协议](https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview)
- `https://api.poixe.com/v1/models`（188 个 ID，无 Mistral 模型）与 `https://backend.poixe.com/api/tool/price_v2`（8.0 折），2026-12-31 读取
- [Poixe AI 价格页](https://poixe.com/pricing)
