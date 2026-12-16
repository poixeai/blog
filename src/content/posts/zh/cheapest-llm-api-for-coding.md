---
title: "2026 写代码最便宜的 LLM API：12 个模型官方价 8 折的真实单价"
pubDatetime: 2026-12-16T18:05:00Z
modDatetime: 2026-12-16T18:05:00Z
description: "写代码到底用哪个模型最省钱：GPT-5.3 Codex、Claude Sonnet 5.5、Gemini 3.7 Flash 等 12 个模型每百万 token 官方价与 8 折后单价，外加一天的真实开销和能白嫖的免费额度。"
tags: [pricing, coding-agents, api-gateway, free-models]
draft: false
ogImage: "../../../assets/images/blog/cheapest-llm-api-for-coding-cover.png"
---

![Poixe AI 价格页，每行都带 8.0 折平台折扣列](../../../assets/images/blog/cheapest-llm-api-for-coding-cover.png)

*截图：Poixe AI 价格页（2026-12-17 抓取），每行左边是官方价，右边是折后价。*

搜「最便宜的 LLM API」，大多数文章只比官方标价。对写代码的 Agent 来说，这个数字不太够用：Agent 每一轮都要把同一份仓库上下文重新发一遍，没有提示词缓存的话，输入 token 是要反复付费的。所以下面把两件事摆在一起看：你实际付的 token 单价，以及一个正常工作日要花多少钱。

数据都在 **2026 年 12 月 17 日** 拉取：Poixe AI 的价格页和它公开的价格数据接口（`backend.poixe.com/api/tool/price_v2`）。平台上每个模型都挂着同一个 **8.0 折** 标签，也就是官方美元价的 80%（便宜 20%）。

## 每百万 token 的单价

单位是美元 / 每百万 token，输入 / 输出，前面是官方价，后面是折后价：

| 模型 ID | 官方价 输入 / 输出 | Poixe AI（8.0 折）输入 / 输出 |
|---|---|---|
| gpt-5-nano | $0.05 / $0.40 | $0.04 / $0.32 |
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 |
| gpt-5.1-codex-mini | $0.25 / $2.00 | $0.20 / $1.60 |
| gemini-3.5-flash-lite | $0.30 / $2.50 | $0.24 / $2.00 |
| gpt-4.1-mini | $0.40 / $1.60 | $0.32 / $1.28 |
| gemini-3.7-flash | $0.75 / $3.75 | $0.60 / $3.00 |
| gpt-5.4-mini | $0.75 / $4.50 | $0.60 / $3.60 |
| qwen3-coder-480b-a35b-instruct | $0.82 / $3.28 | $0.66 / $2.62 |
| gpt-5.1-codex | $1.25 / $10.00 | $1.00 / $8.00 |
| gpt-5.3-codex | $1.75 / $14.00 | $1.40 / $11.20 |
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |
| grok-4.7 | $2.00 / $6.00 | $1.60 / $4.80 |

模型名字要照抄，各家写法不统一：Claude 系列是连字符（`claude-sonnet-5-5`），Qwen coder 是完整的开源仓库名，`gpt-5.2-codex` 和 `gpt-5.3-codex` 同价但属于两个不同的行。写死之前先用 `GET https://api.poixe.com/v1/models` 对一遍。

表格有个说明：DeepSeek、Kimi 这类由多家厂商同时提供的模型，不同路由的标准定价不一样，所以没放进这张快照，价格页上会按厂商分列显示。

## 一个工作日要花多少钱

假设一天中等强度：**200 万输入 token + 20 万输出 token**，不算缓存命中。差不多是几百轮 Agent 对话、带中等大小仓库上下文。

| 模型 | 每天 | 30 天 |
|---|---|---|
| gpt-5-nano | $0.14 | $4.32 |
| claude-haiku-5-5 | $0.24 | $7.20 |
| gpt-5.1-codex-mini | $0.72 | $21.60 |
| gemini-3.7-flash | $1.80 | $54.00 |
| claude-sonnet-5-5 | $4.80 | $144.00 |
| gpt-5.3-codex | $5.04 | $151.20 |

同样的用量，最便宜和最贵之间差了 20 倍左右。但便宜模型不一定更省：选错文件、多绕两圈，烧掉的钱可能比一次做对的大模型还多。如果任务以搜索、总结、小改动为主，`gpt-5.1-codex-mini` 或 `gemini-3.7-flash` 能把一个月控制在 60 美元以内。

