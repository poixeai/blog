---
title: "免费 GPT API 2026：OpenAI 官方不送额度，3 条真能白用 GPT 的路子（含 100+ 免费模型）"
pubDatetime: 2026-12-18T08:20:00Z
modDatetime: 2026-12-18T08:20:00Z
description: "免费 GPT API 没有官方的免费 Key：OpenAI 新账号至少预付 5 美元，Usage tiers 里的 Free 是每月 100 美元上限不是送的额度。真正能白用 GPT 模型的有 3 条路——数据共享免费 Token、ChatGPT Pro/Business 每月 API credits、以及中转站 100+ 个免费模型，附各自配额与踩坑点。"
tags: [openai, free-models, api-gateway, api-tips]
draft: false
ogImage: "../../../assets/images/blog/free-gpt-api-2026-cover.png"
---

![Poixe AI 免费模型页：大杯、小杯与 CLI2API 配额](../../../assets/images/blog/free-gpt-api-2026-cover.png)

*Poixe AI 免费模型页，四个独立配额桶：大杯、小杯、Claude Code、Codex。2026-12-18 截图。*

天天有人搜「免费 GPT API」，先说结论：OpenAI 官方不发免费 Key，Usage tiers 里的「Free」是消费上限，不是送的余额。建 Key 不花钱，但新账号不充值，第一个请求就跑不通。

不过「白用 GPT 模型」确实有路，一共 3 条，其中 2 条是 OpenAI 官方项目。下面每条都按 OpenAI 官方文档和 Poixe 实时配额页在 2026 年 12 月 18 日核对过。

## 先纠正一个被到处误读的数字

OpenAI 速率限制文档里的用量层级表有 4 行，第一行写着 Free，很多人以为新号送额度。看列名：

| 层级 | 资格 | 用量上限 |
|---|---|---|
| Free | 用户需在允许的地区 | 每月 $100 |
| Build | 累计充值 $5 | 每月 $500 |
| Launch | 累计充值 $100 | 每月 $5,000 |
| Grow | 累计充值 $500 | 每月 $200,000 |

![OpenAI API 文档 Usage tiers 表格](../../../assets/images/blog/free-gpt-api-2026-2.png)

*OpenAI 文档的 Usage tiers 表：最后一列是「一个月最多能花多少」，不是余额。2026-12-18 截图。*

「Usage limits」限制的是这个月最多能花多少，不是账上的钱。OpenAI 的预付账单帮助页写得更直白：新 API 账号默认预付制，最低充值 **5 美元**（表单默认 10 美元），auto-reload 默认开启，购买的额度 1 年过期，未用完不退。余额为 0 的账号调用只会收到 `429 credit_balance_exhausted`。网上说「新账号送 5 美元」的内容，在现在的 OpenAI 文档里已经找不到依据。

## 路子 1：数据共享免费 Token（官方最大方的一条）

OpenAI 有个不太显眼的项目：符合条件的组织开启「与 OpenAI 共享 API 输入输出」，每天就能在指定模型上白用一批 Token。官方帮助页把数字写得很清楚：

| 层级 | 快模型组 / 每天 | 小模型组 / 每天 |
|---|---|---|
| Build | 25 万 Token | 250 万 Token |
| Launch、Grow | 100 万 Token | 1,000 万 Token |

快模型组包括 `gpt-6.1-sol`、`gpt-6-astra`、`gpt-6-sol`、`gpt-6-luna` 等；小模型组包括 `gpt-5.6-terra`、`gpt-5.6-luna`、`gpt-5.4-mini`、`gpt-5.1-codex-mini` 等。注意 GPT-6.3 Astra 不在列表里，用前先看一眼官方名单。

坑在这里：

- 账号仍需要**正余额**，所以绕不开那 5 美元首充。
- 只有组织 Owner 能在数据共享设置页开启；看得到「You're eligible for free daily usage」才有资格。开了 Zero Data Retention 的账号不能参加。
- 微调模型、微调训练、evals 和工具调用不算。
- 每天 UTC 00:00 重置；两组额度各自独立；如果某一条请求会让当天累计超出上限，**整条请求**按正常价计费。
- OpenAI 说终止该计划前会提前 30 天通知。

