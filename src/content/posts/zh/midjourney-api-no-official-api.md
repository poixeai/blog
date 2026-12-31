---
title: "Midjourney API 有吗？官方明确说不提供：订阅价格、第三方「中转」的坑，以及一张 1K 图的真实成本（2026 年 12 月）"
pubDatetime: 2026-12-31T10:05:00Z
modDatetime: 2026-12-31T10:05:00Z
description: "Midjourney 社区指南原话：除极少数例外，官方不提供 API；服务条款也禁止自动化和转售。那网上那些「Midjourney API 文档」卖的是什么？四档订阅多少钱？真要 HTTP 调用，一张 1K 图在真实生图 API 上花多少钱（实测 token 账单）。"
tags: [midjourney, image-generation, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/midjourney-api-no-official-api-cover.png"
---

![通过 Poixe AI 的 nano-banana-2 别名生成的 1K 插画，2026-12-31](../../../assets/images/blog/midjourney-api-no-official-api-cover.png)

*2026-12-31 用 Poixe AI 的 `nano-banana-2` 别名生成的 1:1、1K 图片。接口回了 1,120 个图像 token，折后约 $0.054。*

「Midjourney API」是生图领域被搜得最多的词之一，但到 2026 年底，答案其实很干净：**官方没有 API、没有 API Key、也没有官方单张价格。** 你在搜索结果里看到那些带接口地址、Key 和价目表的页面，全是第三方服务；而 Midjourney 自己的规则写着，这类服务不允许。

下面把官方文档原话、这些「中转」在卖什么、以及真要程序调用时一张图花多少钱，一次说清。

## Midjourney 有 API 吗？官方文档说得很直接

Midjourney 的帮助中心没有开发者板块：没有端点、没有 Key、没有按量计费。一锤定音的那句话在社区指南第 4 条「Unauthorized automation and third party apps are not allowed」下面：

> "With a few rare exceptions that are explicitly granted, Midjourney does not provide an API, nor provide third-party apps or scripts, and automating interactions with Midjourney service is strictly prohibited according to our Terms of Service. Accounts who do not comply with these rules may be blocked."

服务条款（2026 年 5 月 27 日生效版本）用合同语言又讲了一遍：

> "You may not use automated tools to access, interact with, or generate Assets through the Services. You may not resell or redistribute the Services or access to the Service. Only one user may use the Services per registered account."

以上两页都是 2026-12-31 查的。帮助中心里没有企业 API 入口，也没有申请排队页——所谓「极少数例外」不是你能报名参加的。

## 那些「Midjourney API」到底在卖什么

几乎都是自动化普通订阅：一堆付费账号，加上非官方脚本去驱动 Discord 机器人或网页版，外面套一层 REST 和加价后的额度。有的还提供「带自己的订阅」模式，把你自己账号链进去。不管哪种，你租到的是别人的账号，不是一个产品：

- **先违反刚读到的规则。** 自动化和转售都禁止，指南写明不合规账号可能被封。你的生产流程赌的是「没人注意到」。
- **没有合同。** 没有 SLA、没有版本、没有下线通知。第三方改每任务出图数、改额度有效期、改价格，不用告诉你。
- **版权归属含糊。** Midjourney 条款说资产归你（在法律允许范围内），但也说年收入超过 100 万美元的公司要买 Pro 或 Mega 才拥有资产——在别人池化账号上，你不是订阅人。

## Midjourney 真正卖的东西：四档人类订阅

官方「Comparing Midjourney Plans」页面（2026-12-31 查）：

| 档位 | 月付 | 年付 | 快速 GPU 时长 | Relax 模式 | 快速并发任务 | Stealth |
|---|---|---|---|---|---|---|
| Basic | $10 | $96（$8/月） | 3.3 小时（200 分钟） | — | 3 | — |
| Standard | $30 | $288（$24/月） | 15 小时 | 无限图片 | 3 | — |
| Pro | $60 | $576（$48/月） | 30 小时 | 无限图片 + SD 视频 | 12 | 有 |
| Mega | $120 | $1,152（$96/月） | 60 小时 | 无限图片 + SD 视频 | 12 | 有 |

四档都能 $4/小时 另买 GPU 时长。Relax 无限出图是生图里最划算的生意——**前提是人坐在那儿点**。它不是程序方案：条款禁自动化，应用不能合法地靠 Relax 跑，而且并发最多 3 或 12 个任务。

## 真要发 HTTP 请求：真实生图 API 的每张成本

Poixe AI 用一个 OpenAI / Gemini 兼容的 Key 提供 Google Gemini 生图模型。图片按独立的「图像输出」行按百万 token 计费，整单再打平台的 8.0 折（0.8 倍）。下表的单张价按 Google 文档给出的 1K 图片 token 数算：

| Poixe 别名 | 官方模型 | 图像输出 $/1M（原价 → 8 折） | 1K 图（原价） | 8 折后 1K 图 |
|---|---|---|---|---|
| `nano-banana` | gemini-2.5-flash-image | 30 → 24 | ~$0.039（1,290 token） | **~$0.031** |
| `nano-banana-2` | gemini-3.1-flash-image | 60 → 48 | $0.067（1,120 token） | **~$0.054** |
| `nano-banana-pro` | gemini-3-pro-image | 120 → 96 | $0.134（1,120 token） | **~$0.108** |

`GET https://api.poixe.com/v1/models` 在 2026-12-31 返回 188 个模型 ID，banana 别名就这三个——Google 更新的 `gemini-nano-banana-3`（每张 1K 图 $0.0336）还没上网关。价格是当天 `price_v2` 快照，充值 $5 起。

## 我实际打了一次，账单长这样

Gemini Content 协议在 Poixe 上走 `/v1beta`：

```bash
curl -s -X POST "https://api.poixe.com/v1beta/models/nano-banana-2:generateContent" \
  -H "x-goog-api-key: $POIXE_API_KEY" -H "Content-Type: application/json" \
  -d '{
    "contents": [{"role": "user", "parts": [{"text": "A simple flat illustration of an orange cat sitting on a windowsill"}]}],
    "generationConfig": {"responseModalities": ["Text", "Image"], "imageConfig": {"aspectRatio": "1:1", "imageSize": "1K"}}
  }'
```

第一次我省了 `"role": "user"`，直接回 `400 Please use a valid role: user, model.`。补上后 200，返回一个 `inlineData` 的 image/png part。元数据是：`modelVersion: gemini-3.1-flash-image`、`finishReason: STOP`，以及在下面这段：

```json
{"promptTokenCount": 20, "candidatesTokenCount": 1120, "totalTokenCount": 1140,
 "candidatesTokensDetails": [{"modality": "IMAGE", "tokenCount": 1120}]}
```

所以一张 1K 方图 = 1,120 图像 token × $60/1M = 原价 $0.0672，**8 折后 $0.0538**，加上 20 个输入 token（$0.50/1M，不到一分钱）。封面就是这张输出图；第二张图是文档里三个别名的对照页。

![Poixe 文档「Nano Banana 图片生成」页面，列出三个模型别名](../../../assets/images/blog/midjourney-api-no-official-api-2.png)

*Poixe 文档「Nano Banana 图片生成」（2026-12-31 截图）：别名表把 `nano-banana`、`nano-banana-2`、`nano-banana-pro` 映射到官方 Gemini 模型名。*

## 反过来说，Midjourney 还在哪些地方赢

如果一个设计师每月手工出 600 张图，按量 API 是 $0.054 × 600 = $32.4，Standard $30 配无限 Relax 反而更便宜——而且 Midjourney 的画风确实是很多人留下来的原因。Pro 多了 Stealth 模式，Pro/Mega 的 Relax 还包含 SD 视频；按量 API 没有「一直点就行」这种买法。

但 Midjourney 给不了 API 该有的一切：稳定端点、按张计费、凌晨三点批量跑、更新日志、一份合同。做产品功能，用生图 API，预算按每张 1K 图 $0.03–$0.13 算；做个人创作，买订阅。

## 参考来源

- Midjourney 社区指南（第 4 条「Unauthorized automation and third party apps are not allowed」）：https://docs.midjourney.com/hc/en-us/articles/32013696484109-Community-Guidelines
- Midjourney 服务条款（2026-05-27 生效版）：https://docs.midjourney.com/hc/en-us/articles/32083055291277-Terms-of-Service
- Midjourney 订阅档位对照：https://docs.midjourney.com/hc/en-us/articles/27870484040333-Comparing-Midjourney-Plans
- Google Gemini API 生图文档（SynthID 说明、单张 token 数）：https://ai.google.dev/gemini-api/docs/image-generation
- Google Gemini Developer API 定价：https://ai.google.dev/gemini-api/docs/pricing
- Poixe 文档「Nano Banana 图片生成」：https://docs.poixe.com/cn/docs/models-pricing/nano-banana
- Poixe 价格页与实时价格接口：https://poixe.com/pricing · `https://backend.poixe.com/api/tool/price_v2`（2026-12-31 快照）
- Poixe `/v1/models`（188 个 ID，2026-12-31 快照）与 2026-12-31 10:06 UTC 的 `nano-banana-2` `generateContent` 请求
