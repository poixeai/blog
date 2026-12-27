---
title: "Poixe 模型 ID 实测对照：请求 gpt-5.6 实际由 gpt-5.6-sol 回答，102 个 ID 的版本与上游一览（2026-12）"
pubDatetime: 2026-12-27T05:25:00Z
modDatetime: 2026-12-27T05:25:00Z
description: "2026-12-27 对 api.poixe.com 发 102 次 chat completions 请求：48 个 ID 返回 200、47 个 503 model_overloaded、7 个 400。裸别名会落到具体快照（gpt-4o → gpt-4o-2024-11-20），gpt-5.6 现在答的是 gpt-5.6-sol，deepseek-v4-flash 由 deepseek-flash 承接，8 个 GPT-6.x ID 的上游写着 cli2api。"
tags: [api-gateway, model-versions, openai, testing, poixe]
draft: false
ogImage: "../../../assets/images/blog/poixe-model-id-version-map-cover.png"
---

![Poixe 文档 Specify Provider 页：provider/base_model 前缀示例](../../../assets/images/blog/poixe-model-id-version-map-cover.png)

*截图：docs.poixe.com，Models & Pricing → Specify Provider。加前缀就锁上游（`openai/gpt-4o`、`azure/gpt-5.2`），不加前缀就是默认路由。2026-12-27 抓取。*

往中转发 `"model": "gpt-4o"`，回来的不会写 `gpt-4o`，而是 `gpt-4o-2024-11-20`，响应头里还带一句 `poixe-balancer-provider: azure`。聊天没事，一旦你要按模型名记账、做缓存键或者复现结果，这就很别扭。

所以 **2026-12-27 13:00–13:20 CST**，我给 `api.poixe.com` 上 **102 个模型 ID** 各发了一次最小请求（`"Reply OK."`，`max_tokens: 8`，GPT-5/6 系用 `max_completion_tokens: 8`），每个记录三样：HTTP 状态码、响应里的 `model` 字段，以及 `poixe-processed-model` / `poixe-balancer-provider` 两个响应头。

结果：**48 个返回 200，47 个返回 503 `model_overloaded`，7 个返回 400。**

## 回来的东西长什么样

| 请求的 ID | `response.model` | `poixe-balancer-provider` |
| :--- | :--- | :--- |
| `gpt-4o` | `gpt-4o-2024-11-20` | azure |
| `gpt-4o-mini` | `gpt-4o-mini-2024-07-18` | azure |
| `gpt-4o-2024-08-06` | `gpt-4o-2024-08-06` | openai |
| `gpt-4.1` | `gpt-4.1-2025-04-14` | azure |
| `gpt-4.1-mini` | `gpt-4.1-mini-2025-04-14` | azure |
| `gpt-4.1-nano` | `gpt-4.1-nano-2025-04-14` | azure |
| `gpt-5` | `gpt-5-2025-08-07` | azure |
| `gpt-5.1` | `gpt-5.1-2025-11-13` | azure |
| `gpt-5.2` | `gpt-5.2-2025-12-11` | openai |
| `gpt-5.4` | `gpt-5.4-2026-03-05` | azure |
| `gpt-5.4-mini` | `gpt-5.4-mini-2026-03-17` | azure |
| `gpt-5.5` | `gpt-5.5-2026-04-24` | azure |
| `gpt-5.5-2026-04-23` | `gpt-5.5-2026-04-23` | openai |
| `gpt-5.6` | `gpt-5.6-sol` | openai |
| `gpt-5.6-sol` | `gpt-5.6-sol-2026-07-09` | azure |
| `gpt-5.6-luna` | `gpt-5.6-luna` | cli2api |
| `gpt-6.3-astra` | `gpt-6.3-astra` | cli2api |
| `gpt-oss-120b` | `openai/gpt-oss-120b` | groq |
| `o3-mini` | `o3-mini-2025-01-31` | azure |
| `deepseek-v4-flash` | `deepseek-flash` | deepseek |
| `deepseek-v4-pro` | `deepseek-v4-pro` | deepseek |
| `gemini-4-neon` | `gemini-4-neon` | google |
| `gemini-2.5-flash` | `gemini-2.5-flash` | google |
| `qwen-plus` | `qwen-plus` | aliyun |

48 个成功的上游分布：**azure 13、google 13、cli2api 8、openai 6、aliyun 4、deepseek 3、groq 1**。`poixe-processed-model` 与 `response.model` 在 48 次里完全一致——这两个字段是同一个值。

## 五个容易踩的点

**1. 裸 OpenAI 模型名是「别名 → 日期快照」。** 48 个回答里有 17 个返回的名字和你请求的不一样，全是 OpenAI 或 DeepSeek 的别名：`gpt-4o` → `gpt-4o-2024-11-20`、`gpt-5` → `gpt-5-2025-08-07`、`gpt-5.2` → `gpt-5.2-2025-12-11`、`o3-mini` → `o3-mini-2025-01-31`。要下周还是同一版权重，就请求带日期的 ID。

**2. `gpt-5.6` 现在答的不是 `gpt-5.6-terra`。** 今天裸别名返回 **`gpt-5.6-sol`**（openai），而 `gpt-5.6-sol` 自己又落到快照 `gpt-5.6-sol-2026-07-09`（azure）。`gpt-5.6-luna` 和 `gpt-5.6-terra` 是另外两个独立 ID，上游都写 `cli2api`。

**3. 同一个模型的别名和带日期版本，可能落在不同上游、甚至是不同快照上。** `gpt-5.5` 返回 `gpt-5.5-2026-04-24`（azure）；`/v1/models` 里列的带日期 ID 是 `gpt-5.5-2026-04-23`，它自己答自己（openai）。同一个家族、两个构建日期、两个上游，差的只是一个前缀。

