---
title: "Perplexity 免费编程到 2027 年 1 月 31 日：DeepSeek V4.1 Flash 与 Amazon Ergo 1.0 当编排模型不要钱，哪些情况照常扣费"
pubDatetime: 2026-12-30T19:20:00Z
modDatetime: 2026-12-30T19:20:00Z
description: "Perplexity 12 月 27 日宣布：付费 Pro、Max、Enterprise 用户在 Mac、Windows 客户端和 CLI 里用 DeepSeek V4.1 Flash 或 Amazon Ergo 1.0 免 token 费，到 2027 年 1 月 31 日。免费只覆盖「编排模型」，转派给 Claude/GPT 的部分照常扣 credits，API 也不在内。附官方价目表、10M+2M 账单实算、1 月 15 日 1017 快照下线坑，以及和 Poixe 8 折价的对比。"
tags: [perplexity, deepseek, free-tier, api-pricing, coding-agent]
draft: false
ogImage: "../../../assets/images/blog/perplexity-free-deepseek-v4-1-flash-cover.png"
---

![Perplexity Orchestrator Models & Pricing 页面，DeepSeek 标签页已选中，2026-12-31 截图](../../../assets/images/blog/perplexity-free-deepseek-v4-1-flash-cover.png)

*Perplexity 自家价目表里正在「免费送」的两个模型：`perplexity/deepseek-v4.1-flash` 与 `-1214`，输入 $0.30 / 输出 $1.20 每百万 Token，缓存读 $0.006。截图于 2026-12-31。*

12 月 27 日，Perplexity 在 X 上宣布：付费的 Pro、Max、Enterprise 用户可以在 Mac 客户端、Windows 客户端和 Perplexity CLI 里免费使用 **DeepSeek V4.1 Flash** 或 **Amazon Ergo 1.0** 编程，活动持续到 **2027 年 1 月 31 日**。原文很短：在客户端模型选择器里选其中一个，或在 CLI 里输入 `/model`。这条帖子已被阅读 12.6 万次——想在 1 月省点编程代理费的人显然很多。

但决定你到底能不能省钱的细节，不在标题里，而在后续说明和 Perplexity 自己的文档里。

## 「免费」只覆盖编排模型

Perplexity 用的是一套多模型 harness：其中一个模型担任**编排模型（orchestrator）**，负责读仓库、拆步骤、调工具，还可以把某个子任务转交给 Claude、GPT、Gemini 或 Grok。Perplexity 在后续帖里说明，免单只适用于 DeepSeek V4.1 Flash 或 Ergo 1.0 处于编排位置时。

于是：

- **免费**：编排模型自己消耗的 Token。
- **照常计费**：转派给其他模型的部分。一个不断升级到前沿模型的会话，会看到编排那一行是 0，其余行照常出账。
- **不包含**：免费账号、网页版、以及 Perplexity API。Orchestrator API 的价目表上，这两个模型仍是正常价格。

另外还有一笔钱先到期。12 月 24 日 Perplexity 给付费的 Mac / Windows / CLI 用户发了 100,000 个假期 credits（按 100 credits = $1 折算约 $1,000），**2027 年 1 月 2 日 23:59（太平洋时间）过期**。这笔先用掉，再谈免单。

## 免掉的到底是什么价

两个模型都属于**Tier 0**（最低使用档），新账号就能调。下表来自 `docs.perplexity.ai/docs/orchestrator/models`，2026-12-31 读取。

| 模型 ID | 输入 / 输出 / 缓存读（$/1M） | 上下文 / 最大输出 | 备注 |
| :--- | :--- | :--- | :--- |
| `perplexity/deepseek-v4.1-flash` | 0.30 / 1.20 / 0.006 | 262,144 / 65,536 | 对应 V4.1-Flash-1017，**2027-01-15 下线** |
| `perplexity/deepseek-v4.1-flash-1214` | 0.30 / 1.20 / 0.006 | 1,048,576 / 393,216 | 12 月 14 日快照，建议选它 |
| `amazon/ergo-1.0` | 1.00 / 3.00 / 0.03 | 1,000,000 / 131,072 | 严格零留存（strict ZDR）组织不可用；缓存写入按 1.25 倍计 |

![同一份 Perplexity 价目表的 Amazon 标签页：amazon/ergo-1.0 输入 $1.00、输出 $3.00 每百万 Token](../../../assets/images/blog/perplexity-free-deepseek-v4-1-flash-2.png)

*Amazon 标签页：`amazon/ergo-1.0` 标价输入 $1.00、输出 $3.00、缓存读 $0.03 每百万 Token。截图于 2026-12-31。*

Ergo 1.0 是亚马逊 12 月 1 日发布的开源权重模型：1.1 万亿参数 MoE、每 Token 激活 550 亿、100 万上下文。DeepSeek V4.1 Flash 偏编程与终端场景，Perplexity 在 12 月 15 日把 1214 快照加进了 Orchestrator API。

## 五周「免费」值多少钱

拿一个月的量来算：1000 万未命中缓存输入 + 200 万输出。

| 工作量 | DeepSeek V4.1 Flash | Amazon Ergo 1.0 |
| :--- | ---: | ---: |
| 10M 输入 + 2M 输出（Perplexity 标价） | $5.40 | $16.00 |
| 1 月 31 日前当编排模型 | $0 | $0 |
| 100M 输入 + 20M 输出（标价） | $54.00 | $160.00 |
| 10M 输入 + 2M 输出（Poixe `deepseek-flash`，8.0 折） | $4.30 | 未上架 |

