---
title: "Seedance 2.6、可灵 4.5 Preview、PixVerse V7、HappyWan 怎么选：12 月国产视频模型对比，单条 45–60 秒、每秒多少钱（2026）"
pubDatetime: 2026-12-18T07:25:00Z
modDatetime: 2026-12-18T07:25:00Z
description: "五天里四家把 AI 视频单次生成从 30 秒拉到 45–60 秒：Seedance 2.6（4K 旗舰、API 还没开）、可灵 4.5 Preview（45 秒 + 480p 草稿模式）、PixVerse V7（60 秒 beta、1080p 每秒 $0.142）、阿里 HappyWan（45 秒、70 个参考、1080P 每秒 $0.165025）。规格、API 状态与每分钟成本对比。"
tags: [video-models, seedance, kling, pixverse, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/seedance-2-6-kling-4-5-pixverse-v7-cover.jpg"
---

![可灵 Kling 4.5 Preview 发布封面](../../../assets/images/blog/seedance-2-6-kling-4-5-pixverse-v7-cover.jpg)

*可灵 4.5 Preview 的官方发布图，2026-12-14 上线。图：Kling AI。*

12 月 14 日到 16 日这三天，快手、PixVerse、字节、阿里云把 AI 视频的单次生成时长集体推过了 30 秒：**可灵 4.5 Preview** 45 秒，**PixVerse V7** 60 秒（beta），字节 **Seedance 2.6** 单次 30 秒可续接，阿里云 **HappyWan** 45 秒。但它们的工作方式不一样、不是今天都能调、公开了每秒 API 价格的只有两家。下面按 2026 年 12 月 18 日读到的官方页面做对比。

## 这一周发了什么

| 模型 | 发布 | 单次时长 | 分辨率 | 参考素材 | 今天能不能调 API |
|---|---|---|---|---|---|
| 可灵 4.5 Preview | 12 月 14 日 | 最长 45 秒 | 480p 草稿、1080p 成片 | 首尾帧 | 面向部分企业和开发者；支持 MCP 与 CLI |
| PixVerse V7 | 12 月 15 日 | 最长 60 秒（beta） | 480p / 720p / 1080p / 2K | 30 图、5 视频、5 音频 | PixVerse API 已上线 |
| Seedance 2.6 / 2.6 Flash | 12 月 16 日 | 4–30 秒，24fps | 旗舰 720p/1080p/4K；Flash 720p/1080p | 旗舰 30 图 + 10 视频 + 10 音频 | 官方称「近期」，模型卡仍标 coming soon |
| HappyWan | 12 月 8 日 | 2–45 秒，24fps | 480P / 720P / 1080P | 最多 70 个：50 图、10 视频、10 音频 | 阿里云百炼已上线 |

## Seedance 2.6：30 秒、两个档，但还不能调

字节 12 月 16 日在上海火山引擎 FORCE 大会发布 Seedance 2.6，分 **旗舰版** 和 **Flash 版**。即梦产品页给的规格：单次 4–30 秒、24fps，旗舰 720p / 1080p / 原生 4K，Flash 720p / 1080p——Flash 才是真升级，上一代 2.5 Flash 最高只有 720p，这次价格表里也把 480p 砍掉了。旗舰版一次最多 50 个参考文件（30 图、10 视频、10 音频），覆盖文生视频、首尾帧图生视频、参考生视频、视频编辑、视频延长五条路线，原生同步音频。

到 12 月 18 日还缺两样：**API 和正式价格**。火山引擎说 API「近期上线」，发布当天火山方舟和 BytePlus ModelArk 的模型卡都还标着 coming soon。BytePlus 模型卡只有一个估算价：5 秒 16:9 视频，旗舰 720p 约 **1.22 美元**、Flash 约 **0.80 美元**（1080p 3.01 / 1.99 美元，4K 4.86 美元）——是估算价，不是正式刊例价。同场还预告了 **Seedance 3.0 于 2027 年初** 推出。

## 可灵 4.5 Preview：45 秒，加一个便宜的草稿模式

可灵 4.5 Preview 12 月 14 日对订阅用户开放。单次生成拉到 **45 秒**（4.0 是 30 秒），提示词最长 **16,000 tokens**，可以一次写清镜头顺序和节奏；对白在中文、英文、日文、韩文、西班牙文、德文、葡萄牙文、印地文之外，**新增 18 种语言**。

真正的效率功能是 **Draft Mode（草稿模式）**：先用 480p 试剧情和机位，定了再出 1080p 成片。有固定分镜的企业用户还能通过 API 选 **Precision Mode**。开放面比另外三家窄：可灵订阅用户在 App 里用，API 只对部分企业和开发者开放，另带 MCP 和 CLI 支持。可灵这次**没有公布每秒价格**，并说明完整的 4.5 还在打磨。

![PixVerse V7 发布封面](../../../assets/images/blog/seedance-2-6-kling-4-5-pixverse-v7-2.jpg)

*PixVerse V7 于 2026-12-15 发布，带 60 秒 beta 模式。图：PixVerse。*

## PixVerse V7：60 秒 beta，价格直接公开

PixVerse V7 12 月 15 日上线，是四家里唯一「既能出 60 秒、又把 API 价格摆出来」的。60 秒模式还是 **beta**：单次生成、原生音频、最多 **40 个镜头**、最高 **2K** 输出，提示词里可以用 **0.1 秒精度**的时间戳（如 `[0.5s]`）卡剪辑点、动作和对白。参考素材最多 30 张图、5 段视频、5 段音频。PixVerse 称 V7 截至 12 月 15 日在 Artificial Analysis 的文生视频榜排第一、图生视频并列第一——这是厂商在发布当天的说法，不是第三方实测。

API 价格（225 credits = 1 美元，按输出秒数计费；开关音频同价，参考图和参考音频不收费）：

| 输出分辨率 | 每秒 | 10 秒 |
|---|---|---|
| 480p | $0.036 | $0.36 |
| 720p | $0.071 | $0.71 |
| 1080p | $0.142 | $1.42 |
| 2K | $0.267 | $2.67 |

一个坑：如果喂的是**参考视频**，参考视频的时长会加进计费秒数（总长向上取整一次）。一段 5.3 秒参考 + 10 秒输出、720p，按 16 秒计费，约 1.14 美元。

## HappyWan：45 秒、70 个参考，放在阿里云百炼

阿里云的 HappyWan 是全能参考模型，支持文生视频、图生视频（首帧/尾帧/首尾帧）、参考生视频、视频编辑和视频延长。生成 **2–45 秒**、24fps，480P / 720P / 1080P 三档（默认 1080P），最多 **70 个参考输入**：50 张图、10 段视频、10 段音频。模型 ID 有 `happywan` 和更快的 `happywan-prime`。

它是四家里计费写得最清楚的：输入视频和输出视频**都按秒计费**，单价看输出分辨率。国际部署是每秒 **$0.041256 / $0.082513 / $0.165025**（480P / 720P / 1080P）；音频开或关同价。

## 一分钟多少钱

按公开价格或估算价折算成 60 秒输出：

| 模型 | 480p | 720p | 1080p | 最高档 |
|---|---|---|---|---|
| HappyWan（官方价） | $2.48 | $4.95 | $9.90 | — |
| PixVerse V7（官方价） | $2.16 | $4.26 | $8.52 | $16.02（2K） |
| Seedance 2.6 Flash（BytePlus 估算价） | 无此档 | $9.59 | $23.92 | — |
| Seedance 2.6 旗舰（BytePlus 估算价） | 无此档 | $14.64 | $36.16 | $58.32（4K） |
| 可灵 4.5 Preview | 未公布 | — | — | — |

1080p 里，PixVerse V7 是四家中已核实的最低价，一分钟约 **8.52 美元**；HappyWan 9.90 美元。Seedance 2.6 按 BytePlus 估算价是另一个量级，而且现在也买不到。

## 怎么选

- **今天就要 API、1080p 越便宜越好**：PixVerse V7。60 秒模式是 beta，正式生产先别全押在满时长上。
- **长片段 + 大量参考素材**：HappyWan，唯一宣传 50 张图片参考、文档化异步 API 的。
- **反复改片**：可灵 4.5 Preview 的 480p 草稿就是为这个做的，但 API 是定向开放，也没有公开单价。
- **想要 4K 或最新的 Seedance**：等 API 开放。30 秒上限意味着更长场景要续接，而不是一次成片。

四家共同的坑：PixVerse 和 HappyWan 的输入视频都算钱，多轮续接就是多轮计费；除了 PixVerse 自己的排名说法，这几款都还没有独立基准测评。

## 如果瓶颈其实在脚本

这四款视频模型目前都不在 Poixe AI 上——`https://api.poixe.com/v1/models`（2026-12-18 实测 185 个模型）里没有 Seedance、可灵、PixVerse、HappyWan 的 ID。生成之前的分镜、脚本、提示词改写还是文本模型干的活：一把 Poixe Key、官方价 8.0 折，Claude、GPT、Gemini、Qwen 都能调，OpenAI 兼容入口 `https://api.poixe.com/v1`，5 美元起充。

## 参考来源

- PixVerse V7 发布博客（2026-12-15）：https://pixverse.ai/en/blog/pixverse-unveils-v7
- PixVerse API 价格页（V7 每秒费率与计费规则）：https://docs.platform.pixverse.ai/pixverse-api-pricing-2394995m0
- 可灵 4.5 Preview 公告（2026-12-14）：https://kling.ai/blog/kling45preview-is-now-live-subscribers-get-early-access
- HappyWan 模型信息与价格（阿里云百炼）：https://www.alibabacloud.com/help/en/model-studio/happywan
- HappyWan 视频生成 API 参考（时长、分辨率、70 个参考）：https://www.alibabacloud.com/help/zh/model-studio/happywan-video-generation-api-reference
- 人民网 / Global Times，国产 AI 视频模型密集发新（2026-12-18）：https://en.people.cn/n3/2026/1218/c90000-20530770.html
- 新华网，火山引擎 FORCE 发布 Seedance 2.6（2026-12-16）：https://news.cn/tech/20261216/7e9247ce38114fc1bdc0d2569e20eefe/c.html
- Seedance 2.6 产品页（即梦 Dreamina）：https://dreamina.capcut.com/seedance/seedance-2-6
- Poixe AI 模型列表与价格页：https://api.poixe.com/v1/models · https://poixe.com/pricing
