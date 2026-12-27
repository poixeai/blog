---
title: "一个二维码装下整个 TTS 模型：sanoTTS 把 8,979 个权重塞进 2,795 字节（2026）"
pubDatetime: 2026-12-27T14:40:00Z
modDatetime: 2026-12-27T14:40:00Z
description: "尼泊尔 Ampixa Labs 把一个完整的神经网络语音合成模型塞进一张 Version 40-L 二维码：8,979 个参数加 80 个合成相位，共 2,795 字节，浏览器从 URL fragment 解码后本地发声，WER 11.04%。原理、质量差距，以及这个 1.2k star 项目的其余部分。"
tags: [tts, open-source, quantization, edge-ai]
draft: false
ogImage: "../../../assets/images/blog/sanotts-qr-code-tts-cover.png"
---

![sanoTTS 二维码海报：扫描这个二维码，听它说话；8,979 个权重加 80 个合成相位，共 2,795 字节](../../../assets/images/blog/sanotts-qr-code-tts-cover.png)

*项目为二维码版本做的海报：用手机摄像头扫一下，打开网页就能发声——所有权重都放在 URL fragment 里（Ampixa/sanoTTS，2026-12-20）。*

用手机扫码，打开网页，敲一句话，它念出来 —— 而且**不需要下载任何模型**。尼泊尔的小团队 Ampixa Labs 在 **2026 年 12 月 20 日** 把一个完整的神经网络语音合成模型塞进了**一张二维码**：**8,979 个参数 + 80 个 DSP 合成相位，共 2,795 字节**，装在一个 **Version 40-L 二维码**（177×177 模块、4,214 个字符）里，平均每个参数 **2.49 bit**。

这是个噱头，作者自己也这么说。但它同时也是你能直接递到别人眼前（字面意义：一张方块）的最小可运行神经网络 TTS。

## 二维码里到底装了什么

二维码编码的是一个 URL：`https://ampixa.com/Q#<weights>`。`#` 后面的部分属于 fragment，浏览器不会发给服务器，所以模型是随页面一起到手机、在本地解码的。页面上一个叫 `snq1.js` 的脚本把 **18,342 字节的 `SNT1` 数据块**（8,979 个 float16 权重 + 80 个 float32 相位）在内存里还原出来，再交给和项目其他音色相同的运行时与「谐波 + 噪声」合成器。

| 项目 | 数值 |
|---|---|
| 参数量 | 8,979 个权重 + 80 个合成相位 |
| 二维码载荷 | 2,795 字节（2.49 bit/参数） |
| 二维码规格 | Version 40-L，177×177 模块，4,214 个 URL 字符 |
| 16 bit 基线 | 18.3 KB（f16） |
| 还原结果 | 18,342 字节 `SNT1` 块，SHA-256 `cb102ca8…4419c` |
| WER / UTMOS | 11.04% / 2.46（200 条未见过英文句子） |
| 16 bit 基线 | 6.09% WER / 2.92 UTMOS |

这套格式用 OpenCV、Node 的 `jsQR` 和项目自带解码器逐位校验过，仓库里同时给出了载荷和还原块的 SHA-256，你可以自己扫完核对。项目也带离线 CLI：`python3 qr/qr_to_tts.py qr.png`。

## 边界说清楚

二维码里是 **100% 的学习权重和 80 个合成相位** —— 音素编码器、时长预测器、帧级音高/清浊/频谱包络预测器。它**不**包含代码：无参数的 DSP 运行时（`tiny_voice.js`、`nano_tiny.py`、`snt_tiny.c`）在仓库里，任意英文文本转音素仍然要靠二维码之外的 `espeak-ng`（或者直接用 `--ids` 传音素编号，全程零网络）。

质量是这套把戏最疼的地方：**11.04% 的 WER 意味着大约每 9 个词错 1 个**，UTMOS 2.46 离可用产品还差得远。放在项目自己的音色表里看：

