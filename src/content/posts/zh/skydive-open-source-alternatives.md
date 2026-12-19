---
title: "OpenAI Skydive 的 3 个开源替代：Freefall、Opensky、DeskDive 怎么选（2026 年 12 月）"
pubDatetime: 2026-12-19T06:05:00Z
modDatetime: 2026-12-19T06:05:00Z
description: "OpenAI 12 月 14 日发布 Skydive，macOS 桌面端语音控电脑，官方称比旧 computer use 快 10 倍以上。四天后社区出了三个开源平替：Freefall（约 3.1 万星）、Opensky（约 5.8 千星）、DeskDive（约 3.5 千星）。各自特点、自报数字、用自己的 API Key 怎么接。"
tags: [openai, skydive, freefall, opensky, deskdive, 桌面代理]
draft: false
ogImage: "../../../assets/images/blog/skydive-alternatives-cover.png"
---

![Skydive 用连续视频和音频流替代旧版截图循环（OpenAI 官方图）](../../../assets/images/blog/skydive-alternatives-cover.png)

*OpenAI 对 Skydive 的示意：从「截图—发送—再截图」改成连续直播视频与音频流（openai.com，2026-12-14）。*

**2026 年 12 月 14 日**，OpenAI 上线 **Skydive**：ChatGPT macOS 桌面端里的一个新界面，你用语音或文字跟电脑说话，模型实时看着屏幕点鼠标、打字、跨应用操作。四天后，开源社区已经有了三个能干的平替——最火的星数比不少融资的开发者工具都多。

## 先看 OpenAI 自己公布的口径

| 指标 | 官方数字 |
|---|---|
| 对比 ChatGPT 旧 computer use 的速度 | 快 10 倍以上 |
| 响应时间 Default 档 | 17 倍 |
| 响应时间 Fastest 档 | 26 倍 |
| 对照基线 | 同一模型 GPT-6.1 Terra 在旧 computer use 的 Fast 档 |
| OSWorld 2.1 单任务耗时 | 约 2 分钟（此前 11 分钟；人类平均 1.6 小时） |
| 实现方式 | 连续视频 + 音频流，不再截图往返 |
| 可用范围 | macOS 版 ChatGPT（macOS 26+），Pro（欧洲经济区/英国/瑞士除外）与全球 Business Premium |

使用 Skydive 会从你现有的 ChatGPT / Codex 额度里扣。官方给的「全部额度都用它」的时长表：Pro 100 每周 5 小时、Pro 200 10 小时、Pro 500 默认档 25 小时、Pro 500 最快档 2.7 小时、Business Premium 5 小时。官方称图像、视频、音频不保存；连按两次 Esc 或移动鼠标即可接管。

## 三个开源平替

三仓库都在 **12 月 14–15 日**创建。下面星数是 **2026-12-19** 查 GitHub API 的实测值，之后还会变。

### Freefall——最先被点爆的 fork

- 仓库：https://github.com/walidboulanouar/freefall ｜ MIT ｜ Python
- 星数（12-19）：约 3.1 万 ｜ 版本 0.3.0（12-17）
- 平台：macOS 14+ Apple 芯片（主路径）；Windows MSI 与 Linux AppImage 为预览

菜单栏 App，按住 ⌃Space 说话，屏幕上有个小同伴显示它打算在哪动手。**任意模型**都能接：OpenAI、Anthropic、Gemini、OpenRouter、Ollama、LM Studio、vLLM 或任何 OpenAI 兼容服务；也可以用已登录的 ChatGPT 套餐走 Codex CLI；没有 key 也有 Demo 模型。

结构上把活拆开：规划模型一行一行写命令、写完一行马上执行；「这句是不是对我说的」「这步做完没」「这步危不危险」这种小判断交给更快的决策模型。`scroll down`、`next tab`、`open Safari` 这类内置命令不调模型、本地执行，README 说耗时约 **1 毫秒**。四种模式：Dry-run、Background、Drive、Guide。发消息、删除、付款前有倒计时确认。

### Opensky——平台最全、接法最多

