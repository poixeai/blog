---
title: "中转站的 prompt caching 到底命不命中？实测 GPT-6.3 Astra、Claude Sonnet 5.6 和 DeepSeek（2026 年 12 月）"
pubDatetime: 2026-12-26T07:25:00Z
modDatetime: 2026-12-26T07:25:00Z
description: "4 个模型、每个连发 3 次一模一样的请求：GPT-6.3 Astra 第 2 次缓存命中 3,508/3,511 token，Claude Sonnet 5.6 只有加 cache_control 才命中 5,191，DeepSeek 命中 3,200/3,355。真实 usage 字段、真实省下的钱，以及 5 分钟绑定为什么会失效。"
tags: [prompt-caching, api-gateway, cost, claude-api]
draft: false
ogImage: "../../../assets/images/blog/prompt-cache-hit-test-relay-cover.png"
---

![Poixe 文档：与官方 API 的缓存命中差异](../../../assets/images/blog/prompt-cache-hit-test-relay-cover.png)

*Poixe 的「Cache Hit Differences」页面（2026-12-26 截图）：网关表示不改变厂商的缓存计费规则。*

每个中转站都说自己支持 prompt caching。唯一能验证的办法，是把同一段前缀发两次，然后看 `usage` 字段。这次用一个 Poixe key 对 4 个模型这么做了——没有任何配置，也不指定通道。

## 怎么测的

- **时间**：2026-12-26 15:18–15:25（北京时间），`https://api.poixe.com/v1`，经本机代理。
- **前缀**：一段 44 个英文词的「项目背景」重复 60 次（约 2,700 词）。不同模型切出来是 3,211–5,611 token，所以比命中率，不要比绝对数。
- **Chat Completions 模型**（`gpt-6.3-astra`、`gpt-5.6-luna`、`deepseek-v4-flash`）：完全相同的 system + user 消息，`max_tokens: 12`，间隔 4 秒，每个 3–4 次。不加任何缓存参数——这几家是自动缓存。
- **Claude**（`claude-sonnet-5-6`）：走 `/v1/messages`，system 块标 `cache_control: {type: "ephemeral"}`，间隔 5 秒连发 3 次；然后再发 2 次同样前缀但**不加** `cache_control`。

## 结果

| 模型 | Prompt token | 第 1 次 | 第 2–3 次 | 缓存读价 | 单次请求比不缓存省 |
|---|---|---|---|---|---|
| gpt-6.3-astra | 3,511 | 0 命中 | 3,508 命中 | $0.40 vs 输入 $8（5%） | −94.9% |
| gpt-5.6-luna | 3,215 | 0 命中 | 3,212 命中 | $0.02 vs $0.20（10%） | −89.9% |
| deepseek-v4-flash | 3,355 | 0 命中 / 3,355 未命中 | 3,200 命中 / 155 未命中 | $0.0060 vs $0.30（2%） | −93.5% |
| claude-sonnet-5-6 + `cache_control` | 420 + 5,191 | 写入 5,191 | 读取 5,191 | $0.10 vs $2（5%） | −87.9% |
| claude-sonnet-5-6 无 `cache_control` | 5,611 | 读 0 / 写 0 | 读 0 / 写 0 | — | 0% |

价格为 Poixe 列表价（美元/百万 token）；8 折会把每一项都乘 0.8，所以百分比不变。最后一列是「一次缓存命中的请求」对比「同样内容按全新输入计费」。

## 三个发现

**1. 自动缓存在中转站上站得住——从第 2 次开始。** 三个自动缓存模型第一次都返回 `cached_tokens: 0`，第二次就命中前缀的 95%–99.9%，之后保持稳定。这在网关上并不是理所当然的事：缓存挂在某一个上游账号上，负载均衡把请求打散就没命中了。Poixe 文档里解释了他们怎么避免——**缓存亲和性路由**在第一次成功后把「用户 + 模型 → 通道」绑住。

![Poixe 文档：缓存亲和性路由的绑定过期条件](../../../assets/images/blog/prompt-cache-hit-test-relay-2.png)

*让缓存活下来的绑定：5 分钟 TTL、100 次请求，通道一出错立即释放（文档，2026-12-26）。*

**2. Claude 不主动标就不缓存。** system 块带 `cache_control` 时，第 1 次返回 `cache_creation_input_tokens: 5,191`，第 2、3 次返回 `cache_read_input_tokens: 5,191`，按 0.05 倍计费。把 `cache_control` 去掉，每一次都是 `input_tokens: 5,611`、`cache_read_input_tokens: 0`——永远全价。Anthropic 的[缓存文档](https://platform.claude.com/docs/en/build-with-claude/prompt-caching)还给每个模型设了最小可缓存长度（512 到 4,096 token 不等），低于这个长度会静默不缓存。

**3. Claude 第 1 次更贵，第 2 次回本。** Anthropic 的 5 分钟缓存写入按输入价 1.25 倍计费——Sonnet 5.6 是 $2.50/百万，而输入是 $2.00/百万。所以第 1 次比全价还贵 23%：5,191 token 前缀 $0.0138 对比 $0.0112。第 2 次降到 $0.0014，两次加起来已经便宜 32%。

## 换到 20 轮的写码会话里

假设：5,191 token 前缀全程复用，每轮 420 token 新输入 + 500 token 输出，Claude Sonnet 5.6 列表价，最后再乘 8 折。

| | 输入 | 输出 | 20 轮（列表价） | 20 轮（8 折） |
|---|---|---|---|---|
| 不加 `cache_control` | 5,611 × 20 | 500 × 20 | $0.324 | $0.260 |
| 加 `cache_control` | 1 次写 + 19 次读 | 500 × 20 | $0.140 | $0.112 |

对话内容一字不改，只多了请求体里一个字段，成本降 57%。同样的算术在 GPT-6.3 Astra 上影响更大，因为 $8/百万 的输入价让 3,508 token 的前缀成为账单的主要一项。

## 什么时候还是会不命中

Poixe 文档列了绑定失效的几种情况：5 分钟 TTL 到期（不续期）、单个绑定最多 100 次请求、**任何**通道报错都会立即释放绑定，TPM/RPM 紧张的通道会被主动拒绝建立亲和——「请求健康优先于缓存成本」。此外前缀改动一个字节，后面全部失效，所以把时间戳、会话 id、顺序会变的工具 schema 放在上下文最前面是很贵的。

一个实测到的小坑：DeepSeek 最后 155 个 token 始终不缓存（总数 3,355）。第一次请求是 `prompt_cache_hit_tokens: 0`、`prompt_cache_miss_tokens: 3,355`，之后每次都是 3,200 命中、155 未命中。做预算时给这条尾巴留全价。

如果看完只改一件事：把 Claude 系统提示里不变的部分加上 `cache_control` 断点，把会变的内容都放到消息尾部。

## 参考来源

- Poixe 文档 — 缓存命中差异：https://docs.poixe.com/en/api-reference/introduction/differences/cache
- Poixe 文档 — 提示词缓存（缓存亲和性路由）：https://docs.poixe.com/en/api-reference/introduction/prompt-caching
- Anthropic 文档 — Prompt caching（价格、倍率、最小长度）：https://platform.claude.com/docs/en/build-with-claude/prompt-caching
- Poixe 价格接口 `/api/tool/price_v2`（2026-12-26 查询）
- 原始数据：每模型 4 次相同请求返回的 `usage` 对象，2026-12-26 15:18–15:25（北京时间）