| 音色 | 参数 | 大小 | WER | UTMOS |
|---|---|---|---|---|
| **9.0k（二维码版）** | 8,979 | 2,795 B | **11.04%** | 2.46 |
| 9.0k，16 bit 基线 | 8,979 | 18.3 KB | 6.09% | 2.92 |
| `en-hfc-26k` | 26,435 | 53.3 KB | 4.23% | 3.69 |
| 110k 音色（`q8/f16`） | 110,143 | 203 KB | 3.89% | 4.19 |
| `heart`（0.8.0） | 888k | 3.44 MB | 2.83% | 4.05 |

从每参数 16 bit 压到 2.49 bit，词错率几乎翻倍。这就是把模型装进最大标准二维码符号的代价。

## 项目其余部分才是正题

二维码只是一个演示。背后是一族从 **8,979 到 230 万参数** 的音色，不用云、不用 NPU 也能跑：

- **3 美元的芯片上跑实时。** README 报告 **ESP32-S3 上 RTF 0.383** —— 比实时快 2.6 倍（Arduino 库默认汇编了 Xtensa SIMD 内核）；同一块板子上纯标量 C 是 1.58，也就是慢于实时。
- **浏览器里零构建。** `ampixa.github.io/sanoTTS` 用 WASM 版 espeak-ng 做音素化，全部本地合成。
- **多种安装方式。** `pip install sanotts`、`npm install sanotts-web`、Arduino/PlatformIO 库，Hugging Face 上也有音色包。
- **迭代很快。** 仓库（GPL-3.0，核心 Python 运行时 MIT，商用需联系 Ampixa Labs）创建于 **2026-07-11**，**2026-12-27** 查询时 **1,225 star / 120 fork**；当天最新提交把版本推到 `sanotts 0.11.0` / `sanotts-web 0.8.0`，一次新增 74 种语言、共 124 种（提交信息口径）。

![Ampixa/sanoTTS 的 GitHub 仓库页面，显示 1.2k star 与目录结构](../../../assets/images/blog/sanotts-qr-code-tts-2.png)

*2026-12-27 的 GitHub 仓库页：1.2k star、120 fork、122 次提交、GPL-3.0。*

## 到底能不能用

给一个没网、需要一个嗓子的小设备——二维码、ESP32 构建和 Arduino 库都是正经答案，不是玩梗。任何要被用户听到的场景，11% 的词错率会变成客服工单，还是该用云端 TTS 或更大的本地模型。

顺带一提：文本模型和语音模型不在同一套接口上。Poixe AI 的一个 Key 覆盖 **188 个模型 ID**，全是文本和图像模型（2026-12-27 查询），base 统一 `https://api.poixe.com/v1`，官方价 8 折、$5 起充——这份列表里没有 TTS。如果你要用 sanoTTS 这类东西搭语音 agent，语音那一半在本地（或专门的 TTS 服务）跑，思考那一半就是普通的 chat completions 调用。

**参考来源**

- sanoTTS 仓库与 README：https://github.com/Ampixa/sanoTTS
- 二维码版本说明、字节布局与 SHA-256：https://github.com/Ampixa/sanoTTS/blob/master/qr/README.md
- 在线扫码与运行页：https://ampixa.com/Q
- 浏览器演示：https://ampixa.github.io/sanoTTS/
- Tom's Hardware《AI lab crams an entire text-to-speech AI into a 2,795-byte QR code》（2026 年 12 月）：https://www.tomshardware.com/tech-industry/artificial-intelligence/nepal-based-ai-lab-squeezes-a-text-to-speech-model-into-a-single-qr-code-all-2-795-bytes-load-from-the-square-itself-with-no-model-download
- GitHub API 仓库数据（1,225 star / 120 fork，2026-12-27）：https://api.github.com/repos/Ampixa/sanoTTS
- Poixe AI 模型列表：https://api.poixe.com/v1/models