## 路子 2：ChatGPT Pro / Business 送的每月 API credits

2026 年 10 月起，付费 ChatGPT 订阅自带每月 API credits，可以绑定到自己的 API 组织：

| 订阅 | 每月 API credits |
|---|---|
| ChatGPT Pro（$100 档） | $100 |
| ChatGPT Pro（$200 档） | $200 |
| ChatGPT Pro（$500 档） | $500 |
| Business Standard 席位 | 每付费席位 $20，工作区共享池 |
| Business Premium 席位 | 每付费席位 $100，工作区共享池 |
| Business 工作区封顶 | 合计每月 $500 |

Plus 和免费版不参加，订阅需满 7 天才能领，额度每个账单周期末过期、不结转。周期中途领取首月按剩余天数折算；按年付费的 Business 工作区一次性发放全年，封顶 $6,000。所以如果你本来就在为聊天产品付 Pro 或 Business，这条路确实不用多花钱——但那笔钱其实是订阅费。

## 路子 3：中转站的免费模型（不用 OpenAI 账号）

对多数开发者最省事的是中转站自带的免费额度。Poixe AI 免费模型页现在标注覆盖率「超 57%」，分成 4 个每天独立刷新的配额桶：

| 桶 | 每分钟请求 | 每天请求（未充值 → 已充值） | 单请求 Token |
|---|---|---|---|
| 大杯模型 | 2 rpm | 5 → 20 | 4,000 输入 / 2,000 输出 |
| 小杯模型 | 20 rpm | 50 → 1,000 | 4,000 输入 / 4,000 输出 |
| CLI2API — Claude Code（Anthropic Messages） | 10 rpm | 200 | 10 万 tpm / 200 万 tpd |
| CLI2API — Codex（OpenAI Responses） | 20 rpm | 1,000 | 20 万 tpm / 1,000 万 tpd |

免费聊天模型在模型名后加 `:free` 后缀，文档里的例子是 `gpt-5.2:free`。两条规则要注意：`:free` 只能走 OpenAI Chat Completions 协议，而且只能走默认路由（不能带 `openai/` 这类厂商前缀）。单请求输入上限 4,000 Token，长提示会被拒——适合冒烟测试、分类和轻量个人使用，不适合生产。

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "gpt-5.2:free",
    "messages": [{"role": "user", "content": "用一句中文打个招呼"}]
  }'
```

Key 在 `poixe.com/token` 建，Base URL 是 `https://api.poixe.com/v1`。超出免费额度后，付费模型用同一个 Key，按官方价 8.0 折计费，5 美元起充。

## 怎么选？

| 需求 | 用哪条 |
|---|---|
| 一分钱不花先跑通 SDK / 协议 | Poixe 小杯 `:free`，50 次/天 |
| 0 预算跑 Claude Code / Codex CLI | Poixe CLI2API 免费桶 |
| 要 GPT-6 Astra 且提示词超过 4k Token | OpenAI 数据共享 Token（需有 5 美元余额） |
| 本来就有 ChatGPT Pro / Business | 先领每月 API credits |

## 参考来源

- OpenAI 速率限制与用量层级：https://developers.openai.com/api/docs/guides/rate-limits
- OpenAI 数据共享免费 Token：https://help.openai.com/en/articles/10306912-sharing-feedback-evaluation-and-fine-tuning-data-and-api-inputs-and-outputs-with-openai
- OpenAI 预付账单：https://help.openai.com/en/articles/8264644-what-is-the-free-tier
- ChatGPT 订阅赠送 API credits：https://help.openai.com/en/articles/20001626-api-credits-benefit-for-eligible-chatgpt-subscriptions
- Poixe AI 免费模型与配额：https://poixe.com/products/free
- Poixe 模型命名与 `:free` 规则：https://docs.poixe.com/cn/api-reference/introduction/model-naming
- Poixe 模型列表（`/v1/models`，2026-12-18 实测 185 个）：https://api.poixe.com/v1/models
