---
title: "AI API 价格指数（2026 年 12 月）：新模型中位价涨了 78%，便宜的还藏在哪"
pubDatetime: 2026-12-26T03:15:00Z
modDatetime: 2026-12-26T03:15:00Z
description: "AI Pulse 12 月 26 日的 API 价格指数：近 90 天上架的新模型中位输出价 2.67 美元/百万 token，比前 90 天贵 78%。月度中位价、各家实验室中位价、DeepSeek 0.01 与 0.15 美元的区别，以及 Poixe 0.8 折对照表。"
tags: [llm-api, pricing, api-gateway, deepseek]
draft: false
ogImage: "../../../assets/images/blog/ai-api-price-index-cover.png"
---

![AI Pulse AI API 价格指数页面，2026 年 12 月 26 日截取](../../../assets/images/blog/ai-api-price-index-cover.png)

*AI Pulse 的 AI API 价格指数页面，2026 年 12 月 26 日截取。来源：aipulsetoday.com。*

都说 2026 年 token 越来越便宜。AI Pulse 在 12 月 26 日更新的这版 API 价格指数却给出了相反的观察：近 90 天上架的新模型，中位输出价是 **2.67 美元 / 百万 token**，比前 90 天上架的 1.50 美元贵了 78%；中位输入价从 0.36 美元涨到 0.60 美元。

这份指数不是厂商的宣传页：它每天抓 OpenRouter 的公开标价，截至 12 月 26 日覆盖 68 家提供方的 460 个模型，原始数据以 CSV 公开（CC BY 4.0）。想查「现在 API 大概什么价」，它是目前最好用的一份公开底表，同时也很适合用来提醒自己：标价变动的原因，往往和你的实际用量没多大关系。

## 这个月的核心数字

| 指标（2026-12-26） | 数值 |
|---|---|
| 跟踪模型数 | 460 个，68 家提供方 |
| 近 90 天新上架模型的中位输出价 | 2.67 美元 / 百万 token |
| 前 90 天同一指标 | 1.50 美元（+78%） |
| 近 90 天中位输入价 | 0.60 美元，此前 0.36 美元 |
| 支持 100 万 token 上下文的模型占比 | 42% |
| 最便宜的百万上下文模型 | DeepSeek V4.1 Flash 1214，输入 0.02 / 输出 0.10 美元 |
| 最贵的输出价 | o1-pro，600.00 美元 / 百万 |

最后两行之间差了 6000 倍。所谓「AI 的价格」从来不是一个数。

## 2026 年各月新模型的中位价

| 月份 | 新模型数 | 中位输入 | 中位输出 |
|---|---|---|---|
| 2026 年 12 月 | 26 | $0.45 | $1.80 |
| 2026 年 11 月 | 41 | $0.50 | $2.50 |
| 2026 年 10 月 | 30 | $0.65 | $2.85 |
| 2026 年 9 月 | 47 | $0.825 | $3.96 |
| 2026 年 8 月 | 33 | $0.15 | $0.647 |
| 2026 年 7 月 | 25 | $0.70 | $3.75 |

引用 78% 之前先看这张表：逐月看，新模型的中位输出价从 9 月的 3.96 美元一路降到 12 月的 1.80 美元。78% 是「最近 90 天」和「上一个 90 天」两个窗口的对比，而前一个窗口在 9 月那批 47 个模型上架前就结束了。它反映的是最近这批发售的结构，不代表以后会一路涨。

## 按实验室看：中位价会骗人

| 实验室 | 模型数 | 中位输出 | 最便宜的输出 | 最贵的输出 |
|---|---|---|---|---|
| Anthropic | 21 | $25.00 | Claude Haiku 5.5 $0.50 | Claude Fable 5 $50.00 |
| OpenAI | 40 | $11.00 | GPT-6 Luna Pro $0.50 | GPT-6.2 Cyber $200.00 |
| MoonshotAI | 12 | $10.00 | Kimi K3.2 Flash $1.20 | Kimi K3.1 Pro (TEE) $20.00 |
| Google | 32 | $7.50 | Gemma 4 26B A4B (TEE) $0.117 | Gemini Pro Latest $20.00 |
| Qwen | 29 | $1.56 | Qwen3.5-9B $0.125 | Qwen3.8 Max Prime $12.00 |
| DeepSeek | 14 | $0.474 | DeepSeek V4.1 Flash 1214 $0.10 | DeepSeek V4 Pro 0813 $3.96 |

