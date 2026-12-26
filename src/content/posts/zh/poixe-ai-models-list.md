---
title: "Poixe AI 支持哪些模型？188 个 model ID 按厂商全整理（2026 年 12 月）"
pubDatetime: 2026-12-26T10:15:00Z
modDatetime: 2026-12-26T10:15:00Z
description: "2026-12-26 实测 Poixe AI 的 /v1/models 返回 188 个 model ID：OpenAI 75、Claude 28、Gemini 20、Grok 17、Qwen 25、豆包 12、Kimi 5、DeepSeek 3，另有 8 个图片模型；附全量 ID 清单和本周还没上架的模型。"
tags: [poixe-ai, 模型列表, api网关, 价格]
draft: false
ogImage: "../../../assets/images/blog/poixe-ai-models-list-cover.png"
---

![Poixe AI 价格页的模型列表，每行都标着 8.0 折](../../../assets/images/blog/poixe-ai-models-list-cover.png)

*截图：poixe.com/pricing，2026-12-26 抓取。每行是灰色删除线的官方价 → 绿色折后价。*

要把 SDK、编程 Agent 或者脚本指向 Poixe AI，第一个问题很朴素但很关键：**这个平台到底有没有我要的模型，model ID 具体叫什么？**

**2026 年 12 月 26 日 18:00（CST）**，`GET https://api.poixe.com/v1/models` 返回了 **188 个 model ID**。下面就是这份清单，按官方文档的分法整理，同时把「还没上」的部分说清楚。

## Poixe AI 支持哪些模型系列？

