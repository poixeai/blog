---
title: "Claude 提示缓存 1 小时 TTL 怎么用：写入 2 倍价、什么时候值，中转实测 ttl:1h 不生效"
pubDatetime: 2026-12-27T20:20:00Z
modDatetime: 2026-12-27T20:20:00Z
description: "Anthropic 的 1 小时提示缓存：写入按输入价 2 倍计费（5 分钟是 1.25 倍），Opus 5.6 / Sonnet 5.6 命中读取 0.05 倍。算清什么场景值得用、512 token 门槛和 20 块回看窗口，再附中转实测：15 次带 ttl:\"1h\" 的请求全部 200，但写入全部落在 5 分钟桶里，ephemeral_1h_input_tokens 恒为 0。"
tags: [claude, 提示缓存, prompt-caching, 价格, 实测]
draft: false
ogImage: "../../../assets/images/blog/claude-prompt-caching-1h-ttl-cover.png"
---

![Claude Platform 文档提示缓存价格表：基础输入、5m 写入、1h 写入与缓存命中价](../../../assets/images/blog/claude-prompt-caching-1h-ttl-cover.png)

*Claude Platform 文档 Prompt caching → Pricing：带 1h writes 那一列就是 2 倍输入价。截图自 platform.claude.com，2026-12-28。*

Claude 的提示缓存有两种寿命，长的那种不是免费升级。Anthropic 的 Prompt caching 文档现在在 `cache_control` 里加 `"ttl": "1h"` 就能把缓存延长到 **1 小时**：写入按**输入价 2 倍**计费，默认的 5 分钟是 1.25 倍；在 Claude Opus 5.6、Sonnet 5.6 上，命中读取是 **0.05 倍**。所以 1 小时缓存只在一种节奏下划算——请求间隔超过 5 分钟、但短于 1 小时。

问题在于你用的端点认不认这个参数。2026 年 12 月 28 日走 Poixe AI 实测：**15 次带 `ttl: "1h"` 的请求全部返回 200，但写入全被记进了 5 分钟桶**，两条路由的 `ephemeral_1h_input_tokens` 都是 0。

## 1 小时缓存的价格

官方价，每百万 token，2026-12-28 读自 Prompt caching 价格表：

| 模型 | 基础输入 | 5 分钟写入 | 1 小时写入 | 缓存命中 |
|---|---|---|---|---|
| Claude Opus 5.6 | $4.00 | $5.00 | **$8.00** | $0.20 |
| Claude Sonnet 5.6 | $2.00 | $2.50 | **$4.00** | $0.10 |
| Claude Haiku 5.5（≤10 万 token） | $0.10 | $0.125 | $0.20 | $0.01 |
| Claude Fable 5.2 | $8.00 | $10.00 | $16.00 | $0.20 |

两个脚注要看清：0.05 倍命中价只属于 Opus 5.6/5.5 和 Sonnet 5.6/5.5，Fable、Mythos 是 0.025 倍，更老的模型仍是 0.1 倍；倍率还能和 Batch（5 折）、长上下文计价叠加。Poixe 的 8.0 折价目里，Opus 5.6 记的是 $4 输入 / $0.20 缓存，Sonnet 5.6 是 $2 / $0.10（折后 $3.20 / $0.16、$1.60 / $0.08）；缓存写入在价目里没有单独字段，走的是上游的倍率。

## 什么时候 1 小时比 5 分钟划算

按 100 万 token 的缓存前缀算，单位是「基础输入价的倍数」：

| 请求节奏 | 5 分钟 TTL | 1 小时 TTL | 谁便宜 |
|---|---|---|---|
| 10 次，每 2 分钟一次 | 1.25 + 9×0.05 = **1.70×** | 2 + 9×0.05 = 2.45× | 5 分钟 |
| 6 次，每 10 分钟一次 | 6×1.25 = 7.50× | 2 + 5×0.05 = **2.25×** | 1 小时 |
| 3 次，每 20 分钟一次 | 3×1.25 = 3.75× | 2 + 2×0.05 = **2.10×** | 1 小时 |
| 2 次，间隔 30 分钟 | 2×1.25 = 2.50× | 2 + 0.05 = **2.05×** | 1 小时 |

道理很直白：5 分钟的缓存在每次命中时会免费重置计时，所以连续对话一直只付读取价；1 小时缓存是给「间隙」准备的——Agent 想十分钟、用户晚点回复、任务一小时跑两次。Anthropic 文档列的正是这些场景，外加一个好处：命中不计入输入 token 限流。

## 决定「能不能命中」的几条规则

