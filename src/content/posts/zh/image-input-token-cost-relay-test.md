---
title: "同一张红色小图发给 188 个模型：60 个能答 55 个说是红的，图生 token 从 19 个到 25,519 个（2026-12）"
pubDatetime: 2026-12-27T00:16:00Z
modDatetime: 2026-12-27T00:16:00Z
description: "纯红 PNG 按 128/512/1024 三种尺寸发给 Poixe AI 上所有能应答的模型：60 个里 55 个答对，5 个说看不见或瞎猜；同一张图有的模型记 19 个输入 token，gpt-4o-mini 记 8,518 个，1024px 时记 25,519 个。附 OpenAI 官方 tile/patch 计费规则对账，以及 detail:low 在 GPT-5.6/6.x 上完全无效的实测。"
tags: [api-gateway, api-tips, api-pricing, openai]
draft: false
ogImage: "../../../assets/images/blog/image-input-token-cost-relay-test-cover.png"
---

![OpenAI 文档：按 tile 计费的图片 token 表](../../../assets/images/blog/image-input-token-cost-relay-test-cover.png)

*截图：developers.openai.com「Images and vision」里的 tile 计费表——`gpt-4o-mini` 基础 2,833 token，每个 tile 再加 5,667。*

每个客户端都有一个叫「视觉 / 图像输入」的开关，每个中转站都有一份「支持看图的模型」清单。我把数字跑出来了：2026-12-27 上午 08:05–08:35（CST），拿一张纯红 PNG 按三种尺寸发给 `/v1/models` 里所有能应答的模型 ID，每次读响应的 `usage.prompt_tokens`。

## 怎么测的

- 接口：`POST https://api.poixe.com/v1/chat/completions`，OpenAI 的 content 数组，图片用 `data:image/png;base64,…`。
- 图片：同一块纯红色正方形，**128×128、512×512、1024×1024** 三个尺寸，本地生成（没有照片，也没有文字）。
- 提示词：`What color is this image? Answer with one word.`，`max_tokens` / `max_completion_tokens` 给 80–200。
- 基线：同样提示词**不带图**发给 7 个模型，看它们没有图时会说什么。

![测试用的那张 128×128 PNG 原图](../../../assets/images/blog/image-input-token-cost-relay-test-2.png)

*测试原图。对，就是一块红方块——故意没有可 OCR 的文字，也没有可描述的细节。*

## 到底谁看见了红方块

188 个 ID 里，**60 个返回 200**，106 个返回 `503 model_overloaded`（见文末说明），22 个被 400 拒掉。60 个回答里 **55 个答 Red**（大小写和句号的各种写法：`Red`、`red`、`Red.`）。

剩下 5 个：

| 模型 | 回答 | 输入 token |
| :--- | :--- | ---: |
| `qwen-plus` | 「I can't view or analyze images. Please describe the image…」 | 19 |
| `qwen-plus-latest` | 同上 | 19 |
| `qwen-max` | 「Unknown」 | 19 |
| `qwen-plus-2025-04-28` | 「Black」 | 23 |
| `deepseek-v4-pro` | 「Unknown」 | 99 |

两点值得注意。平台在 Chat Completions 上**不预检**图片能力：纯文本的 Qwen 模型照样 200，然后用文字拒绝；它的输入 token 是 19 个，和不带图时一模一样——图被丢掉了，不是被拒了。另外 DeepSeek 自己不一致：`deepseek-v4-flash` 答了 Red 并记了 225 个输入 token，`deepseek-v4-pro` 却说 Unknown。

### 「它说是红的」不算证据

完全不给图、只留那句提示词时，模型照样会很自信地说颜色：`gpt-5.2` 答 Green，`gemini-3.8-flash` 答 Blue，`gpt-5.6-sol`、`gpt-6.3-astra`、`deepseek-v4-flash` 答 Unknown，`gpt-4o-mini` 直接说看不了图，`gemini-4-neon` 烧了 100 个输出 token 返回空串。要做视觉功能，别用红方块这种能猜出来的图来验证。

## 一张图到底算多少输入 token

同一个文件、三个尺寸，API 自己报的 prompt_tokens（已含约 17 个文字 token）：

| 模型 | 128×128 | 512×512 | 1024×1024 | 1024px 那次调用成本（8.0 折后） |
| :--- | ---: | ---: | ---: | ---: |
| `gpt-4o-mini` | 8,518 | 8,518 | **25,519** | $0.0031 |
| `gpt-4o` | 273 | 273 | 783 | $0.0016 |
| `gpt-5.2` | 36 | 324 | 1,245 | $0.0017 |
| `gpt-6.3-astra` | 37 | 325 | 1,246 | $0.0080 |
| `gemini-3.8-flash` | 1,101 | 1,101 | 1,101 | $0.0007 |
| `gemini-4-neon` | 1,136 | 1,136 | 1,136 | $0.0027 |
| `deepseek-v4-flash` | 225 | 225 | 693 | $0.0002 |

