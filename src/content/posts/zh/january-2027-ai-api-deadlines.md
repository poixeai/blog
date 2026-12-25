---
title: "2027 年 1 月 AI API 九个截止日：Gemini 涨价、gpt-4o 退役、Claude Opus 4.5 下线，一张表看完"
pubDatetime: 2026-12-25T16:20:00Z
modDatetime: 2026-12-25T16:20:00Z
description: "2027 年 1 月 1 日到 30 日，AI API 有九个必须记住的日期：Gemini 3.8 Flash 和 3.6 Flash 价格翻倍、缓存写入 1 月 12 日起 1.25 倍、gpt-4o 与 gpt-4.1 全家 1 月 14 日关停、gpt-realtime/gpt-audio 1 月 20 日下线、Claude Opus 4.5 1 月 22 日退役、Gemini TTS 预览版 1 月 30 日关停。全部日期、替代模型和 8.0 折后的单价都在这里。"
tags: [api-pricing, api-deprecation, openai, google, anthropic]
draft: false
ogImage: "../../../assets/images/blog/january-2027-ai-api-deadlines-cover.png"
---

![Anthropic 模型弃用页：claude-opus-4-5-20251101 于 2026-11-23 标记 Deprecated，暂定退役日期 2027 年 1 月 22 日](../../../assets/images/blog/january-2027-ai-api-deadlines-cover.png)

2027 年的头 30 天里挤了九个截止日：一个把谷歌新一代 Flash 的价格直接翻倍，三个关停 OpenAI 的语音和 TTS 模型，两个是「免费额度到期」，还有两个是硬退役——到期之后请求直接报错。下面的日期都是各家官方页面的原文，没做时区换算，如果你在半夜跑批，自己核对一下日期边界。

## 日历表

| 日期（2027） | 会发生什么 | 受影响的 ID | 替代方案 |
|---|---|---|---|
| **1 月 1 日** | Gemini 3.8 Flash、3.6 Flash 翻倍：Standard $0.75/$3.75 → **$1.50/$7.50**；缓存 $0.075 → $0.15；缓存存储 $0.50 → $1.00（每百万 token 每小时）；Batch $0.375/$1.875 → $0.75/$3.75 | `gemini-3.8-flash`、`gemini-3.6-flash` | 无——AI Studio 免费层仍写 Free of charge |
| **1 月 1 日** | Gemini 3.8 Flash TTS 翻倍：文本 $0.50 → $1.00，音频 $9.00 → $18.00 每百万（每 10 秒音频 $0.00225 → $0.0045） | `gemini-3.8-flash-tts` | 无 |
| **1 月 3 日** | Devin「Free with ChatGPT」活动不能再兑换（$200 额度 + 30 天） | Devin Free 账号 | — |
| **1 月 3 日 16:00 PT** | Claude 假日 2 倍用量结束（仅订阅，API 从来不参与） | Pro/Max/Ultra/Team | — |
| **1 月 6 日** | OpenAI TTS 关停 | `tts-1`、`tts-1-hd`、`gpt-4o-mini-tts` | `gpt-realtime-2.1-mini` |
| **1 月 11 日** | GPT-5.2/5.4 系列在欧盟数据驻留下的 `service_tier: fast`/`priority` 结束 | `gpt-5.2`、`gpt-5.4`、`gpt-5.4-mini`（欧盟驻留） | 同模型改 Standard，或用 GPT-6.2 系列 |
| **1 月 12 日** | 所有 Gemini 4 模型的缓存写入按输入价 **1.25 倍**计费；换来的是默认 5 分钟 TTL 的 0.05x 读取折扣，可以提前退出缓存写入 | `gemini-4-carbon`、`gemini-4-neon`、`gemini-4-hydrogen` | 提前 opt out 缓存写入 |
| **1 月 14 日** | GPT-4o、GPT-4.1 全家关停 | `gpt-4o`、`gpt-4o-mini`、`gpt-4.1`、`gpt-4.1-mini` 及带日期快照 | `gpt-6-luna` |
| **1 月 20 日** | 旧版音频与实时模型关停 | `gpt-realtime`、`gpt-audio`、`gpt-4o-audio`、`gpt-4o-realtime` 及各自的 mini、`gpt-4o-mini-transcribe-2025-03-20` | `gpt-realtime-2.1`、`gpt-audio-1.5`、`gpt-realtime-2.1-mini` |
| **1 月 22 日** | Claude Opus 4.5 退役，请求开始返回 404 `not_found_error` | `claude-opus-4-5-20251101` | `claude-opus-5-6` 或 `claude-opus-5-5` |
| **1 月 30 日** | Gemini TTS 预览版关停 | `gemini-3.1-flash-tts-preview`、`gemini-2.5-flash-preview-tts`、`gemini-2.5-pro-preview-tts` | `gemini-3.8-flash-tts` 或 `gemini-3.8-flash-lite-tts` |

## 每个日期对账单的影响

**1 月 1 日，Gemini 3.8 Flash。** 算一遍：5,000 万输入 + 1,000 万输出，按现在的 $0.75/$3.75 是 $37.50 + $37.50 = **每月 $75**；1 月 1 日起是 $75 + $75 = **$150**。Batch 同样翻倍（$0.375/$1.875 → $0.75/$3.75），缓存存储也翻倍。如果你缓存用得重，注意存储那行：$0.50 → $1.00 每百万 token 每小时，对长驻上下文来说比 token 单价更疼。