Poixe 那行是同一份 V4.1 Flash 权重走中转的价格：Poixe 把 `deepseek-flash`（以及旧名 `deepseek-v4-flash`）标在 $0.2985 输入 / $1.194 输出 / $0.00597 缓存 每百万 Token，按 8.0 折算是 **$0.2388 / $0.9552 / $0.00478**（2026-12-31 查 `price_v2`）。一半输入命中缓存时这笔量降到 $3.13。Poixe 当时的 188 个模型 ID 里没有 `amazon/ergo-1.0`（同日查 `api.poixe.com/v1/models`），所以 Ergo 目前还是 Perplexity 或 Bedrock 的模型。

现实检查：如果你的编排模型把其中 20% 的 Token 转给 Claude Opus 5.6，这一份在 Perplexity 标价下就要 $16——比同一配比按标价算出的 $28.80 还多一半。这里的「免费」是免监督层的费，不是免编程的费。

## 三个会咬人的地方

1. **1017 这个 ID 会在免费期里死掉。** `perplexity/deepseek-v4.1-flash` 是 10 月 17 日快照，2027 年 1 月 15 日下线，比活动结束早两周。如果默认保存的是它，现在就换成 `perplexity/deepseek-v4.1-flash-1214`，两个 ID 单价一样。
2. **Enterprise 和 Ergo 在 Perplexity 两处页面自相矛盾。** 公告把 Enterprise 列为适用套餐；一份最后修改于 12 月 25 日的帮助页却说 Enterprise 的 Computer 套餐里没有 Ergo。以你自己客户端的模型选择器为准。
3. **Ergo 的 API 怪癖没变。** 严格零留存组织不能调它；它不支持 AI 内容水印；一次请求里若 strict 函数工具超过 70 个、或联合类型参数超过 16 个，API 会悄悄关掉 strict 模式而不是报错。

## 怎么打开

1. 用付费 Pro、Max 或 Enterprise 账号登录 Mac 客户端、Windows 客户端或 Perplexity CLI。
2. 客户端里打开模型选择器，选 DeepSeek V4.1 Flash 或 Amazon Ergo 1.0；CLI 里输入 `/model`。
3. 开一个会话，盯住用量页：编排那行应该是 $0，被转派的那些行不该是。

## Perplexity 图什么

这招它玩过一次。API changelog 记着 DeepSeek V4.1 Flash 和 GLM 5.3 Flash 在 Orchestrator API 上 12 月 2 日到 16 日免过费，那次没有续；现在的活动刻意把 API 排除在外。这一轮覆盖面更窄（只有桌面端和 CLI）但长得多，看起来更像养成习惯：让开发者习惯在 Perplexity 的 harness 里用开源权重模型当调度。

对走 API 计费的人来说，12 月 27 日什么都没变。DeepSeek 官网 `deepseek-flash` 仍是峰时 $0.30 / $1.20 每百万、错峰半价；Poixe 8.0 折是 $0.2388 / $0.9552。已经付了 Pro 的人，1 月就开免费编排、把 credits 留给会升级到前沿模型的任务；本来没付的人，为这个活动单买一个月 Pro，只有你确实要在桌面端或 CLI 里编程才回得了本。

## 参考来源

- [Perplexity 官方 X 公告，2026-12-27 21:56 UTC](https://x.com/perplexity_ai/status/2137306673471742213)（2026-12-31 经 fxtwitter API 读取原文）
- [Perplexity API 文档：Orchestrator Models & Pricing](https://docs.perplexity.ai/docs/orchestrator/models)（模型 ID、价格、上下文上限、1017 下线、Ergo 限制，2026-12-31 读取）
- [AlphaSignal：Perplexity Drops Fees for DeepSeek V4.1 Flash and Ergo Coding Agents](https://alphasignal.ai/news/perplexity-drops-fees-for-deepseek-v4-1-flash-and-ergo-coding-agents)
- [i10x.ai：Perplexity coding gets free DeepSeek and Amazon Ergo until January 31](https://i10x.ai/news/perplexity-coding-free-deepseek-amazon-ergo-january-2027)（后续帖口径、$28.80 / $16 转派算法、12 月 2–16 日 API 免费记录）
- [dev.to：Perplexity Makes DeepSeek Flash and Amazon Ergo Free Until January 31](https://dev.to/paullovelace/perplexity-makes-deepseek-flash-and-amazon-ergo-free-until-january-31-orchestrator-tokens-cost-1ic4)（Enterprise/Ergo 矛盾与 credits 到期）
- [Perplexity 100,000 假期 credits 说明](https://poixeai.github.io/blog/posts/zh/perplexity-holiday-credits-100000/)（100 credits = $1，2027-01-02 到期）
- `https://backend.poixe.com/api/tool/price_v2` 与 `https://api.poixe.com/v1/models`（2026-12-31 读取，188 个模型 ID，无 Ergo）
- [docs.poixe.com 计费说明](https://docs.poixe.com/cn/docs/models-pricing/pricing) 与 [poixe.com/pricing](https://poixe.com/pricing)
