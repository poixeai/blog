---
title: "NeuTTS Mini 1：80MB 能在手机 CPU 上跑的开源 TTS，九语种、47ms 出声，但先看清这三道坎（2026-12）"
pubDatetime: 2026-12-27T09:12:00Z
modDatetime: 2026-12-27T09:12:00Z
description: "Neuphonic 12 月 22 日发布 NeuTTS Mini 1（v2.0.0）：80MB 下载、九种语言、5–8 秒音频克隆音色，不用 GPU 也不用 PyTorch，手机处理器就能跑；官方称 47ms 出第一声、内置音色平均词错率 2.36%，Open TTS 排行榜第一。但许可证不是 OSI 标准、权重库要登录同意条款、单次调用最多 30 秒——以及 API 中转站上没有 TTS 这回事。"
tags: [tts, open-weights, on-device, neuphonic]
draft: false
ogImage: "../../../assets/images/blog/neutts_cover.jpg"
---

![NeuTTS Mini 1 在 Hugging Face 的模型卡：386 个赞、上月下载 7,353、Open TTS 排行榜第一](../../../assets/images/blog/neutts_cover.jpg)

*NeuTTS Mini 1 的 Hugging Face 模型卡（2026-12-27 截）。仓库是门控的：要登录并接受许可条款才能下载 GGUF 文件。*

12 月 22 日，Neuphonic 打了 **NeuTTS 2.0.0** 的 tag，放出 **NeuTTS Mini 1**：一个 80MB 下载的语音合成模型，说九种语言，5–8 秒录音就能在本地克隆音色，边生成边流式播放。不用 GPU，也不用 PyTorch，`pip install neutts` 之后在手机处理器上就能跑。

它现在是 **Open TTS Leaderboard 第一**（2026 年 12 月 22 日）——这是模型卡自己写着的成绩：九种语言平均词错率 2.36%，声音克隆 1.94%，英语内置音色 1.07%。这些数字来自厂商自己提交的榜单，读的时候当"厂商声明"而不是"第三方复核"更合适。

两周过去，`github.com/neuphonic/neutts` 已经有 **6,690 个 star**、692 个 fork（GitHub API，2026-12-27 查询），最新 tag 是 2.0.1，模型上月下载 7,353 次。换句话说，这是这个月最值得试的语音开源模型，但动手之前有几件事必须先看清。

![GitHub 上 neuphonic/neutts 仓库页：6.7k star、最新提交 NeuTTS 2.0.1、代码 80.6% 是 C++](../../../assets/images/blog/neutts_2.jpg)

*仓库页（2026-12-27 截）：6.7k star、122 次提交，运行时代码 80.6% 是 C++。*

## 具体规格

| | NeuTTS Mini 1 |
| :--- | :--- |
| 下载体积 | 80MB（GGUF：骨干 54.1MB、解码器 24.5MB、音色编码器 49.2MB） |
| 参数量 | 语音模型约 37M；模型卡写解码器约 10.7M，官网写 16.8M |
| 语言 | 九种：英、法、德、西、葡、意、韩、中、日 |
| 音色 | 内置 22 种，或本地从 5–8 秒录音克隆 |
| 附加能力 | 流式输出、逐词时间戳、数字/日期/价格按各自语言读法读出 |
| 运行环境 | CPU（x86 需 AVX2，ARM Linux 需 Armv8.2 及以上）；苹果设备可用 Neural Engine |
| 许可 | NeuTTS Open License 1.1；音色编码器是 Apache 2.0（来自 Qwen3-TTS） |
| 单次时长 | 最多 30 秒语音 |

## 官方自己公布的成绩

模型卡写的数字：2026 年 12 月，43 台安卓手机，五句短英文，取中位数。

| | NeuTTS Mini 1 | Phonon 40M | Kokoro-82M |
| :--- | ---: | ---: | ---: |
| 出第一声的时间 | 47 ms | 209 ms | 2,752 ms |
| 实时因子（RTF） | 0.095 | 0.193 | 1.081 |
| 峰值内存 | 206 MB | 262 MB | 673 MB |

