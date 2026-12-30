---
title: "免费中文语音合成 mili-tts：单个声音 5.1 MB，浏览器里离线跑，合成速度是实时 31 倍（2026-12-30）"
pubDatetime: 2026-12-30T11:15:00Z
modDatetime: 2026-12-30T11:15:00Z
description: "mili-tts 是一个 450 万参数的中文语音合成系统：一个声音 Q8_0 只有 5.1 MB，输出 24 kHz，浏览器里单线程合成约 31 倍实时。代码、模型、三个声音全 Apache-2.0、可商用。附实测指标、安装命令，以及中英混排这个坑。"
tags: [tts, chinese-tts, open-source, local-ai]
draft: false
ogImage: "../../../assets/images/blog/mili-tts-free-chinese-tts-cover.png"
---

![mili-tts 的 GitHub 仓库页（2026-12-30）：Apache-2.0、4.5M 参数、5.1 MB 一个声音、445 star](../../../assets/images/blog/mili-tts-free-chinese-tts-cover.png)

*mili-tts 的 GitHub 仓库页，截于 2026-12-30。star 数每天都在变，这张图里是 445。*

想找**免费的中文语音合成**，翻到最后一般只有两条路：按字符计费的云 API，或者要一张显卡的开源模型。开发者 kevinzhow 在 2026 年 12 月 29 日放出的 `mili-tts` 两边都不占——文字进去，24 kHz 语音出来，单核 CPU 或一个浏览器标签页就能跑，不用 API Key、不用注册、也没有按字数收费的账单。

## 它是什么

仓库 `kevinzhow/mili-tts` 的定位就一句话："A small Mandarin Chinese speech synthesizer: text in, 24 kHz speech out, on the device or in the browser." 拆开看是三块：

- **`zh_frontend`**：纯 Rust 的中文前端，负责 NFKC 归一化、繁转简、数字/时间/金额/百分比展开、jieba 分词、变调（一、不、三声连读）、儿化。
- **`mili-yomi-zh`**：可选的 269 万参数 Transformer，决定多音字读音、预测停顿。
- **声学模型 + 声码器**：450 万参数，含时长预测、韵律与声学 Transformer、source-filter 声码器，权重以 GGUF 格式发布。

代码、模型、三个声音全部 Apache-2.0，可以商用。

## 体积与声音

| 文件 | 声音 / 作用 | 参数 | Q8_0 | Q4_1 | F16 |
|---|---|---:|---:|---:|---:|
| `mili-tts-zh-suqing` | 女声 | 4.5M | 4.82 MiB（约 5.1 MB） | 2.96 MiB | 8.81 MiB |
| `mili-tts-zh-linxi` | 女声 | 4.5M | 4.82 MiB | 2.96 MiB | 8.81 MiB |
| `mili-tts-zh-luchuan` | 男声 | 4.5M | 4.82 MiB | 2.96 MiB | 8.81 MiB |
| `mili-yomi-zh` | 多音字 + 停顿 | 2.69M | 2.86 MiB | 1.88 MiB | — |

Hugging Face 上的 `kevinzhow/mili-tts` 还带一个 165 说话人的 AISHELL-3 底模和 1155 条重放音频，用来训练自己的声音。12 月 30 日查的时候，GitHub 仓库 445 star，Hugging Face 298 次下载、31 个赞——还算是个刚起步的小项目。

## 指标能看哪几个

README 给了两个比较好用的数字。CPP 多音字测试集（10254 句）：永远取最常用读音会读错 19.8%，纯规则前端降到 6.3%，加上 `mili-yomi-zh` 降到 1.5%。Seed-TTS-eval 中文集上，用 FunASR 转写回来算字错率，日常句子 1.53%（苏晴）/ 1.49%（林溪）/ 1.70%（陆川）；绕口令和叠字那个 hardcase 子集升到 6.2%–6.6%。

速度是在 Ryzen 7 8845HS 单线程上测的：浏览器开 relaxed SIMD 约 31.5 倍实时，普通 SIMD 29.6 倍，x86-64 原生 26.5 倍。

![mili-tts 浏览器 demo：中文输入框、语速与音调滑块、示例句，以及 5.1 MB / 98.5% / 1.7% 三个指标](../../../assets/images/blog/mili-tts-free-chinese-tts-2.png)

*浏览器 demo 截于 2026-12-30。文字不上传；首次打开要下大约 10 MB 的 WASM 和权重。*

## 怎么跑

**浏览器**：`kevinzhow.github.io/mili-tts/` 这个 demo 把前端、多音字模型和声音打包成一个 WebAssembly worker 模块跑。README 说一个声音加 `mili-yomi-zh` 加前端占 72 MiB WASM 内存，首次访问要下约 10 MB（声音 Q8_0，yomi 用 Q4_1），之后缓存在本机，文字不会上传。

**命令行**：先编译 Rust 前端，再装 Python 包：

```sh
git clone https://github.com/kevinzhow/mili-tts.git
cd mili-tts && cd zh_frontend && cargo build --release && cd ..
pip install -e .
```

拿 checkpoint 目录直接合成：

```sh
mili-tts-zh speak --model runs/m2_duo/model --voice suqing \
  --text "你好，欢迎使用中文语音合成。" --output hello.wav
```

想用神经多音字模型而不是规则词典，编译时加 `--features neural-yomi`。训练、对齐、导出 GGUF 需要 Python 3.11+ 和 PyTorch 2.4+；纯 CPU 推理不需要。

## 坑在哪

- **中英混排还不行**。12 月 30 日有人开了 issue #15，说英文支持差很多，`codex` 会被读成 c-o-d-e-x。前端的文本规整只覆盖英文技术缩写，夹在中文句子里的英文单词还没处理，也没给时间表。
- **绕口令还是难**。hardcase 6.2%–6.6% 的字错率是日常句子的四倍左右，别拿它念 rap。
- **它是合成库，不是服务**。没有 HTTP 接口、没有流式协议、输出 24 kHz 单声道、自带三个固定声音；想加声音要跑 `add-voice` 训练和 GGUF 导出那一套。
- **"5.1 MB" 是一个文件，不是一个系统**。声音 + `mili-yomi-zh` + 前端要一起装，前端组件和首次下载的 10 MB 才是真实占用。

## 还要不要买 TTS API

如果是给 App 加中文旁白，mili-tts 就是那个免费档：不按字收费、离线可跑、能商用。它给不了的是带 SLA 的托管接口、流式输出和云端声音克隆。

同一套技术栈的文字那一侧，`GET https://api.poixe.com/v1/models` 在 2026 年 12 月 30 日 19:00（CST）返回 188 个模型 ID：Claude、GPT、Gemini、DeepSeek、Qwen、Kimi、Grok 以及 nano-banana 图像模型，其中没有语音合成模型。所以中文发声要么本地跑 mili-tts 这类引擎，要么另找语音厂商。Poixe 的对话与视觉模型按官方标价 8.0 折计费、$5 起充，base URL 是 `https://api.poixe.com/v1`（Anthropic Messages 走 `https://api.poixe.com`，不带 `/v1`）。

## 参考来源

- GitHub：https://github.com/kevinzhow/mili-tts （README、指标、安装；2026-12-30 时 445 star）
- Hugging Face：https://huggingface.co/kevinzhow/mili-tts （2026-12-30 时 298 次下载、31 赞）
- 在线 demo：https://kevinzhow.github.io/mili-tts/
- 中英混排 issue #15：https://github.com/kevinzhow/mili-tts/issues/15
- Poixe 模型列表与价格：https://api.poixe.com/v1/models 、https://poixe.com/pricing
