---
title: "GPT-6.3 Astra 自己写了个 C++ 路径追踪器：浏览器里能走进去的废弃泳池，和一段 20 秒短片"
pubDatetime: 2026-12-29T00:45:00Z
modDatetime: 2026-12-29T00:45:00Z
description: "Hayden Bleasel 让 GPT-6.3 Astra 在浏览器里做一个照片级、能走进去的场景。它自己写了 C++ 路径追踪器、按每个光照图像素 768 采样烘焙全局光照，28 分钟就给出可玩链接。同一周它还写了 C++/Metal 渲染器，做了一段 20 秒短片。"
tags: [openai, gpt-6-3-astra, coding-agents, demos]
draft: false
ogImage: "../../../assets/images/blog/gpt-6-3-astra-afterlight-cover.png"
---

![Afterlight：午后的阳光穿过拱形窗，落在干涸泳池的台阶上](../../../assets/images/blog/gpt-6-3-astra-afterlight-cover.png)

*GPT-6.3 Astra 在 Codex 里做出来的 Afterlight。太阳不动，水洼的倒影随你走动实时变化。来源：OpenAI 开发者博客《Building a photorealistic browser game with GPT-6.3 Astra》。*

大多数「模型写了个游戏」的帖子里，成品是一个带 canvas 的 HTML 文件。这次最后落地的是 **C++ 路径追踪器**、一整套烘焙式全局光照，还有一个 4K 分辨率选项——都是 GPT-6.3 Astra 在 Codex 里一个下午做出来的。作者 Hayden Bleasel（X 简介写的是 OpenAI API 团队）把过程写在 OpenAI 开发者博客上，12 月 26 日又在 X 上发了一部配套短片。

