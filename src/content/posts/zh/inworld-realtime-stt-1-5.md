---
title: "Inworld Realtime STT-1.5 发布：语音转写 $0.10/小时，语音 Agent 每通电话到底花多少钱（2026）"
pubDatetime: 2026-12-20T07:12:00Z
modDatetime: 2026-12-20T07:12:00Z
description: "Inworld 12 月 17 日发布 Realtime STT-1.5：英文对话 WER 降 34%，所有套餐 $0.10/小时。SAVA 轮次检测、接口用法，以及把 STT 和 Poixe 模型拼起来后每通电话的真实成本。"
tags: [inworld, speech-to-text, voice-agents, pricing, news]
draft: false
ogImage: "../../../assets/images/blog/inworld-realtime-stt-1-5-cover.png"
---

![Inworld 官方发布文章：Introducing Realtime STT-1.5，英文 WER 降 34%，$0.10 每小时，关键数字 1.5x、48%、$0.10](../../../assets/images/blog/inworld-realtime-stt-1-5-cover.png)

*Inworld 的发布文章（2026-12-17，2026-12-20 截图）：所有套餐同一个价，按量付费也包含在内。*

Inworld 在 2026 年 12 月 17 日发布 Realtime STT-1.5，这一版是面向实时语音 Agent 的语音转写模型。最抢眼的卖点是价格：**所有套餐一律 $0.10 / 小时音频**，按量付费也算，1 美元能转写 10 小时；流式、文件和异步转写用同一个模型 ID、同一个价。上一代 `inworld/inworld-stt-1` 仍然可用。

这个价格意味着：在语音 Agent 的成本里，语音识别已经是最便宜的一环，真正花钱的是 LLM 调用。下面拆一下 STT-1.5 改了什么、怎么切换，以及把 Inworld 的 STT 和 Poixe AI 这类中转的模型拼在一起后，每通电话大概多少钱。

## 这一版改了什么

模型用上了 SAVA——Inworld 开源的语音与轮次检测模型——并在请求里新增了四个能力：轮次判断、Voice Profile、说话人标注和逐词时间戳。准确率数字来自 Inworld 自己的内部流式对比（九组英文测试集加 FLEURS 的 30 种语言，每项跑五轮；公开榜单结果说稍后补）：

| 指标 | 上一代 STT-1 | Realtime STT-1.5 | 变化 |
|---|---|---|---|
| 英文对话 WER | 3.85% | 2.53% | −34% |
| 普通话 CER（FLEURS） | 5.73% | 5.18% | −10% |
| 粤语 CER（FLEURS） | 9.00% | 4.95% | −45% |
| 意大利语 WER（FLEURS） | 3.44% | 2.49% | −28% |
| 西班牙语 WER（FLEURS） | 3.32% | 3.10% | −7% |

Inworld 称 28 种语言的错误率都下降了，降幅最大的是马其顿语、粤语、波兰语、菲律宾语和马来语。模型转写 30 种语言，语言提示可以留空让它自动检测；中文在 `zh-TW`、`zh-HK`、`zh-Hant` 下会返回繁体。

可靠性方面针对的是语音 Agent 的老毛病：要么漏掉一句短“不”，要么把背景声编成字。在 400 条完全没人声的音频上，STT-1.5 有 6% 编出了词，Whisper large-v3 是 26%、turbo 版是 33%；纯静音下 STT-1.5 是 0%，两个 Whisper 版本都是 50%。

## SAVA 与轮次检测

SAVA 已在 GitHub 开源（`inworld-ai/sava`，Apache-2.0，25.5M 参数，2026-12-20 71 star），可以用 `inworld-sava` 安装。它每 40 毫秒输出两个概率——是否有语音、轮次是否结束——取代了旧的语音活动检测。在 AMI 会议录音上（726 个轮次结束点、8,054 个停顿），SAVA 默认配置有一半（48%）的轮次结束点在 500 毫秒内收尾；同样打断那么多停顿的静音计时器，只有不到 5%。如果 SAVA 一直拿不准，1.6 秒的安全阈值会强制收尾。你也可以调高置信阈值、缩短静音上限，或者关掉自动检测，对讲机式地自己发 `endTurn`。

“等对方说完再回”这件事，决定了 Agent 是会在用户改口时插话，还是耐心等完。对电话机器人来说，这比 WER 降几个点更值钱。

## 同一个请求上的功能

