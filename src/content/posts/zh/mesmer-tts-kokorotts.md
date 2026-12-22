---
title: "0.74 MB、比实时快 1326 倍：把 KokoroTTS 蒸馏进浏览器标签页的 Show HN 项目（2026 年 12 月）"
pubDatetime: 2026-12-22T07:45:00Z
modDatetime: 2026-12-22T07:45:00Z
description: "2026 年 12 月 22 日登上 Hacker News 的 mesm-tts：把 Kokoro-82M 的声音蒸馏成 0.74 MB 的浏览器冷启动包，单核 CPU 线程跑出 1326 倍实时，1.3 毫秒出声，不用服务器也不用 onnxruntime。10 个英文音色、Apache-2.0 权重，附跑分、Python/JS 调用代码和局限。"
tags: [tts, kokoro, open-source, on-device, personal-project]
draft: false
ogImage: "../../../assets/images/blog/mesmer-tts-kokorotts-cover.png"
---

![MesmerTools TTS Generator 页面：10 个音色、1326 倍实时、0.74 MB 数据卡](../../../assets/images/blog/mesmer-tts-kokorotts-cover.png)

*MesmerTools 的 TTS Generator 页面，2026-12-22 截取：10 个音色、单核 1326 倍实时、0.74 MB 冷启动包。*

2026 年 12 月 22 日 Hacker News 上有个 Show HN 帖：「600-1200x realtime TTS, 0.7 MB. Distilled KokoroTTS」。做语音合成（TTS）的项目里，这种数字能当场在你现在这个浏览器标签页里验一遍的不多。作者 `mesmertech` 放出的项目叫 **mesm-tts**：10 个英文音色、Apache-2.0 权重，外加一个自己写的 56.5 kB WebAssembly 引擎，不要服务器、不要显卡、也不用 onnxruntime。截至写稿，帖子在 HN 上是 **130 分、26 条评论**。

## 0.74 MB 里到底装了什么

头条数字来自 **Heart v4** 这版：模型（压缩后 405 kB）+ 自研 `pdn v3` WebAssembly 引擎（56.5 kB）+ 约 250 kB 的无损美式英语音素转换器，**整个浏览器冷启动包 0.74 MB**，WASM 堆 4.7 MB，**1.3 毫秒出第一声**，单核单线程 **1326 倍实时**（i7-14700K 的一个 P 核，三轮交错测量取中位数）。

| 版本 | 模型文件（原始 / brotli-11） | 浏览器冷启动包 | 单核速度 | 首次出声 |
|---|---|---:|---:|---:|
| Heart v2g+（最高质量） | 1.94 / 1.29 MB | 1.62 MB | 547 倍 | 3.0 ms |
| Heart v3（默认） | 0.93 / 0.65 MB | 0.98 MB | 990 倍 | 1.6 ms |
| Heart v4（最快最小） | 0.58 / 0.41 MB | 0.74 MB | **1326 倍**（峰值 1448 倍） | 1.3 ms |
| 9 个 Phonon 音色（Wren、Edwin…） | 5.3–6.5 MB ONNX | — | 55–80 倍 | 55 ms |

另外九个音色来自 Gradium 的 **Phonon-31m-en**，每个 4.8–5.9 MB，浏览器里大约 80 倍实时。对比一下：同一个 CPU 上，PyTorch 跑 Kokoro-82M 只有 1.04 倍实时，Phonon-31m-en 是 1.7–2.9 倍。iPhone 13 Pro 跑 Heart v2 大约 50 倍实时，Phonon 音色约 33 倍。

## 压这么小，音质还在吗

作者用 **UTMOS**（音质预测模型，不是真人盲听）和 Whisper 转写错误率（WER）在 200 条留出的 WikiText 句子、3 个随机种子上做了统计检验：

| 模型 | UTMOS | WER（Whisper-base） | WER（large-v3-turbo） |
|---|---:|---:|---:|
| Kokoro-82M（母模型） | 4.520 | 5.67% | 3.35% |
| Heart v3（0.98 MB 包） | 4.447 | 5.74% | 2.98% |
| Heart v4（0.74 MB 包） | 4.417 | 5.39% | 2.94% |

也就是说，自然度比 Kokoro-82M **低 0.07–0.10 分 UTMOS**，但按转写错误率算反而比 82M 母模型略好一点。Phonon 那批音色比各自母模型低 0.03–0.17 分，转写错误率没有统计显著差异。当然不是完美：HN 评论区有人反馈偶尔读错词（把 "machines" 念成 "mah-hines"）。

## 怎么用

浏览器里，不用打包：