Anthropic 的中位价 25 美元是 OpenAI（11 美元）的 2.3 倍，是 DeepSeek（0.474 美元）的 52 倍。但如果你大部分 token 花在改代码、补测试这类日常活，预算该按每家最便宜那一行算，而不是按中位数。

## 那个 0.01 美元，不是官方降价

指数在 12 月 23 日的变动记录里写着一笔 -93%：DeepSeek Flash Latest 输入从 0.15 降到 0.01 美元，输出从 0.60 降到 0.12 美元。当天其他价格追踪站也在 OpenRouter 上看到了同样的变化，DeepSeek V4.1 Flash 1214 也从 0.15/0.60 掉到同一档 0.01/0.12。

但 DeepSeek 自己的价目表是另一回事：

![DeepSeek 官方 Models & Pricing 页面，2026 年 12 月 26 日截取](../../../assets/images/blog/ai-api-price-index-2.png)

*DeepSeek 官方 Models & Pricing 页面，2026 年 12 月 26 日截取：`deepseek-flash` 错峰价输入 0.15（未命中缓存）、输出 0.60 美元，峰时 0.30 / 1.20 美元。*

所以 0.01 美元是 OpenRouter 上的第三方报价，不是 DeepSeek 官方 API 调价。同一周还有反过来的例子：GPT-5.6 Sol 在 OpenRouter 的标价涨了 10%，变成输入 5.50、输出 33 美元，而 OpenAI 官方仍是 5/30，Poixe 在打折前也是 5/30。看到价格变动，第一个要问的是「变的是哪一张价目表」。

## 0.8 折的网关会把账算成什么样

Poixe AI 在 2026 年 12 月 26 日 `/v1/models` 里列出 **188 个模型 ID**（这个数字几乎每天变），我们抽查的模型都按官方标价 × 0.8 计费（价格 JSON 里的 `level_config` 字段）。同一行里的输入、输出、缓存价共用这一个乘数。

| 模型 | 官方价 / 百万 token（入 / 出） | Poixe 折后 |
|---|---|---|
| claude-opus-5-6 | $4.00 / $20.00 | $3.20 / $16.00 |
| claude-sonnet-5-6 | $2.00 / $10.00 | $1.60 / $8.00 |
| gpt-5.6-sol | $5.00 / $30.00 | $4.00 / $24.00 |
| gemini-helium | $1.50 / $7.50 | $1.20 / $6.00 |

OpenAI 兼容调用走 `https://api.poixe.com/v1`，Anthropic Messages 走 `https://api.poixe.com`（不带 `/v1`），$5 起充。

## 挑模型前先查三件事

1. **你在按哪张表计费。** 官方 API、聚合平台挂价、还是网关折扣价。同一个 DeepSeek Flash，一个是 0.01，一个是错峰 0.15。
2. **缓存读取价。** Claude Sonnet 5.6 缓存读 0.10 美元，新输入 2.00 美元。长跑的 agent 会话大部分是缓存读，这里的折扣比输出单价重要得多。
3. **分时价。** DeepSeek 错峰半价（周一到周五 01:00–04:00、06:00–10:00 UTC 为峰时）。能等的批量任务，等一等就是五折。

78% 这个数字值得记住，但它描述的是最新一批上架模型，不是你那个 coding agent 真正跑出来的账单。指数公开的 CSV 是查「我要选的那个模型到底多少钱」最快的方式。

## 参考来源

- [AI Pulse，AI API Price Index（2026 年 12 月 26 日更新）](https://aipulsetoday.com/research/ai-api-price-index)
- [DeepSeek API 文档，Models & Pricing](https://api-docs.deepseek.com/quick_start/pricing)
- [Poixe AI 模型列表接口](https://api.poixe.com/v1/models)
- [Poixe AI 价格页](https://poixe.com/pricing)
- [Poixe AI 文档](https://docs.poixe.com/)
