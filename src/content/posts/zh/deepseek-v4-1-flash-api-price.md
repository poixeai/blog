---
title: "DeepSeek V4.1 Flash 价格对比：OpenRouter 每百万 $0.02–$0.90，官方直连 $0.30，Poixe 8 折 $0.24（2026）"
pubDatetime: 2026-12-27T15:10:00Z
modDatetime: 2026-12-27T15:10:00Z
description: "DeepSeek 官方 deepseek-flash 高峰 $0.30 输入 / $1.20 输出，低谷半价。同一份开放权重在 OpenRouter 的 99 个端点上从每百万输入 $0.02 到 $0.90，Poixe AI 的 deepseek-v4-flash 打 8 折后是 $0.2388 / $0.9552。快照版本名、量化精度和充值手续费怎么改变账单，一次算清。"
tags: [deepseek, api-pricing, openrouter, api-gateway, llm-api]
draft: false
ogImage: "../../../assets/images/blog/deepseek-v4-1-flash-api-price-cover.jpg"
---

![OpenRouter 的 DeepSeek V4.1 Flash 页面：摘要卡 $0.05 / $0.24 每百万，下面是各家供应商价格表](../../../assets/images/blog/deepseek-v4-1-flash-api-price-cover.jpg)

*OpenRouter 的 DeepSeek V4.1 Flash 页面，2026-12-27 截图：摘要卡写 $0.05 / $0.24 每百万，下面供应商表里同一份权重有五种报价。*

**DeepSeek V4.1 Flash** 是当下最便宜的好用模型之一，而你付多少几乎完全取决于在哪调。**2026 年 12 月 27 日**实测：同一份开放权重，DeepSeek 官方 API 高峰输入每百万 **$0.30**，OpenRouter 最便宜的端点 **$0.02**，Poixe AI 打 8 折后 **$0.2388**——同样的权重，差了 15 倍。

下面把三条路线逐个列清楚，以及那些「标价不等于账单」的地方。

## 一、DeepSeek 官方价格

| 项目（每 100 万 token） | 高峰 | 低谷 |
|---|---|---|
| 输入（缓存未命中） | $0.30 | $0.15 |
| 输入（缓存命中） | $0.006 | $0.003 |
| 输出 | $1.20 | $0.60 |

高峰时段是 **UTC 01:00–04:00 与 06:00–10:00，周一到周五**（中国法定节假日除外），其余时间包括周末都是低谷价。API 模型名是 `deepseek-flash`，价格页写明当前服务版本为 **DeepSeek-V4.1-Flash-1214**。上下文 1M，最大输出 384K，Anthropic 格式端点在 `https://api.deepseek.com/anthropic`。

比价时有个脚注很关键：DeepSeek 仍接受旧名 `deepseek-v4-flash` 和 `deepseek-v4-flash-vision-exp`，请求会路由到 1214 版本并按 Flash 价格计费。换句话说，网关里挂 `deepseek-v4-flash` 的，卖的可能是新版模型。

![DeepSeek 官方 Models & Pricing 页，deepseek-flash 的高峰与低谷价](../../../assets/images/blog/deepseek-v4-1-flash-api-price-2.jpg)

*DeepSeek 官方 Models & Pricing 页，2026-12-27 截图。价格区列着缓存命中、缓存未命中与输出的高峰/低谷价。*

## 二、OpenRouter：两个挂单，99 个端点

OpenRouter 自己不提供算力，只做路由。12 月 27 日它的模型 API 里有两个挂单：

| 挂单 | 端点数量 | 输入区间 | 输出区间 |
|---|---|---|---|
| `deepseek/deepseek-v4.1-flash`（9 月 10 日版本） | 29 | $0.05 – $0.58 | $0.20 – $2.40 |
| `deepseek/deepseek-v4.1-flash-1214`（12 月 14 日版本） | 70 | $0.02 – $0.90 | $0.10 – $3.65 |

最便宜的都是量化版。PrimaLabs 提供 1214 版本，**$0.02 / $0.10**，权重 `mxfp4`，缓存读取 $0.018；Wafer 提供旧版，**$0.05 / $0.24**（`mxfp4`，缓存读取 $0.018）。精度比较完整的里头最便宜的是 Morph，**$0.034 / $0.201**，`fp8`，缓存读取 $0.001。对比一下，旧挂单上 CoreWeave 的 `fp8` 端点是 $0.13 / $0.59，缓存读取 $0.002。

实际调用时要注意四点：

- **摘要卡显示的是地板价，不是你的账单。** 模型页写 $0.05 / $0.24 每百万，但按 OpenRouter 默认的「Balanced」路由，页面上的混合价是 $0.0792 每百万；供应商表里 Relace 吃到 37.3% 流量（输入 $0.15）、CoreWeave 22.4%（$0.13）、River 7.1%（$0.12）、Wafer 只有 6.0%（$0.05）。想要最便宜的端点，得切到「Floor」模式或指定供应商。
- **输入便宜，缓存读取可能很贵。** Wafer 和 PrimaLabs 的缓存读取都是每百万 $0.018，是 CoreWeave $0.002 的 9 倍。每轮都重发长提示的 Agent 循环，这里多花的可能比输入省下来的还多。
- **刷卡充值有手续费。** OpenRouter 自己的价格页写明：Standard 计划充值 5.5%、Business 8%（12 月 27 日核对），实际成本要乘 1.055。
- **快照后缀不是装饰。** $0.05 的招牌价属于 9 月 10 日版本；要用 12 月 14 日更新，就得显式调 `-1214`，别用不带日期的 ID。

## 三、Poixe AI：8 折一口价，不分高峰低谷

[Poixe AI](https://poixe.com/pricing) 里这个模型叫 `deepseek-v4-flash`，标价 $0.2985 输入 / $1.194 输出，乘 0.8 后是 **$0.2388 输入、$0.9552 输出、$0.0048 缓存命中**（每百万 token）。它不随时间变，没有高峰期。

两点提醒。第一，Poixe 是固定价：UTC 20:00 时你付 $0.2388，而 DeepSeek 官方低谷只要 $0.15，低谷期直连更便宜；但在官方高峰窗口里，Poixe 比直连便宜 20%。第二，Poixe 没写 `deepseek-v4-flash` 这个旧 ID 背后是哪个快照。它的卖点主要是目录：12 月 27 日有 188 个模型 ID，一把 key 同时覆盖 OpenAI 兼容 Chat Completions、Responses 与 Anthropic Messages（Messages 用 `https://api.poixe.com`，不带 `/v1`），$5 起充。

## 四、100 万输入 + 20 万输出到底多少钱

| 路线 | 成本 | 加 5.5% 充值手续费 |
|---|---|---|
| OpenRouter · PrimaLabs 1214（mxfp4） | $0.04 | $0.042 |
| OpenRouter · Morph 1214（fp8） | $0.074 | $0.078 |
| OpenRouter · Wafer（0910，mxfp4） | $0.098 | $0.103 |
| DeepSeek 官方 · 低谷 | $0.27 | — |
| Poixe AI · 8 折 | $0.43 | — |
| DeepSeek 官方 · 高峰 | $0.54 | — |

再看缓存占比高的场景——100 万 token 提示、80% 命中缓存，外加 10 万输出：DeepSeek 官方高峰 **$0.1848**，Poixe **$0.1471**，OpenRouter 上 CoreWeave **$0.0866**、Wafer **$0.0484**、PrimaLabs **$0.0284**。量化和缓存价格对账单的影响，比卡面上的输入价更大。

## 简短结论

- 要用最新版本 + `fp8` 权重：DeepSeek 官方低谷 $0.15 / $0.60 很难被打败，且 `deepseek-flash` 永远指向 1214。
- 只求地板价：OpenRouter 量化版 1214 的 $0.02 / $0.10 是官方的十五分之一，代价是 `mxfp4`、慢供应商和 $0.018 的缓存读取。
- 想一把 key 通吃、一口价不分时段：Poixe 8 折的 $0.2388 / $0.9552 正好卡在两者中间。
- 看价之前先看快照 ID 和量化标注。「DeepSeek V4.1 Flash」现在至少对应 0910、1017、1214 三个版本、三种价格。

## 参考来源

- DeepSeek API Docs · Models & Pricing（2026-12-27 核对）：https://api-docs.deepseek.com/quick_start/pricing
- DeepSeek API Docs · Change Log，DeepSeek-V4.1-Flash-1214（2026-12-14）：https://api-docs.deepseek.com/updates
- OpenRouter 模型 API：https://openrouter.ai/api/v1/models ；`deepseek/deepseek-v4.1-flash` 端点：https://openrouter.ai/api/v1/models/deepseek/deepseek-v4.1-flash/endpoints ；`-1214` 端点：https://openrouter.ai/api/v1/models/deepseek/deepseek-v4.1-flash-1214/endpoints
- OpenRouter 模型页：https://openrouter.ai/deepseek/deepseek-v4.1-flash
- OpenRouter 价格页（充值手续费 Standard 5.5% / Business 8%，2026-12-27 核对）：https://openrouter.ai/pricing
- Poixe AI 价格页与价格接口（`deepseek-v4-flash`，0.8 档）：https://poixe.com/pricing · https://backend.poixe.com/api/tool/price_v2
- Poixe AI `/v1/models`（2026-12-27 为 188 个 ID）：https://api.poixe.com/v1/models
