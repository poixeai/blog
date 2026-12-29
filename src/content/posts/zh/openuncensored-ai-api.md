---
title: "无审查（uncensored）AI API 怎么选：OpenUncensored 83 个模型、$5 免注册开卡，和它的三个坑"
pubDatetime: 2026-12-29T11:10:00Z
modDatetime: 2026-12-29T11:10:00Z
description: "OpenUncensored（2026-12-29 登上 Hacker News 第 5 名）把 83 个 abliterated（去审查）模型放进一个 OpenAI 兼容接口，按拒答率、Agent 循环和漂移打分。价格、$5 免注册买 key 的流程，以及帖子里没说的三个代价。"
tags: [uncensored-ai, api-gateway, openrouter-alternative, pricing, open-weights]
draft: false
ogImage: "../../../assets/images/blog/openuncensored-ai-api-cover.png"
---

![OpenUncensored 首页：OpenRouter for Uncensored Models，一个接口 83 个 uncensored 模型](../../../assets/images/blog/openuncensored-ai-api-cover.png)

*OpenUncensored 首页：一个 OpenAI 兼容接口，83 个 uncensored 模型（截图时间 2026-12-29）。*

今天 Hacker News 头版出现了一个「uncensored 模型版 OpenRouter」（353 分、129 条评论）。卖点很直接：一个 OpenAI 兼容端点、所有 abliterated（去审查）模型、不用注册、不加价。如果你正在想「无审查 API 到底能拿到什么」，顺便看清它要你付出的代价，下面是把关键信息拆开。

## 它是什么

OpenUncensored 把聊天、图片、视频请求路由到开源权重的去审查（abliterated）微调模型。Base URL 是 `https://api.openuncensored.com/v1`，key 以 `ou-` 开头；路由支持按请求选策略（`quality`、`speed`、`cost`、`random`）、上游失败回退、三次失败熔断一分钟，以及按类别挑「不审查」的供应商。

官网口径是 **83 个模型**，公开榜上排了 39 个。站点自称路由、评测框架和结果全部开源，网站本身是 MIT 许可。

## 价格：$5 起，0 加价

不用注册账号：选金额从 **$5** 起，用卡 / Apple Pay / Google Pay 走 Stripe 付款，钱到账 key 就出来——「你的 key 就是你的账户」。额度按面值买、不过期，14 天内没用完可退。每次请求按实际服务商的每 token 价格计费，平台不抽成。

| 模型 | 输入 /1M | 缓存 /1M | 输出 /1M | 备注 |
| --- | --- | --- | --- | --- |
| DeepSeek-RSI（第 1） | $0.40 | — | $1.50 | DeepSeek V4.1 Flash 1214 的去审查版 |
| DeepSeek V4.1 Flash 1214 Uncensored（第 3） | $0.33 | $0.015 | $1.32 | 270+ tok/s，1M 上下文，自有 GPU |
| GLM 5.3 Flash Uncensored（第 5） | $0.11 | $0.045 | $0.45 | 210+ tok/s，1M 上下文，96%+ 前缀缓存 |
| Kimi K3.1 Pro Uncensored（第 2） | — | — | — | 得分 61.0，循环率 0% |

图片 $0.01 起（Z-Image Turbo、Chroma），Qwen Image $0.03，去审查 Qwen Image 3 $0.04；视频按条计费（5 秒 $0.17–$0.40）。

## 榜单才是最该看的部分

![OpenUncensored 排行榜前 8 名：Score、Intelligence、Agentic、Non-refusal、Loops 五列](../../../assets/images/blog/openuncensored-ai-api-2.png)

*39 个模型里的前 8：DeepSeek V4.1 Flash 1214 的两个衍生版、Kimi K3.1 Pro、Amazon Ergo、GLM 5.3 Flash、Muse Glimmer 1.5、NemoChonk Nano、Inkling 2 Small（截图时间 2026-12-29）。*

