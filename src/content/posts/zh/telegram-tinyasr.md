---
title: "Telegram 的 TinyASR 改成 Apache 2.0：30 MB 离线语音模型，75 种语言（2026 年 12 月）"
pubDatetime: 2026-12-30T05:45:00Z
modDatetime: 2026-12-30T05:45:00Z
description: "2026 年 12 月 29 日，tinyasr 仓库把许可证从 GPL-3.0 换成 Apache 2.0，闭源 App 终于可以打包它的 38 个 INT4 语言包（每个 30–38 MiB，覆盖 75 种语言和文字变体）。手机和浏览器里的实测速度、FLEURS 词错率对比 Apple Speech 与 Google MLKit、语言包捆绑的坑，以及两条上手命令。"
tags: [tinyasr, speech-to-text, open-weights, telegram, apache]
draft: false
ogImage: "../../../assets/images/blog/telegram-tinyasr-cover.png"
---

![GitHub 上的 dkaraush/tinyasr 仓库](../../../assets/images/blog/telegram-tinyasr-cover.png)

*2026-12-30 截取的 github.com/dkaraush/tinyasr：7,572 星、644 个 fork，README 旁边挂着 Apache-2.0 徽章。*

TinyASR 是 Telegram 做的端侧语音识别栈：一个 Rust 库加一组极小的量化模型，能做 75 种语言的转写，音频不出设备。模型本身不新——首个公开版本在 2026 年 12 月 17 日——但**许可证在 12 月 29 日变了**：提交 `ded454f`（「License update from GPL-v3 to Apache 2.0」）重写了 LICENSE 文件，并删掉了 `LICENSE-EXCEPTION.md`。前一天项目刚加了一条应用商店例外，让 GPL 应用也能通过条款与 GPL 冲突的商店分发；换成 Apache 2.0 之后，这个问题彻底不存在。

这件事比模型本身更重要。GPL-3.0 下，任何打包这些语言包的 App 都必须公开自己的源码；Apache 2.0 只要求保留许可证声明、标注改动过的文件，闭源或付费 App 都能带。凌晨改完协议后几个小时，Telegram 创始人 Pavel Durov 发帖称它是「Hugging Face 全站第一」和「75 种语言里最好的端侧语音识别模型」。我们 12 月 30 日查看时，Hugging Face 页面有 2.1k 个赞、47 个量化版本。

## 到底下载什么

- **38 个语言包**，INT4 量化，**每个压缩后 30–38 MiB**，内存占用约 100 MiB。语言包会把相近语言捆在一起：英文在 31.9 MiB 的 `en-ru-uk` 包里，和俄语、乌克兰语一起。
- **运行时**：多线程 Rust 库，带 C API 和 WebAssembly 构建，SIMD 内核覆盖 ARM（i8mm、dotprod、NEON）、x86_64（AVX-512 VNNI、AVX-VNNI、AVX2）和 WASM SIMD128，零依赖。早期语言包用 Zipformer，新的是变体 Zapformer。
- **两遍输出**：先流式给出正在说的句子，整段录完再做一次全上下文第二遍，带标点、大小写和词级时间戳。
- **附加组件**：超过 300 字的长文本由 700 KB 的 `tinypar` 自动分段；内置 Silero VAD（MIT 许可）和话轮结束检测；`tinylid` 是 78 种语言的语种识别模型（4-bit Whisper-tiny 编码器，约 4 MiB）。
- **checkpoint**：`checkpoints/float32` 下有 40 个 float32 模型（30 个原始 + 10 个反量化），想微调用这个。

纯 CPU 速度：Galaxy Z Fold7 上约 **39 倍实时**，Apple Silicon（M5 Pro，4 线程）约 **120 倍**，Chrome 里走 WebAssembly 约 **60 倍**，都是全上下文第二遍（`beam=4`）模式下的数字。

![Hugging Face 上的 TelegramMessenger/TinyASR 模型卡](../../../assets/images/blog/telegram-tinyasr-2.png)

*2026-12-30 截取的 Hugging Face 模型卡：2.1k 个赞、标签写着「74 languages」，以及那张散点图——越高越靠左，代表下载体积更小、错误更少。*

## 准确率：赢在 Apple 和 Google 最弱的地方

FLEURS 词错率（WER，越低越好），数据来自 Telegram 自己的基准测试：