文档的[支持模型](https://docs.poixe.com/cn/docs/models-pricing/models)页列了 8 个系列：ChatGPT、DeepSeek、Claude、Gemini、Grok、豆包（Doubao）、Qwen、Kimi。线上接口和文档对得上——188 个 ID 全部落在这 8 个系列里，数量如下：

| 系列 | ID 数量 | 代表性 ID |
|---|---|---|
| OpenAI / ChatGPT | 75 | `gpt-6.3-astra`、`gpt-6.2-sol`、`gpt-5.6-luna`、`gpt-5.3-codex` |
| Claude | 28 | `claude-opus-5-6`、`claude-sonnet-5-6`、`claude-haiku-5-5`、`claude-fable-5-2` |
| Gemini | 20 | `gemini-4-neon`、`gemini-4-hydrogen`、`gemini-4-carbon`、`gemini-helium` |
| Grok | 17 | `grok-4.7`、`grok-4.6`、`grok-4.5` |
| Qwen | 25 | `qwen3-32b`、`qwen3-235b-a22b`、`qwen3-coder-480b-a35b-instruct` |
| 豆包 Doubao | 12 | `doubao-seed-1-6-thinking-250615` |
| Kimi | 5 | `kimi-k3`、`kimi-k2.7-code`、`kimi-k2.7-code-highspeed` |
| DeepSeek | 3 | `deepseek-v4-pro`、`deepseek-v4-flash`、`deepseek-flash` |
| nano-banana（图片） | 3 | `nano-banana-pro`、`nano-banana-2`、`nano-banana` |

75 + 28 + 20 + 17 + 25 + 12 + 5 + 3 + 3 = 188。

![Poixe Docs 支持模型页，列出 8 个模型系列](../../../assets/images/blog/poixe-ai-models-list-2.png)

*截图：docs.poixe.com/en/docs/models-pricing/models，2026-12-26。*

## 开始写代码后才会踩的几个细节

### 带日期的版本会并存，要精确点名

OpenAI 这边最明显：`gpt-4o`、`gpt-4o-2024-05-13`、`gpt-4o-2024-08-06`、`gpt-4o-2024-11-20` 是四个独立 ID，GPT-6 也拆成了 `gpt-6-astra`、`gpt-6.2-astra`、`gpt-6.3-astra`。写死版本号比默认某个别名指向最新版更稳。

### 编程 Agent 有单独的 6 个 ID

`gpt-5.3-codex`、`gpt-5.2-codex`、`gpt-5.1-codex`、`gpt-5.1-codex-max`、`gpt-5.1-codex-mini`、`gpt-5-codex`。除了这 6 个，列表里再没有带 codex 的 ID，`config.toml` 写错一个字符就是 404 级别的报错。

### 文档说图片模型「正在适配」，线上已经有 8 个

文档原话是图片 / 视频 / 语音生成模型「正在适配中，会逐步上线」。接口跑到前面去了：现在已经挂着 **8 个图片模型 ID**——`nano-banana`、`nano-banana-2`、`nano-banana-pro`、`gemini-2.5-flash-image`、`gemini-3-pro-image`、`gemini-3-pro-image-preview`、`gemini-3.1-flash-image`、`gemini-3.1-flash-image-preview`。同一个返回里，视频、语音、TTS、whisper、embedding 类 ID 是 **0 个**。

### 有两个 ID 返回的模型名和请求名不一样

当天下午做价格实测时，请求 `deepseek-v4-flash` 拿回的响应里 `"model": "deepseek-flash"`；请求 `qwen3-32b` 拿回 `"model": "Qwen/Qwen3-32B"`。如果你要对账、记日志，两个字段都存下来。

### 列表里没有任何时间信息

每一行的 `owned_by` 都是 `poixe`，`created` 全部相同，所以没法按发布时间排序。想看「哪个版本最新」，只能去价格页。

## 本周发布了但还没上架的（2026-12-26）

这周的新闻大多还没进接口：**Kimi K3.2 Flash**、**DeepSeek V4.1 Flash 1214**（带并行工具调用）、**腾讯 Hy4.1 Flash**、**蚂蚁 Ling-3.3 Flash**、**Meta Muse Glimmer 1.5**、腾讯 **HY 3D 3.6** 和 **GPT-Ada**，在列表里都搜不到。Kimi 最高只到 `kimi-k3`，DeepSeek 只有 3 个 ID，3D 生成、视频、语音则完全没有。选型之前先查一遍 `/v1/models`，别按新闻稿做计划。

## 自己拉这份列表

```bash
curl -s https://api.poixe.com/v1/models | jq -r '.data[].id' | sort
```

按需过滤：

```bash
# 只要 Claude 和 GPT-6
curl -s https://api.poixe.com/v1/models | jq -r '.data[].id' | grep -E '^claude|^gpt-6'
# 只要图片模型
curl -s https://api.poixe.com/v1/models | jq -r '.data[].id' | grep -E 'image|nano-banana'
```

同一把 Key 可以走三种协议：OpenAI 兼容的 Chat Completions（`https://api.poixe.com/v1/chat/completions`）、OpenAI Responses（`https://api.poixe.com/v1/responses`，Codex CLI 用的就是这个）、Anthropic Messages（`https://api.poixe.com`，注意这个 base URL 没有 `/v1`）。

## 价格和免费行

价格不在模型列表里，在 [poixe.com/pricing](https://poixe.com/pricing)，几乎每一行都标 **8.0 折**（官方价 × 0.8）。同一天抓到的三例：`gpt-6.3-astra` 输入 $8.00 → $6.40、输出 $40.00 → $32.00（每百万 Token）；`gpt-6.2-sol` $2.00 → $1.60 / $10.00 → $8.00；`claude-sonnet-5-6` $2.00 → $1.60 / $10.00 → $8.00。计费是先算官方费用、再应用折扣、最后扣余额，所以缓存 Token 同样吃 0.8 倍折扣。最低充值 $5，按美元结算。

价格表里还有一些行带 `free` 角标，本次截到的首屏里 `gpt-3.5-turbo`、`gpt-4.1`、`gpt-4.1-mini`、`gpt-4.1-nano`、`gpt-4o` 都有。哪些行免费用的是实时列表，别写死在代码里。

## TL;DR

| 问题 | 答案（2026-12-26） |
|---|---|
| 一共多少个 model ID | 188 |
| 模型系列 | 8 个，和文档一致 |
| 最大系列 | OpenAI / ChatGPT，75 个 |
| 图片模型 | 8 个（nano-banana 3 个 + Gemini `*-image` 5 个） |
| 视频 / 语音 / embedding | 0 个 |
| 已在列表里的最新旗舰 | `gpt-6.3-astra`、`claude-opus-5-6`、`claude-sonnet-5-6`、`gemini-4-neon`、`gemini-helium`、`kimi-k3`、`deepseek-v4-pro` |
| 本周发布但还没上 | Kimi K3.2 Flash、DeepSeek V4.1 Flash、Hy4.1 Flash、Ling-3.3 Flash |
| 价格 | 官方价 8.0 折，$5 起充 |

## 全量清单：188 个 ID

**OpenAI / ChatGPT（75）**
```
gpt-3.5-turbo, gpt-3.5-turbo-0125, gpt-3.5-turbo-1106, gpt-4, gpt-4-0125-preview, gpt-4-0613, gpt-4-1106-preview, gpt-4-turbo, gpt-4-turbo-2024-04-09, gpt-4.1, gpt-4.1-2025-04-14, gpt-4.1-mini, gpt-4.1-mini-2025-04-14, gpt-4.1-nano, gpt-4.1-nano-2025-04-14, gpt-4o, gpt-4o-2024-05-13, gpt-4o-2024-08-06, gpt-4o-2024-11-20, gpt-4o-mini, gpt-4o-mini-2024-07-18, gpt-5, gpt-5-2025-08-07, gpt-5-chat-latest, gpt-5-codex, gpt-5-mini, gpt-5-mini-2025-08-07, gpt-5-nano, gpt-5-nano-2025-08-07, gpt-5.1, gpt-5.1-2025-11-13, gpt-5.1-codex, gpt-5.1-codex-max, gpt-5.1-codex-mini, gpt-5.2, gpt-5.2-2025-12-11, gpt-5.2-codex, gpt-5.3-chat-latest, gpt-5.3-codex, gpt-5.4, gpt-5.4-2026-03-05, gpt-5.4-mini, gpt-5.4-mini-2026-03-17, gpt-5.4-nano, gpt-5.4-nano-2026-03-17, gpt-5.4-pro, gpt-5.4-pro-2026-03-05, gpt-5.5, gpt-5.5-2026-04-23, gpt-5.5-pro, gpt-5.5-pro-2026-04-23, gpt-5.6, gpt-5.6-luna, gpt-5.6-sol, gpt-5.6-terra, gpt-6-astra, gpt-6-luna, gpt-6-sol, gpt-6.1-sol, gpt-6.1-terra, gpt-6.2-astra, gpt-6.2-sol, gpt-6.3-astra, gpt-oss-120b, gpt-oss-20b, o1, o1-2024-12-17, o1-mini, o1-mini-2024-09-12, o3, o3-2025-04-16, o3-mini, o3-mini-2025-01-31, o4-mini, o4-mini-2025-04-16
```

**Claude（28）**
```
claude-fable-5, claude-fable-5-1, claude-fable-5-2, claude-haiku-4-5, claude-haiku-4-5-20251001, claude-haiku-5-5, claude-mythos-5, claude-mythos-5-1, claude-opus-4-0, claude-opus-4-1, claude-opus-4-1-20250805, claude-opus-4-20250514, claude-opus-4-5, claude-opus-4-5-20251101, claude-opus-4-6, claude-opus-4-7, claude-opus-4-8, claude-opus-5, claude-opus-5-5, claude-opus-5-6, claude-sonnet-4-0, claude-sonnet-4-20250514, claude-sonnet-4-5, claude-sonnet-4-5-20250929, claude-sonnet-4-6, claude-sonnet-5, claude-sonnet-5-5, claude-sonnet-5-6
```

**Gemini（20）**
```
gemini-2.5-flash, gemini-2.5-flash-image, gemini-2.5-flash-lite, gemini-2.5-pro, gemini-3-flash-preview, gemini-3-pro-image, gemini-3-pro-image-preview, gemini-3.1-flash-image, gemini-3.1-flash-image-preview, gemini-3.1-flash-lite, gemini-3.1-pro-preview, gemini-3.5-flash, gemini-3.5-flash-lite, gemini-3.6-flash, gemini-3.7-flash, gemini-3.8-flash, gemini-4-carbon, gemini-4-hydrogen, gemini-4-neon, gemini-helium
```

**nano-banana + 豆包（15）**
```
doubao-1-5-lite-32k-250115, doubao-1-5-pro-256k-250115, doubao-1-5-pro-32k-250115, doubao-1-5-pro-32k-character-250228, doubao-1-5-thinking-pro-250415, doubao-1-5-thinking-vision-pro-250428, doubao-1-5-vision-pro-32k-250115, doubao-1.5-vision-lite-250315, doubao-1.5-vision-pro-250328, doubao-seed-1-6-250615, doubao-seed-1-6-flash-250615, doubao-seed-1-6-thinking-250615, nano-banana, nano-banana-2, nano-banana-pro
```

**Grok（17）**
```
grok-2-1212, grok-2-vision-1212, grok-3, grok-3-beta, grok-3-fast, grok-3-fast-beta, grok-3-mini, grok-3-mini-beta, grok-3-mini-fast, grok-3-mini-fast-beta, grok-4, grok-4-0709, grok-4-latest, grok-4.3, grok-4.5, grok-4.6, grok-4.7
```

**Qwen（25）**
```
qwen-long, qwen-long-2025-01-25, qwen-long-latest, qwen-max, qwen-max-2025-01-25, qwen-max-latest, qwen-plus, qwen-plus-2025-04-28, qwen-plus-latest, qwen-turbo, qwen-turbo-2025-04-28, qwen-turbo-latest, qwen3-0.6b, qwen3-1.7b, qwen3-14b, qwen3-235b-a22b, qwen3-235b-a22b-instruct-2507, qwen3-30b-a3b, qwen3-32b, qwen3-4b, qwen3-8b, qwen3-coder-480b-a35b-instruct, qwq-plus, qwq-plus-2025-03-05, qwq-plus-latest
```

**Kimi（5）**
```
kimi-k2.5, kimi-k2.6, kimi-k2.7-code, kimi-k2.7-code-highspeed, kimi-k3
```

**DeepSeek（3）**
```
deepseek-flash, deepseek-v4-flash, deepseek-v4-pro
```

## 参考来源

- Poixe AI 在线模型列表（`GET https://api.poixe.com/v1/models`，2026-12-26 18:00 CST 抓取，188 个 ID）：https://api.poixe.com/v1/models
- Poixe 文档 — 支持模型（8 个系列、协议列表、图片/视频/语音适配说明）：https://docs.poixe.com/cn/docs/models-pricing/models
- Poixe 文档 — 模型价格（三步计费、8 折示例）：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe 文档 — 获取模型列表（Models）接口说明：https://docs.poixe.com/cn/api-reference/extension-api/models/overview
- Poixe AI 价格页（8.0 折与 free 角标，2026-12-26 快照）：https://poixe.com/pricing
- Poixe 文档 — 接口地址与协议（Anthropic base 不带 `/v1`）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe 博客 — 上文提到的免费额度文章：https://poixeai.github.io/blog/posts/zh/106-of-186-models-are-free-what-poixe-free-tier-covers/
