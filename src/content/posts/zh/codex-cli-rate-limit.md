---
title: "Codex CLI 限流怎么办：/status 查额度、5 小时与每周窗口的重置时间，以及继续干活的三种办法（2026）"
pubDatetime: 2026-12-24T23:12:00Z
modDatetime: 2026-12-24T23:12:00Z
description: "Codex CLI 提示 You've hit your usage limit 不是网络错，也不是 429，而是 ChatGPT 套餐额度用完。5 小时窗口和每周限额怎么算、/status 和用量面板怎么看、以及换 API Key 到底划不划算。"
tags: [codex, rate-limits, coding-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-rate-limit-cover.png"
---

![OpenAI 官方给出的 Plus 与 Standard Business 各模型五小时消息估算表](../../../assets/images/blog/codex-cli-rate-limit-cover.png)

*OpenAI 官方定价页的估算表：Plus / Standard Business 每个五小时窗口能发多少条本地消息。图片来源：learn.chatgpt.com/docs/pricing。*

写代码写到一半，Codex CLI 甩出一句 `You've hit your usage limit. Try again at ...`。这不是断网，也不是 HTTP 429，是 ChatGPT 套餐里的用量额度没了——它和 API 的速率限制是两套完全独立的系统，各走各的时钟。下面把怎么看、什么时候重置、以及三种继续干活的办法讲清楚。

## 先分清两套限制

| | 账号订阅登录 | API Key |
|---|---|---|
| 计量对象 | ChatGPT 套餐额度 | API 组织下的 RPM / TPM |
| 窗口 | 5 小时窗口 + 每周限额（看套餐） | 按分钟、按天 |
| 报错形态 | `You've hit your usage limit` 带重置时间 | HTTP `429`，看 body 里的 `error.code` |
| 在哪查 | `chatgpt.com/codex/settings/usage`、`/status` | 响应头、平台的 Limits 页 |
| 计费 | 套餐内包含，用完买 credits | 按 token 付费 |

OpenAI 定价页写得很直白：用 API Key 的会话走的是 API 定价，不消耗 ChatGPT 额度，反之 API 价格也不能用来估算套餐里能做多少事。所以在这两套之间切换，改变的是你会撞哪一种墙，不是 Codex 跑得多快。

## 现在还剩多少，去哪看

- **会话里敲 `/status`**：输出当前模型、审批策略、可写目录和 token 用量；OpenAI 的 FAQ 就让你用它看剩余额度。
- **会话里敲 `/usage`**：打开用量菜单，可以看 token 活跃度，也可以兑换已经拿到的 reset；`/usage daily`、`/usage weekly`、`/usage cumulative` 直接跳视图。
- **用量面板**：`chatgpt.com/codex/settings/usage` 是当前限额和重置时间的权威页面，官方建议每一两周看一眼自己的消耗节奏。

两个容易误判的点：5 小时窗口是从你上一次窗口结束后的第一条消息开始算，不是整点对齐；报错里那句 `try again at` 是你本地时间，要拿去和用量页上**每一行**的重置时间对，Plus 有两条窗口，各自独立刷新。

## 5 小时窗口和每周限额

按 OpenAI 定价页的说法：Plus 和 Standard Business 有 5 小时窗口，另外「每周限额也可能适用」；**Pro 目前没有 5 小时限制**；Enterprise / Edu 用弹性计费则没有固定速率上限，按 credits 走。另外 Plus、Pro、Business 现在是 ChatGPT 和 Codex 共用一个额度——Instant 的纯文本回复不计数，但更高推理档和生成图片要计数，即使你从 Instant 开始也一样。

下面这张表是官方给的「Plus 和 Standard Business 每个 5 小时周期的本地消息数估算」，注意是区间不是固定条数：

| 模型 | Plus | Standard Business |
|---|---:|---:|
| GPT-6.3 Astra | 18–150 | 18–150 |
| GPT-6.2 Astra | 6–50 | 6–50 |
| GPT-6.2 Sol | 17–180 | 17–180 |
| GPT-6 Astra | 5–45 | 5–45 |
| GPT-6.1 Sol | 15–160 | 15–160 |
| GPT-6.1 Terra | 35–285 | 35–285 |
| GPT-6 Sol | 15–150 | 15–150 |
| GPT-6 Luna | 350–3,000 | 350–3,000 |

这张表值得看两遍：同一个套餐下，GPT-6 Luna 的消息数是 GPT-6 Astra 的 20 倍；GPT-6.2 Astra 大概比 GPT-6.2 Sol 贵三倍。换个小模型，是最省钱的一招。

## 什么东西在偷偷烧额度

| 档位 | 套餐内额度消耗 | Credits / PAYG |
|---|---|---|
| Fast — GPT-6.3 Astra、GPT-6.2 Astra/Sol | 2× | 2× |
| Fast — GPT-6.1 Sol/Terra、GPT-6 Astra/Sol/Luna | 2.5× | 2× |
| Ultrafast — GPT-6.2 Astra/Sol | 6× | 3×（优惠到 2027-02-28，之后 6×） |
| Ultrafast — GPT-6 Astra、GPT-6.1 Sol | 8× | 6× |

Codex 内置生图平均是一次普通对话轮次的 **3–5 倍**。长会话带着更多上下文，每条消息也比小脚本更贵。官方给的省额度建议很朴素：精简提示词、只提供相关文件、用目录嵌套缩小 `AGENTS.md`、把用不上的 MCP server 关掉——每挂一个 MCP，上下文都会灌进每条消息。

## 撞墙之后的三种活法

1. **等重置**：先看清是哪一行空了。Plus 上通常是 5 小时窗口，从它开始算满五小时后回血。
2. **买 credits**：Plus 和 Pro 在套餐额度用完后，符合条件的新请求会自动扣你已有的 credits，也可以不换套餐直接补货。
3. **换 API Key**：OpenAI 明确说所有人都可以用 API Key 跑额外的本地会话，按标准 API 价计费。这是唯一和 ChatGPT 不共用计量表的办法。

用 Poixe AI 这类网关，`~/.codex/config.toml` 写四行就行：

```toml
model_provider = "codex"
model = "gpt-6.2-sol"
model_reasoning_effort = "high"

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

`/v1` 别丢，`wire_api = "responses"` 是 Codex 走的协议；密钥用环境变量 `K_CODEX` 导出，不要写进配置文件。

## API Key 这边也有上限

![OpenAI API 速率限制文档页封面](../../../assets/images/blog/codex-cli-rate-limit-2.png)

*换成 API Key 只是把套餐额度换成 RPM / TPM。图片来源：developers.openai.com。*

有 key 也不等于无限跑。开发者文档里 API 分三档付费 + Free，卡你的通常是模型所在档位的限制：

| 档位 | 门槛 | 每月用量上限 | Astra/Sol/Terra | Luna |
|---|---|---:|---|---|
| Free | 允许的地区 | $100 | — | — |
| Build | 累计购买 $5 | $500 | 5,000 RPM / 1M TPM | 5,000 / 2M |
| Launch | 累计购买 $100 | $5,000 | 10,000 RPM / 4M TPM | 10,000 / 10M |
| Grow | 累计购买 $500 | $200,000 | 15,000 RPM / 40M TPM | 30,000 / 180M |

设了 hard spend limit 也会返回 `429`，所以重试前先看 `error.code`：`rate_limit_exceeded` 是让你减速或缩短请求；`slow_down` 是流量爬得太快（即使 RPM/TPM 还有余量也会 429）；`credit_balance_exhausted`、`billing_not_active` 这类重试一百次也没用。官方 SDK 默认重试两次，会遵守 `retry-after`、`retry-after-ms` 和 `x-should-retry: false`。

## 换 API Key 到底划不划算

Poixe AI 上所有模型按官方价 **0.8 折**结算，$5 起充。以下为每百万 token 价格，2026-12-25 核对：

| 模型 ID | 官方 输入 / 输出 | Poixe 输入 / 输出 |
|---|---|---|
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8 |
| `gpt-6-sol` | $2 / $10 | $1.60 / $8 |
| `gpt-6.1-terra` | $1 / $5 | $0.80 / $4 |
| `gpt-6.2-astra` | $8 / $40 | $6.40 / $32 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32 |
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 |

缓存输入更便宜，Poixe 上 `gpt-6.2-sol` 的缓存价是每百万 $0.08，而 Agent 循环的 token 大头恰好都在缓存命中的输入上。但别拍脑袋切：重度用一天 Agent 很容易跑掉 1000 万以上输入 token，按 $1.60 算就是一天 $16，一个月远超 $20 的 Plus。API Key 路线赢在突发、断续、需要随时拉满并用多个模型的场景，不是「整天写代码」的省钱方案。

## 参考来源

- OpenAI 定价页（ChatGPT / Codex 套餐、包含额度、速度倍率）：https://learn.chatgpt.com/docs/pricing
- OpenAI 开发者命令（`/status`、`/usage`）：https://learn.chatgpt.com/docs/developer-commands
- OpenAI API 速率限制（档位、响应头、429 错误码）：https://developers.openai.com/api/docs/guides/rate-limits
- Poixe AI 价格数据（`price_v2` 的 0.8 折配置）与 `/v1/models`，2026-12-25 核对：https://poixe.com/pricing · https://docs.poixe.com
