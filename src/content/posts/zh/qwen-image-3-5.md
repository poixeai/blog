---
title: "阿里 Qwen-Image-3.5 发布：改 100 轮不跑形、最多 10 张参考图、原生透明通道，1K 出图 $0.012 一张（2026 年 12 月）"
pubDatetime: 2026-12-30T08:30:00Z
modDatetime: 2026-12-30T08:30:00Z
description: "12 月 30 日阿里 ATH 发布 Qwen-Image-3.5：连续编辑 100 轮以上保持一致，单次请求最多 10 张参考图，直接输出 RGBA 透明图，支持数十种语言文字渲染。模型 ID 就是 qwen-image-3.5，已在 QwenCloud 和百炼上线，输入图 $0.008/张、输出 1K $0.012 / 2K $0.024。"
tags: [qwen, 图像生成, api-pricing, 阿里]
draft: false
ogImage: "../../../assets/images/blog/qwen-image-3-5-cover.png"
---

![Qwen-Image-3.5 把 10 张参考图合成一张：上方是五只狗和五顶派对帽，下方是合成结果](../../../assets/images/blog/qwen-image-3-5-cover.png)

*官方示例：上方 10 张参考图（5 只狗 + 5 件配饰），下方为合成结果。来源：Qwen 官方博客，2026-12-30。*

12 月 30 日，阿里 ATH 发布 **Qwen-Image-3.5**。一个模型同时覆盖文生图、图生图和多轮编辑，定位是 Qwen-Image 系列的新一代。官方这次的卖点不是单张图更好看，而是改到第 10 轮、第 100 轮之后东西还在不在——人脸、手写字、排版文字和背景细节，普通图像模型改三五次就开始走样。

模型已经在 QwenCloud 和阿里云百炼上线，模型 ID 就是 `qwen-image-3.5`，同系列还有 `qwen-image-3.0-pro`、`qwen-image-3.0`、`qwen-image-2.1-pro` 和 `qwen-image-2.1-turbo`。

| QwenCloud 官方价 | 每张 |
|---|---|
| 输入图（1K / 2K 同价） | $0.008 |
| 输出图 1K | $0.012 |
| 输出图 2K | $0.024 |

纯文生图只产生输出图，1K 一张就是 $0.012；带一张参考图做编辑则加上 $0.008 的输入费。QwenCloud 页面标的限流是 60 RPM、10 并发、异步队列 200 个任务。

## 这次到底改了什么

**连改几百轮还保持一致。** 官方说模型只改指定区域，其余部分保持像素级一致。博客里放的都是编辑链，不是单张图：蒙娜丽莎换装 500 次、手写信一个字一个字写到 158 轮、生态缸逐日变化 365 轮、推箱子每一轮都以上一帧的箱子位置为准（42 轮）。这些是厂商挑过的样例，但对应的都是真实活儿：杂志封面、分镜、游戏素材、包装打样。

**一次最多喂 10 张参考图。** 人物、大衣、墨镜、楼梯各给一张，合成到同一个画面里。API 文档写得更细：Qwen-Image 3.5 和 2.1 系列支持 1–10 张参考图，3.0 系列只支持 1–3 张。

**原生 RGBA 透明输出。** 直接出带 alpha 通道的四通道 PNG，图标、logo、精华液瓶子、精灵图都不用再去背。也可以只把主体从照片里抠出来，或者在保留透明背景的前提下改素材。

**数十种语言文字渲染，还带点 Agent 味。** 官方点名支持中、英、日、韩、西班牙、葡萄牙、德、法、阿拉伯、印地等语言，演示了同一版设计适配不同市场。新东西是 Agentic 架构：3.5 的提示词改写默认走 `agent` 模式，可以先联网查场景相关的资料再写提示词。

![白猫加眼镜和领结的编辑前后对比，透明背景保留](../../../assets/images/blog/qwen-image-3-5-2.png)

*官方示例：给白猫加金丝眼镜和领结，背景保持透明。来源：Qwen 官方博客，2026-12-30。*

## 怎么调

最快的路是百炼的 OpenAI 兼容端点，body 还是熟悉的 `model` / `prompt` / `image`：

```bash
curl --location 'https://{WorkspaceId}.ap-southeast-1.maas.aliyuncs.com/compatible-mode/v1/images/generations' \
--header 'Content-Type: application/json' \
--header "Authorization: Bearer $DASHSCOPE_API_KEY" \
--data '{
    "model": "qwen-image-3.5",
    "prompt": "A glass serum bottle with golden droplets, product shot",
    "force_rgba": true
}'
```

