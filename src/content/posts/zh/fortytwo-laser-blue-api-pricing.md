---
title: "Fortytwo Laser Blue API 价格：$0.225 输入 / $0.90 输出，跑一个 KernelBench 任务 $0.67，却比自己的底座贵 1.5 倍（2026-12-30）"
pubDatetime: 2026-12-30T13:12:00Z
modDatetime: 2026-12-30T13:12:00Z
description: "Fortytwo 的 Laser Blue（fortytwo/laser-blue）标准价 $0.225 输入 / $0.004 缓存 / $0.90 输出每百万 token，产品页正在半价促销 $0.113 / $0.002 / $0.45。它是在 DeepSeek V4.1 Flash 1214 上后训练的，单价是底座的 1.5 倍——所以只有真能省下三分之一 token 才划算。附 Fortytwo 自测的每任务成本表、计费细则，以及走 Poixe 8 折的替代路线。"
tags: [api-pricing, fortytwo, laser-blue, deepseek, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/fortytwo-laser-blue-api-pricing-cover.jpg"
---

![Fortytwo Laser Blue 发布主视觉](../../../assets/images/blog/fortytwo-laser-blue-api-pricing-cover.jpg)

*Fortytwo Laser Blue 产品页的官方 og:image（laser.fortytwo.network，2026-12-30 抓取）。*

**Laser Blue** 是 Fortytwo 第一个后训练模型：底座是 DeepSeek V4.1 Flash 1214，上面加了一层「群体推理（swarm inference）」适配器，让模型在生成过程中同时采样多条推理路径，再往更省钱、更可能正确的那条上靠。2026 年 12 月 23 日上线，模型 ID 是 `fortytwo/laser-blue`，OpenAI 兼容端点 `https://api.fortytwo.network/v1`。要查 Laser Blue API 价格，看这一篇就够了：价目表、一个任务到底花多少钱、以及决定它是不是真比底座便宜的计费细则。

## 价格表

每百万 token，2026-12-30 从 Fortytwo 定价文档和 Laser Blue 产品页拉到：

| 模型 / 渠道 | 输入 | 缓存输入 | 输出 |
|---|---|---|---|
| `fortytwo/laser-blue` 标准价 | $0.225 | $0.004 | $0.90 |
| `fortytwo/laser-blue` 产品页促销 | **$0.113** | **$0.002** | **$0.45** |
| `deepseek/deepseek-v4.1-flash-1214`（同接口的底座） | $0.15 | $0.003 | $0.60 |
| DeepSeek 官方 `deepseek-flash` 峰时 | $0.30 | — | $1.20 |
| DeepSeek 官方 `deepseek-flash` 闲时 | $0.15 | — | $0.60 |
| Poixe AI 8 折的 `deepseek-v4-flash` | $0.2388 | $0.0048 | $0.9552 |

![Fortytwo 文档定价页](../../../assets/images/blog/fortytwo-laser-blue-api-pricing-2.png)

*Fortytwo 文档的定价页（2026-12-30）：公开模型三个，预付费，无订阅。文档写明这里只列标准价、促销不显示——$0.113 / $0.45 只挂在 Laser Blue 产品页上。*

有两点值得划出来。第一，**Laser Blue 标准价正好是底座的 1.5 倍**（$0.225 对 $0.15，$0.90 对 $0.60）；第二，产品页那个促销价正好是标准价的一半，等于比底座便宜 25%——但产品页和文档都没写促销截止日期，做预算按标准价算更稳。

背景补充：DeepSeek 官方现在用 `deepseek-flash` 这个名字，背后跑的就是 V4.1-Flash-1214，旧 ID `deepseek-v4-flash` 仍然可用、按 Flash 价格计费。峰时是 UTC 周一到周五 01:00–04:00 和 06:00–10:00（北京时间平时 09:00–12:00、14:00–18:00），其余时段半价。Fortytwo 给同一个底座开的 $0.15 / $0.60，正好等于 DeepSeek 的闲时价。

## 跑一个任务多少钱

Fortytwo 发布页给了自家 KernelBench 测试（KernelBench-CUDA，三个推理 kernel，用官方评分器在 RTX PRO 6000 Blackwell 上打分，测试完成于 12 月 21 日）的「每任务估算成本」。标准模式，按价格从低到高排：

| 模型 | 每任务估算成本 | 归一化得分（1.0 = 表内最高） |
|---|---|---|
| Claude Haiku 5.5 | $0.44 | 0.31 |
| Laser Blue | **$0.67** | 0.65 |
| GPT-6 Luna | $0.92 | 0.23 |
| DeepSeek V4.1 Flash 1214（Fortytwo 测） | $1.32 | 0.59 |
| GPT-6.1 Sol | $2.14 | 0.35 |
| GPT-6.2 Astra | $5.39 | 0.51 |
| DeepSeek V4 Pro | $6.32 | 0.34 |
| Qwen 4 Max | $8.20 | 0.44 |
| Gemini 4 Neon | $32.18 | 0.67 |
| Claude Opus 5.5 | $42.70 | 0.60 |
| Claude Sonnet 5.5 | $68.18 | 0.69 |

主打的对比是 Laser Blue 对自家底座：**同一个任务 $0.67 对 $1.32**，大约一半的钱，分数还略高。但放到全表里它不是每任务最便宜——Haiku 5.5 只要 $0.44；不过按「每一分得分花多少钱」算，$0.67 这一行是表里最划算的。

还有一个「goal 模式」：agent 一直干到把 200 万 token 预算花完为止。Laser Blue 在这个模式下拿到全表最高分（1.00），但每任务要 **$4.61**，是标准模式的 6.9 倍；同样模式下的 Gemini 4 Neon 花 $120.50 才拿到 0.77 分。

## 10 倍的说法，和盈亏平衡点

官方话术是「每个解决的任务最多 10 倍 token 效率」。公布的和 DeepSeek V4.1 Flash 1214 的逐项对比要克制得多：

| 评测 | Laser Blue | DeepSeek V4.1 Flash 1214 | token 说法 |
|---|---|---|---|
| Terminal-Bench 4.1（Claude Code） | 56.1% | 54.5% | 每个解决任务少 54% token（15.1M 对 32.7M），模型调用 92 次对 189 次 |
| ArXivMath 2026 年 10 月 | 58.5% | 53.2% | 每次尝试少 64% token（1.90M 对 5.27M） |
| HLE-Diamond（1000 题） | 35.3% | 33.7% | 输出 token 少 31% |
| RULER 64K–512K | 96.1% | 94.8% | 错误少 1.3 倍 |

准确率只高一两个点，这产品本质是打 token 效率。这就直接决定账单：单价是 1.5 倍，**至少要省下 33% 的 token 才回本**。按它自己 Terminal-Bench 少 54% token 算，标准价下每解决任务便宜大约 31%，促销价下便宜大约 65%。如果你的活省不到这个数——Fortytwo 说 Laser Blue 是冲着编程、数学和 agent 任务调的——那就是白付溢价。

两句实话：这些数字都来自 Fortytwo 自己的测试，对比模型是同一份 DeepSeek 权重用 vLLM 起的，不是第三方榜单；另外「群体推理」的候选答案只是不计费，不等于不花时间，延迟要自己测。

## 会咬人的计费细则

- **推理 token 按输出计费**，出现在 `usage.completion_tokens` 里。
- **群体推理的候选不收费**：只算输入、缓存输入和最终输出。
- **失败只有在开始前失败才免费**（502、504 以外的错误）。流中途断开、或开始后遇到 502/504，输入和已生成部分照收；重试算新请求，没有幂等键。
- **预付费充值**，单笔 $5 到 $10,000，走 Stripe 刷卡。手续费（一个百分比加一个固定额）和税加在充值额之上——充 $20 的额度要花超过 $20。额度不过期；余额为 0 时报 `402 insufficient_quota`。
- **限流从 30 RPM / 750 RPH 起**，六个档位最高 600 RPM / 20,000 RPH。
- **现在没有免费模型**：文档介绍了 `:free` ID，紧接着写明当前一个都没有。
- 规格：上下文 1,048,576 token，最大输出 393,216，支持文本+图片输入、JSON 模式、结构化输出、流式和工具调用。

## 怎么调，以及不用外币卡的路

```bash
curl https://api.fortytwo.network/v1/chat/completions \
  -H "Authorization: Bearer $FORTYTWO_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"fortytwo/laser-blue","messages":[{"role":"user","content":"Say hello in one sentence."}]}'
```

这个模型在 OpenRouter 和 Architect Inference 上也有；因为它只说 Chat Completions，Fortytwo 文档给 Claude Code 和 Codex CLI 的方案是本地起一个 LiteLLM 代理做协议转换。

如果卡在「外币卡 + 手续费」这一步——国内最常见的情况——同一份 **DeepSeek V4.1 Flash 1214** 在 [Poixe AI](https://poixe.com/pricing) 上叫 `deepseek-v4-flash`，**输入 $0.2388 / 缓存命中 $0.0048 / 输出 $0.9552** 每百万 token，全天一个价，$5 起充。2026-12-30 拉 Poixe 的 `/v1/models` 是 **188 个 ID**；里面没有 `fortytwo/laser-blue`，也没有 `deepseek-v4.1-flash-1214` 这个名字，但上面那张对比表里的好几个模型都有，8 折之后是：Claude Haiku 5.5 $0.08 / $0.40、Sonnet 5.5 $1.60 / $8.00、Opus 5.5 $3.20 / $16.00、Gemini 4 Neon $2.40 / $12.00。一个 key 同时覆盖 Chat Completions、Responses 和 Anthropic Messages 三种协议。

## 参考来源

- Fortytwo，[Laser Blue 产品页](https://laser.fortytwo.network/)（2026-12-30 抓取；促销价、规格、KernelBench 每任务成本表、评测脚注）
- Fortytwo，[Pricing 文档](https://docs.fortytwo.network/docs/pricing)（2026-12-30 抓取；标准价、计费规则、充值、402 错误码）
- Fortytwo，[Models](https://docs.fortytwo.network/docs/models) 与 [Quickstart](https://docs.fortytwo.network/docs/quickstart)（2026-12-30 抓取；模型 ID、`:free` 状态、base URL）
- DeepSeek，[Models & Pricing](https://api-docs.deepseek.com/quick_start/pricing)（2026-12-30 抓取；`deepseek-flash` 由 V4.1-Flash-1214 提供、峰谷半价规则）
- Poixe AI，[`/v1/models`](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)（2026-12-30 拉取；188 个 ID、8 折、$5 起充）