实时因子 0.095，意思是这台中位手机上生成 1 分钟语音要花掉约 **5.7 秒** CPU 时间。Neuphonic 自己的模型页给的是苹果设备上的数字：iPhone（Neural Engine）首声 19 ms、安卓 48 ms，样本 65 台。另外模型卡承认那张表用的是**早期的 16M 解码器**，正式发的是 10M——上面"10.7M vs 16.8M"的口径打架就是这么来的。

## "开源"这两个字后面还有三条小字

1. **许可证不是 OSI 认可的那种开源。** NeuTTS Mini 1 走 NeuTTS Open License 1.1；音色编码器是 Apache 2.0（Qwen3-TTS 的编码器），日语词典 BSD 3-Clause，22 个内置音色来自 FLEURS（CC BY 4.0）和 Mozilla Common Voice（CC0）。商用前把条款读完——视频封面上的"Open Source"比协议原文宽松。
2. **权重库是门控的。** Hugging Face 页面要你登录并同意条款，`get_models.sh` 拉文件前需要 `hf auth login` 或 `HF_TOKEN`。
3. **榜单是自己交的。** 排行榜不是第三方独立复测；Hugging Face 上也没有任何推理服务商部署它（页面写着 "This model isn't deployed"）。

遥测可以用 `NEUTTS_TELEMETRY=0` 关掉（模型卡说收集匿名使用计数）。

## 用起来会撞到的限制

- **单次 30 秒。** 超了就拒绝，音频到上限会直接截断并给警告。播客、有声书要自己切块拼接。
- **九种语言，不是 44 种。** 云端模型 NeuTTS-Max 覆盖 44 种；Mini 1 是 9 种，日语还需要额外 107MB 词典目录。
- **克隆条件挺严。** 5–8 秒干净语音、少停顿，还要逐字文稿，并且得本人同意。
- **CPU 有要求。** Intel/AMD 要 AVX2（2013/2015 年以后的处理器），ARM Linux 要 Armv8.2 带点积和半精度（比如树莓派 5）。

## 本地跑，还是买 API？

说句实话：**Poixe 上没有 TTS 模型**。2026 年 12 月 27 日 `/v1/models` 返回 188 个 ID，全是文本或图片对话模型——语音合成目前不在 API 中转站的覆盖范围里，所以想要语音，只能在本地跑权重、或者买厂商自己的 TTS API。

这让 NeuTTS Mini 1 变成一个很好的对比样本：80MB 落到硬盘以后，每说一句话的边际成本是 0，数据完全不出设备（客户录音、不方便上传的文档很合适）。你要付的是工程量：切块、流式管道，以及每生成 1 分钟语音就占用 5.7 秒的 CPU。服务端高频批量生成，按字符计费的托管 API 还是更省事；端侧 App、离线听写、有隐私要求的地方，一个不用 GPU 的 80MB 很难有替代品。

```python
pip install neutts
```

```python
from neutts import NeuTTSMini
import soundfile as sf

tts = NeuTTSMini()
sf.write("hello.wav", tts.infer("你好，这是本地合成的语音。"), tts.sample_rate)
```

相关阅读：[0.74MB、1,326 倍实时速度的蒸馏 KokoroTTS](/blog/posts/zh/mesmer-tts-kokorotts/)、[能中途切换情绪的 LAION 开源 TTS](/blog/posts/zh/humaneness-voice-1-8-streaming-tts/)、[Sakana 的 LongTail-TTS 怎么读生僻字](/blog/posts/zh/longtail-tts-japanese-kanji/)。

## 参考来源

- Hugging Face 模型卡 [neuphonic/neutts-mini-1](https://huggingface.co/neuphonic/neutts-mini-1)（成绩、许可、功能清单、榜单声明，2026-12-27 访问）。
- GitHub [neuphonic/neutts](https://github.com/neuphonic/neutts) 与 Release [v2.0.0: NeuTTS Mini 1](https://github.com/neuphonic/neutts/releases/tag/v2.0.0)（2026-12-22 发布）；star/fork 数取自 GitHub REST API，2026-12-27 查询。
- Neuphonic 官网 [NeuTTS text-to-speech models](https://www.neuphonic.com/models/tts)（iPhone/Android 首声时间，Mini 1 / 2E / Max 对比）。
- Poixe AI `GET https://api.poixe.com/v1/models`，2026-12-27 共 188 个模型 ID，无 TTS 模型。
