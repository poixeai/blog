---
title: "Kanti TTS：254 KB 的神经语音模型，跑在 ESP32 上，不用 GPU 也不用联网"
pubDatetime: 2026-12-29T20:12:00Z
modDatetime: 2026-12-29T20:12:00Z
description: "Kanti Tiny 把英文 TTS 压到 259,878 字节——语音权重、C99 引擎、词典和规则全算在内，55.6 万参数、约 0.5 MB 工作内存、24 kHz 输出。实测 ESP32-P4 上 0.50 倍实时、ESP32-C3 上 6.0 倍，另外还有 1/5 生词读错的坑。附编译命令、开发板表格和浏览器试听。"
tags: [tts, open-source, on-device, esp32, edge]
draft: false
ogImage: "../../../assets/images/blog/kanti-tts-254kb-esp32-cover.png"
---

![Kanti AI 首页：Neural speech for firmware，Kanti Tiny 254 KB 含引擎，点芯片就能播放 24 kHz 语音样例](../../../assets/images/blog/kanti-tts-254kb-esp32-cover.png)

*Kanti AI 首页（2026-12-30 截）：「Neural speech for firmware」——Kanti Tiny 含引擎 254 KB，页面上的芯片点一下就能播一段 3.8 秒的样例。*

神经 TTS 在大家印象里是百来 MB 的模型加一个推理运行时，然后你还得找台服务器把它跑起来。Kanti TTS 反着来：**259,878 字节**，引擎都算在内，纯 C99、不停 malloc、24 kHz 单声道输出，直接跑在单片机上。