端点覆盖 `ap-southeast-1`、`us-east-1`、`cn-beijing`、`cn-hongkong`、`eu-central-1`、`ap-northeast-1`，主机名里带 workspace ID。QwenCloud 控制台也给 DashScope 风格的原生端点（`.../api/v1/services/aigc/multimodal-generation/generation`），要 mask、异步任务或完整参数就走那边——5、3.0、2.1 三代共用这套端点。

## 上手前五个坑

1. **`consistent_edit` 和 `force_rgba` 互斥。** 两个都是 3.5 专属参数，同时开会报错。做连续编辑时官方建议用 RGB 参考图、别在提示词里要透明背景，并把上一轮结果作为下一轮参考图；传多张图时，改写提示词之后的第一张被当作底图，想指定底图就只传一张。
2. **默认参数在偷偷吃时间。** `prompt_extend` 默认 `true`，3.5 的 `prompt_extend_mode` 默认 `agent`，`enable_thinking` 也默认 `true`——出图前先多走一遍改写和思考。要按原样用提示词就设 `prompt_extend: false`，客户端超时按文档建议设到 600 秒（OpenAI 兼容模式只有同步调用）。
3. **`negative_prompt` 文档只写给 3.0。** QwenCloud 产品页把 Negative Prompt 列成功能，但 API 参数表写着「Only the Qwen-Image 3.0 series supports this parameter」。在 3.5 上别直接依赖，先实测。
4. **两种协议的尺寸写法不一样。** OpenAI 兼容用 `1024x1024`，DashScope 用 `1024*1024`。输出面积 512x512 到 2048x2048、宽高比 1:8 到 8:1；输入图每边 1–8000 像素、不超过 10 MB、长短边比不超过 10:1。`image` 传 `null` 或空数组直接 400。
5. **OpenAI 兼容是阉割版。** 没有 `/images/edits`、不支持 multipart 上传、没有 mask、不支持流式和 partial image。`n` 是 1–6，但 `b64_json` 要求 `n=1`，而且 `"1"` 写成字符串会 400。

## 价格横向对比

顺便看下同类价签：Poixe AI 的 `/v1/models` 在 2026-12-30 返回 **188 个模型 ID**，里面还没有 Qwen-Image-3.5——Poixe 的生图走 Gemini Content 协议，是 Nano Banana 家族。下表按 Poixe 文档的折算口径（官方 token 价折成单张，未计平台折扣）：

| 模型 | 每张价格 | 最高分辨率 |
|---|---|---|
| Qwen-Image-3.5（QwenCloud） | 1K $0.012 / 2K $0.024，每张输入图再加 $0.008 | 2K |
| Nano Banana（`gemini-2.5-flash-image`） | 约 $0.039 | 1K |
| Nano Banana 2（`gemini-3.1-flash-image-preview`） | 1K 约 $0.067 / 2K 约 $0.101 | 4K |
| Nano Banana Pro（`gemini-3-pro-image-preview`） | 1K/2K 约 $0.134 / 4K 约 $0.240 | 4K |

功能不是一个量级：Nano Banana 2 和 Pro 最多 14 张参考图、能出 4K，Qwen-Image-3.5 只到 2K，但 1K 文生图价格大约只有 Nano Banana 2 的五分之一。如果本来就在用 OpenAI 兼容网关，`qwen-image-3.5` 的请求格式和 `images/generations` 一样；如果想要一把 key 走图像模型再叠个折扣，Poixe 这边是 Gemini 图像系列，列表价约 $0.039 一张起（充值 8.0 折，$5 起充）。

## 参考来源

- Qwen 团队，[Qwen-Image-3.5: From Generation to the 100th Edit](https://qwen.ai/blog?id=qwen-image-3.5)（2026-12-30）
- Qwen 官方 X 账号，[发布推文](https://x.com/Alibaba_Qwen/status/2138184689110405281)（2026-12-30）
- QwenCloud，[Qwen-Image-3.5 模型页与定价](http://www.qwencloud.com/models/qwen-image-3.5)（2026-12-30 访问）
- 阿里云百炼，[Qwen-Image 生成与编辑 API 参考](https://docs.modelstudio.console.alibabacloud.com/en/model-studio/qwen-image-generation-and-editing-api-reference)（2026-12-30 访问）
- Poixe AI，[Nano Banana 图片生成文档](https://docs.poixe.com/cn/docs/models-pricing/nano-banana)、[`/v1/models`](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)（2026-12-30 拉取，188 个 ID、8.0 折、$5 起充）
