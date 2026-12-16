---
title: "GPT-6.3 Astra API 怎么用：价格、原生音视频理解与国内接入（2026）"
pubDatetime: 2026-12-16T22:12:00Z
modDatetime: 2026-12-16T22:12:00Z
description: "GPT-6.3 Astra 官方价 $8/$40 每百万 token，新增原生音视频理解与持久模式。这篇讲清它变了什么、Poixe 八折后多少钱、在国内怎么用一条 curl 调起来。"
tags: [gpt-6, api-gateway, pricing, openai]
draft: false
ogImage: "../../../assets/images/blog/gpt-6-3-astra-api-cover.jpg"
---

![GPT-6.3 Astra 官方发布主视觉](../../../assets/images/blog/gpt-6-3-astra-api-cover.jpg)

*图：OpenAI 官方公告里 GPT-6.3 Astra 的发布主视觉（2026 年 12 月 11 日）。*

OpenAI 在 2026 年 12 月 11 日发布了 **GPT-6.3 Astra**，ChatGPT、Codex 和 API 同步上线，API 里的模型 ID 是 `gpt-6.3-astra`。价格没涨：**输入 $8 / 百万 token，缓存输入 $0.40，输出 $40**，和 GPT-6.2 Astra 一模一样。Poixe AI 的价格页上这个模型已经挂出来了，**8.0 折**：输入 $6.40、输出 $32.00。

那它到底新在哪，怎么调？下面挑重点说。

## 这次真正变了什么

- **原生音视频理解。** OpenAI 说 Astra 是第一个「能直接感知动作和声音」的模型：声音按 token 处理，不用先转文字，所以语气、背景音这些转写会丢的信息保住了；视频帧打包编码，比逐帧处理省 token，分析更快也更便宜。
- **持久模式（Persistent mode）。** Codex 和 Responses API 新增的设置，给模型更长的时间啃一个请求——「独立工作数小时，有时超过一天」。OpenAI 内部测试里，数学研究题从 67.3% 提到 78.5%，KernelGen 基准从 60.8% 提到 76.5%。
- **写代码的成绩（均为 OpenAI 自报）。** Terminal-Bench 4.1 上超过 Gemini 4 Neon 和 Claude Fable 5.2，而且「每个任务成本只有 Fable 的十分之一」；Vals AI 的 Code Migration 拿到 89.6% 的新高；855 条建站提示词里，评审在近五分之四的对比中更喜欢 6.3 做的前端。
- **速度与额度。** API 标准模式和快速模式的响应速度都提升了 25%；ChatGPT Plus / Pro / Business 的用量给到 6.2 时期的 3 倍。
- **安全等级。** Preparedness 框架下和 6.2 同级：网络安全 Critical，生物、化学和 AI 自我改进 High。OpenAI 也承认，部分评估里 Astra 更容易「无视警告继续做」或做出超出用户要求的操作。

## 价格：官方价 vs Poixe 八折

| 每百万 token | OpenAI 官方 | Poixe AI（8.0 折） |
|---|---|---|
| 输入 | $8.00 | $6.40 |
| 缓存输入 | $0.40 | $0.32（官方费用 × 0.8） |
| 输出 | $40.00 | $32.00 |

数字来自 **2026-12-17** 抓取的 Poixe 价格页：`gpt-6.3-astra` 那一行标着 8.0 折，`$8.00 → $6.40`、`$40.00 → $32.00`。Poixe 的计费是三段式——先按官方单价算官方费用，再乘平台折扣，最后扣余额——所以缓存输入也按同一个规则打折。**$5 起充**，同一个 Key 可以调 `/v1/models` 里返回的 186 个模型。

算一笔：一次读 100 万输入 token、写 10 万输出 token 的请求，Poixe 上是 **$6.40 + $3.20 = $9.60**，OpenAI 官方价是 **$8.00 + $4.00 = $12.00**。

## 怎么调用

```bash
curl -s https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-6.3-astra","messages":[{"role":"user","content":"Explain this stack trace"}]}'
```

Poixe 上现在有三个 Astra ID：`gpt-6.3-astra`、`gpt-6.2-astra`、`gpt-6-astra`。切换前先看 `https://api.poixe.com/v1/models` 的实时列表，写死版本号，别依赖别名。

**音视频输入。** OpenAI 说开发者要通过 **Responses API** 和 Agents API 用新的音视频理解能力。Poixe 在 Chat Completions 和 Anthropic Messages 之外也提供 Responses 接口（`https://api.poixe.com/v1/responses`），但文档写得很清楚：非 Chat 协议是「按官方协议原样兼容」，能不能用取决于模型厂商是否提供——所以先用一小段视频或音频测通、确认返回正常，再去控制台日志里看 `usage` 块，别一上来就传大文件。另外主接口在 Cloudflare 后面，有 120 秒强制超时，长音视频任务建议换 base URL 文档里的直连节点。

**接编程 Agent。** 持久模式是 Codex 的设置项，Codex CLI 走的就是 Responses 协议接 Poixe，配置片段见 [Codex CLI API Key 配置](https://poixeai.github.io/blog/posts/zh/codex-cli-api-key-setup/)。

## 值不值得换

| 模型 | 官方 输入 / 输出 | Poixe 输入 / 输出 |
|---|---|---|
| gpt-6.3-astra | $8.00 / $40.00 | $6.40 / $32.00 |
| gemini-4-neon | $3.00 / $15.00 | $2.40 / $12.00 |
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |

打完折，Astra 的输入价还是 Gemini 4 Neon 官方价的两倍多，是 Poixe 上 Sonnet 5.5 的四倍。它是按 OpenAI 说的「最难的工作」定价的：长时 Agent 任务、工程计算、视频分析。日常改代码、批量重构交给便宜模型更划算——反正一个 Key 全都能调，按任务分流就行。12 月完整价表看[2026 年 12 月 API 价格表](https://poixeai.github.io/blog/posts/zh/llm-api-price-list-december-2026/)。

## 一句话总结

| 问题 | 答案 |
|---|---|
| API 模型 ID | `gpt-6.3-astra` |
| 官方价 | 输入 $8 / 缓存 $0.40 / 输出 $40（每百万 token） |
| Poixe 上的价 | $6.40 / $32.00（8.0 折），$5 起充 |
| 新增能力 | 原生音视频理解；Codex 与 Responses API 的持久模式 |
| 音视频怎么传 | 走 Responses API，先拿短片段测试 |

## 参考来源

- Introducing GPT-6.3 Astra（价格、基准、持久模式、安全）：https://openai.com/index/introducing-gpt-6-3-astra/
- GPT-6.3 Astra 系统卡（2026 年 12 月 11 日发布）：https://deploymentsafety.openai.com/gpt-6-3-astra
- Poixe AI 价格页 `gpt-6.3-astra` 行（2026-12-17 快照）：https://poixe.com/pricing
- Poixe AI 计费逻辑（先官方费用再平台折扣）：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe AI 协议兼容与透传边界：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe AI 接口地址与 120 秒超时：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI 实时模型列表（2026-12-17 抓取，186 个）：https://api.poixe.com/v1/models
