---
title: "Codex API Key 还是 ChatGPT 订阅：Plus、Pro、按量计费到底哪个划算（2026）"
pubDatetime: 2026-12-18T03:10:00Z
modDatetime: 2026-12-18T03:10:00Z
description: "Codex CLI 可以用 ChatGPT 登录，也可以用 API Key。把 Free、Go、Plus、Pro（$100–$500）和走中转按 token 计费的真实单价算一遍。"
tags: [codex, codex-cli, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-api-key-vs-subscription-cover.png"
---

![OpenAI Codex 定价页：Free $0、Go $8、Plus $20、Pro $100 起](../../../assets/images/blog/codex-api-key-vs-subscription-cover.png)

*OpenAI 的 Codex 定价页（2026-12-18 截图）：用 API Key 的会话按 API 价格单独计费，不占 ChatGPT 套餐额度。来源：learn.chatgpt.com。*

Codex CLI 有两扇门。一扇是 ChatGPT 登录，消耗套餐里的用量额度；另一扇是 API Key，每走一个 token 单独计费。OpenAI 文档写得很直白：用 API Key 的会话按 API 价格结算，不占 ChatGPT 额度。问题在于，按你实际的写代码方式，哪扇门更便宜。

## 先把套餐摊开

| 套餐 | 价格 | Codex 能用什么 |
|---|---|---|
| Free | $0 | GPT-6 Luna，标准速度，桌面端（分批开放） |
| Go | $8/月 | 和 Free 一样 |
| Plus | $20/月 | Codex 网页版、CLI、IDE、iOS；云端代码审查；GPT-6.3 Astra / GPT-6.2 Sol / GPT-6 Luna；可用 credits 加量 |
| Pro | $100 / $200 / $500 每月 | Plus 全部，没有 5 小时上限，合资格档位可用 Ultrafast，并送 $100 / $200 / $500 的每月 API credits |
| Business | $20/人/月（年付，月付 $25） | 跨端 Codex、独立工作区、每席位 $20–$100 API credits |
| API Key | 按 token 计费 | 只能用在 CLI / SDK / IDE，没有云端功能；模型以 Key 实际可用为准 |

Plus 的额度按“每 5 小时本地消息数”估算：GPT-6.2 Sol 17–180 条，GPT-6.3 Astra 18–150 条，GPT-6.1 Terra 35–285 条，GPT-6 Luna 350–3,000 条。Pro 当前没有 5 小时上限，但可能仍有每周限制。开 Fast 模式，套餐额度消耗变成 2x–2.5x（GPT-6.2 Sol、Astra 是 2x）；Ultrafast 是 6x–8x。

## 套餐里的 credits 怎么算

额度用完后，付费套餐可以烧 ChatGPT credits。Codex 的 credits 费率按每百万 token 标：

![OpenAI 文档：ChatGPT 订阅用户可领取每月 API credits](../../../assets/images/blog/codex-api-key-vs-subscription-2.png)

*Pro 和 Business 用户还有一项单独的权益：每月赠送 API credits，和 Codex 套餐额度是两回事。来源：developers.openai.com。*

| 模型 | 输入 | 缓存输入 | 输出 |
|---|---|---|---|
| GPT-6.3 Astra | 200 credits | 10 | 1,000 |
| GPT-6.2 Sol | 50 | 2.5 | 250 |
| GPT-6.1 Terra | 25 | 1.25 | 125 |
| GPT-6 Luna | 2.5 | 0.25 | 12.5 |

OpenAI 给的参考是：“GPT-6.2 Sol 一次典型的 Codex 任务大约用 2–15 credits。”这套 credits 计费没有单独的缓存写入费；同一批模型的美元按量价，Astra 是 $8 / $40 每百万，Sol 是 $2 / $10，和 API 列表价一致。

Pro 送的 API credits 是另一回事：Pro $100 / $200 / $500 三档分别送 $100 / $200 / $500 的 OpenAI API credits 每月，Business 每席位送 $20（Standard）或 $100（Premium）。条件是订阅和 API 组织是同一个 owner、邮箱一致、订阅已满 7 天；首次发放按周期折算，没用完的当月到期作废，Business 按工作区共池、每月上限 $500。它是 OpenAI 自家 API 的 credits，搬不到别家。

## 走中转按量计费是多少钱

Poixe AI 上架的模型一律按官方价的 8.0 折计费，$5 起充，一个 Key 对应 185 个模型（2026-12-18 实测）。Codex 家族和 GPT-6 系列的价格（美元 / 每百万 token）：

| 模型 | 官方 输入 / 缓存 / 输出 | Poixe 输入 / 缓存 / 输出 |
|---|---|---|
| gpt-5.3-codex | $1.75 / $0.175 / $14 | $1.40 / $0.14 / $11.20 |
| gpt-5.2-codex | $1.75 / $0.175 / $14 | $1.40 / $0.14 / $11.20 |
| gpt-5.1-codex-max | $1.25 / $0.125 / $10 | $1.00 / $0.10 / $8.00 |
| gpt-5.1-codex-mini | $0.25 / $0.025 / $2 | $0.20 / $0.02 / $1.60 |
| gpt-6.3-astra | $8 / $0.40 / $40 | $6.40 / $0.32 / $32.00 |
| gpt-6.2-sol | $2 / $0.10 / $10 | $1.60 / $0.08 / $8.00 |
| gpt-6.1-terra | $1 / $0.05 / $5 | $0.80 / $0.04 / $4.00 |
| gpt-6-luna | $0.10 / $0.01 / $0.50 | $0.08 / $0.008 / $0.40 |

Codex 每一轮都把整段对话重新发一遍，缓存命中决定账单。按一次专注任务 60,000 输入 token（90% 命中缓存）+ 3,000 输出、一个长会话 400,000 输入（90% 命中）+ 20,000 输出来算：

| 模型 | 专注任务（官方） | 专注任务（Poixe） | 长会话（官方） | 长会话（Poixe） |
|---|---|---|---|---|
| gpt-5.3-codex | $0.06 | $0.05 | $0.41 | $0.33 |
| gpt-6.2-sol | $0.05 | $0.04 | $0.32 | $0.25 |
| gpt-6.3-astra | $0.19 | $0.15 | $1.26 | $1.01 |

按每次 $0.05 算，$20 大约能跑 400 次 gpt-5.3-codex 的专注任务，或者 61 个长会话。一个月 100 次专注任务不到 $5，比 Plus 还便宜；但如果一周都在跑长会话，$20 很快就会见底。

## 那到底选哪边

走中转按量计费更适合：不想付月费、想按任务换模型（改代码用便宜模型、难 bug 用旗舰）、一个 Key 同时给别的工具用。订阅更适合：你要云端代码审查、iOS 和网页版、账单可预期——而且如果你本来一个月就要花 $100 的 API 费，Pro 100 档等于把这 $100 以 API credits 的形式还给你。

在花钱之前，Poixe 的 CLI2API Codex 桶可以免费测试：20 请求/分钟、1,000 请求/天、1,000 万 token/天。一个提醒：主接口在 Cloudflare 后面有 120 秒超时，超时会返回 HTML 页面而不是 JSON，长会话记得开流式。

## 参考来源

- Codex 定价、套餐额度、credits 与速度倍率：https://learn.chatgpt.com/docs/pricing
- ChatGPT 套餐与定价：https://chatgpt.com/pricing/
- ChatGPT 订阅用户的 API credits：https://developers.openai.com/api/docs/guides/chatgpt-api-credits
- Codex CLI 登录与配置：https://developers.openai.com/codex/ ，以及我们的 [Codex CLI API Key 配置](/blog/posts/zh/codex-cli-api-key-setup/)
- Poixe AI 计费（8.0 折）与 base URL：https://docs.poixe.com 与 https://poixe.com/pricing
- Poixe AI 模型列表：https://api.poixe.com/v1/models（2026-12-18 实测 185 个）
- Poixe AI 价格快照：https://backend.poixe.com/api/tool/price_v2（2026-12-18）
