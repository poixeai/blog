---
title: "Nano Banana 3 API 价格：1K 图 $0.0336、没有免费层，模型 ID 是 gemini-nano-banana-3（2026）"
pubDatetime: 2026-12-21T14:20:00Z
modDatetime: 2026-12-21T14:20:00Z
description: "Nano Banana 3（gemini-nano-banana-3）只有付费层：输入 $1.50、文本输出 $7.50、图片输出 $30/百万 Token，1K 图 $0.0336、8K 图 $0.3402，Batch 半价。附真实 REST 调用、maxOutputTokens 报 400 的坑，以及 Poixe AI 上香蕉系列 8 折后的每张图价格。"
tags: [nano-banana, gemini, 图片生成, 价格, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/nano-banana-3-api-pricing-cover.png"
---

![六张用 Nano Banana 3 生成的透明背景贴纸示例](../../../assets/images/blog/nano-banana-3-api-pricing-cover.png)

*Google 12 月 8 日发布文里的 Nano Banana 3 透明背景示例。棋盘格是 alpha 通道，不是设计元素。图源：Google 官方博客。*

Google 在 **2026 年 12 月 8 日**放出 **Nano Banana 3**，Gemini API 只有付费层。四天后大家问得最多的三件事：一张图多少钱、模型 ID 是什么、有没有免费额度。答案分别是：**1K 图 $0.0336**、**`gemini-nano-banana-3`**、**没有**。

![Google Cloud Nano Banana 3 开发者指南头图，展示 Interactions API 调用](../../../assets/images/blog/nano-banana-3-api-pricing-2.png)

*Google Cloud 开发者指南的配图：一次 `client.interactions.create` 调用，带 `image_size`、SVG 分层、透明抠图和遮罩编辑。图源：Google Cloud 博客。*

## Nano Banana 3 API 价格（Gemini Developer API，美元 / 百万 Token）

| 项目 | 标准价 | Batch（五折） |
|---|---|---|
| 输入（文本 / 图片 / 视频） | $1.50 | $0.75 |
| 输出（文本与思考） | $7.50 | $3.75 |
| 输出（图片） | $30.00 | $15.00 |
| 1K 图，1024×1024（1,120 Token） | **$0.0336** | $0.0168 |
| 2K 图，2048×2048（1,680 Token） | $0.0504 | $0.0252 |
| 4K 图，4096×4096（3,780 Token） | $0.113 | $0.0567 |
| 8K 图，8192×8192（11,340 Token） | $0.3402 | $0.1701 |

分层 SVG 输出不单独计价，和文本（$7.50）、图片（$30）输出同一档费率。搜索接地（Grounding）是所有 Gemini 3 及更新模型共享的：每月 5,000 次免费搜索请求，之后每 1,000 次 $14，每天上限 1,500 次。**API 没有免费层**——Gemini App 里普通用户能用上 Nano Banana 3，开发者接口不行。

## 这个价买到什么

Nano Banana 3 是「精细控制」那一版：原生 alpha 透明（真 RGBA PNG）、图层拆解（一次调用把平面图拆成 3–6 张全画布 PNG 图层，被挡住的背景自动补全）、物体分割、像素对齐的深度图与法线图、直接放大到 2K/4K/8K、硬遮罩编辑（只有二值遮罩白色区域允许改，其余像素不动）、可编辑的分层 SVG（`<text>` 是真文字节点）。默认输出 1K，思考档位可选 `minimal`、`medium`（默认）、`high`。

按标准价算 100 张图：1K **$3.36**、2K **$5.04**、4K **$11.30**、8K **$34.02**。思考 Token 走文本输出那一行，所以开 `high` 会在图片成本上再加一笔。能等的话，Batch 直接半价。

## 官方文档里的调用方式

Nano Banana 3 同时挂在 Interactions API 和 `generateContent` 上。Interactions 就是一个普通 POST：

```bash
curl -s -X POST "https://generativelanguage.googleapis.com/v1beta/interactions" \
  -H "x-goog-api-key: $GEMINI_API_KEY" \
  -H "Content-Type: application/json" \
  -H "Api-Revision: 2026-05-20" \
  -d '{
    "model": "gemini-nano-banana-3",
    "input": [{"type": "text", "text": "A die-cut sticker of a retro rocket, transparent background"}],
    "generation_config": {"thinking_level": "medium"},
    "response_format": {"type": "image", "mime_type": "image/png", "aspect_ratio": "1:1", "image_size": "1K"}
  }'
```

返回里图片是 base64，放在 `steps[]` 中类型为 `model_output` 的块里；做图层拆解时按 z 序把这些块逐个写文件，第 0 层是不透明背景，其余是透明 PNG。

## 几个真会多花钱的坑

- **模型 ID 不是想当然那个。** 这个系列现在是「品牌 ID」（`gemini-nano-banana-3`、`gemini-nano-banana-2.1`）和旧代码 ID（`gemini-3.1-flash-image`、`gemini-3-pro-image`、`gemini-3.1-flash-lite-image`）并存。把 `gemini-3-pro-image` 写死进代码，拿到的是 Nano Banana Pro，1K 图 $0.134，是 Nano Banana 3 的四倍，而且不是同一个模型。
- **别传 `maxOutputTokens`。** 图片生成文档写得很直白：Nano Banana 系列不支持 `generation_config.max_output_tokens`，它既不限制图片 Token 也不限制计费输出，传了可能导致请求不完整或失败；要控制推理深度和输出大小用 `thinking_level` 和 `image_size`。Google 开发者论坛里的官方回复说，`gemini-nano-banana-3` 上这个参数直接返回 `400 INVALID_ARGUMENT`。
- **旧香蕉已经进入退役倒计时。** `gemini-2.5-flash-image` 已标记弃用，2027 年 3 月 15 日关停，官方建议迁到 Gemini 3.1 Flash Lite Image。代码里还在调初代 Nano Banana 的，账和 ID 都是临时的。
- **比价要看每张图。** 1K 图官方价：Nano Banana（2.5 Flash Image）$0.039，Nano Banana 2 $0.067，Nano Banana Pro $0.134，而 Nano Banana 3、2.1、2 Lite 都是 $0.0336。最新那个在 1K 反而最便宜。

## 在 Poixe AI 上现在什么价

Poixe AI 沿用官方计费结构（输入、文本输出、图片输出三部分），再在官方价上打 8 折。下表「8 折后每张」按 1K 图 1,120 Token 估算（初代香蕉 1,290 Token），基础数据取 **2026-12-21** 的 `price_v2` 快照：

| Poixe 别名 | 官方模型 | 输入 $/百万 | 图片输出 $/百万 | 8 折后 1K 图 |
|---|---|---|---|---|
| `nano-banana` | Gemini 2.5 Flash Image | 0.30 → 0.24 | 30 → 24 | 约 $0.031 |
| `nano-banana-2` | Gemini 3.1 Flash Image | 0.50 → 0.40 | 60 → 48 | 约 $0.054 |
| `nano-banana-pro` | Gemini 3 Pro Image | 2.00 → 1.60 | 120 → 96 | 约 $0.108 |
| — | `gemini-nano-banana-3` | 1.50 | 30 | 暂未上架 |

**截至 2026-12-21，Nano Banana 3 还没上 Poixe。** 当天 `/v1/models` 返回 186 个 ID（约 106 个免费，最低 $5 起充），香蕉相关只有 `nano-banana`、`nano-banana-2`、`nano-banana-pro`，以及原始 ID `gemini-3-pro-image`、`gemini-3.1-flash-image`。Poixe 的 Gemini Content 端点是 `https://api.poixe.com/v1beta/models/<model>:generateContent`，鉴权用 `x-goog-api-key`，和老款香蕉是同一套请求格式；如果之后上了新模型，先变的会是 `/v1/models`，不是某一篇博客。

眼下的实用分工：要透明背景和分层输出，用 Gemini API 直连或 AI Studio；想一个 key 同时跑文本和图片、价格是官方价 8 折，就用 Poixe 的 `nano-banana-pro` 或 `nano-banana-2`。两者质量不能互相替代——3 一共是更新、更便宜的那一版，但在 1K 这个分辨率上，它确实是最低的。

## 参考来源

- Google AI — Gemini API 版本记录，2026 年 12 月 8 日（Gemini Nano Banana 3 GA）：https://ai.google.dev/gemini-api/docs/changelog
- Google AI — Gemini Developer API 价格页（Nano Banana 3 / 2.1 / 2 / Lite / Pro）：https://ai.google.dev/gemini-api/docs/pricing
- Google AI — Nano Banana 图片生成文档（参数、思考档位、`max_output_tokens` 说明）：https://ai.google.dev/gemini-api/docs/image-generation
- Google 官方博客 — Nano Banana 3 brings precise creative control to your images（2026-12-08）：https://blog.google/innovation-and-ai/models-and-research/gemini-models/nano-banana-3/
- Google Cloud 博客 — Developer's guide to Nano Banana 3：https://cloud.google.com/blog/topics/developers-practitioners/devs-guide-to-nano-banana-3
- Google AI 开发者论坛 — 关于 `maxOutputTokens` 与 Nano Banana 3 的官方回复：https://discuss.ai.google.dev/t/does-maxoutputtokens-cap-all-billable-output-for-nano-banana-2-1/208110
- Poixe 文档 — Google Gemini Content 协议、模型命名：https://docs.poixe.com/cn/api-reference/text-api/google-gemini-content/overview 、https://docs.poixe.com/cn/api-reference/introduction/model-naming
- 2026-12-21 查询：https://api.poixe.com/v1/models 、https://backend.poixe.com/api/tool/price_v2 、https://poixe.com/pricing
