---
title: "chibi-asr：30MB 的日语语音识别模型，直接在浏览器里跑，说一半就能出字（开源 Apache-2.0）"
pubDatetime: 2026-12-22T13:16:00Z
modDatetime: 2026-12-22T13:16:00Z
description: "Simulacra 的逆瀬川 2026 年 12 月 21 日发布 chibi-asr：2770 万参数的日语语音识别模型，浏览器版 int8 权重 30MB，asr-ja-bench v1.1 字符错误率 12.1%，Apple M5 单线程 Chrome 里 RTFx 29.7（5 秒语音不到 0.2 秒）。说话时每 0.64 秒出一次中间文本，音频不出设备，权重和代码都是 Apache-2.0，npm 有 chibi-runtime。"
tags: [chibi-asr, 语音识别, wasm, 本地ai, 开源]
draft: false
ogImage: "../../../assets/images/blog/chibi-asr-browser-cover.jpg"
---

![chibi-asr 发布文章封面：一个可以轻松嵌进 Web 应用的小型语音识别模型](../../../assets/images/blog/chibi-asr-browser-cover.jpg)

*作者逆瀬川 2026 年 12 月 21 日发布文章的封面（nyosegawa.com 的 og:image）。*

想在网页里加语音输入，通常只有两条路：把麦克风数据整段发到云端 ASR 接口，或者塞一个几百 MB 的 Whisper。**chibi-asr** 走的是第三条：一个 **2770 万参数**的日语语音识别模型，**2026 年 12 月 21 日**由 Simulacra 的逆瀬川（@gyakuse）发布，浏览器用的 **int8 权重只有 30MB**，代码和权重都是 **Apache-2.0**，而且支持边说话边出字。

这是该公司「chibi」系列的第二弹：第一弹是负责「说」的 chibi-tts 和 chibi-yomi，这次是负责「听」的 chibi-asr，下一弹是小型语言模型 chibi-llm。四个模型拼起来，就是 AI 角色应用 animyu 的纯本地演示模式。

## 关键数字

以下来自作者技术博客（2026-12-21）和 Hugging Face 模型卡：

| 项目 | 数值 |
|---|---|
| 参数量 | 2770 万 |
| 输出 | 显示文本（汉字假名混写）+ 读音（片假名） |
| 输入 | 16 kHz 音频 |
| 浏览器权重 | 30.0 MB（int8）、18.0 MB（int4） |
| WebAssembly 模块 / 内存 | 302 KB / 61.3 MB |
| 准确率 | asr-ja-bench v1.1 字符错误率 12.1% |
| 浏览器速度 | RTFx 29.7（Apple M5、Chrome、单线程、relaxed SIMD）；不开 relaxed SIMD 为 20.6 |
| 许可 | Apache-2.0（权重和代码） |

![作者博客「作ったもの」一节：2770 万参数、30MB 浏览器文件、12.1% 字符错误率、RTFx 29.7 的规格表](../../../assets/images/blog/chibi-asr-browser-2.png)

*作者博客「我做出来的东西」一节（2026-12-22 截图）：GitHub 卡片和规格表。*

RTFx 29.7 的意思是识别速度大约是实时速度的 30 倍，5 秒的语音不到 0.2 秒就能识别完。还有更小的 int4 版本，作者在 JSUT 的 500 句上对比时字符错误率只差 0.2 个百分点左右，但解码器比 int8 慢，所以默认还是用 int8。

## 准确率：同体量第二，离 Whisper 还有 5 个百分点

