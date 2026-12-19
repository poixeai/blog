---
title: "DeepSeek 语音助手上线：App 里能打电话了，开发者能调的 TTS 只有两个音色（2026 年 12 月）"
pubDatetime: 2026-12-19T11:25:00Z
modDatetime: 2026-12-19T11:25:00Z
description: "DeepSeek 手机 App 上线「语音助手」：贝壳、白浪、海星、暗潮四种音色、智能搜索开关、iOS 灵动岛挂断，IT之家 12 月 17 日实测。对照官方语音合成 / 语音识别接口，开发者实际能调的只有 stella 和 tide 两个音色，价格和限制一并列出。"
tags: [deepseek, voice, api, news]
draft: false
ogImage: "../../../assets/images/blog/deepseek-voice-assistant-cover.jpg"
---

![DeepSeek 语音助手的接通界面，图源 IT之家 2026-12-17](../../../assets/images/blog/deepseek-voice-assistant-cover.jpg)

*语音助手的接通界面。图源：IT之家，2026-12-17。*

12 月 17 日，IT之家 实测后报道：DeepSeek 手机 App 上线了「语音助手」——在对话页点右上角的电话图标，就能像打电话一样跟它说话。DeepSeek 官方没有为这个功能发公告，也没说背后用的是哪个模型、哪套语音技术，目前还在分批开放，不是每个账号都能看到入口。

和开发者侧那些写明参数的更新不同，这次 App 功能的信息几乎全部来自媒体实测。下面把「App 里能看到的」和「开发者真能调到的」放在一起对照。

## App 里有什么（据 IT之家实测）

| 项目 | 实测结果 |
|---|---|
| 入口 | 对话页电话图标，接通前显示「接通中」 |
| 用途 | 陪聊、回答问题、查信息、帮写、帮分析 |
| 音色 | 贝壳（百变活泼）、白浪（明朗坚定）、海星（俏皮甜美）、暗潮（低沉浑厚） |
| 联网 | 独立的「智能搜索」开关，控制通话中要不要联网检索 |
| iPhone | 接入灵动岛和实时活动，锁屏就能关麦克风、挂断 |
| 安卓 | 接入荣耀灵动胶囊、小米超级岛 |

四个音色都延续了 DeepSeek 的海洋命名，对应蓝色鲸鱼 logo。这个功能不是凭空出现的：9 月 12 日 IT之家就报道过语音对话的灰度测试，当时设置里已经能选这四种「朗读音色」。这次是把通话界面和系统级入口补齐，并首次走出灰度。

![DeepSeek 语音设置面板：贝壳音色与智能搜索开关，图源 IT之家](../../../assets/images/blog/deepseek-voice-assistant-2.jpg)

*语音设置面板：朗读音色（下方四个点，当前是贝壳）和「智能搜索」开关。图源：IT之家，2026-12-17。*

## 开发者这边：能调的只有两个音色

DeepSeek 在 2026 年 11 月 13 日把 App 里的能力开放成独立接口，其中就包括语音合成与语音识别。官方文档写得很具体：

| | 语音合成（TTS） | 语音识别（ASR） |
|---|---|---|
| 接口 | `POST https://api.deepseek.com/v1/tools/tts`（整段）· `wss://api.deepseek.com/v1/tools/tts`（流式） | 见语音识别文档，上传 16 位 PCM WAV 或 Ogg Opus |
| 音色 | `stella`（海星，女声，默认）、`tide`（暗潮，男声） | 无 |
| 上限 | 单次 10,000 个计费字符、64 KiB，最多 30 分钟音频 | 文件 ≤ 8 MiB |
| 格式 | `wav`（默认）、`pcm`（24 kHz、16 位、单声道），WebSocket 可用 `opus` | —— |
| 价格 | 每 10,000 字符 3 元，限时 5 折 1.5 元 | 每小时音频 0.78 元，限时 5 折 0.39 元 |

也就是说，App 里实际能听出来的四个音色，开放接口只列了两个：海星和暗潮。贝壳、白浪在公开文档里没有对应的 `voice_id`。

TTS 文档里另外几条容易忽略的规则：语种不用传，按文本自动识别（普通话、粤语、英语、日语、韩语、马来语、阿拉伯语、印尼语、泰语、越南语共十种）；`filter_markdown` 默认打开，会先去掉 Markdown 再朗读；不支持调语速，也不支持断线续传；每个账号最多同时 50 个请求；WebSocket 会话 60 秒没收到文字就结束，单次最长 30 分钟；计费时一个汉字算 2 个字符，字母、数字、空格算 1 个。

## 用中转能调语音吗

2026-12-19 在 Poixe AI 的 `/v1/models` 里数了 186 个模型 ID，DeepSeek 系列有 `deepseek-flash`、`deepseek-v4-flash`、`deepseek-v4-pro`，全部是对话模型，没有 TTS、ASR 接口。所以语音这部分目前只能直连 DeepSeek；中转能省的是文字这一侧：`deepseek-v4-flash` 在 Poixe 免费档，`deepseek-flash`（12 月 14 日 DeepSeek-V4.1-Flash-1214 的接口别名）官方价 $0.30 / $1.19 每百万 Token，Poixe 8 折后 $0.24 / $0.96。

## 还没答案的三件事

- **没有官方公告**：App 功能的可用范围、收费方式、背后模型都没有官方说法，目前全部来自 IT之家实测。
- **两套音色不是一回事**：App 的四个音色和 API 的两个音色对不上，也没有任何证据表明 App 用的是公开的 TTS 接口。
- **分批开放**：入口按账号灰度，图标没出现不一定只是版本问题。

## 参考来源

- IT之家，2026-12-17：https://ithome.com/1/043/783.htm
- IT之家，2026-09-12 灰度测试报道：https://ithome.com/1/001/498.htm
- DeepSeek API 文档「语音合成」：https://api-docs.deepseek.com/zh-cn/guides/tts/
- DeepSeek API 文档「语音识别」：https://api-docs.deepseek.com/zh-cn/guides/asr/
- DeepSeek API 定价：https://api-docs.deepseek.com/zh-cn/quick_start/pricing
- DeepSeek API 更新日志（2026-11-13 应用能力开放）：https://api-docs.deepseek.com/zh-cn/updates
- Poixe AI 模型列表：https://api.poixe.com/v1/models · 价格页：https://poixe.com/pricing