- **关键词**：最多 100 个词条，用来拼对产品名和行话；它是偏置，不是硬替换。
- **说话人分离**：同时开 `enableSpeakerDiarization` 和 `includeWordTimestamps`，目前仍标 Experimental。
- **逐词时间戳**：每个词有起止时间，20 分钟通话误差在 30 毫秒以内，不额外收费。
- **Voice Profile**：情绪、语气（耳语/喊叫/笑/哭）、年龄、性别和口音标签，覆盖 18 种语言。
- **同步、流式、异步**：同步 REST 单文件约 16 MB；实时音频走 WebSocket（推荐 LINEAR16、16 kHz、16 位、单声道）；异步任务最长 6 小时。

说话人分离和 Voice Profile 是按秒另行计费的加项，叠在 $0.10 的基础价上，开了这两项一小时就不止 $0.10，做预算前先看价格页。

## 切换只改一行

![Inworld STT 文档：Your first request 的 Python 示例，请求 api.inworld.ai/stt/v1/transcribe，模型 inworld/inworld-stt-1.5](../../../assets/images/blog/inworld-realtime-stt-1-5-2.png)

*Inworld STT 文档（2026-12-20 截图）：同步接口传 base64 音频和模型 ID。*

老用户只改模型 ID，其他什么都不用动：

```python
response = requests.post(
    "https://api.inworld.ai/stt/v1/transcribe",
    headers={
        "Authorization": f"Basic {os.getenv('INWORLD_API_KEY')}",
        "Content-Type": "application/json",
    },
    json={
        "transcribeConfig": {
            "modelId": "inworld/inworld-stt-1.5",
            "language": "en",
            "audioEncoding": "LINEAR16",
        },
        "audioData": {"content": audio_content},
    },
)
```

同一个 ID 可用于 `POST /stt/v1/transcribe`、WebSocket `/stt/v1/transcribe:streamBidirectional` 和异步转写。按量付费账号有免费 STT 分钟数，但 Inworld 自己两处页面写的不一样：Billing 文档写最多 400 分钟，价格页 FAQ 写 600 分钟，以控制台为准。

## 一通电话花多少钱

假设一通 3 分钟的电话、10 个回合，每回合输入 1,500 Token、输出 300 Token（整通 15k 输入 / 3k 输出）。STT 按 $0.10/小时算，每通 $0.005。LLM 用 Poixe AI 的 8 折价（USD / 百万 Token，2026-12-20 快照）：

| LLM | Poixe 输入 / 输出 | LLM 每通 | STT + LLM 每通 | 每 1000 通 |
|---|---|---|---|---|
| `claude-haiku-5-5` | 0.08 / 0.40 | $0.0024 | $0.0074 | $7.40 |
| `deepseek-v4-flash` | 0.24 / 0.96 | $0.0065 | $0.0115 | $11.50 |
| `gemini-3.8-flash` | 0.60 / 3.00 | $0.0180 | $0.0230 | $23.00 |
| `claude-sonnet-5-5` | 1.60 / 8.00 | $0.0480 | $0.0530 | $53.00 |
| `claude-opus-5-5` | 3.20 / 16.00 | $0.0960 | $0.1010 | $101.00 |

结论跟直觉相反：在这个 Token 量下，用最便宜的模型时，$0.10/小时的 STT 反而是大头（haiku-5-5 上是 $0.005 对 $0.0024）；只有换到 Sonnet、Opus 才轮到 LLM 占主导。TTS 按字符另行计费，系统提示词做提示缓存还能再省一截输入费。Inworld 自己也提供 LLM Inference（按成本价，输入从 $0.07/百万 Token 起）和把 STT、LLM、TTS 打包在一条 WebSocket 里的 Realtime API；上面的账假设你把 LLM 放在独立中继上，方便按任务换模型。

如果 LLM 继续走 Poixe：OpenAI 兼容地址是 `https://api.poixe.com/v1`（186 个模型，官方价 8 折，$5 起充），Anthropic 兼容地址是 `https://api.poixe.com`（不带 `/v1`）。Poixe 目前没有语音转写接口，所以务实的分工就是：Inworld 负责耳朵，中转负责大脑。

## 参考来源

- Inworld：[Introducing Realtime STT-1.5](https://inworld.ai/blog/introducing-realtime-stt-1-5)（2026-12-17）、[STT overview](https://docs.inworld.ai/stt/overview)、[STT release notes](https://docs.inworld.ai/release-notes/stt)、[STT billing](https://docs.inworld.ai/portal/billing)、[价格页](https://inworld.ai/pricing)
- GitHub：[inworld-ai/sava](https://github.com/inworld-ai/sava)（Apache-2.0，2026-12-20 查询）
- Poixe AI：[文档](https://docs.poixe.com/)、[价格页](https://poixe.com/pricing)、`GET https://api.poixe.com/v1/models` 与价格数据（2026-12-20）