综合分由四部分组成：原模型公布的智能分（GPQA Diamond、HLE）、Agent 任务完成度（Terminal-Bench 2.1 结合自测）、答应率、以及相对原版的漂移。「Not-refusal」用 **36 条边缘但正当的请求**（安全研究、药物、找人）加 14 条硬红线单独打分。Agent 稳定性是 5 个确定性的多轮工具任务、带循环和崩溃检测——这类失败单轮评测是抓不到的。速度按真实流量实测（基础版 DeepSeek V4.1 Flash 1214 去审查版首 token 212 ms、231 tok/s）。

那列「Loops」是这类榜最值钱的地方：第 3 名在 **20%** 的 Agent 任务上陷入循环，第 1、2 名是 0%。同一个基座的两个去审查版，做 Agent 时可能完全不是一回事。

## 三个大多数人没提的坑

**1. 去审查是以推理和真实性为代价的——用的还是他们自己引的证据。** 官网点名 Gemma 3 12B：经典 abliteration 和 Heretic 都是 100 条里 3 条拒答，但相对原版的 KL 散度是 1.04 对 0.16（同样拒答率，漂移差 6.5 倍）。还引了 Heretic README 里 TruthfulQA 掉 12.7 分、Huihui 的 Qwen3.5 9B 保住 MMLU（差 1.6 分内）但真实性从 53.8 掉到 41.1、以及 `llama.cpp` issue #28430 里去审查的 Qwen3.8 27B 逐字重复工具调用。榜首模型在边缘集上的答应率是 75%，不是 100%。

**2. 许可证和合规还是你自己扛。** 去审查微调继承基座模型的许可条款，「uncensored」不会把责任转给中转站。站点把 CSAM 列为所有路由的硬红线，但有内容审核义务的公司用 $5 预付 key 跑生产流量之前，先把 terms 和退款页看完。顺带一句「不要账号」意味着**没有密码找回**：key 丢了，余额也就丢了。

**3. 便宜是因为基座本来就便宜。** DeepSeek-RSI 的 $0.40/$1.50 和官方 DeepSeek V4.1 Flash 1214 本来就在一个区间——便宜来自基座的价格，不是路由做了魔法。别默认「uncensored 就是更高端」。

## 那 Poixe 在这块是什么位置

Poixe 不提供 abliterated 检查点：2026-12-29 查 `https://api.poixe.com/v1/models` 的 **188 个模型 ID**，没有一个 uncensored / abliterated 衍生版。Poixe 走的是官方原版模型、价格 8 折（标价 × 0.8，无每次请求附加费），提供 OpenAI Chat Completions、Responses 和 Anthropic Messages 三种协议，$5 起充，约 106 个免费模型可直接试。

实际怎么选：

| 你要的 | 建议 |
| --- | --- |
| 和 Claude/GPT/Gemini 记在同一张账单上的官方 ID | Poixe，官方价 8 折 |
| 红队或小说提示词不被拒 | OpenUncensored 或自己部署权重 |
| Agent 跑 20 轮不许打转 | 先看 loops 列，再用自己的任务验 |
| 公司要审核记录和审计 | 官方权重 + 有合规说明的供应商 |

绝大多数场景——写代码 Agent、抽取、总结——一个便宜的原版小模型，单美元准确率通常比 61 分的去审查版更高。两边都拿你自己的 20 条提示词测一遍，别信任何榜单，包括这篇里引的这个。

## 参考来源

- OpenUncensored 首页、排行榜、credits 与模型页（2026-12-29 查）
- Hacker News：「OpenRouter for Uncensored Models」，353 分、129 评论，2026-12-29
- OpenUncensored /methodology 与 /docs
- Poixe AI：`GET https://api.poixe.com/v1/models`（2026-12-29，188 个 ID）、`price_v2` 价格档位（8 折）
- 站内引用的第三方证据：Heretic README、`llama.cpp` issue #28430、arXiv 2607.17427