成果有两样：**Afterlight**，一个能第一人称走进去的废弃市政泳池，在线可玩（[afterlight-piscine-des-ormes.openai.chatgpt.site](https://afterlight-piscine-des-ormes.openai.chatgpt.site/)）；以及 **《2 AM》**，一段 20 秒的短片。

## 那段 20 秒短片

他的原话是：「它为一个 20 秒的短片写了 C++/Metal 渲染器，然后在第一帧之前模拟了六秒的雨，只为了让挡风玻璃湿起来。霓虹灯牌全程亮着，你只有一次雨刷机会去读它。」

![《2 AM》第 12 秒的一帧：车内视角，挡风玻璃上全是雨，仪表台时钟显示 2:00](../../../assets/images/blog/gpt-6-3-astra-afterlight-2.png)

*《2 AM》第 12 秒的一帧：仪表台时钟是 2:00，雨幕后面的霓虹招牌仍然读不出来。来源：[@haydenbleasel](https://x.com/haydenbleasel/status/2136885292489679076)，2026-12-26。*

关键细节是那六秒模拟出来的雨只为了在玻璃上留下水珠和流痕——片子里没有任何实拍素材。

## Afterlight 是怎么做出来的

公开的第一段提示词（稍作删减）：

```text
Build a photorealistic first-person scene in the browser with global illumination and high dynamic range (HDR). I'd like an abandoned building with graffiti and signs that people have been living there. It's golden hour outside. Sunlight comes through broken walls and windows and lights up parts of the interior.

It should feel like walking around with a body camera. Start in an empty project and leave the neighboring projects alone. Use reference images, inspect what you render, and split up the work among agents where it helps.
```

博客里的时间线：

| 节点 | 距第一段提示词 |
|---|---|
| Persistent 模式下给出可玩的工坊链接 | 28 分钟 |
| 改成干涸泳池，已经在 4K 下测试 | 不到 1 小时 |
| 后来一次光照烘焙（作者自己的 Mac 上跑） | 约 41 分钟 CPU 时间 |

技术栈是 Astra 自己选的：**Three.js + WebGL 2** 管网格、相机和绘制，**Vite** 构建，**sharp** 处理贴图，**Playwright** 检查跑起来的画面，**ChatGPT Images** 先画一张泳池概念图当参考。声音用浏览器里的 Web Audio API 合成，支持 HDR 的显示器上通过 WebGPU 输出高光。

## 有意思的是光照

Astra 没有硬追实时全局光照，而是把问题拆开了：

- **烘焙漫反射。** 一个 CPU 路径追踪器从墙面、地面的点反向发射光线，看它们打到的位置能否接到阳光，结果烘进 lightmap——第一个泳池平均**每个光照图像素 768 个采样、每条路径最多 5 次反弹**，另外还有一层光照探针网格给没有自己 lightmap 的物体用。
- **实时反射。** 水洼每帧从镜像相机渲染一次平面反射；釉面瓷砖用反射探针，所以窗户的倒影会随着你横移在釉面上滑过去。
- **手电只反弹一次。** 从手电视角再采样一次光束里的表面，GPU 只估算一次反弹，更新光斑附近一小片采样网格。
- **240 万块碎石。** 作者说「碎屑能不能多一百倍」，Astra 就写了程序化生成器，并剔除藏在别的房间、或者根本看不见的碎块。

每个表面存了两张光照图——天空直射和反弹光——按 `G` 可以关掉反弹光对比。作者在 4K 屏上发现画质选项把画面限制在 235 万像素，Astra 于是加了原生分辨率选项，并在菜单里把真实像素尺寸印出来（3840 × 2160 约 830 万像素）。

## 真正关键的是「截图—反馈」这个循环

最有意思的工程其实是排错。一张「湿地面光斑里有奇怪的方块」的截图，根因是 z-fighting：混凝土地基和完成面正好在一个高度上。「走到走廊里光会闪」这句描述，最后变成了一段浏览器测试——把相机放在门槛两侧相距 10 微米的位置，关掉运动模糊和颗粒对比两帧；这个测试后来在别的房间又抓到了同一种闪烁。

「描述哪里不对 → 让模型自己回去看」这个循环，是整篇博客里唯一不靠图形学技巧的东西。

## 想试要花多少钱

这个模型在 Poixe AI 上的 ID 是 `gpt-6.3-astra`。官方标价每百万 token 输入 $8 / 输出 $40，平台 8.0 折后是 **$6.40 / $32.00**，缓存输入 $0.32，12 小时缓存写入 $16.00（2026-12-29 快照；平台 188 个模型 ID，最低充值 $5）。注意时间花在哪：作者等得最久的是 CPU 光照烘焙和 GPU 渲染 4K 帧，这些「完全不用模型 token」。

博客里还留了一段可以直接改的开场提示词——废弃泳池、傍晚的阳光穿过破窗、能绕着走的第一人称视角，并让模型去看真实照片确定比例和材质。作者的建议很直白：早点要一个能玩的版本，因为在第一个房间里走两圈想到的主意，比凭空调提示词多得多。

## 参考来源

- OpenAI 开发者博客《Building a photorealistic browser game with GPT-6.3 Astra》（提示词、时间线、路径追踪、lightmap、截图排错）：https://developers.openai.com/blog/building-afterlight-with-astra
- @haydenbleasel 的 X 帖子，2026-12-26（《2 AM》，C++/Metal 渲染器，20 秒，六秒雨模拟）：https://x.com/haydenbleasel/status/2136885292489679076
- Afterlight 在线试玩：https://afterlight-piscine-des-ormes.openai.chatgpt.site/
- OpenAI 开发者博客《How to build games with GPT-6.3 Astra》（更早的 Void Explorer）：https://developers.openai.com/blog/how-to-build-games-with-astra
- Poixe AI 价格数据（gpt-6.3-astra 行，2026-12-29 快照）：https://backend.poixe.com/api/tool/price_v2 与 https://poixe.com/pricing
- Poixe AI 模型列表（188 个 ID，2026-12-29）：https://api.poixe.com/v1/models
