---
title: "Mercury API 12 月 28 日停服：今天要导出的数据，和 OpenAI 兼容接口怎么迁移"
pubDatetime: 2026-12-27T21:05:00Z
modDatetime: 2026-12-27T21:05:00Z
description: "Inception 的 Mercury API 只开到 2026 年 12 月 28 日，之后 api.inceptionlabs.ai 不再响应，后台、请求日志、账单也一起没了。今天要导出什么、原来的模型多少钱，以及换到 Poixe 时 base URL 怎么改、价格表和在 8 折下的真实账单。"
tags: [api-news, api-migration, openai-compatible, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/mercury-api-shutdown-migration-cover.png"
---

![Inception 官方的 Mercury API 停止服务公告页](../../../assets/images/blog/mercury-api-shutdown-migration-cover.png)

*Inception 的 wind-down 公告页，2026-12-28 截图：「After December 28, 2026, API requests stop being served, and you lose access to the platform and to any data submitted to it.」*

Inception Labs 把 Mercury API 停了。公告写得很直白：服务和 Inception Platform 后台「保持完全可用到 2026 年 12 月 28 日」，之后 API 请求不再处理，**平台上的数据也一起拿不到**。没有宽限期、没有只读阶段、没有一键导出按钮，也没写原因。只要是你在调 `api.inceptionlabs.ai` 的东西，今天就得处理。

## 12 月 28 日之后会消失的东西

| 项目 | 会发生什么 | 今天要做 |
| :--- | :--- | :--- |
| `api.inceptionlabs.ai` | 请求不再被处理 | 期限内换 base URL |
| 后台 + 请求日志 | 无法访问 | 需要的日志先下载 |
| 账单历史、发票 | 无法访问 | 报税用的先导出 |
| 提交到平台的数据 | 无法访问 | 自己留好 prompt 和输出副本 |

页面没写时区，别赌「28 号晚上还来得及」。

## 你失去的是什么

以下来自 Inception 官方 Models 页（2026-12-28 拉取）：

| 模型 | 输入 / 百万 | 输出 / 百万 | 上下文 | 备注 |
| :--- | ---: | ---: | :--- | :--- |
| Mercury 3 | ~~$0.20~~ $0.10 | ~~$0.70~~ $0.35 | 100 万 | 最大输出 131,072，推理档 instant/low/medium/high |
| Mercury Voice | $0.20 | $0.75 | 128K | 语音 agent，最大输出 50,000 |
| Mercury Decide | $0.02 | $0 | — | 只有 `/v1/decisions` 端点 |
| Mercury 2.5 | $0.20 | $0.75 | 260K | 最大输出 65,536 |
| Mercury 2 | $0.25 | $0.75 | 128K | 最大输出 50,000 |
| Mercury Edit 2 | $0.25 | $0.75 | 32K | FIM / next-edit，不是 chat |

Mercury 3 的 $0.10/$0.35 是上线 50% 折扣，至今还挂在一个有截止日期的服务上。新账号送的 1 亿 token 也随着 API 一起作废。另外 Mercury 3 只收文本，不接受 `seed`，temperature 超出 0.5–1.0 会被悄悄重置并在响应里塞个 `warning`，没有 `/v1/embeddings`，也不能微调。

![Inception 的模型与价格表](../../../assets/images/blog/mercury-api-shutdown-migration-2.png)

*Models 页，2026-12-28——所以横幅上的「50% off」是给一个马上要关闭的产品用的。*

## 迁移四步

1. **找出所有调用方。** `grep -rn "api.inceptionlabs.ai" .`，再翻 env 文件和 CI secret 里的 `INCEPTION_API_KEY`。Mercury 是 OpenAI 兼容的（`https://api.inceptionlabs.ai/v1`），很多代码看起来就是普通 OpenAI SDK 加了个 base URL，只搜「inception」会漏。
2. **先导出。** 日志、发票，赶在后台关之前。
3. **换 base URL 和模型 ID。** OpenAI SDK 客户端就两行改动；官方没指定接盘方。
4. **重跑评测。** 容易在别家翻车的参数：`reasoning_effort: instant` 是 Mercury 专有档位；temperature 低于 0.5 别家一般能收；结构化输出的 schema 支持各家不一样。

## 迁到哪里：带真实价格

Poixe 是 OpenAI 兼容接口 `https://api.poixe.com/v1`，官方价 8 折、$5 起充，2026-12-28 查 `/v1/models` 有 188 个 ID。下面是离 Mercury 3 价位最近、适合写代码的几个选项，已经把 8 折算好：

| Poixe 模型 ID | 牌价 输入 / 输出 | 8 折后 |
| :--- | ---: | ---: |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `deepseek-v4-flash` | $0.2985 / $1.194 | $0.239 / $0.955（缓存 $0.00597 → $0.0048） |
| `gemini-3.8-flash` | $0.75 / $3.75 | $0.60 / $3.00 |
| `qwen3-coder-480b-a35b-instruct` | $0.82 / $3.28 | $0.656 / $2.624 |
| `gpt-6.1-terra` | $1.00 / $5.00 | $0.80 / $4.00 |

说句实在的：这张表里没有谁真能对上 Mercury 3 的 $0.10/$0.35。`claude-haiku-5-5` 折后 $0.08/$0.40 输入更便宜、输出贵 14%；`deepseek-v4-flash` 折后 $0.239/$0.955，输入约 2.4 倍、输出约 2.7 倍。原来一个月 $30 的账单，大概就涨这个量级。如果你用的是 Mercury Voice 或 IDE 自动补全的 Edit 2，中转这边没有 FIM/edit 端点，这两个功能得换别的产品。

切换前还有两个 Poixe 的具体坑。它的 Anthropic 协议端点（`POST /v1/messages`）只放 Claude：2026-12-27 对 188 个 ID 逐个实测，143 个被拒，报错「not allowed for provider default under relay format anthropic_messages」。如果你是照着 Inception 文档里 Claude Code + LiteLLM 桥接的路子接的 Mercury，要么换到 `/v1/messages` 上的 Claude 模型，要么把客户端改成 `/v1/chat/completions`。另外 `gemini-3.8-flash` 牌价 2027 年 1 月 1 日翻倍，别拿今天的 8 折价做长期预算。

## 停服背后

Inception 的公告只说「经过认真考虑，我们决定停止 Mercury API」。旁边的报道是：The Information 称英伟达正深度洽谈以超过 5 亿美元收购 Inception，三位联合创始人（Stefano Ermon、Aditya Grover、Volodymyr Kuleshov）全职加入英伟达。双方均未确认。另一边，据 Azeem Hassni 12 月 27 日的报道，Zed 已在 12 月 23 日把 Inception provider 从代码库里拿掉，旧版 Zed 的 Mercury 补全会在 API 停掉那一刻失效。我自己在 2026-12-28 查 OpenRouter 模型列表，已经找不到任何 Inception / Mercury 条目。

## 参考来源

- Inception 官方公告 Mercury API wind-down：https://docs.inceptionlabs.ai/support/wind-down
- Inception Models 与定价：https://docs.inceptionlabs.ai/get-started/models
- Inception FAQ（免费额度、seed、temperature、embeddings）：https://docs.inceptionlabs.ai/resources/faq
- VKTR《Nvidia Moves to Buy Diffusion Model Startup Inception for $500M+》（引 The Information）：https://www.vktr.com/ai-market/nvidia-in-advanced-talks-to-buy-diffusion-llm-startup-inception-for-over-500m/
- Azeem Hassni《Inception Labs shuts down its Mercury API tomorrow》（2026-12-27）：https://azeemhassni.com/blog/wire-inception-mercury-api-shutdown
- Poixe：https://poixe.com/pricing · https://docs.poixe.com · `GET https://api.poixe.com/v1/models` 与 `price_v2`（2026-12-28）
- OpenRouter 模型列表（已无 Inception 条目，2026-12-28）：https://openrouter.ai/api/v1/models
