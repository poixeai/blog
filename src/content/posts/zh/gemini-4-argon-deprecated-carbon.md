---
title: "Gemini 4 Argon 停用：请求自动转 Gemini 4 Carbon，模型名和账单怎么变（2026-12-15）"
pubDatetime: 2026-12-17T00:12:00Z
modDatetime: 2026-12-17T00:12:00Z
description: "Google 12 月 15 日把 gemini-4-argon 标为停用：老项目请求自动路由到 gemini-4-carbon 并按 Carbon 计价，新项目不能再调。模型名怎么改、Carbon 官方价与 Poixe 8 折价、Neon 和 Hydrogen 怎么选，以及本周其它 Gemini API 更新。"
tags: [gemini, deprecation, api-gateway, google]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-argon-deprecated-cover.png"
---

![Google AI Studio 的 Gemini 停用页面：gemini-4-argon 的弃用提示](../../../assets/images/blog/gemini-4-argon-deprecated-cover.png)

*截图：Google AI Studio「Gemini deprecations」页（2026-12-17 抓取）——`gemini-4-argon` 已停用，2026 年 12 月 15 日起请求自动路由到 `gemini-4-carbon`。*

如果你的脚本、工作流或者网关配置里写死了 `gemini-4-argon`，它现在还会回你话——只是回话的已经不是 Argon 了。Google 12 月 15 日的更新日志把 `gemini-4-argon` 标为弃用：老项目的请求自动转到 Gemini 4 Carbon，并按 Carbon 的价格计费；新项目根本无法调用 Argon。

## 12 月 15 日到底改了什么

根据官方更新日志和停用页：

| 12 月 15 日之前 | 现在 |
|---|---|
| Google AI Studio 里可以选 `gemini-4-argon` | 已弃用，AI Studio 里选不到了 |
| 老项目继续调 `gemini-4-argon` | 自动路由到 `gemini-4-carbon`，按 Gemini 4 Carbon 价格计费 |
| 新项目 | 不能调用 `gemini-4-argon` |
| 官方推荐替代 | `gemini-4-carbon`；想要更快响应可用 `gemini-4-neon` |

停用表里还有两个日期：Argon 2026 年 10 月 13 日上线，停用日期写的是 **2026 年 12 月 15 日**。因为接口靠自动路由还能通，所以你的调用不会报错——只是回你的是另一个模型，账单也是另一个模型的价格。

## Gemini 4 Carbon 官方多少钱

来自 Google Gemini Developer API 价格页（Standard 档，每 100 万 token，美元）：

| 项目 | Gemini 4 Carbon |
|---|---|
| 输入 | $4.00 |
| 输出（含思考 token） | $20.00 |
| 上下文缓存 | $0.20（仅隐式缓存，不支持显式缓存） |
| Batch 档 | $2.00 / $10.00 |
| 免费额度 | 无 |

这个模型处理的每个 token 都计费，包括思考 token，以及使用 grounding 时的内部工具指令。同页还有两条值得记下：Carbon 完全不提供免费档；从 **2027 年 1 月 12 日**起，所有 Gemini 4 模型的缓存写入按该档基础输入价的 1.25 倍计费，95% 读取折扣（0.05 倍）的默认最短 TTL 为 5 分钟——缓存写入可以提前关掉。

## 同样的模型在 Poixe AI 上

Poixe AI 用上游原名列出所有 Gemini 4 文本模型，并在官方价基础上统一下浮 20%（8.0 折）。2026-12-17 的模型列表和价格接口快照：

| 模型 ID | 官方 输入 / 输出（每百万 token） | Poixe AI（8.0 折） |
|---|---|---|
| `gemini-4-carbon` | $4.00 / $20.00 | $3.20 / $16.00 |
| `gemini-4-neon` | $3.00 / $15.00 | $2.40 / $12.00 |
| `gemini-4-hydrogen` | $1.50 / $7.50 | $1.20 / $6.00 |
| `gemini-4-argon` | $4.00 / $20.00 | $3.20 / $16.00 |

注意列表里 `gemini-4-argon` 还在——2026-12-17 用 `GET https://api.poixe.com/v1/models` 能拿到全部 186 个模型。在模型列表里能看到，不等于上游还在支持它：最好显式写 `gemini-4-carbon`，让「你付的钱」和「日志里记的模型」是同一个东西。

## 代码里怎么改

改一个字符串就行。直接调 Gemini API 的把模型换成 `gemini-4-carbon`：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gemini-4-carbon","messages":[{"role":"user","content":"hi"}]}'
```

走网关或第三方工具的话，模型 ID 是裸名（Poixe 上就是 `gemini-4-carbon`，不带 `google/` 前缀）。用一次 `GET /v1/models` 核对，然后把脚本、`.env`、Agent 配置里的旧名字全局替换掉，再发一个测试请求。弃用通知里链过去的迁移指南还说明了 Argon 和 Carbon 在推理模式上的差异。

## 要不要改用 Neon 或 Hydrogen

Google 的建议是想要更快响应就换 `gemini-4-neon`，它的输入输出都比 Carbon 便宜 25%。再往下是 `gemini-4-hydrogen`，官方 $1.50 / $7.50。代价是能力和速度取向：Carbon 是 Google 目前最强的推理模型，主打复杂软件工程、数学和长链路 Agent；Neon 主打更快响应，Hydrogen 是低价档。批量任务、高频摘要用便宜档通常更划算；做深度任务的 Agent 循环，Carbon 才是 Argon 用户被迁过去的那一档。

## 本周其它 Gemini API 更新

| 日期 | 更新 |
|---|---|
| 12 月 16 日 | `gemini-live-1` 正式上线，免费档和付费档都有；`gemini-live-duplex-1` 在 `v1beta` 发布 |
| 12 月 16 日 | Live Interactions API 新增 WebRTC 和 WebSocket 流式接口 |
| 12 月 15 日 | Decisions API（`v1beta`）上线 `gemini-decision-2`，零输出 token，返回 yes/no 概率 |
| 12 月 15 日 | Lyria 4（`lyria-4`）正式上线：每次请求 $0.10（含每次编辑），仅付费档、无免费档 |

![Google AI Studio 2026 年 12 月 16 日更新日志](../../../assets/images/blog/gemini-4-argon-deprecated-2.png)

*截图：Google AI Studio 更新日志 2026-12-16：Gemini Live 1 与 Gemini Live Duplex 1。*

纯文本项目这周只有 Argon 自动路由会影响账单；如果你用到语音或音频接口，其余几条也值得看一眼。

## 参考来源

- Google AI Studio — Gemini API 更新日志（2026-12-15）：https://aistudio.google.com/docs/changelog（2026-12-17 核对）
- Google AI Studio — Gemini 停用页：https://aistudio.google.com/docs/deprecations（2026-12-17 核对）
- Google AI Studio — Gemini Developer API 价格：https://aistudio.google.com/docs/pricing（2026-12-17 核对）
- Google AI Studio — Gemini 4 Carbon 迁移指南：https://aistudio.google.com/docs/whats-new-gemini-4-carbon
- Poixe AI 模型列表：https://api.poixe.com/v1/models（186 个模型，2026-12-17 核对）
- Poixe AI 价格：https://poixe.com/pricing
- Poixe 文档 — 计费与折扣：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe 文档 — 接口地址（Base URL）：https://docs.poixe.com/cn/api-reference/introduction/base-url
