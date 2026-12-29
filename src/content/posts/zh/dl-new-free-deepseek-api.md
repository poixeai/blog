---
title: "免费 DeepSeek API：dl.new 每周 1000 万 token、不用绑卡，但要先看懂 95.5% 缓存假设"
pubDatetime: 2026-12-29T08:13:00Z
modDatetime: 2026-12-29T08:13:00Z
description: "12 月 29 日实读 dl.new 定价页：免费档 $0、GitHub 登录、不用绑卡，每周 1000 万 DeepSeek V4.1 Flash token，周一 00:00 UTC 重置，用完暂停不扣超量费。坑在额度算法——缓存命中的输入只按 2% 计，1000 万这个数是按 95.5% 缓存命中率折算出来的。附套餐表、缓存算术，以及同样 token 在 Poixe 要多少钱。"
tags: [deepseek, free-models, api-pricing, coding-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/dl-new-free-deepseek-api-cover.png"
---

![dl.new 定价页：免费档每周 1000 万 DeepSeek token、不用绑卡，下面还有 Lite、Starter、Plus、Max](../../../assets/images/blog/dl-new-free-deepseek-api-cover.png)

*2026-12-29 的 dl.new 定价页：免费档用 GitHub 登录、不用绑卡，每周 1000 万 DeepSeek V4.1 Flash 1214 token。图片：dl.new。*

如果你搜「免费 DeepSeek API」搜到 dl.new，那个数是真：免费档 $0、不用绑卡、**每周 1000 万 DeepSeek V4.1 Flash 1214 token**，走标准线路，每周一 00:00 UTC 重置；额度用完就暂停请求，页面写明不会收超量费。需要多看两眼的是这 1000 万是怎么算出来的。

## 免费档到底给什么

| 项目 | 免费档 |
|---|---|
| 价格 | $0，不用绑卡 |
| 注册 | GitHub 登录 |
| 模型 | 只有 DeepSeek V4.1 Flash 1214 |
| 额度 | 每周 1000 万 token（按 95.5% 缓存折算） |
| 重置 | 周一 00:00 UTC |
| 用完 | 暂停到下次重置，不收超量费 |
| 速度 | 标准线路（付费档走更快线路，Ultra Fast 最高 1,200 tok/s） |

两个限制先记住：免费档**只有一个模型**，而且是三条线路里最慢的。当天一篇第三方评测说，免费请求被路由到实测 60 tok/s 以上的 provider，付费线路是 200 tok/s 以上，并且每个自然人也只允许一个免费账号。

## 95.5% 缓存假设是这么回事

dl.new 把缓存命中的输入只按**一个 token 的 2%** 计费，新输入和输出按 100% 计。它给的 1000 万，是按典型编程 Agent 会话折算的：95.5% 缓存输入、3.8% 新输入、0.7% 输出。缓存命中率掉了，同样的额度能装的 token 就变少；站内计算器直接写「同一套餐最多差 7.0 倍」。

反过来算：按这个典型比例（0.955 × 0.02 + 0.038 + 0.007 = 0.0641），1000 万额度的计量单位大约对应 **1.56 亿原始 token**。你看到的是 1000 万还是 1.56 亿，取决于数的是发出去的 token 还是表里扣的 token。

规模上还有个清醒剂：第三方引用了 dl.new 自己的使用数据（11 月 30 日到 12 月 22 日），中位数是每周约 300 万 token、大约 100 到 130 次 Agent 请求。免费档是给"轻度一周"用的，不是给整天挂着 Agent 用的。

## 付费套餐，以及那个"翻倍"活动

基础额度（活动前）：

| 套餐 | 价格 | 每周预算 | Kimi（单独） | 要不要绑卡 |
|---|---|---|---|---|
| Free | $0 | 10M DeepSeek | — | 不要 |
| Lite | $3/月 | 25M DeepSeek | — | 要 |
| Starter | 首月 $3.50，之后 $7/月 | 62M DeepSeek / 100M Hy4 / 20M GLM | — | 要 |
| Plus | 首月 $10，之后 $20/月 | 300M DeepSeek / 450M Hy4 / 90M GLM | 1.5M | 要 |
| Max | 首月 $30，之后 $60/月 | 1B DeepSeek / 1.5B Hy4 / 300M GLM | 4M | 要 |
| Ultra Fast Plus | $60/月 | ~120M DeepSeek | — | 要 |
| Ultra Fast Max | $129/月 | ~260M DeepSeek | — | 要 |
| Ultra Fast Pro | $500/月 | ~1B DeepSeek | — | 要 |

看着像改价的其实是活动：现在卡片上写的是 50M / 124M / 600M / 2B DeepSeek、Kimi 3M / 8M，正好翻倍。页面顶部横幅说明了——**1 月 1 日之前所有付费套餐每周额度 2 倍**，已经自动生效，不用领，过期就恢复。套餐内换模型按固定倍率：DeepSeek 1x、Hy4 0.667x、GLM 3.33x，同样按 95.5% 缓存折算。

![dl.new 套餐对比表：Free 到 Max 的价格、每周额度、Kimi 与是否要绑卡](../../../assets/images/blog/dl-new-free-deepseek-api-2.png)

*2026-12-29 的套餐对比表，当前显示的是节假日翻倍后的额度（DeepSeek 50M / 124M / 600M / 2B，Kimi 3M / 8M）。图片：dl.new。*

## 怎么接到 Agent 上

卖点就是省事。一条命令配好你已有的 Agent：`dl claude`、`dl opencode`、`dl codex`、`dl pi`、`dl t3`。其他工具（Grok Build、Cline、Zed 或任意 OpenAI SDK）用 `dl api-key <name>` 或去 dl.new/keys 生成 key 粘进去就行。据当天那篇第三方评测，免费账号也能拿到 OpenAI 兼容和 Anthropic 兼容端点的 API key，额度从同一份每周预算里扣。模型本身（DeepSeek、Kimi、Hy4、GLM）是从各家推理 provider 买的，dl.new 的 trust 页有说明。

## 同样这些 token，在 Poixe 是多少钱

Poixe 的 `deepseek-v4-flash` 挂牌价是输入 $0.2985 / 缓存 $0.00597 / 输出 $1.194（每百万 token），再打官方价 8 折：**输入 $0.2388、缓存 $0.004776、输出 $0.9552**。按同样的 95.5% / 3.8% / 0.7% 比例，合每百万原始 token 约 **$0.0203**，那 1.56 亿原始 token 在 Poixe 大约 **$3.17**，而且不会被绑在一个模型上。

说白一点：免费档每周送的不是 3 美元，而是省掉配置的时间。Poixe 12-29 的模型表有 188 个 ID，免费页口径 57%+（约 106 个）免费，官方价 8 折、$5 起充，三种协议——Chat Completions 与 Responses 走 `https://api.poixe.com/v1`，Anthropic Messages 走 `https://api.poixe.com`（不带 `/v1`）。想要一个 key 通吃 Claude Code、Codex 和其它模型，这是它的取舍；只想轻度写一周代码、又不想填卡，dl.new 免费档挺划算。

## 几个坑

- **没有截止日期。** 免费档页面没写有效期，额度随时可能改。
- **单模型 + 最慢线路。** 免费只有 DeepSeek V4.1 Flash 1214 标准线路，没有 Kimi、GLM、Hy4。
- **额度吃缓存率。** 缓存命中低，可用 token 掉得很快；建议先跑一周量一下。
- **用完是暂停，不是限速。** 预算耗尽后请求直接停到周一 00:00 UTC。
- **新服务、没第三方实测。** 本文依据是 dl.new 页面加当天一篇第三方报道，目前没人公开过独立吞吐或账单测试。

## 参考来源

- dl.new 定价页（免费档、套餐、95.5% 缓存说明、节假日 2 倍横幅）：https://dl.new/pricing （2026-12-29 读取）
- dl.new 缓存计算器与账单页：https://dl.new/caching 、https://dl.new/bill
- TAU-HOME《10M free tokens a week, no card: dl.new and its caching caveat》，2026-12-29：https://tau-home.com/en/post/dl-new-free-deepseek-10m-tokens-week-no-card
- Poixe 价格与模型表：`https://backend.poixe.com/api/tool/price_v2` 、`https://api.poixe.com/v1/models`（188 个 ID，2026-12-29）
- Poixe 价格与充值：https://poixe.com/pricing
