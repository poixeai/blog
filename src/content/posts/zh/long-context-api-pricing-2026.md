---
title: "长上下文 API 价格 2026：OpenAI 超 272K 翻倍、Gemini 超 200K 加价，Claude 只剩 Haiku 5.5 有 10 万门槛"
pubDatetime: 2026-12-18T01:10:00Z
modDatetime: 2026-12-18T01:10:00Z
description: "1M 上下文不等于 1M 同价：OpenAI 输入超过 272K 会把整次请求按长价重算，Gemini 3.1 Pro 超 200K 翻倍，Claude Haiku 5.5 超 10 万按 5 倍计价。各处门槛与真实账单算例，附 Poixe 8 折后的价格。"
tags: [api-pricing, long-context, openai, claude, gemini]
draft: false
ogImage: "../../../assets/images/blog/long-context-api-pricing-2026-cover.jpg"
---

![GPT-6.2 Sol 模型页：$2/$10 定价与 272K 长上下文规则](../../../assets/images/blog/long-context-api-pricing-2026-cover.jpg)

*OpenAI 的 gpt-6.2-sol 模型页，2026-12-18 截图：输入 $2 / 输出 $10（每百万 Token），以及「超过 272K 输入 Token 的请求，整次请求按长上下文费率计价」的说明。*

现在每家旗舰模型都说自己有 1M Token 上下文，而多数「LLM API 价格对比」还在报单一组输入/输出单价。这组价格只在一个隐藏门槛之下成立。一旦越过门槛，厂商并不是给超出的那点 Token 加价，而是把**整次请求**按更贵的费率重算。

2026 年 12 月，三个门槛分别是：OpenAI 的 272K 输入 Token、Google 的 200K（只剩 Gemini 3.1 Pro Preview），以及 Claude Haiku 5.5 的 10 万 prompt Token。Claude 其余型号和新的 Gemini 4 都是平价的。

## 一张表看三个门槛

| 厂商 | 模型 | 门槛 | 门槛前 → 门槛后（每百万 输入 / 输出） |
|---|---|---|---|
| OpenAI | gpt-6.2-sol | 272,000 输入 Token | $2 / $10 → $4 / $15 |
| OpenAI | gpt-6.3-astra | 272,000 输入 Token | $8 / $40 → $16 / $60 |
| OpenAI | gpt-6.1-terra | 272,000 输入 Token | $1 / $5 → $2 / $7.50 |
| OpenAI | gpt-6-luna | 272,000 输入 Token | $0.10 / $0.50 → $0.20 / $0.75 |
| Claude | Sonnet 5.5 | 无 | 1M 内平价 $2 / $10 |
| Claude | Opus 5.5 | 无 | 1M 内平价 $4 / $20 |
| Claude | Haiku 5.5 | 100,000 prompt Token | $0.10 / $0.50 → $0.50 / $2.50 |
| Gemini | 3.1 Pro Preview | 200,000 Token | $2 / $12 → $4 / $18 |
| Gemini | 4 Neon | 无 | 平价 $3 / $15 |
| Gemini | 4 Hydrogen | 无 | 平价 $1.50 / $7.50 |

## OpenAI：多 1K Token，整单重算

OpenAI 在定价页把「Short context」和「Long context」分成两列，规则只有一句：输入不超过 **272,000 Token（含缓存命中的输入）** 用短价；超过后，该请求的全部输入和输出 Token 都按长价算——输入和缓存费率 ×2，输出 ×1.5。

门槛是断崖式的：gpt-6.2-sol 输入 272K 是 $0.544，输入 273K 是 $1.092；多 1K Token 价格翻倍，因为前面那 272K 也要跟着重算。再加 4K 输出，一次 300K 输入、按标价「只值 $0.64」的请求，实际账单是 **$1.26**。

两个实际影响：

- **缓存命中不豁免。** 门槛按输入总量算（包含缓存读取），一份 90% 命中缓存的 280K prompt 依然进长价档。
- **过线之后，降档比硬扛便宜。** 300K 输入 + 4K 输出时，gpt-6.2-sol 要 $1.26，而 gpt-6.1-terra 按长价（$2 / $7.50）只要 $0.63。Terra 的长价输入恰好等于 Sol 的短价输入——换个型号直接省一半，而不是付 2 倍。

## Claude：1M 内平价，只有 Haiku 5.5 按长度分档

Anthropic 的文档最宽松：Claude 4.6 及之后（Haiku 5.5 除外）在标准价下包含完整的 1M Token 上下文——90 万 Token 的请求和 9 千 Token 的请求每 Token 单价相同，提示词缓存和 Batch 折扣也一样适用于整个窗口。Sonnet 5.5 跑 900K 输入 + 4K 输出是 $1.84，没有溢价。

Haiku 5.5 是例外：prompt **超过 100,000 Token** 就按 5 倍计价（$0.10 / $0.50 变成 $0.50 / $2.50）。这里 prompt 长度算的是全部输入 Token，包括缓存读取和写入；每个请求独立判定——哪怕一大半是缓存命中，只要总量过线就按高价算。