| 语言 | tinyasr | Apple Speech | Google MLKit |
|---|---|---|---|
| 英语 | 7.8 | 7.4 | 11.6 |
| 西班牙语 | 5.7 | 4.9 | 7.4 |
| 简体中文 | 10.0 | 9.2 | 20.2 |
| 日语 | 7.7 | 6.2 | 11.9 |
| 韩语 | 5.5 | 5.3 | 8.2 |
| 印地语 | 10.4 | 26.1 | 26.5 |
| 乌尔都语 | 13.1 | 92.1 | — |
| 印尼语 | 5.9 | — | 10.2 |

Common Voice 17 上也是同样的规律（英语：tinyasr 13.5，Apple 11.7）：主流西方语言里 Apple Speech 仍然领先一两个百分点，但在手机系统默认识别很吃力的语言上，TinyASR 的词错率差不多只有一半。如果你的用户说印地语、乌尔都语、泰卢固语、孟加拉语或印尼语，差距就是价值。

## 三个要注意的坑

- **数据是项目自己的基准。** Telegram 自己几处口径也不完全一致：Hugging Face 标签写「74 languages」，模型卡写 75 种「语言和文字变体」。卡片里的散点图也显示，更大的开源模型（GigaAM v2、Cohere 2）准确率更高，但下载体积是它的 20–100 倍。
- **语言包捆绑会放大下载量。** 只要英文也得拖 `en-ru-uk`；38 个包覆盖 75 种语言，不是一种语言一个包。按包算存储，别按 App 算。
- **覆盖缺口。** 菲律宾语（Filipino）和宿务语不在列表里（GitHub issue #75 就是在求这两个），斯瓦希里语、豪萨语、约鲁巴语、伊博语和毛利语也没有。

## 两条命令跑起来

```bash
git clone https://github.com/dkaraush/tinyasr.git
cd tinyasr
cargo build --release --features c-api
# 产出 target/release/libtinyasr.a，头文件在 include/tinyasr.h

# 不想克隆整个仓库，可以只下一个语言包
hf download TelegramMessenger/TinyASR models/en-ru-uk.tzf.gz --local-dir .
```

还有[浏览器在线 demo](https://dkaraush.github.io/tinyasr/web/) 和[完整基准页](https://dkaraush.github.io/tinyasr/benchmark.html)。训练数据主要是 YODAS v3（知识共享许可的 YouTube 音频，CC BY 3.0），乌兹别克语模型与 kotib.ai 合作训练。

## 本地模型还是云端 API

云端语音识别按音频时长计费，TinyASR 的边际成本是零——但麦克风链路、30 MB 的下载和集成都得自己维护。参考一下：2026-12-26 我们核对各家价格页时，Groq 的 `whisper-large-v3-turbo` 是 $0.04/小时，OpenAI 的 `gpt-4o-mini-transcribe` 是 $0.003/分钟（$0.18/小时）。

常见的分工是：本地模型跑第一遍转写，再调 LLM API 做整理和摘要。Poixe AI 按官方价 8.0 折计费、$5 起充，OpenAI 兼容的 Chat Completions 在 `https://api.poixe.com/v1`，第二步接上去也就是几行代码。

## 参考来源

- [TelegramMessenger/TinyASR（Hugging Face）](https://huggingface.co/TelegramMessenger/TinyASR) — 模型卡、FLEURS / Common Voice 数据、特性列表（2026-12-30 读取）
- [dkaraush/tinyasr（GitHub）](https://github.com/dkaraush/tinyasr) — README 与构建步骤；仓库 API 显示 7,572 星、Apache-2.0 许可、最后推送 2026-12-29
- 提交 [`ded454f`](https://github.com/dkaraush/tinyasr/commit/ded454fb883c967cbb970a866170ada4b7f85fc9)「License update from GPL-v3 to Apache 2.0」，2026-12-29 12:33 UTC
- [基准页](https://dkaraush.github.io/tinyasr/benchmark.html) 与[在线 demo](https://dkaraush.github.io/tinyasr/web/)
- [MarkTechPost](https://www.marktechpost.com/2026/12/29/telegram-tinyasr-apache-2-on-device-speech-recognition/) 与 Unite.AI 关于许可证变更的报道；Pavel Durov 的 X 帖（2026-12-29）
- 各厂商语音识别价格页，核对日期 2026-12-26；Poixe AI [价格页](https://poixe.com/pricing)