项目 2026-12-29 上了 [Show HN](https://news.ycombinator.com/item?id=51104266)（12-30 查 181 分、69 条评论），[GitHub 仓库](https://github.com/kantiai/kanti-tts) 12-27 建、12 次提交、122 星、9 fork、Apache-2.0，98.3% 是 C。小而怪但真有用——会让人重新想一遍：一个能说话的声音模型到底需要多大。

## 254 KB 里装了什么

| | Kanti Tiny | Kanti Small |
|---|---|---|
| 体积 | 254 KB（259,878 字节）：语音、引擎代码、词典、规则 | 5.4 MB（5,678,184 字节）：语音、词典、规则，不含引擎代码 |
| 语音权重 | 189,893 字节，按 3–8 位打包 | — |
| 参数量 | 556,153 | — |
| 声音 | 24 kHz，单声道，16 位 | 24 kHz |
| 工作内存 | 约 0.5 MB | — |
| 面向 | 带 PSRAM 的 ESP32-S3 级别芯片 | 8 MB PSRAM 的 ESP32-S3 |
| 许可 | Apache-2.0 | 权重「未来几天」开放 |

里面没有 espeak-ng 也没有 ONNX Runtime：单词靠词典和规则变成声音，这些都算在那 254 KB 里——所以占用是六分之一 MB，而不是一堆共享库。项目最初是想试试微型神经语音能不能跑在 ESP-8266 上，官网上还留着那块板子用早期 16 kHz 声音说话的视频。训练数据是约 11 小时语音，用 Ming-3.0-tts-0.5B（MIT）生成后自己过滤对齐，Kokoro 82M 帮忙做时间对齐；发音词典来自 CMU Pronouncing Dictionary。

## 真能在板子上跑吗

项目的[开发板表格](https://github.com/kantiai/kanti-tts/blob/main/docs/BOARDS.md)很实诚，标了哪些是实测、哪些是估算。数字是「每生成 1 秒语音要花几秒计算」，小于 1 就是比播放快：

| 开发板 | 能放下 | 内存 | 每 1 秒语音的计算时间 |
|---|---|---|---|
| ESP32-P4（带 PSRAM） | 是 | 531,696 B | 0.50，实测 |
| ESP32-S3 N16R8 | 是 | 535,872 B | 0.56–0.97，估算 |
| ESP32-S3 N8R2 | 是 | 535,872 B | 0.60–1.09，估算 |
| Teensy 4.1 | 是 | 518,384 B | 1.4–7.2，估算 |
| ESP32-C3 | 是 | 293,580 B | 6.0，实测 |
| ESP32 + PSRAM（WROVER） | 是 | 518,400 B | 5.0–23，估算 |
| Raspberry Pi Pico 2（Arm 核） | 是 | 518,384 B | 7.9–33，估算 |

真正上过实板的只有两行：Olimex ESP32-P4-PC（50 句全对，每个采样都对）和 ESP32-C3（9 次里 9 次都对）。C3 那行对创客最有参考价值——能跑，但每 1 秒语音要算 6 秒左右，一句「咖啡好了」得等一下。同一张表里完全放不下的板子：不带 PSRAM 的 ESP32、ESP32-C6、ESP8266、Pico 1、STM32F407、nRF52840、Arduino Uno R4 Minima。

![GitHub 仓库 kantiai/kanti-tts：122 星、Apache-2.0、98.3% C、12 次提交，README 写 English text to speech in 254 KB, engine included. Plain C99.](../../../assets/images/blog/kanti-tts-254kb-esp32-2.png)

*github.com/kantiai/kanti-tts（2026-12-30 截）：122 星、Apache-2.0、12 次提交、98.3% C。*

## 两分钟听到声音

不用买板子。官网和 Hugging Face Space 用 WebAssembly 跑的是同一套 C 引擎，桌面版三条命令：

```sh
git clone https://github.com/kantiai/kanti-tts
cd kanti-tts
make kanti
./kanti "Your coffee is ready." kanti.wav
make test
```

`make test` 拿 50 句和参考输出逐采样比对，应该打印 `50 of 50 sentences match, sample for sample`；同样的 50 句在 Chromium 和 WebKit 里也逐采样一致。还有 `pip install kanti-tts` 和 `npm install kanti-tts`，ESP32-C3 的固件在 `firmware/esp32-c3`。官网那段视频把等待剪掉了，所以 6 倍实时看视频是感觉不到的。

## 什么时候会读错

做产品之前先读限制：

- **只有英文、一个声音、一种语气。** 别的都没有。
- **生词经常翻车。** 官方测试里大约 1/5 的生词、超过 1/3 的生僻人名读错；办法是把词按音重拼。
- **有些 yes/no 疑问句结尾不上扬。** 这里的韵律靠规则，不是模型理解句意。
- **长文本按最多 256 个音素切块**，段落是拼起来的。
- 官方明确请求不要用它伪造别人说过的话。

这个画像对应的是词汇量很小的设备：闹钟、计时器、对讲、家电、玩具、可穿戴——也是模型卡上列的场景。它们只需要常用短语念得清楚，不需要一个能朗读任意文章的播音员。任意文本、多语种、自然情绪还是得用云端 TTS 模型或 API；但「Leave the switch in the off position until all the cables are plugged in safely」这种句子，一个离线 254 KB 的模型真的很难被替代。

给本站读者补一句：2026-12-30 查 `/v1/models` 共 188 个 ID，没有 tts/speech/voice 类模型，所以这东西不是 Poixe 某条产品线的平替，它压根不在同一个位置。你的 LLM/agent 调用继续走 `https://api.poixe.com/v1`（官方价 8 折），门铃的嗓子就留在门铃上。

## 参考来源

- Kanti AI：[kantiai.com](https://kantiai.com/)，[Show HN 讨论](https://news.ycombinator.com/item?id=51104266)（2026-12-29；12-30 查 181 分、69 条评论）
- [Hugging Face 模型卡 kantiml/kanti-tiny](https://huggingface.co/kantiml/kanti-tiny)——体积、参数、限制、许可、训练说明
- [github.com/kantiai/kanti-tts](https://github.com/kantiai/kanti-tts) 与 [docs/BOARDS.md](https://github.com/kantiai/kanti-tts/blob/main/docs/BOARDS.md)——编译步骤，实测与估算的板子速度
- Poixe AI `https://api.poixe.com/v1/models` 快照，2026-12-30
