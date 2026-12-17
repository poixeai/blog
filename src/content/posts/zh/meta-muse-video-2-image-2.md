---
title: "Meta 发布 Muse Video 2 和 Muse Image 2：30 秒带声音视频 $2.40，图片 $0.01 一张（2026）"
pubDatetime: 2026-12-17T07:10:00Z
modDatetime: 2026-12-17T07:10:00Z
description: "Meta 的 Muse Video 2 按 $0.08/秒生成 4–30 秒 720p 带同步声音的视频，Muse Image 2 每张 $0.01。规格、价格算术、接口怎么调，以及中转站上有没有。"
tags: [meta, video-generation, image-generation, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/meta-muse-video-2-image-2-cover.png"
---

![Meta 公告配图里一只毛绒小生物在黄昏的街道上行走](../../../assets/images/blog/meta-muse-video-2-image-2-cover.png)

*Meta 为 Muse Image 2 发布的公告配图，画面由该模型生成。图片来源：Meta Newsroom。*

Meta 在 2026 年 12 月 16 日发布 **Muse Video 2** 和 **Muse Image 2**，按新闻室公告的说法，这是它「做视频和图片最强的一代模型」。视频单条 4 到 30 秒、720p，声音跟着画面一起出，不用再单独配音。开发者文档同一天上线，价格写得异常直白：**视频 $0.08/秒，图片 $0.01/张**，没有再提平台费。

## 这次发了什么

![Muse Image 2 用一句提示词把雪地里的狗改成夕阳光线](../../../assets/images/blog/meta-muse-video-2-image-2-2.png)

*开发者博客的题图：一张原图，加一句「还我同一张图，但换成金色夕阳」。图片来源：Meta Model API 博客。*

Muse Video 2 可以用文字、参考图、输入视频或输入音频生成片段：能从一段视频的最后一帧接着往下编，能改现有视频的风格，也能把同一个声音或旋律带到不同镜头。文档里的默认值和限制如下：

| | Muse Video 2 | Muse Image 2 |
|---|---|---|
| 模型 ID | `muse-video-2.0` | `muse-image-2.0` |
| 接口 | `POST /v1/videos`（提交任务 + 轮询） | `POST /v1/images/generations`、`/v1/images/edits` |
| 价格 | 生成 $0.08/秒；输入视频也按 $0.08/秒 | $0.01/张 |
| 输出 | MP4，H.264 24fps，AAC 音轨 | webp / png / jpeg，base64 |
| 规格 | 4–30 秒，720p，六种比例（16:9、9:16、4:3、3:4、1:1、21:9） | 约 460 万像素以内，1:4–4:1，单次 1–10 张 |
| 参考素材 | 最多 20 张图、5 段视频、5 段音频 | 最多 10 张输入图 |
| 备注 | 渲染约 1–4 分钟，成品保留 30 天 | 请求之间不保留历史，改图要把结果发回去 |

音轨和参考图都含在视频单价里；但送进去的输入视频同样按 $0.08/秒计费——拿一段 10 秒视频去改，送进去 $0.80、生成出来再 $0.80。

## 实际花多少钱

算术很无聊，而这正是重点：

| 任务 | 算式 | 费用 |
|---|---|---|
| 最短 4 秒片段 | 4 × $0.08 | $0.32 |
| 默认 10 秒片段 | 10 × $0.08 | $0.80 |
| 20 秒广告片 | 20 × $0.08 | $1.60 |
| 满长 30 秒片段 | 30 × $0.08 | $2.40 |
| 10 张图片 | 10 × $0.01 | $0.10 |
| 30 秒故事拆成三条 10 秒 | 3 × 10 × $0.08 | $2.40 |

Meta 文档明确说**大约 10 秒是质量与提示词遵循的甜点区**：更长的单镜头适合一段连续动作，但拍详细脚本时会漏镜头、自己加剪辑、打乱顺序。所以一条 30 秒故事现实的做法是几次 10 秒生成，而不是一次 30 秒；而且每次重抽都按整次计费。Muse Image 2 便宜得像顺手送的：给视频准备角色设定图、场景图和首帧，总共只花几分钱。

## 接之前要知道的工程细节

- **图片很好接。** 路径和 OpenAI Images API 一样，把 OpenAI SDK 指向 `https://api.meta.ai/v1` 就能用；但 Muse Image 2 不能在 Responses 或 Chat Completions 里调。
- **视频不兼容 SDK。** `POST /v1/videos` 提交后返回任务，轮询 `GET /v1/videos/{id}` 到 `completed`，再从 `/content` 下载 MP4。文档提醒 OpenAI SDK 的 `videos.create` 发的是 multipart 表单，会被接口拒绝，要用普通 HTTP 请求。
- **输入视频校验很严。** MP4 或 MOV、必须是列出的 720p 尺寸之一、恰好 24fps、不能带旋转元数据，单段至少 4 秒、一次请求最多共 30 秒。带旋转标记的手机视频会被直接拒，文档建议先用 ffmpeg 转一道。
- **给 Agent 读的是 Markdown 技能文件。** 开发者博客让把任何编程 Agent（包括 Muse Code）指向 `dev.meta.ai/docs/skills/image-generation.md`、`…/muse-video-2-guide.md`、`…/muse-image.md`、`…/muse-video.md`，让它照着提示词规则做。「提示词指南」现在是一个工具能直接读的文件。
- **Muse Code** 用一行脚本安装（macOS 和 Linux 是 `curl -fsSL https://dev.meta.ai/install.sh | bash`，另有 Windows 版本）；模型也进了 Muse App、Meta AI、Instagram、Edits、WhatsApp、Messenger，以及 fal、Higgsfield、Runway，Adobe Firefly 说「即将」接入。
- **Meta 自己承认的短板**：角色只是「大致」一致，声音在不同片段间会变，接续时旋律和节奏不一定接得上，分辨率只有 720p。生成内容带 Content Seal 隐形水印。

## 中转站上能调吗？

还不能。2026-12-17 查 Poixe AI 的 `GET /v1/models` 共 **186 个模型**，没有任何 `muse-*` 的 ID，整个列表里也没有视频模型。图片方面覆盖的是 Gemini 图片系列（`gemini-3-pro-image-preview`、`gemini-3.1-flash-image*`、`gemini-2.5-flash-image`、`gemini-3-pro-image`），按我们[之前那篇 Nano Banana 指南](https://poixeai.github.io/blog/posts/zh/nano-banana-api-guide/)，最便宜的一档 $0.039/张，是 Muse Image 2 的四倍，但那是另一个平台、另一个模型。

所以现在的分工很清楚：Meta 的模型图片更便宜，也是唯一能一次 API 调用出 30 秒带声视频的，但 Key、账单和 $0.08/秒 的计价表都在 Meta 自己的 `api.meta.ai` 上；Poixe 这种中转站适合用一把 Key 调 Gemini、Claude、GPT、DeepSeek 的文本和图片模型——至少这一代 Muse 还没上去。等 Meta 像之前几代媒体模型那样把它们铺到聚合平台，这个对比才更有意思；在那之前，直接去 Meta Model API 注册，视频任务先按 10 秒来做。

## 参考来源

- Meta Newsroom — Tell Your Story With New Muse Image and Video Features（2026-12-16）：https://about.fb.com/news/2026/12/introducing-muse-image-2-muse-video-2-new-ai-features/
- Meta Model API 博客 — Start creating with Muse Image 2 and Muse Video 2：https://dev.meta.ai/resources/blog/build-with-muse-image-2-and-muse-video-2
- Meta Model API 文档 — Image generation with Muse Image：https://dev.meta.ai/docs/muse-image.md
- Meta Model API 文档 — Video generation with Muse Video 2：https://dev.meta.ai/docs/muse-video.md
- Meta Model API 文档 — Pricing and rate limits：https://dev.meta.ai/docs/pricing-rate-limits
- Poixe AI 模型列表：https://api.poixe.com/v1/models（186 个，2026-12-17 核对）
- Poixe AI 博客 — Nano Banana API：https://poixeai.github.io/blog/posts/zh/nano-banana-api-guide/