- **最小长度**：Opus 5.6/5.5、Sonnet 5.6/5.5、Haiku 5.5 是 512 token；Opus 4.8、Sonnet 5、Sonnet 4.6 是 1,024；Opus 4.6/4.5、Haiku 4.5 是 4,096。不够长就静默不缓存，也不报错。
- **计时从请求开始时算**，不是响应结束。文档特别说明：流式响应如果花了 4 分钟，5 分钟缓存只剩约 1 分钟发给下一条。
- **首次写入要在响应开始后才可读**，并发打出去的请求不能共享一次写入。
- **长 TTL 放前面**：1 小时断点必须在 5 分钟断点之前。混用时按 A / B / C 三个位置分段计费：A 之前读缓存，A→B 按 1 小时写入，B→C 按 5 分钟写入。
- **20 块回看窗口**：每个断点只往前找 20 个位置；连续的 `tool_use` 块算一个位置。

![Anthropic 混用 1 小时与 5 分钟缓存断点的示意图，标注 A、B、C 三个计费点](../../../assets/images/blog/claude-prompt-caching-1h-ttl-2.png)

*Anthropic 官方混合 TTL 示意图：A 是最后一次命中，B 是最后一个 1 小时断点，C 是最后一个断点。来源：platform.claude.com 文档。*

## 中转到底返回了什么

测试条件：2026-12-28 04:00–04:10（北京时间），请求 `https://api.poixe.com/v1/messages`，带 `anthropic-version: 2023-06-01`，每个用例用全新约 10,850 token 的 system 前缀，模型 `claude-sonnet-5-6` 与 `claude-opus-5-6`。

| 请求（每个都用全新前缀） | 路由 | 写入（5m） | 写入（1h） | 第二次请求 |
|---|---|---|---|---|
| Sonnet 5.6，普通 `ephemeral` | openrouter | 10,855 | **0** | 读到 10,855 |
| Sonnet 5.6，`ttl: "1h"` | openrouter | 10,853 | **0** | 读到 10,853 |
| Opus 5.6，`ttl: "1h"`（2 个新前缀） | azure | 10,852 | **0** | 未重发 |
| Sonnet 5.6，顶层自动缓存 + `ttl: "1h"` | openrouter | 11,269 | **0** | 读到 11,269 |
| Sonnet 5.6，`ttl: "2h"`（非法值） | openrouter | 10,854 | 0 | 200，无报错 |
| Sonnet 5.6，5m 块放 1h 块前面 | openrouter | 10,848 | 0 | 200，无报错 |

缓存本身是通的：三秒后的第二次请求读到 10,853/10,853 全部命中。没保住的是 TTL 选择。中转对 `ttl: "1h"` 照单全收——连非法值 `ttl: "2h"` 也收——返回 200，上游写的仍是普通 5 分钟条目。两条路由表现一致：Sonnet 走 `openrouter`，Opus 走 `azure`；非法值和错误顺序也都没有 400，响应里没有任何提示。

实际影响：别因为请求体写了 `ttl: "1h"` 就假设 1 小时缓存已生效。看真实响应的 `usage.cache_creation`：要是你要求了 1 小时，而 `ephemeral_1h_input_tokens` 是 0，那你手上就是 5 分钟缓存——要么把预热间隔压在 5 分钟内，要么接受每次暂停后重新付 1.25 倍写入。

## 用自己的 Key 复验

在一个至少 512 token 的稳定前缀上打 `"cache_control": {"type": "ephemeral", "ttl": "1h"}`，发一条请求，只看一个字段：

```bash
jq '.usage.cache_creation' response.json
# {"ephemeral_5m_input_tokens": 10853, "ephemeral_1h_input_tokens": 0}
```

5 分钟字段非零、1 小时字段为 0，就说明 `ttl` 在到达 Anthropic 之前被丢掉了。整个验证就这一行。

## 一句话结论

1 小时缓存对稀疏的 Agent 会话是好买卖：一次 2 倍写入，省掉反复的 1.25 倍重写。但前提是整条链路都把 `ttl` 透传到底；在我们测的这条中转路径上，它只是一个挂着 1 小时标签的 5 分钟缓存。

## 参考来源

- [Claude Platform 文档 — Prompt caching](https://platform.claude.com/docs/en/build-with-claude/prompt-caching)（价格表、1 小时缓存、最小长度、混合 TTL，2026-12-28 读取）
- [混合 TTL 示意图（SVG）](https://platform.claude.com/docs/images/prompt-cache-mixed-ttl.svg)
- [Claude Platform 定价页](https://platform.claude.com/docs/en/about-claude/pricing)
- [Poixe AI 价目接口](https://backend.poixe.com/api/tool/price_v2)（2026-12-28 读取，level 0.8 折）
- [Poixe AI 文档](https://docs.poixe.com/) 与 2026-12-28 04:00–04:10（北京时间）的 `/v1/messages` 实测