评测集是 [asr-ja-bench v1.1](https://huggingface.co/datasets/third-intelligence/asr-ja-bench)：18,318 条语音、23.4 小时，来自 JSUT、JVNV、TEDxJP-10K、FLEURS、SpeechBSD 五个集合，用 jacer 1.2 评分。平均字符错误率：

| 模型 | 参数量 | 平均字符错误率 |
|---|---|---|
| whisper-large-v3 | 1.55B | 7.0% |
| reazonspeech-k2-v2 | 159M | 7.4% |
| moonshine-streaming-tiny-ja | 27.0M | 10.8% |
| **chibi-asr** | **27.7M** | **12.1%** |
| whisper-ja-22M | 21.8M | 15.5% |
| moonshine-tiny-ja | 27.1M | 15.5% |

在 2000 万参数这个级别的四个模型里 chibi-asr 排第二，落后 moonshine-streaming-tiny-ja。它赢在 JVNV（带感情的语音，9.5% 对 11.5%）和 FLEURS（9.3% 对 10.5%），输在 JSUT、SpeechBSD 和差距最大的 TEDxJP-10K——自由演讲只有 16.8%，对手是 12.7%。和 Whisper large-v3 差约 5 个百分点，参数量只有对方的 1/56。作者自己的建议很直白：字幕这种要准的场景用大模型，只是让对话对象听懂意图的话，30MB 这个精度够用了。

## 怎么做到的

模型是 Conformer，三路输出一起训练：读音的 CTC、显示文本的 CTC，再加一个在整句结束后来重新打分的解码器。说话过程中 `listen` 每 0.64 秒吐出一次中间文本；停顿 0.6 秒就切出一句，然后把整句重读一遍输出最终结果。断句靠音量判断，不用单独的 VAD 模型。整个模型是从零训练的，没有用预训练底座，数据是 ReazonSpeech v2 和 Common Voice 17 日语集，再用日语维基百科和 Haqumei 做「文本注入」补读音知识；训练代码也在同一个仓库里。

浏览器里它通过 npm 包 `chibi-runtime` 跑在 Web Worker 的 WebAssembly 里，权重第一次从 Hugging Face 下载后就缓存在浏览器里，音频不会离开设备。

```js
import { load } from "chibi-runtime/asr";

const recognizer = await load("chibi-asr");              // int8；"chibi-asr:int4" 更小
const result = JSON.parse(recognizer.recognize(samples)); // samples：16 kHz 的 Int16Array
console.log(result.sel, result.kana);
```

也有 Python 路线（`pip install git+https://github.com/simulacra-inc/chibi-asr`），纯 CPU，同一份 float32 权重（110.9 MB）。

## 它做不了什么

作者专门列了一节「做不到的事」，做产品前值得先看：

- **自由演讲是弱项。** TEDxJP-10K 的字符错误率 16.8%，演讲里的停顿、语速变化和专业词都难。
- **英文词会写成片假名。** 测试里 push 变プッシュ、Zoom 变ズーム——日语聊天没事，遇到代码和产品名就错了。
- **切得很干净的音频可能啥都不输出。** TEDxJP-10K 的 9,200 条里，有 819 条没有前后静音的切片输出为空；录音在说完前被掐断时，`recognize` 可能漏掉最后一句（7.0 秒两句的合成音频切掉最后 0.4 秒，第二句整句没出来）。
- **句子要短。** 训练音频都在 20 秒以内；`listen` 在说完 10 秒后会按 0.2 秒停顿切开，到 15 秒强制切。
- **音量太小会变差。** RMS 低于约 −40 dBFS 时错误率上升，送进去之前先把响度拉齐。
- **只支持日语**；手机上边说话边出字可能跟不上麦克风（animyu 演示在手机上只用说完后的最终结果）。

## 适合放在哪

浏览器里的日语语音输入、离线演示、一体机、以及不想每句话都往服务器跑一趟的语音对话角色，都是它合适的位置：chibi-asr 加 chibi-tts、chibi-yomi 和 6770 万参数的 chibi-llm，全部在标签页里跑，animyu 演示里选「この端末で」（在这台设备上）就是这套本地模式。GitHub 仓库在发布一天后（2026-12-22 查询）是 15 个 star——这是很早期的代码，不是成品 SDK。

如果对话那一步需要比 6770 万参数小模型更强的脑子，可以把语音识别留在本地，只把识别完的文字发给云端模型。这一步走任意 OpenAI 兼容接口都行，比如 [Poixe AI](https://poixe.com/pricing)：上架模型按官方价 0.8 倍计费、$5 起充，用 `claude-sonnet-5-6` 做对话就是每百万 Token $1.60/$8.00——音频依然不用离开浏览器。

## 参考来源

- [作者发布文章：Webアプリにすぐ組み込める小さな音声認識モデルを作りました！](https://nyosegawa.com/posts/chibi-asr/)（逆瀬川，2026-12-21）
- [Hugging Face 模型卡：simulacra-inc/chibi-asr](https://huggingface.co/simulacra-inc/chibi-asr)（规格、评测表、许可，2026-12-22 查询）
- [GitHub：simulacra-inc/chibi-asr](https://github.com/simulacra-inc/chibi-asr)、[simulacra-inc/chibi-runtime](https://github.com/simulacra-inc/chibi-runtime)
- [npm：chibi-runtime](https://www.npmjs.com/package/chibi-runtime)
- [animyu 演示](https://animyu.app/demo/)（本地语音对话）
- [Poixe AI 定价](https://poixe.com/pricing)
