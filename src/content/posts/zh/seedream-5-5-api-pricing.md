---
title: "Seedream 5.5 API 价格怎么算：输入图 0.05 元、输出图 0.13 元起，2K 改一张 0.28 元（2026 年 12 月）"
pubDatetime: 2026-12-29T18:20:00Z
modDatetime: 2026-12-29T18:20:00Z
description: "字节 Seedream 5.5 在火山方舟按张计费，不按 token：输入参考图 0.05 元一张，输出图按像素分三档 0.13 / 0.23 / 0.52 元。本文给出官方价目表、1K/2K/4K 实算成本、图层拆分与参考图计费、50 IPM 限流，以及「不到 5.0 Pro 一半」这句话成立的条件。"
tags: [seedream, bytedance, image-generation, api-pricing, volcano-ark]
draft: false
ogImage: "../../../assets/images/blog/seedream-5-5-api-pricing-cover.png"
---

![字节 ByteDance Seed 的 Seedream 5.5 官方页面](../../../assets/images/blog/seedream-5-5-api-pricing-cover.png)

*ByteDance Seed 官网的 Seedream 5.5 主页，2026-12-30 截图。*

Seedream 5.5 是字节 Seed 团队 11 月 9 日发布的图像模型，而且它是少数**不按 token、按张计费**的生图 API。火山方舟的算法很直白：每张输入图固定价格，每张输出图按像素多少分三档。看懂这三档，中文媒体里「2K 改一张 0.28 元」的数字就对上了——同时也能看出它在什么情况下其实不便宜。

## Seedream 5.5 是什么

2026 年 11 月 9 日发布，相对 Seedream 5.0 Pro 有三项升级：

- **多轮编辑更稳**：非编辑区域做到像素级保持，同一张作品连改 100 轮，不偏色、不掉细节。
- **原生 RGBA 透明输出**：直接出带 alpha 通道的透明/半透明图，省掉后期抠图修边，生成的元素可以直接进设计稿。
- **质感和小字更好**：光照、材质、皮肤纹理更接近真实拍摄，复杂字形和密集小字的还原明显提升。

火山方舟上的模型 ID 是 `doubao-seedream-5-5-261028`，接口是 `POST https://ark.cn-beijing.volces.com/api/v3/images/generations`。另外还有**图层拆分**模式：一张图进，最多输出 1 张底图 + 99 个图层。

![ByteDance Seed 官方博客：2026 年 11 月 9 日发布 Seedream 5.5](../../../assets/images/blog/seedream-5-5-api-pricing-2.png)

*ByteDance Seed 官方发布博客（2026-11-09），列出三项升级：百轮编辑、原生 RGBA、小字渲染。*

## 官方价目表

火山方舟「模型价格」文档，2026-12-30 查，单位是人民币元/张，不含税：

| 模型 | 输入图单价 | 输出图单价 |
|---|---|---|
| **Doubao-Seedream-5.5** | 0.05 | ≤2.61M 像素：**0.13** · 2.61M–4.63M：**0.23** · 4.63M–8.30M：**0.52** |
| Doubao-Seedream-5.0-pro | 首张免费，第 2 张起 0.02 | 单图生成：≤2.61M 0.30 · >2.61M 0.60；图层拆分 0.15 / 0.30 |
| Doubao-Seedream-5.0-flash | 免费 | 0.12 |
| Doubao-Seedream-4.0 | 免费 | 0.20 |

文档里的计费公式：

```text
单次请求费用 = Σ（每张输入图 × 0.05）
             + Σ（每张输出图 × 对应像素档位的单价）
```

审核等原因没成功输出的图不计费。

## 实际一张多少钱

档位只看像素数，所以同一个模型单张从 13 分到 52 分不等。带 1 张参考图的实算：

| 请求 | 像素数 | 输出档位 | 合计 |
|---|---|---|---|
| 1K 改图（1024×1024） | 1.05M | 0.13 | **0.18 元** |
| 2K 改图（2048×2048） | 4.19M | 0.23 | **0.28 元** |
| 4K 16:9 改图（3840×2160） | 8.29M | 0.52 | **0.57 元** |
| 纯文生图 2K | — | 0.23 | **0.23 元** |

按 1 美元约 7.2 元粗算，0.28 元大约是 **$0.039 一张**。

## 「不到 5.0 Pro 一半」这句话成立在哪

2K 方图这一档：Seedream 5.5 = 0.05 + 0.23 = **0.28 元**；Seedream 5.0 Pro 同样的请求是 **0.60 元**（它的输出价一超过 2.61M 像素就从 0.30 跳到 0.60），输入首张免费。0.60 对 0.28，这就是科技日报、IT之家 11 月 9 日报道里「不到 5.0 Pro 一半」的来源。

但这个差距不是处处成立：

- **1K 档**：5.5 是 0.18 元，5.0 Pro 是 0.30 元，便宜约 40%，没到一半。
- **1K 场景下 Seedream 5.0 Flash 更便宜**（0.12 元，输入图免费），不需要 5.5 的多轮一致性就没必要换。
- 5.0 Pro 的图层拆分按 0.15 / 0.30 元一层计费，而 5.5 的每个图层按各自分辨率档位单独计费——拆 99 层就是 99 张输出。

## 还有几个会改变账单的地方

- **参考图也收钱。** 5.5 最多支持传 **10 张参考图**，每张 0.05 元。10 张参考图改一张 2K 图 = 0.50 + 0.23 = **0.73 元**，是单张参考图的两倍多。
- **尺寸怎么填。** 可以选档位（1K / 1.5K / 2K，默认 2K），也可以直接写宽×高，总像素要在 921,600 到 8,294,400 之间、宽高比 1/16 到 16；16:9 最高 3840×2160。
- **限流。** 2026-11-30 21:00 起开通 Seedream 5.5 的账户默认 **50 IPM**；更早开通的账户在 12 月 4 日前维持原限流，12 月 5 日起统一为 50 IPM。
- **Pro 版在预告里。** 字节表示 Seedream 5.5 系列后续还会推出 Pro 版本，面向更复杂的上下文输入与创作指令（IT之家报道）。

## Poixe 上有吗

没有。2026-12-30 查 `/v1/models` 共 188 个 ID，其中没有任何 Seedream 模型。Poixe 上的图像模型是 Gemini / Nano Banana 那一支，而且按 **token** 计费：`nano-banana-2` 官方价 $0.5 输入 / $3 输出每百万 token（结账 8 折），`nano-banana-pro` 是 $2 / $12。要对比的话得两边都换算成「一张成品图多少钱」；方舟这种按张分档的报价，成本更容易提前算准。

## 参考来源

- [ByteDance Seed：Seedream 5.5 发布博客（2026-11-09）](https://seed.bytedance.com/zh/blog/more-realistic-images-more-stable-editing-across-100-rounds-introducing-seedream-5-5)
- [Seedream 5.5 产品页（research.doubao.com）](https://research.doubao.com/zh/seedream5_5)
- [火山方舟 模型价格 — 图片生成模型（2026-12-30 查）](https://docs.volcengine.com/docs/ark/model-pricing)
- [火山方舟 图片生成 API 文档（尺寸档位、50 IPM、图层拆分）](https://console.volcengine.com/ark/region:cn-beijing/docs/image-generation-api)
- [IT之家：Seedream 5.5 发布，2K 改图约 0.28 元，后续有 Pro 版](https://m.ithome.com/html/1024379.htm)
- [Poixe AI 价格数据（`price_v2`）与 `/v1/models`，2026-12-30 查询](https://poixe.com/pricing)