**4. `deepseek-v4-flash` 已经没了，现在是 `deepseek-flash`。** DeepSeek 官方价格页写得很清楚：旧名字还能调，但由 DeepSeek-V4.1-Flash-1214 提供服务、按 Flash 价格计费；中转实测一致，两个 ID 的上游都是 `deepseek`。如果你的代码里判断 `response.model == "deepseek-v4-flash"`，它再也不会成立。

**5. `gpt-oss-120b` 会被上游加回命名空间。** 你请求 `gpt-oss-120b`，回来的是 `openai/gpt-oss-120b`，上游 groq。Poixe 的 Model Naming 页公开了映射表：`chutes` 和 `groq` 下面 `gpt-oss-120b` 都映射到 `openai/gpt-oss-120b`，`chutes` 下 `deepseek-r1` 映射到 `deepseek-ai/DeepSeek-R1`。响应给的是上游真实 ID，不是你发出去的那个短名。

![Poixe 文档 Model mapping configuration：chutes、aliyun、groq 把 base_model 映射到上游真实 ID，例如 gpt-oss-120b → openai/gpt-oss-120b](../../../assets/images/blog/poixe-model-id-version-map-2.png)

*截图：docs.poixe.com，API Reference → Model Naming → Provider Model Mapping。`groq` 段的 `gpt-oss-120b` 映射到 `openai/gpt-oss-120b`，正是实测里回来的那个字符串。2026-12-27 抓取。*

## 返回 400 的 7 个 ID

| ID | 报错原文 | 怎么读 |
| :--- | :--- | :--- |
| `gpt-6` | `The model you requested is unknown. Please choose another model.` | 今天在 `/v1/models` 里，但 chat completions 调不通 |
| `gpt-5-codex`、`gpt-5.1-codex`、`gpt-5.3-codex`、`gpt-5.4-pro`、`gpt-5.4-pro-2026-03-05`、`gpt-5.5-pro` | `Model <id> is not allowed for provider default under relay format openai_completions.` | 该协议下默认路由不放行，不是模型不存在 |

还有一种友好一点的 400：给任何 GPT-5/6 模型传 `max_tokens` 都会回 `Unsupported parameter: 'max_tokens' is not supported with this model. Use 'max_completion_tokens' instead.`。把字段换成 `max_completion_tokens` 后，这 10 个 GPT-5/6 ID 全部 200。

`gpt-6` 那一行最坑：它就在今天的 188 个 `/v1/models` ID 里，不是拼错，报错的 `source` 还是 `system`。

## 返回 503 的 47 个 ID

试过的 Claude 全中（15 个）、Grok 全部（7 个）、Kimi 全部（4 个）、o 系（`o1`、`o3`、`o4-mini` 及各带日期版本）、`gpt-3.5-turbo`、`gpt-4`、`gpt-4-turbo`、`gpt-4o-2024-05-13`、豆包两个、`qwen3-235b-a22b`、`qwen3-coder-480b-a35b-instruct`、`qwen-turbo`、`qwen-max-latest`、`qwq-plus`、`gemini-3.6-flash`——全部回 **503 `model_overloaded`**：「This model is currently under heavy load. Please switch to another model or try again later.」

有一个不对称值得记一下：同一 20 分钟内，`gpt-5-2025-08-07` 回 503，而别名 `gpt-5` 回 200、还自称是 `gpt-5-2025-08-07`。带日期快照的 503 不等于权重挂了，只是那个精确 ID 后面的池子忙。

## 日志里该怎么记

- **记 `response.model` 和 `poixe-balancer-provider`，别只记你发出去的模型名。** 请求侧是你的意图，响应侧才说明这批 token 是谁的账单、哪个快照出的。
- **要稳定就锁带日期的 ID**（`gpt-4o-2024-11-20`、`gpt-5.2-2025-12-11`），但也要知道它们是最先被下线的一批——OpenAI 弃用页已经把好几个排在 **2027 年 1 月 14 日**。
- **503 就重试，别改请求体。** 那是容量信号，不是参数错误。
- **在意上游就加厂商前缀**（`azure/gpt-5.2`、`google/gemini-2.5-flash`）；Poixe 文档也提醒默认路由和指定厂商的价格可能不同。

以上都是 2026-12-27 的快照，而这份列表本身就在转：前后相隔一小时拉两次 `/v1/models`，188 个 ID 一样，但顺序和 `created` 时间戳每次都变。要写死之前先重跑一遍探测。一把 key 打 `https://api.poixe.com/v1` 就够——188 个模型 ID、官方价 8.0 折、$5 起充，另外还有 `:free` 后缀可用于冒烟测试。

## 参考来源

- Poixe 文档，Model Naming（结构、厂商前缀、Provider Model Mapping）：https://docs.poixe.com/en/api-reference/introduction/model-naming
- Poixe 文档，Specifying a Model Provider（Routing）：https://docs.poixe.com/en/docs/models-pricing/provider-routing
- DeepSeek API 文档，模型 & 价格（`deepseek-flash` 由 V4.1-Flash-1214 承接、旧名字仍可调用）：https://api-docs.deepseek.com/zh-cn/quick_start/pricing
- OpenAI 弃用页（带日期快照的停服日期）：https://developers.openai.com/api/docs/deprecations
- 实测：102 次 `POST /v1/chat/completions`，2026-12-27 13:00–13:20 CST，`https://api.poixe.com`；`max_tokens: 8`（GPT-5/6 与 o 系用 `max_completion_tokens`），提示词「Reply OK.」
- Poixe 模型列表：https://api.poixe.com/v1/models（188 个 ID，2026-12-27 13:00 CST）