```html
<script type="module">
import { loadParadee } from "https://mesmer.tools/paradee/v3/paradee.mjs";
const tts = await loadParadee({ model: "v4" });   // "v3"(0.98 MB)、"v4"(0.74 MB) 或 "v2g_v3"
const audio = await tts.synth("Your text never leaves this tab.");   // Float32Array, 24 kHz
for await (const chunk of tts.stream("Long text streams from the first milliseconds.")) { /* 播放 */ }
</script>
```

命令行，零依赖：

```bash
node web/say.mjs "Good evening. Shall we begin?" evening.wav edwin
python tts.py "Hello there. How are you?" --voice hadley --out hello.wav
```

`onnx/` 下每个文件都沿用 Paradee-8M v1.1 的接口——`input_ids` int64 `[1, T]`、`speed`，输出 `waveform` 单声道 24 kHz——现成的 onnxruntime 流程可以直接套。

## 一个 3000 万参数的声音怎么变成 0.58 MB

模型是把 Kokoro-82M 的 `af_heart` 经 Sahil Mahendrakar 的 Paradee-8M v1.1 蒸馏，再往下压。README 里写明：**模型、引擎和评测框架由一支 AI 编程 agent 团队在 T3 Code 里用大约一周、一台桌面显卡做出来**，人负责定目标、试听和拍板。一句指令「Think beyond the runtime」让 agent 注意到 onnxruntime-web 的 21.6 MB WASM 比模型本身大 7 倍，于是自己写了 `pdn` 引擎。第一批七个 Kokoro 音色试听后被嫌「不够好」，项目就换成 Phonon-31m-en 当老师。

模型、引擎、代码全部 **Apache-2.0**。上游致谢：Kokoro-82M（hexgrad）、Paradee-8M v1.1、Phonon-31m-en / phonon-voices（Gradium），以及 misaki 音素转换器。

## 上手前先看的局限

- **只支持英文。** 连英式音色也是美式 misaki 音素。
- **生僻词（开发集约 3.5%）需要 eSpeak NG（GPL-3.0）**，Heart v3 版故意不用它；老版本遇到词表外的词仍会加载。
- **每次最多 512 个音素 ID**（约 25 秒），长文本会被切分。
- **不可比特复现**——模型自己采样噪声。
- **没有真人 MOS 盲听**，音质数字是 UTMOS 预测值。
- **速度是单核桌面 CPU 测的。** 手机数字是降频模拟加一台手测的 iPhone。
- **注意许可链条**：Phonon 基于 Kyutai 的 Pocket TTS 和 Mimi 编解码器；这个仓库不含 Phonon 权重，只用了 Apache-2.0 的 31m 模型的输出。

## 和调 API 比，它站在哪

给阅读网页、游戏、离线笔记这类场景加点语音，或者任何需要断网可用的东西——一个不到 1 MB、1.3 毫秒就开口、文本永远不出设备的模型，和按字符计费的云端 TTS 接口完全是两种产品。代价也正好是它的另一面：只有 10 个英文音色、想换风格只能重合成、不能克隆声音、除了英文别的语言都没有。

顺带说一句给搭中转栈的同学：Poixe 的 `/v1/models` 目前没有专门的 TTS / 语音模型——上架的是对话、推理和图像生成——所以在线语音还得二选一：找语音厂商，或者本地跑一个像这样的模型，或者两个都要。

想下载： [huggingface.co/mesmertech/mesm-tts](https://huggingface.co/mesmertech/mesm-tts)（2026-12-22 查询时 133 次月下载、19 个 like）和[在线演示](https://mesmer.tools/free-tools/tts-generator)。

![Hugging Face 上 mesmertech/mesm-tts 模型卡：banner、Apache-2.0 许可和下载数](../../../assets/images/blog/mesmer-tts-kokorotts-2.png)

*Hugging Face 的 mesmertech/mesm-tts 模型卡，2026-12-22 截取：Apache-2.0、上月下载 133 次。*

## 参考来源

- [Show HN: 600-1200x realtime TTS, 0.7 MB. Distilled KokoroTTS（Hacker News，2026-12-22）](https://news.ycombinator.com/item?id=51000025)
- [mesmertech/mesm-tts 模型卡（规格、跑分、局限、许可）](https://huggingface.co/mesmertech/mesm-tts)
- [MesmerTools TTS Generator 在线演示](https://mesmer.tools/free-tools/tts-generator)
- [基座模型：sahilmahendrakar/Paradee-8M-v1.1](https://huggingface.co/sahilmahendrakar/Paradee-8M-v1.1) 与 [hexgrad/Kokoro-82M](https://huggingface.co/hexgrad/Kokoro-82M)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)（2026-12-22 查询；188 个 ID，无 TTS 模型）
