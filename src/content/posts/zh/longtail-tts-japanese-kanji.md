---
title: "Sakana AI 开源 LongTail-TTS：难读汉字不给注音也能读对，2B 日语 TTS 的 92% 和它翻车的地方（2026）"
pubDatetime: 2026-12-25T18:20:00Z
modDatetime: 2026-12-25T18:20:00Z
description: "LongTail-TTS 是 Sakana AI 基于 Qwen3-TTS 1.7B 微调的 2B 日语语音合成模型，输入纯文本就能读对 時鳥、山茶花 这类书面难读词：在自家 SpeechFreq-Yomi 基准的「从未出现过的词」上拿到 92.0%，同期 Gemini 3.8 Flash TTS 是 77.3%。权重非商用、要本地 GPU，第三方实测也暴露了它在语境读音上的硬伤。"
tags: [sakana-ai, tts, 日语, 开源权重, 基准测试, 语音]
draft: false
ogImage: "../../../assets/images/blog/longtail-tts-japanese-kanji-cover.png"
---

![SakanaAI/longtail-tts 的 Hugging Face 模型卡](../../../assets/images/blog/longtail-tts-japanese-kanji-cover.png)

*[SakanaAI/longtail-tts](https://huggingface.co/SakanaAI/longtail-tts) 模型卡（2026-12-26 截图）：2B 参数、BF16、许可 `longtail-tts-nc`，上月下载 221 次，官方还没部署推理接口。*

日语 TTS 有个很别扭的老问题：模型是从「人怎么说」里学发音的，可我们让它读的是「人怎么写」。時鳥（ほととぎす）、山茶花（さざんか）、四月一日（ついたち）这种书报里天天见、口语里几乎不说的词，模型没见过发音样本，只能照着字形猜，然后读错。Sakana AI 在 2026 年 12 月 23 日放出了 **LongTail-TTS** 的权重——一个专门补这个缺口的 2B 模型，连同它考试用的基准一起开源了。

## 这次放出来的东西

| 项目 | 内容 |
|---|---|
| 模型 | `SakanaAI/longtail-tts`，基于 `Qwen/Qwen3-TTS-12Hz-1.7B-Base` 微调 |
| 规模 | 2B 参数，BF16，单个 `model.safetensors` 约 3.8 GB |
| 输出 | 24 kHz 单声道 WAV，只有一个内置音色（`ref_audio`，JVS 语料的 x-vector） |
| 输入 | 纯日语文本，不需要注音（ruby），不需要任何读音提示 |
| 权重许可 | Sakana AI LongTail-TTS Non-Commercial License 1.0（代码 MIT；权重、音色资产、衍生模型和生成音频都受非商用限制） |
| 基准 | `SakanaAI/speechfreq-yomi-bench`，纯评测用，15,150 句 |
| 论文 | arXiv 2611.37197 |
| HF 数据（12-26 查） | 23 个赞、上月 221 次下载，页面写「This model isn't deployed」 |

方法比模型本身更有意思。它先训了一个「能读注音」的教师模型（ruby 就是汉字上面那行小假名），用教师去合成难句，再用发音校验筛一遍，攒出 **HardToRead（HTR）数据集**：大约 13.9 万小时合成语音、覆盖约 12.6 万组「词—读音」。学生模型 LongTail-TTS 再拿真实语音加这批合成数据来训，而且训练时把注音去掉了，所以推理时它只看到纯文本。

![按播客词频分组的读音正确率曲线](../../../assets/images/blog/longtail-tts-japanese-kanji-2.png)

*官方主图：横轴是按播客转写词频分组的句子正确率，最左边是「从未出现过的词」。LongTail-TTS（深蓝）在这一组是 92%，Gemini 3.8 Flash TTS 是 77%，基座模型只有 42%。*

## 数字是谁测的

SpeechFreq-Yomi 把日语汉字词按「在真实口语转写里的出现频率」分成 100 组，外加一组「完全没出现过」的词；每组挑 50 组词—读音对、各造 3 句。评分是把生成的音频用 Kana-Whisper 转写成假名，看目标词的读音对不对——所以识别模型写不出汉字不算错，只读错音才扣分。

| 模型 | 总体 | 未出现词 | 定向合成词 | 常用汉字 | JSUT（假名字错率，越低越好） |
|---|---|---|---|---|---|
| LongTail-TTS（真实 + HTR） | **96.6** | **92.0** | **91.6** | **95.6** | **1.50** |
| Gemini 3.8 Flash TTS | 94.2 | 77.3 | 82.5 | 94.0 | 1.60 |
| Fish Audio Drama 3 | 93.0 | 69.3 | 77.8 | 93.0 | 1.85 |
| Gemini 3.8 Flash Lite TTS | 91.9 | 72.0 | 72.5 | 90.0 | 2.17 |
| ElevenLabs Eleven v4 Turbo | 88.9 | 58.7 | 68.6 | 91.3 | 4.04 |
| Sarashina2.2-TTS | 87.7 | 60.0 | 73.4 | 90.4 | 3.71 |
| Qwen3-TTS-1.7B-Base（日语模式） | 86.0 | 46.0 | 42.5 | 78.3 | 3.72 |

真正让这个成绩不像是自吹的是消融：基座模型在「未出现词」上 42.0%，只用真实语音微调升到 50.0%，真实语音加 HTR 合成数据才到 92.0%，而且推理时不给注音。高频词那一侧（图右半边）大家挤在 95–99% 附近，差距只在左边那条稀有词的尾巴上。

官方自己写的限制也很直白：语音自然度没有细评，合成语音的语速分布偏窄（特别慢和特别快的样本少），单个词的读法能不能泛化到没见过的新词还不清楚，词频统计也受识别模型选哪种写法影响。

## 第三方实测：哪里会翻车

那个 96.6% 还没有独立复现，但日本开发者 hiouchiy 在 Databricks 上取 SpeechFreq-Yomi 的 128 句跑了一遍，用官方打分代码：**122/128（95.3%）**，未出现词 29/32（90.6%），定向合成词 17/20（85.0%）——在小样本噪声范围内和官方数字对得上。手向け、朝餉、聳え、夥しい、蕗の薹 这些词不看注音都读对了，生憎 还是读错。更能说明问题的是他加测的 4 句「同一个汉字按语境读两个音」：人気 两次都被读成 にんき，色紙 两次都是 いろがみ，语境判断全错。也就是说，字面生僻词的读音大体解决，同形异音的词义选读还差得远。

## 怎么跑

只能本地跑，要求 Linux、Python 3.12、`uv` 和 NVIDIA GPU（官方在 H200 + CUDA 12.9 上测的）：

```bash
git clone https://github.com/SakanaAI/longtail-tts.git
cd longtail-tts
uv sync --frozen --extra local
source .venv/bin/activate
python -m longtail_tts.inference --text '大人気ない二人が、大人気の菓子を奪い合う。' --output sample.wav
```

默认参数是 `task_type="CustomVoice"`、`speaker="ref_audio"`、`language="Auto"`、`max_new_tokens=2048`。只有一个音色、不支持克隆，而且非商用许可连生成的音频一起管，所以它现在适合研究和玩，不适合直接进产品。

如果你是想找「有现成 API 的 TTS」：Poixe AI 的[模型列表](https://api.poixe.com/v1/models) 12 月 26 日查到 188 个 ID，里面没有语音模型，只有文本和生图——要调托管 TTS 还是得找 Google 的 Gemini TTS、ElevenLabs 或 Fish Audio，也就是上表里那些名字。如果你的管道两端是 LLM 的活（翻译、生造词表、字幕清理之类），中转这边还是 `https://api.poixe.com/v1`，官方价 8 折、$5 起充。

## 参考来源

- Sakana AI，LongTail-TTS 模型卡 — https://huggingface.co/SakanaAI/longtail-tts
- Sakana AI，TTS Learns from Speech, So It Misreads Writing — https://pub.sakana.ai/j-tts/
- Sakana AI，longtail-tts 推理与评测仓库 — https://github.com/SakanaAI/longtail-tts
- Asano, Kubo, Kuroki，arXiv:2611.37197 — https://arxiv.org/abs/2611.37197
- SpeechFreq-Yomi 基准数据集 — https://huggingface.co/datasets/SakanaAI/speechfreq-yomi-bench
- Zenn 第三方实测（hiouchiy，Databricks，128 句）— https://zenn.dev/hiouchiy/articles/af1c5b7c3bc54c
- Hugging Face 模型 API（likes、downloads、createdAt），2026-12-26 查询 — https://huggingface.co/api/models/SakanaAI/longtail-tts
- Poixe AI 模型列表 — https://api.poixe.com/v1/models
- Poixe AI 价格 — https://poixe.com/pricing