听起来吓人，但绝对金额仍然很小：120K prompt + 2K 输出在 Haiku 5.5 上是 $0.065（如果按基础价算只要 $0.013），仍然比同样请求跑 Sonnet 5.5 的 $0.26 便宜约 4 倍。

![Claude 定价文档的 Long context pricing 小节](../../../assets/images/blog/long-context-api-pricing-2026-2.jpg)

*Claude 文档「Long context pricing」，2026-12-18 截图：4.6 及以后 1M 上下文按标准价，Haiku 5.5 按 prompt 长度分档（10 万 Token 以上为高价）。*

## Gemini：200K 分档只剩一个型号

Google 当前的定价页里，按长度分档的只剩 **Gemini 3.1 Pro Preview**：200K 以内 $2 / $12，超过 $4 / $18。250K 输入 + 4K 输出实际按 $1.072 计费，而用短价算是 $0.548。

Gemini 4 系列则是平价：4 Carbon $4 / $20、4 Neon $3 / $15、4 Hydrogen $1.50 / $7.50（每百万 Token），表格里没有 prompt 长度这一行。这会改变长 prompt 的算法：900K 输入 + 4K 输出时，Gemini 3.1 Pro Preview 要 $3.67，而更新的「中端」Gemini 4 Neon 只要 $2.76。长上下文场景里，平价型号可能比标价更高的「Pro」更便宜。

## 同样的请求在 Poixe AI 上多少钱

Poixe AI 的计费逻辑是：先按厂商官方单价算出官方费用，再乘平台折扣——目前统一 8 折（官方美元价的 80%）。价目表里同样带着厂商的条件行：gpt-6.2-sol 有 `标准` 和 `上下文 > 272k tokens`，claude-haiku-5-5 有 `上下文 > 100000 tokens`，gemini-3.1-pro-preview 有 `上下文 > 200000 tokens`（2026-12-18 快照）；请求落在哪一档，折扣就叠在哪一档上。

| 请求 | 官方价 | Poixe 8 折 |
|---|---|---|
| gpt-6.2-sol，300K 入 + 4K 出（长价档） | $1.26 | $1.01 |
| gpt-6.1-terra，300K 入 + 4K 出（长价档） | $0.63 | $0.50 |
| claude-sonnet-5-5，900K 入 + 4K 出（平价） | $1.84 | $1.47 |
| claude-haiku-5-5，120K 入 + 2K 出（超 10 万） | $0.065 | $0.052 |
| gemini-3.1-pro-preview，250K 入 + 4K 出（长价档） | $1.07 | $0.86 |
| gemini-4-neon，900K 入 + 4K 出（平价） | $2.76 | $2.21 |

一把 Key 在 2026-12-18 覆盖 185 个模型，四种协议（Chat Completions、Responses、Anthropic Messages、Gemini Content），基址 `https://api.poixe.com/v1`；Anthropic Messages 的 SDK 基址是不带 `/v1` 的 `https://api.poixe.com`。付费模型 $5 起充，免费模型另见免费页。

## 五条经验

1. **算门槛，不要只算标价。** prompt 接近 272K（OpenAI）、200K（Gemini 3.1 Pro）或 100K（Haiku 5.5）时，删掉或摘要到门槛以下，别为多几千 Token 过线。
2. **缓存 Token 也是输入 Token。** 在 OpenAI 和 Haiku 5.5 上，缓存命中再便宜也要计入门槛。
3. **长 prompt 比档位，不比旗舰。** gpt-6.1-terra、Gemini 4 Neon、Claude Sonnet 5.5 的长价都可能低于旗舰的长价。
4. **5 万 Token 的活不用买 1M 窗口。** 平价 1M 只有真的填满才有意义。
5. **价目表要看条件行。** 一个模型只写一个价格的表，看不出它有没有长上下文档。

## 参考来源

- OpenAI API 定价页（Short / Long context 两列与 272K 规则）：https://developers.openai.com/api/docs/pricing
- OpenAI 模型页 — gpt-6.2-sol 定价说明：https://developers.openai.com/api/docs/models/gpt-6.2-sol
- Anthropic（Claude）API 定价 — Model pricing 与 Long context pricing：https://platform.claude.com/docs/en/about-claude/pricing
- Google Gemini Developer API 定价 — Gemini 4 Carbon/Neon/Hydrogen 与 Gemini 3.1 Pro Preview：https://ai.google.dev/gemini-api/docs/pricing
- Poixe 文档 — 计费逻辑（先算官方费用，再乘平台折扣）：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe 模型价格数据（各条件行的官方价，2026-12-18 快照）：https://backend.poixe.com/api/tool/price_v2
- Poixe AI 价格页：https://poixe.com/pricing · 模型列表：https://api.poixe.com/v1/models（2026-12-18 实测 185 个）
