---
title: "Claude Code 限流、额度用完怎么办：会话/每周额度怎么看、何时重置，以及换 API Key 的路子（2026）"
pubDatetime: 2026-12-19T01:10:00Z
modDatetime: 2026-12-19T01:10:00Z
description: "Claude Code 有两种完全不同的「限流」：claude.ai 订阅的 5 小时会话额度和每周额度，以及 API 提供商返回的 HTTP 429。本文列出每种报错原文、用 /usage 和状态栏查看剩余额度的方法、重试相关的环境变量，以及改用中转 API Key 后少等什么、多承担什么。"
tags: [claude-code, rate-limit, api-tips, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-rate-limit-cover.png"
---

![Claude Code 官方文档 Error reference：四条订阅额度提示](../../../assets/images/blog/claude-code-rate-limit-cover.png)

*Claude Code 官方文档「Error reference」，2026-12-19 截取：订阅额度用完后会看到的四种提示，都带重置时间。*

搜「Claude Code 限流」，一半答案默认你说的是 claude.ai 订阅额度，另一半默认你说的是 API 返回的 429。这其实是两套系统，解法也不同：一个按时间重置，另一个要等提供商或网关不再限流。下面教你怎么从报错文案分辨它们、去哪看还剩多少，以及哪些设置能缩短等待。

## 同名不同物：两种「限流」

| | claude.ai 订阅额度 | API / 网关限流 |
|---|---|---|
| 用完了什么 | 滚动使用额度：5 小时会话窗口 + 每周窗口 | 每分钟请求数、每分钟输入/输出 Token，或消费上限 |
| 典型报错 | `You've hit your session limit · resets 3:45pm` | `API Error: Request rejected (429)` |
| 跨模型共享？ | 会话额度和每周额度：共享；Opus、Sonnet 额度：仅该模型家族 | 看提供商、Key 或网关的规则 |
| 怎么恢复 | 到提示里的重置时间；`/usage` 可看各窗口 | `retry-after` 响应头、提高等级，或降低并发 |
| 绕开方式 | `/usage-credits` 买额度，或用 `/model` 切到不受限的家族 | 换提供商，或改用按量计费的 API Key |

## 读懂订阅额度提示

Claude Code 错误参考里列了订阅用户会遇到的四种形式：

```text
You've hit your session limit · resets 3:45pm
You've hit your weekly limit · resets Mon 12:00am
You've hit your Opus limit · resets 3:45pm
You've hit your Sonnet limit · resets 3:45pm
```

官方文档把范围写得很清楚：**会话**（滚动 5 小时）和**每周**额度是所有模型共享的，从 Opus 切到 Sonnet 并不能恢复访问；而 **Opus** 和 **Sonnet** 额度只限制发往该模型家族的请求，跑一下 `/model` 换到别的家族就能继续干。不过下一个请求会变慢：每个模型有自己的 prompt cache，换模型后整段对话要重新读、没有缓存命中。

用量会同时计入会话额度和每周额度。一波重度使用（比如大规模 workflow 并发）可能在会话窗口重置前就把每周额度耗光。Pro、Max、Ultra 用户可以用 `/usage-credits` 购买额外用量；Team、Enterprise 则会向管理员发申请。`/usage` 列出你的套餐窗口和各自的解除时间。

有两个较新的机制能缓解等待。一是**收尾额度**：5 小时额度在任务中途用完时，Claude 还能再干一小会儿把当前工作收个尾，这部分计入每周额度（界面提示 `Usage limit reached · wrapping up`）。二是**自动续跑**：在 claude.ai 订阅的交互会话里，Claude Code 会保持会话打开，额度重置后自动继续任务（v2.1.234 起默认开启）。自动续跑三次后会停下并提示用 `/rate-limit-options`。注意：API Key 和按量计费都用不到这些——它们是按请求计费的。

## 撞墙前先看剩余额度

额度用到 85% 时 Claude Code 会提醒（`You've used 85% of your session limit · resets 3:45pm`）。想随时看，直接敲 `/usage`；或者把数字放进状态栏。状态栏拿到的 JSON 里有 `rate_limits` 对象，包含 `five_hour` 和 `seven_day` 两个窗口，各有 `used_percentage`（0–100）和 `resets_at`（Unix 时间戳）。文档特别注明：这个对象只对 claude.ai Pro、Max、Ultra 订阅者存在（或处于带消费上限的 Claude apps 网关后），而且要在第一次 API 响应之后才有。桌面 App 则用「用量环」展示同样信息。

## 报 429 时，不是你的套餐额度

![Claude Code 官方文档 Request rejected (429) 小节](../../../assets/images/blog/claude-code-rate-limit-2.png)

*Claude Code 官方文档「Error reference」，2026-12-19 截取：429 小节。使用自定义 Base URL 时，末尾那句提示会点名你的网关主机。*

429 报错原文是：

```text
API Error: Request rejected (429) · this may be a temporary capacity issue. If it persists, check https://status.claude.com.
```

末尾那句随提供商变化：Bedrock、Google Cloud 的 Agent Platform 和 Microsoft Foundry 会指向各自的状态页；自定义 `ANTHROPIC_BASE_URL` 则点名网关主机。如果代理或网关返回的是自己的 HTML 429 页面，Claude Code 会把该页标题显示在 `·` 之后（例如 `Too Many Requests`）；v2.1.281 之前会把整段 HTML 代码打出来。

有两种「长得像」的报错其实和套餐额度无关：

- `Server is temporarily limiting requests (not your usage limit)`：服务端短暂限流，因为响应里没有套餐配额响应头，所以能区分出来。v2.1.199 起 Claude Code 会自动退避重试。
- **529 overloaded**：容量过载，不是额度，也不计入配额。

真遇到 429，文档给的四步是：跑 `/status` 确认当前生效的凭据（环境里多出来的 `ANTHROPIC_API_KEY` 可能让请求走了低等级 Key，而不是你的订阅）；到提供商控制台看当前限额并申请提级；用 Anthropic API Key 的话看限流文档——限额按 usage tier 划分（Start、Build、Scale 的月度消费上限分别是 $500、$1,000、$200,000），按 RPM、ITPM、OTPM 计算，用令牌桶执行，短时突发可能提前触发；最后是降并发，比如少开并行 subagent，或用 `/model` 换小模型。长会话可以记一条：缓存读取不计入 ITPM，只有未缓存输入和缓存写入计入，所以 prompt caching 能有效提高吞吐。

## 重试行为与相关设置

遇到瞬态故障，Claude Code 会先做最多 **10 次**指数退避重试，都失败才把错误抛给你。文档里的开关：

| 设置 | 默认值 | 作用 |
|---|---|---|
| `CLAUDE_CODE_MAX_RETRIES` | 10（上限 15） | 重试次数；脚本里可调低以便快速失败 |
| `CLAUDE_CODE_RETRY_WATCHDOG` | 未设置 | 设为 `1` 时，无人值守会话在超过重试上限后继续重试 429/529 |
| `CLAUDE_CODE_RETRY_WATCHDOG_MAX_USAGE_LIMIT_WAIT_MS` | 不设上限 | 单个请求为等待套餐额度重置的最长毫秒数 |
| `CLAUDE_CODE_RETRY_WATCHDOG_USAGE_LIMIT_RECHECK_MS` | 未设置 | 多久检查一次额度是否已解除（60000–10800000） |
| `API_TIMEOUT_MS` | 600000 | 单次尝试等待响应头的超时时间 |

Watchdog 有三种情况会停止重试：消费上限 429、用量额度耗尽、以及任何带 `x-should-retry: false` 的 429/529。最后这个响应头正是网关消费上限和普通限流的区别：在 Claude apps 网关后面，`spend limit reached · resets Dec 1` 会直接显示而不重试，因为上限解除前重试也没用。

## 换成中转 API Key 之后

API Key 完全没有套餐窗口：没有 5 小时会话、没有每周额度、没有 Opus/Sonnet 家族额度，每次请求按 Token 计费，「等重置后自动继续」也用不了。接到兼容 Anthropic Messages 的中转站（比如 Poixe AI），配置就是三行环境变量（Base URL 不带 `/v1`）：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-5
```

价格是厂商官方美元价的 **8.0 折**（省 20%），下表按 2026-12-19 的快照取整：

| 模型 ID | 官方 输入 / 输出（每百万 Token） | 8.0 折后 |
|---|---|---|
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 |
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |
| claude-opus-5-5 | $4.00 / $20.00 | $3.20 / $16.00 |
| claude-fable-5-2 | $8.00 / $40.00 | $6.40 / $32.00 |

2026-12-19 当天平台共列出 185 个模型、约 106 个可免费调用，最低 $5 起充。取代会话额度的，是另一套限制：网关仍可能限流或设消费上限（网关消费上限的 429 会带 `x-should-retry: false`），Poixe 文档也提到 CDN 120 秒强制超时会返回 HTML 页面而不是 JSON。用 `/status` 确认当前凭据；遇到中转的 429 就按普通提供商 429 处理——先减少并行 subagent。

## 一句话总结

1. 带重置时间的 `You've hit your ... limit` 是套餐额度：用 `/usage` 查看；若是 Opus/Sonnet 额度，用 `/model` 换家族；等不了就 `/usage-credits` 或换 API Key。
2. `Request rejected (429)` 是限流：查 `/status`、降并发、看提供商控制台和等级。
3. `529` 和 `Server is temporarily limiting requests` 是容量问题，不占额度，会自己恢复。
4. 中转上的 API Key 没有 5 小时窗口，代价是按 Token 计费，以及接受网关自身的限制。

## 参考来源

- Claude Code 文档，Error reference：额度、429 与重试 — https://code.claude.com/docs/en/errors#youve-hit-your-session-limit
- Claude Code 文档，自定义状态栏：限流用量字段 — https://code.claude.com/docs/en/statusline#rate-limit-usage
- Claude Code 文档，交互模式：等待额度重置后继续 — https://code.claude.com/docs/en/interactive-mode#wait-for-a-usage-limit-to-reset
- Claude Code 文档，Fast mode：处理限流 — https://code.claude.com/docs/en/fast-mode#handle-rate-limits
- Claude API 文档，Rate limits — https://platform.claude.com/docs/en/api/rate-limits
- Poixe AI 文档，Claude Code 接入 — https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI 文档，错误处理（120 秒 CDN 超时）— https://docs.poixe.com/cn/api-reference/introduction/errors/overview
- Poixe AI 定价（折扣与模型列表，2026-12-19 核对）— https://poixe.com/pricing
