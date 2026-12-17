---
title: "图片输入 API 对照 2026：给 GPT、Claude、Gemini 传图怎么传、Token 怎么算、400 报错怎么修"
pubDatetime: 2026-12-17T20:10:00Z
modDatetime: 2026-12-17T20:10:00Z
description: "OpenAI、Claude、Gemini 三家图片输入 API 的请求结构、张数与体积限制、Token 计算公式，以及在 Poixe AI 上处理一张 1024px 图片实际要多少钱（8 折后），附常见 400 报错。"
tags: [vision, api-guide, claude, openai, gemini]
draft: false
ogImage: "../../../assets/images/blog/vision-api-image-input-cover.png"
---

![Claude Vision 文档：图片数量限制与分辨率/Token 对照表](../../../assets/images/blog/vision-api-image-input-cover.png)

*Claude Vision 文档（2026-12-18 核对）：200K 上下文模型单请求 100 张、单图 8000×8000 像素、按 28×28 像素块计 Token。*

纯文本调用是最省事的部分。一旦要加图片，每家厂商的字段名、尺寸上限和「像素怎么换算成 Token」的规则全都不一样。下面按 2026-12-18 当天 OpenAI、Anthropic、Google 官方文档原样对照，再算一下同一张图走 Poixe AI 中转的实际成本。

## 同一张图，三种请求结构

| | OpenAI | Claude | Gemini |
|---|---|---|---|
| 图片放哪 | Responses 的 `input_image`（带 `image_url`），或 Chat Completions 的 `image_url` | `image` 内容块 + `source` | `inline_data` 部分，或 Files API 的 `uri` |
| 图片怎么来 | 公网 `https://` 链接，或 `data:image/jpeg;base64,…` | `source.type` 三选一：`base64`（含 `media_type`、`data`）、`url`、Files API 的 `file_id` | `inline_data: {mime_type, data}` |
| 影响 Token 的开关 | `detail`：`low` / `high` / `original` / `auto`（默认 `auto`） | 只看模型档位，没有 detail 参数 | `media_resolution`（Gemini 3 起） |

Claude 最小图片块长这样：`{"type":"image","source":{"type":"base64","media_type":"image/jpeg","data":"…"}}`；同一张图在 OpenAI 是 `{"type":"input_image","image_url":"https://…","detail":"auto"}`。两者不能互换，原因见最后一节。

## 真正会卡人的限制

| | OpenAI | Claude | Gemini |
|---|---|---|---|
| 格式 | PNG、JPEG、WEBP、非动图 GIF | JPEG、PNG、GIF、WebP（动图只用第一帧） | PNG、JPEG、WEBP、HEIC、HEIF |
| 单请求张数 | 1,500 | 200K 上下文模型 100 张，其余 600 张 | 3,600 个文件 |
| 单图上限 | 缩放后 30,000 个 patch，超过直接拒绝、不再缩图 | base64 后 10 MB（Bedrock 5 MB）；8000×8000 像素 | 内联请求合计 20 MB |
| 请求体积 | 512 MB | 官方接口 128 MB | 内联 20 MB，超过改用 Files API |

Claude 这里藏着一个坑：一次请求里**超过 20 张图**时，整条请求的每张图都会套用更严格的像素上限，之前轮次带过的图和嵌在 `tool_result` 里的图都算数。官方建议要么把每张图缩到任一边不超过 **3,000 像素**，要么控制在 20 张（图片 + 文档块）以内。

## 三家怎么算图片 Token

**Claude** 把图片切成 28×28 像素的 patch，每个 patch 一个「视觉 Token」，公式是 `⌈宽 / 28⌉ × ⌈高 / 28⌉`。分两档：Claude 4.7 及以上最长边 2,576 像素、最多 4,784 个视觉 Token；更早的模型降到 1,568 像素 / 1,568 Token。超限是缩图，不是报错。

![OpenAI Images and vision 文档：32×32 patch 公式与模型倍率表](../../../assets/images/blog/vision-api-image-input-2.png)

*OpenAI 文档里的 32×32 patch 计算和每个模型的倍率表（2026-12-18 截图）。*

**OpenAI** 现役模型用 32×32 的 patch：`ceil(宽/32) × ceil(高/32)`，再乘模型倍率（`gpt-6-astra` 为 1.2）后向上取整。`gpt-6-astra` 在 `detail: high` 下有 2,500 个 patch 的预算和 65,535 像素的单边上限，`auto` 等同 `original`。老的按 tile 计费的模型（`gpt-4o`、`gpt-4.1` 等）是固定基础值加 512 像素 tile：85 + 每块 170，`detail: low` 只收基础值。

**Gemini** 最简单：两边都 ≤384 像素算 258 Token，否则切成 768×768 的块、每块 258 Token，裁切单元约为 `floor(min(宽, 高) / 1.5)`。官方例子：960×540 的裁切单元是 360，3×2 = 6 块，共 1,548 Token。

| 图片尺寸 | Claude 标准档 | Claude 4.7+ | OpenAI `gpt-6-astra` high | Gemini |
|---|---|---|---|---|
| 960×540 | 700 | 700 | 612 | 1,548（6 块） |
| 1024×1024 | 1,369 | 1,369 | 1,229 | 约 1,032（4 块） |
| 1920×1080 | 1,560（缩到 1456×819） | 2,691 | 2,448 | — |
| 3840×2160 | 1,560（缩到 1456×819） | 4,784（缩到 2576×1449） | — | — |

Claude 两行大图直接取自官方表格，两行小图按 28 像素 patch 公式计算；OpenAI 的 1,229 和 3,000（见下表）是文档示例，其余按公式推算；Gemini 的 1024×1024 按文档的粗略分块规则估算。

## 在 Poixe 上处理一张图要多少钱

Poixe 按模型官方 Token 价计费，再统一乘平台折扣（官方价 8 折，即 20% off）扣余额。按上面的图片 Token 数和价格接口里的官方输入价计算：

| Poixe 模型 ID | 官方输入价 | 图片 | 图片 Token | 每 1000 张（8 折后） |
|---|---|---|---|---|
| `claude-haiku-5-5` | $0.10 / 1M | 1000×1000 | 1,296 | $0.10 |
| `claude-sonnet-5-5` | $2 / 1M | 1000×1000 | 1,296 | $2.07 |
| `claude-opus-5-5` | $4 / 1M | 1000×1000 | 1,296 | $4.15 |
| `claude-opus-5-5` | $4 / 1M | 3840×2160 | 4,784 | $15.31 |
| `gpt-6.3-astra` | $8 / 1M | 1024×1024 | 1,229 | $7.87 |
| `gpt-6.3-astra` | $8 / 1M | 2048×2048 | 3,000 | $19.20 |
| `gemini-3.7-flash` | $0.75 / 1M | 960×540 | 1,548 | $0.93 |
| `gemini-4-neon` | $3 / 1M | 960×540 | 1,548 | $3.72 |

只算图片输入 Token，文字提示词和输出另算。单张成本 = `Token 数 ÷ 1,000,000 × 官方价 × 0.8`，2026-12-18 用 `backend.poixe.com/api/tool/price_v2` 和 `api.poixe.com/v1/models` 双重核对过。

## 容易踩的 400 报错

- **Claude，单请求超过 20 张图**：触发更严格的尺寸上限时返回 `invalid_request_error`，报错里会写「many-image requests」和当前像素上限。把每张图缩到任一边 ≤3,000 像素，或拆请求。
- **Claude 在 Bedrock / Google 托管版用 `url` 或 `file_id`**：这两个平台只支持 base64，同一份在官方 API 能跑的请求到那边就失败。
- **Claude 的 computer use 截图**：返回给 computer use / browser use 工具的图片超限时是直接校验报错，不缩图，得在应用里先缩。
- **OpenAI patch 超限**：按 detail 规则缩完后仍超过 30,000 个 patch 的图会被拒绝，不会替你缩。把尺寸降下来重试。
- **Gemini 内联过大**：20 MB 是整条请求（提示词 + base64 字节）的上限，一张大照片就可能撑爆，改用 Files API。

## 省钱的几条硬规则

1. **传之前先缩图**。Claude 标准档超过 1,568 像素的长边都是白花钱；`gpt-6-astra` 上 1024×1024 是 1,229 Token，2048×2048 是 3,000 Token——像素翻 4 倍，成本涨 2.4 倍。
2. **Claude 4.7+ 自动走高分辨率**。同是 4K 图，高分辨率档 4,784 Token，标准档只要 1,560 Token；不需要看小字或用 computer use 就别传原图。
3. **提示词顺序各家相反**。Claude 官方建议图片在前、文字在后；Gemini 的指南说单图加文字时把文字放前面。
4. **OpenAI 的 `detail` 要有意识的选**。默认 `auto`；按 tile 计费的老模型用 `low` 只收基础值，`gpt-6-astra` 的 `low` 会把图压到 512×512。
5. **记住中转站不转协议**。Poixe 文档写得很明白：四种文本协议都按原协议转发、不做转换，所以图片块必须按你所调的协议写——OpenAI 兼容走 `https://api.poixe.com/v1`，Anthropic Messages 走 `https://api.poixe.com`（不带 `/v1`），Gemini Content 走 `https://api.poixe.com/v1beta/models/{model}:generateContent` 加 `x-goog-api-key`。

## 参考来源

- [Claude Vision 文档](https://platform.claude.com/docs/en/build-with-claude/vision)
- [OpenAI Images and vision 指南](https://developers.openai.com/api/docs/guides/images-vision)
- [Gemini image understanding](https://ai.google.dev/gemini-api/docs/image-understanding)
- [Poixe 文档：Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url)、[协议兼容性](https://docs.poixe.com/cn/api-reference/introduction/protocols)、[模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing)
- Poixe 价格接口 `backend.poixe.com/api/tool/price_v2` 与 `api.poixe.com/v1/models`（2026-12-18 核对）
- [poixe.com/pricing](https://poixe.com/pricing)