## 缓存命中才是真正省钱的地方

提示词缓存的读取价是输入价的 10%（OpenAI 和 Anthropic 的行都是这样）。折后缓存价，以及 80% 命中率下的日成本：

| 模型 | 缓存读取（8.0 折） | 80% 命中的日成本 |
|---|---|---|
| claude-sonnet-5-5 | $0.16 | $2.50（原 $4.80） |
| gpt-5.3-codex | $0.14 | $3.02（原 $5.04） |
| gemini-3.7-flash | $0.06 | $0.94（原 $1.80） |

如果你的 Agent 每轮发同样的系统提示词和仓库地图，80% 的命中率并不夸张。缓存怎么路由，见[提示词缓存与缓存亲和性路由](https://poixeai.github.io/blog/posts/zh/prompt-caching-affinity-routing-explained/)。

## 免费的那一层：106 个模型 + CLI2API

同一个目录里共有 **186 个模型**，其中 **106 个** 在免费清单里，可以按日配额免费调用。配额按桶给，不是一刀切：

| 配额桶 | 免费账号 | 付费账号 |
|---|---|---|
| 大杯（日请求 / 每分钟） | 5 / 2 | 20 / 2 |
| 小杯（日请求 / 每分钟） | 50 / 20 | 1,000 / 20 |
| Claude Code（CLI2API，日请求 / 日 token / 每分钟） | 200 / 200 万 / 10 | 相同 |
| Codex CLI（CLI2API，日请求 / 日 token / 每分钟） | 1,000 / 1,000 万 / 20 | 相同 |

Claude Code 桶的模型是 `claude-sonnet-4-6`、`claude-haiku-4-5-20251001`，Codex 桶是 `gpt-5.4`、`gpt-5.4-mini`。免费清单里还有老的 Claude、Gemini、DeepSeek 型号和 `qwen3-coder-480b-a35b-instruct`。明细见[186 个模型里有 106 个免费](https://poixeai.github.io/blog/posts/zh/106-of-186-models-are-free-what-poixe-free-tier-covers/)。

## 一个 Key、三种协议、$5 起充

![Poixe AI 文档里的计费说明页](../../../assets/images/blog/cheapest-llm-api-for-coding-2.png)

*截图：Poixe AI 文档「模型价格」页（2026-12-17）。*

- **计费**：先按官方价算官方费用，再打 8.0 折平台折扣，最后从美元余额里扣。**$5 起充**。
- **接口地址**：OpenAI 兼容客户端用 `https://api.poixe.com/v1`；Anthropic 协议客户端（Claude Code）用 `https://api.poixe.com`，**不带 `/v1`**；Codex CLI 走 Responses 协议，用的是同一个 Key。
- **超时**：主接口经过 Cloudflare，有 120 秒硬超时。长时间跑 Agent 建议换直连的副接口 `api-eu-central-1-dc8.poixe.com` 或 `api-eu-central-1-dc15.poixe.com`（约 600 秒）；已经扣费但被超时切断的响应，可以用 [Recoveries API](https://poixeai.github.io/blog/posts/zh/recoveries-api-recover-timed-out-response/) 取回。

## 说「最便宜」之前

这里的「最便宜」只指上面表里这些模型、在同一个 Key 下、按 2026 年 12 月 17 日的价格算出来的结果。价格会跟着厂商更新变动，下预算前先打开 [poixe.com/pricing](https://poixe.com/pricing) 确认你要用的那个 ID 当前那一行。另外把重试算进去：撞上 120 秒超时再重试一次，两次都是要付钱的。

## 参考来源

- Poixe AI 价格页（2026-12-17 快照）：https://poixe.com/pricing
- Poixe AI 公开价格数据接口：https://backend.poixe.com/api/tool/price_v2
- Poixe AI 模型列表（`/v1/models`，186 个模型）：https://api.poixe.com/v1/models
- Poixe AI 免费模型与配额：https://poixe.com/products/free 、https://backend.poixe.com/api/tool/free_model_summaries
- CLI2API 免费配额：https://backend.poixe.com/api/tool/cli2api_free_model_summaries
- Poixe AI 文档（计费、接口地址、提示词缓存）：https://docs.poixe.com