- 仓库：https://github.com/saadkamal/opensky ｜ MIT ｜ Electron/JavaScript
- 星数（12-19）：约 5.8 千 ｜ 版本 v0.9.2
- 平台：macOS、Windows、Linux（Mac 与 Windows 安装包已签名，Mac 应用已公证）

三种接模型的方式：登录 ChatGPT 账号、用自己的 API key（OpenRouter、DeepSeek 等）、或 Ollama + Whisper 完全离线。不登录没 key 也能玩：输入 `label Hello`、`open downloads`，这些内置命令在本地跑。界面 74 种语言，含简体中文。真要点击前，它先在本地把候选按钮标出来，由你决定动不动手。

### DeskDive——单文件 Rust 小钢炮

- 仓库：https://github.com/lymvista/DeskDive ｜ MIT OR Apache-2.0 ｜ Rust
- 星数（12-19）：约 3.5 千 ｜ 版本 v0.4.0
- 平台：Linux（发行包同时带 X11 与 Wayland）、macOS、Windows

没有 Electron，也不需要 CUDA：单个 **14–18 MB** 二进制。README 在 Linux X11、1080p 下测出的数字：截屏 5.74 ms、停止确认 10.74 ms、指针动作 24.83 ms。物理鼠标键盘一动立即让位。危险操作必须在本地桌面点 `Confirm`，**MCP 调用方批不了、绕不过**——它自带 MCP 服务，Claude Code、Codex、OpenCode、Cursor 都能接。Windows 二进制尚未 Authenticode 签名；Wayland 下部分后端无法验证物理输入来源时，确认卡返回 `Unavailable`。

## 放一起对比

| | Freefall | Opensky | DeskDive |
|---|---|---|---|
| 许可 / 技术 | MIT，Python | MIT，Electron/JS | MIT 或 Apache-2.0，Rust |
| 星数（2026-12-19） | 约 3.1 万 | 约 5.8 千 | 约 3.5 千 |
| 平台 | macOS 主路径；Win/Linux 预览 | macOS/Windows/Linux | Linux/macOS/Windows |
| 模型来源 | 任意（OpenAI、Anthropic、Gemini、OpenRouter、Ollama、vLLM、ChatGPT via Codex CLI） | ChatGPT 账号、API key、Ollama+Whisper 离线 | 任意，另有 MCP 给编码代理调用 |
| 亮点 | 上手最快，边说边做 | 接法最多，74 种界面语言 | 二进制最小，本地确认闸最硬 |

## 怎么选

- **Mac 用户，想要最像 Skydive 的体验**：Freefall。
- **Windows 用户，或配置时不想先填 key**：Opensky。
- **已经在用 Claude Code / Codex / Cursor，想让代理能伸手操作桌面**：DeskDive（走 MCP）。

三者数据都是项目自己在 README 里的自报值，没有独立复现；三个仓库创建都不到一周，接口和功能随时会变。另外它们都要读屏和听音权限：要么走本地模型路径，要么只共享单个应用窗口。

自己带 key 的话，任何 OpenAI 兼容端点都能填。[Poixe AI](https://poixe.com/pricing) 一个 key 可调 185 个模型，OpenAI 兼容 base 是 `https://api.poixe.com/v1`（官网价 8 折、$5 起充），Anthropic 兼容 base 是 `https://api.poixe.com`——正是这类 BYO-key 桌面代理要填的那种地址。Poixe 本身不出售 Skydive 这类桌面产品。

## 参考来源

- OpenAI, "Meet Skydive"（2026-12-14）：https://openai.com/index/meet-skydive/
- ChatGPT Learn, "Skydive"（2026-12-19 访问）：https://learn.chatgpt.com/docs/features/skydive
- Freefall 仓库：https://github.com/walidboulanouar/freefall
- Opensky 仓库：https://github.com/saadkamal/opensky
- DeskDive 仓库：https://github.com/lymvista/DeskDive
- GitHub API 星数，查询于 2026-12-19
- Poixe AI 价格与模型列表（2026-12-19 核对）：https://poixe.com/pricing 、https://api.poixe.com/v1/models