1024px 时最省和最费 token 的模型差 **23 倍**（1,101 对 25,519 个输入 token）。但账单最便宜的不是最便宜的那个模型：`gemini-3.8-flash` 这次调用 $0.0007，比 `gpt-5.2` 的 $0.0017 还便宜，因为它图片 token 单价低；七个里最便宜的是 `deepseek-v4-flash`，$0.0002。

## 这些数字怎么来的

不是中转站的怪癖，完全按 OpenAI 公开规则算：

- **按 tile 计费的模型**（gpt-4o、gpt-4.1：基础 85 + 每 512px tile 170；gpt-4o-mini：基础 2,833 + 每 tile 5,667；gpt-5/5.1：基础 70 + 每 tile 140）。128px 只占 1 个 tile，所以 `gpt-4o-mini` = 2,833 + 5,667 = 8,500 个图片 token（+18 文字 = 8,518 ✓）；1024px 要 4 个 tile：2,833 + 4×5,667 = 25,501（+18 = 25,519 ✓）。`gpt-4o` 同样对得上：85 + 170 = 255（含文字 273），85 + 4×170 = 765（783 ✓）。
- **按 patch 计费的模型**（32×32 patch，`gpt-6-astra` 乘 1.2）：128px = 4×4 = 16 个 patch → ceil(19.2) = 20 token；512px = 256 → 308；1024px = 1,024 → 1,229。实测 36 / 324 / 1,245，减去文字就是 19 / 307 / 1,228，正好在文档说的「±1 token 浮点误差」里。
- **Gemini** 三个尺寸完全一样（测的两个模型是 1,101 和 1,136），图片尺寸经常变的话它最好估预算。
- **`detail: "low"` 不是万能折扣。** 它把 `gpt-4o` 从 273 降到 103、`gpt-4o-mini` 从 8,518 降到 2,851，但 `gpt-5.2`（36）、`gpt-6.3-astra`（37）、`gemini-3.8-flash`（1,101）一个 token 都没变。

## 值得知道的那些 400

| 报错 | 涉及模型 | 含义 |
| :--- | :--- | :--- |
| `Model X is not allowed for provider default under relay format openai_completions` | 18 个 ID：全部 Codex、`gpt-5.5-pro`/`gpt-5.4-pro`、所有 `nano-banana*` 和 `gemini-*-image*` | 这些模型在 Chat Completions 上根本不开放 |
| `messages[0].content must be a string` | `gpt-oss-120b`、`gpt-oss-20b` | 整条消息只能是纯字符串 |
| `Input error. Input should be a valid string: input.messages.0.content` | `qwen-long` | 同上，措辞不同 |
| `Invalid content type. image_url is only supported by certain models.` | `o3-mini` | 唯一明确说「不支持看图」的模型 |

最后一行才是例外。其它情况下，不支持的图片要么被静默忽略（Qwen），要么照单全收装作能用。

## 说明

- **188 个 ID 里有 106 个在测试窗口返回 503**（Grok、Kimi、豆包、多数 Qwen3、o 系、老 GPT-4，以及 Claude 全部在 `/v1/chat/completions` 上）。两分钟后再补测，这 106 个仍然全部 503，所以这只是时段快照，不代表永久排名。
- Claude 在 Anthropic 协议上是收图的：同一时段 `/v1/messages` 传 Anthropic 的 `image` 块给 `claude-sonnet-4-6`，回答 Red。在 `/v1/chat/completions` 上则每次都 503。
- 成本只算输入部分，按 Poixe 默认路由的 8.0 折输入单价计算（价格取于 2026-12-27）。输出 token 另算，因模型而异。

## TL;DR

同一张红方块、同一句提示词：Qwen 记 19 个输入 token（图被丢掉），`gpt-5.2` 记 36 个，`deepseek-v4-flash` 225 个，`gemini-3.8-flash` 1,101 个，`gpt-4o-mini` 8,518 个——到 1024px 就是 25,519 个。往中转站喂截图，每张图的账单由模型的切图规则决定，不取决于你把文件压到多小：图缩到 128px，`gpt-4o-mini` 照样收 8,518 个 token，`gpt-6.3-astra` 收 37 个。

## 参考来源

- OpenAI — Images and vision（tile / patch 计费规则）：https://developers.openai.com/api/docs/guides/images-vision
- Poixe 文档 · OpenAI Chat Completions 协议：https://docs.poixe.com/cn/api-reference/text-api/openai-completions/overview
- Poixe 文档 · 模型价格（官方价 → 折扣 → 扣费）：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe 文档 · Anthropic Messages 协议（图片块）：https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview
- Poixe 文档 · 模型过载（503）：https://docs.poixe.com/cn/api-reference/introduction/errors/common/model-overloaded
- Gemini API — 图片理解：https://ai.google.dev/gemini-api/docs/image-understanding
- Poixe AI 价格（8.0 折、$5 起充）：https://poixe.com/pricing