![Gemini API 定价页的 Gemini 3.8 Flash TTS 小节：2026-12-31 前文本 $0.50、音频 $9.00，2027-01-01 起 $1.00 和 $18.00](../../../assets/images/blog/january-2027-ai-api-deadlines-2.png)

**1 月 14 日，gpt-4o → gpt-6-luna。** 这是少见的「迁移反而省钱」的关停。OpenAI 自己的价格表上，gpt-6-luna 是 **$0.10/$0.50** 每百万，缓存输入 $0.01；gpt-4o 是 $2.50/$10，输入便宜 25 倍。在中转站 8.0 折之后是 $0.08/$0.40 对 $2.00/$8.00。

**1 月 22 日，Claude Opus 4.5。** Opus 5.6 和 5.5 都是 $4/$20，比 Opus 4.5 的 $5/$25 还低；8.0 折后 $3.20/$16.00。

| 模型 | 官方原价（每百万输入/输出） | Poixe 8.0 折后 |
|---|---|---|
| `gpt-4o`（1 月 14 日关停） | $2.50 / $10.00 | $2.00 / $8.00 |
| `gpt-6-luna`（替代品） | $0.10 / $0.50 | $0.08 / $0.40 |
| `claude-opus-4-5-20251101`（1 月 22 日退役） | $5.00 / $25.00 | $4.00 / $20.00 |
| `claude-opus-5-6` | $4.00 / $20.00 | $3.20 / $16.00 |
| `gemini-3.8-flash`（12 月 31 日前） | $0.75 / $3.75 | $0.60 / $3.00 |
| `gemini-3.6-flash` | $0.75 / $3.75 → $1.50 / $7.50 | $1.20 / $6.00（目录里已经按涨价后的价格列了） |

最后一行值得多看两眼：12 月 26 日谷歌定价页上 3.6 Flash 还写着 12 月 31 日前 $0.75，但 Poixe 的实时价格表里 `gemini-3.6-flash` 已经显示 $1.50/$7.50，`gemini-3.8-flash` 反而还是 $0.75/$3.75。价格同步提前或滞后取决于上游通道——做预算看价格表，别看公告。

## 这些模型在 Poixe 上还能调多久

Poixe 的模型列表 2026 年 12 月 26 日返回 **188 个 id**，和上面受影响的 ID 对照：

- **仍在售的文本模型**：`gpt-4o`、`gpt-4o-mini`、`gpt-4.1`、`gpt-4.1-mini` 以及各自的带日期快照，`claude-opus-4-5-20251101` / `claude-opus-4-5`。上游的退役日期对它们同样有效——中转站列表里有，不等于厂商关掉端点之后还能用。
- **完全没有的**：188 个 id 里 grep 不到任何 `tts`、`audio`、`realtime`，也没有 `gemini-3.8-flash-tts`。所以 1 月 6 日、20 日、30 日这三个音频类截止日不影响 Poixe 的用户，只影响自己持有 OpenAI 或 Google AI Studio 直连 key 的人。
- **替代品都在**：`gpt-6-luna`、`claude-opus-5-6`、`claude-opus-5-5`、`gemini-3.8-flash`、`gemini-3.6-flash`。

## 过年前花十分钟做的检查

1. **grep 你的模型串。** `gpt-4o-2024-`、`gpt-4.1-2025-04-14`、`claude-opus-4-5`、`tts-1` 这几个有 2027 年关停日期。先改带日期的快照——它们和基础模型同一天关停。
2. **问 API，别只问博客。** OpenAI 的模型列表每个模型带 `shutdown_date` 字段；Anthropic 的弃用页明确写了退役后返回 404。1 月 2 日再查一次，最后时刻的变动那时都已经公布了。
3. **1 月 12 日之前决定 Gemini 缓存怎么办。** 缓存写入 1.25 倍、默认 5 分钟 TTL 换 0.05x 读取，对每一轮都重写上下文的 Agent 循环是实打实的变化，缓存写入可以提前退出。
4. **如果你在用 GPT-5.2/5.4 的欧盟驻留 + `service_tier: fast`**，1 月 11 日这条通道没了：要么改 Standard，要么换 GPT-6.2 系列。
5. **免费的东西到期前用掉。** Claude 的 2 倍用量（不是 API）和 Devin 的 ChatGPT 额度都是 1 月 3 日结束。

## 参考来源

- OpenAI Developers，Deprecations（Upcoming deprecations 表与功能弃用表，2026-12-26 读取）：https://developers.openai.com/api/docs/deprecations
- OpenAI API 定价（gpt-6-luna $0.10/$0.50，gpt-6.2-sol $2.00/$10.00）：https://developers.openai.com/api/docs/pricing
- Google Gemini API 定价（Gemini 3.8 Flash、3.6 Flash、3.8 Flash TTS、缓存变更，2026-12-26 读取）：https://ai.google.dev/gemini-api/docs/pricing
- Anthropic Claude Platform Docs，Model deprecations（claude-opus-4-5-20251101 于 2026-11-23 弃用，2027-01-22 退役）：https://platform.claude.com/docs/en/about-claude/model-deprecations
- Claude Support，Holiday 2026 usage promotion（12 月 21 日至 1 月 3 日 16:00 PT；API 不参与）：https://support.claude.com/en/articles/19096155-holiday-2026-usage-promotion
- Devin Docs，Use your ChatGPT plan in Devin（兑换截止 2027-01-03）：https://docs.devin.ai/admin/billing/chatgpt
- Poixe AI 实时模型列表（188 个 id，2026-12-26）与价格表：https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing
