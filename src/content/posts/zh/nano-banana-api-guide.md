---
title: "Nano Banana API 怎么用：三款模型对比、$0.039 一张图、Gemini 接口调用教程"
pubDatetime: 2026-12-16T16:27:00Z
modDatetime: 2026-12-16T16:27:00Z
description: "用 Poixe AI 调用 Google Nano Banana 系列生图模型：nano-banana、Pro、2 三款对比，单张价格约 $0.039，附可复制的 Gemini generateContent cURL 请求、比例与分辨率参数和限制说明。"
tags: [nano-banana, gemini, image-generation, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/nano-banana-api-cover.jpg"
---

![Nano Banana Pro 生成的赛博朋克风橘猫图](../../../assets/images/blog/nano-banana-api-cover.jpg)

*文档示例提示词的 Nano Banana Pro 输出：雨夜窗台上看雨的橘猫，赛博朋克风格。图片来源：Poixe 文档 / Google Gemini。*

Nano Banana 是 Google 的 Gemini 图像模型家族，支持用文字、图片或两者混合，边聊天边生成和编辑图片。在 Poixe AI 上，目前三款模型共用一个密钥，走 Google Gemini Content 协议调用。因为不想再注册一个 API 账号而一直没试生图的话，这是成本最低的入口。

![Nano Banana 生成的仿清明上河图长卷风格现代城市图](../../../assets/images/blog/nano-banana-api-2.jpg)

*文档里的另一个示例：Nano Banana 生成的“清明上河图”长卷风格现代都市。图片来源：Poixe 文档 / Google Gemini。*

## 三款模型对比

| 特性 | Nano Banana | Nano Banana Pro | Nano Banana 2 |
|---|---|---|---|
| 模型别名 | `nano-banana` | `nano-banana-pro` | `nano-banana-2` |
| 官方模型名 | `gemini-2.5-flash-image` | `gemini-3-pro-image-preview` | `gemini-3.1-flash-image-preview` |
| 生成速度 | 约 10 秒 | 约 20 秒 | 约 8 秒 |
| 最高分辨率 | 1024×1024（1K） | 4096×4096（4K） | 4096×4096（4K） |
| 文字渲染 | 基础 | 优秀 | 良好 |
| 参考图数量 | 最多 3 张 | 最多 14 张 | 最多 14 张 |
| 推理 | 标准 | 高级 | 标准+ |
| 局部编辑 | 基础 | 高级 | 中等 |

按需求选：`nano-banana` 快、适合通用场景；`nano-banana-pro` 清晰、文字准、适合专业设计；`nano-banana-2` 更便宜、并发更高。

有个命名细节值得知道：别名只是内部映射。官方模型更新或替换时，Poixe 可能跟着调整别名指向。文档建议长期使用的代码直接调官方模型名。

## 多少钱一张

Nano Banana 沿用 Google 官方计费结构，分三部分：提示词输入（文字/图片）、文字输出、图片输出。以 `nano-banana`（`gemini-2.5-flash-image`）为例：

| 计费项 | 官方价格 |
|---|---|
| 输入（文字/图片） | $0.30 / 1M tokens |
| 输出（文字） | $2.50 / 1M tokens |
| 输出（图片） | $30.00 / 1M tokens |
| 一张标准 1024×1024 图 | 约 1,290 tokens ≈ **$0.039** |

这是官方原价，Poixe 会再按你的账号等级打折，最终价格看等级，实时价目表在 [poixe.com/pricing](https://poixe.com/pricing)。Pro 和 Nano Banana 2 在文档里各有单独的价格页签，单价不同，批量跑之前先查。

## 快速上手：一个 POST 搞定

Poixe 在 `/v1beta` 下用 Google Gemini Content 协议提供 Nano Banana：

```bash
curl "https://api.poixe.com/v1beta/models/gemini-3-pro-image-preview:generateContent" \
  -H "x-goog-api-key: $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -X POST \
  -d '{
    "contents": [{
      "parts": [{
        "text": "An orange tabby cat sitting on a windowsill watching the rain, cyberpunk style"
      }]
    }],
    "generationConfig": {
      "responseModalities": ["Text", "Image"],
      "imageConfig": {
        "aspectRatio": "16:9",
        "imageSize": "2K"
      }
    }
  }'
```

响应里的 `candidates` 数组，每个 part 要么是 `text` 字符串，要么是带 `mimeType` 和 base64 `data` 的 `inlineData`，解码出来就是 PNG 或 JPEG。`usageMetadata` 会按模态分开统计 token（文字 vs 图片），从这儿能看出这张图实际花了多少。

## 几个关键参数

- **`responseModalities`**：`["Text", "Image"]` 同时返回文字和图片；`["Image"]` 只返回图片。
- **`aspectRatio`**：`1:1`、`2:3`、`3:2`、`3:4`、`4:3`、`4:5`、`5:4`、`9:16`、`16:9`、`21:9`。Nano Banana 2 额外支持 `1:4`、`4:1`、`1:8`、`8:1`。
- **`imageSize`**：`1K`（1024×1024）、`2K`（2048×2048）、`4K`（4096×4096）。Nano Banana 2 还支持 `0.5K`，默认 1K。

## Pro 和 2 多出来的能力

`nano-banana-pro` 支持 4K 输出、高级文字渲染（信息图、菜单、营销素材）、思考模式（先出概念草图再出终稿）、最多 14 张参考图混合（6 张高保真物体 + 5 张人像），还能接 Google 搜索做实时数据生图。

`nano-banana-2` 主打吞吐：延迟更低、思考模式可开关、增强实时搜索、新增超宽比例、构图更稳、多语言文字更好。

## 动手前先看的限制

- **文字渲染技巧**：先让模型生成文字内容，再让它生成包含这些文字的图。一步到位很容易出乱码。
- **所有生成图都带 SynthID 水印**，不可关闭。
- **不支持音频和视频输入**，只支持文字和图片。
- **出图数量不保证精确**：模型返回的张数可能和你要的不一致，这是已知限制。
- **生图请求较慢**：文档建议用不带 Cloudflare CDN、没有 120 秒超时的副接口，同一个密钥换个域名即可（见 [Base URL 页面](https://docs.poixe.com/cn/api-reference/introduction/base-url)）。生成被意外打断的话，扩展 API 里有恢复接口，可以继续取回未完成的响应。

不想写 curl 的话，文档推荐用 Cherry Studio，模型提供商类型选 Google Gemini 原生协议而不是 OpenAI。生成中途断开，也能用 Poixe 的恢复接口接着取结果。

一张 1024×1024 的图约 $0.039，不用新开账号，和聊天、编程模型共用一个余额。这就是通过网关试 Nano Banana 的全部理由。

## 参考来源

- Poixe 文档 — Nano Banana：https://docs.poixe.com/cn/docs/models-pricing/nano-banana（2026-12-16 核对）
- Poixe 文档 — Base URL：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe 文档 — Google Gemini Content 协议：https://docs.poixe.com/cn/api-reference/text-api/google-gemini-content/overview
- Poixe 文档 — 恢复中断的响应：https://docs.poixe.com/cn/api-reference/extension-api/recoveries/overview
- Google Gemini 图像生成文档：https://ai.google.dev/gemini-api/docs/image-generation
- Poixe AI 价格：https://poixe.com/pricing
