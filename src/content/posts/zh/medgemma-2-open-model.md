---
title: "MedGemma 2 开放下载：基于 Gemma 4 的医疗模型，26B MoE 加一个能在手机上离线跑的 4B 版（2026 年 12 月）"
pubDatetime: 2026-12-30T01:15:00Z
modDatetime: 2026-12-30T01:15:00Z
description: "MedGemma 2 是 Google 基于 Gemma 4 做的开源医疗模型，分 26B MoE 与 E4B 两个尺寸，原生支持工具调用、会写 FHIR 和 SQL 查询。规格、跑分、显存要求，以及一条 LiteRT-LM 离线运行命令。"
tags: [medgemma, gemma-4, open-weights, health-ai]
draft: false
ogImage: "../../../assets/images/blog/medgemma-2-open-model-cover.png"
---

![MedGemma 2 与 Gemma 4 在四个临床工具调用基准上的对比](../../../assets/images/blog/medgemma-2-open-model-cover.png)

Google 在 2026 年 12 月 3 日放出了 MedGemma 2，第二代开源医疗模型。底座是 Gemma 4，架构没动，变化在于从「医疗问答」走到了「会调工具」：模型能生成 FHIR 查询、SQL 和做临床计算的 Python 代码，再把结果交回给外部 harness。

两个尺寸、一套许可，最小的那个 4–5 GB 就能在一台近两年的手机上离线跑。下面是这次发布里真正有用的数字。

![MedGemma 2 能力概览：2D 影像、临床音频、文本、智能体工具调用](../../../assets/images/blog/medgemma-2-open-model-2.png)

## 两个模型，同一个架构

| | MedGemma 2 4B（E4B） | MedGemma 2 26B MoE（A4B） |
|---|---|---|
| 总参数 | 约 8B（含 per-layer embedding） | 25.2B |
| 有效 / 激活参数 | 4.5B effective | 每 token 3.8B active |
| 层数 | 42 | 30 |
| 专家数 | 稠密 | 8 激活 / 128 总 + 1 共享 |
| 上下文 | 验证到 128K | 验证到 128K |
| 输入 | 文本、视觉、音频 | 文本、视觉 |
| 输出 | 仅文本 | 仅文本 |
| 推理显存（bf16） | 约 18 GB | 约 58 GB |
| 硬件 | 一张 24 GB 显卡，或 24 GB+ 的 MacBook Pro | 一张 80 GB+ 显卡（H100、A100、RTX PRO 6000） |
| 4-bit .litertlm | 约 4–5 GB，12 GB+ 手机和桌面都能跑 | 没有 |

值得记一句：带音频编码器的是 E4B，有 LiteRT-LM 打包版的也只有它。视觉这边，MedGemma 2 换回 Gemma 4 原生的视觉编码器，不再用 MedGemma 1 / 1.5 那套 MedSigLIP 派生的编码器——之前在旧模型上调过视觉 prompt 的人要重新试。

## 哪些指标变好，哪些还被 1.5 压着

模型卡里的 agentic 数字，对比的是它做后训练前的 Gemma 4 底座：

| 基准 | MedGemma 2 4B | Gemma 4 E4B | MedGemma 2 26B MoE | Gemma 4 26B |
|---|---|---|---|---|
| MedAgentBench（FHIR 查病历，成功率） | 53.3 | 48.7 | 86.3 | 81.3 |
| AgentEHR common（EHR SQL，F1） | 27.7 | 10.2 | 30.7 | 23.5 |
| ClinSeek-Bench（F1） | 44.0 | 33.5 | 49.1 | 47.2 |
| MedCalc-Bench Verified（准确率） | 59.1 | 37.9 | 72.8 | 66.2 |
| Grounded Clinical QA（内部集，准确率） | 94.8 | 85.2 | 95.6 | 90.8 |

纯文本、看 4B 那一栏：MedQA（四选一）82.3，Gemma 4 E4B 74.0，MedGemma 1.5 4B 69.1；PubMedQA 78.6；MMLU Med 81.6。短板在 MedCaseReasoning，只有 23.2——医学推理题还有很大空间。

需要说清楚的反方是影像。模型卡的放射与病理基准里，MedGemma 1.5 4B 在 MIMIC-CXR（89.5 对 86.3）、PathMCQA（70.0 对 63.3）、US-DermMCQA（73.5 对 68.5）上都还赢着 MedGemma 2 4B。MedGemma 2 在解剖框定位（IoU 53.7 对 38.0）和上面四个 agentic 基准上大幅领先，但如果你只做图像分类，Google 自己都建议用 MedGemma 1.5 或 MedSigLIP。

## 怎么跑

工作站上，Transformers 5.15.0 及以上（thinking 模式和工具调用需要），vLLM、llama.cpp、Ollama（`ollama.com/library/medgemma2`）、Unsloth、MLX 都行。端侧就一条 LiteRT-LM 命令：

```bash
pip install litert-lm
litert-lm run \
  --from-huggingface-repo=litert-community/medgemma-2-e4b-it-litert-lm \
  medgemma-2-e4b-it.litertlm \
  --backend=gpu \
  --prompt="Your prompt here"
```

`litert-lm serve` 会起一个本地 OpenAI 兼容端点，任何说这套格式的工具都能接。权重要申请：先在 Hugging Face 页面上接受 Health AI Developer Foundations 条款，再 `hf auth login` 才能下。

## 动手前要知道的几件事

- **许可不是纯 Apache。** 权重按 HAI-DEF Terms of Use 走；GitHub 上的 HAI-DEF Cookbook 代码才是 Apache 2.0。
- **沙箱是你的事。** 模型会写 SQL、FHIR 调用和做临床计算的 Python。Google 的原话是：代码执行和数据库查询的托管、沙箱化与验证，责任完全在开发者。
- **thinking 是一个 token。** 系统提示开头加 `<|think|>` 开推理，去掉就关；多模态顺序是图在文本前、音频在文本后，历史消息里不要回灌上一轮的 thought。
- **默认参数别乱改。** 官方评测用的是 `temperature=1.0`、`top_p=0.95`、`top_k=64`。
- **音频不是流式的。** 4B 处理的是你传进去的音频，没有麦克风采集、没有常驻监听。

只想要在线模型、不想租显卡的话，隔壁就是同一家：`gemini-helium`、`gemini-4-carbon` 这些在 Poixe 的 OpenAI 兼容端点 `https://api.poixe.com/v1` 上都有，12 月 30 日查模型表是 188 个 ID，价格表里 1,261 个定价条目按 8 折走。自建 MedGemma 2 和买一个在线 key 也不冲突——`litert-lm serve` 和中转都讲 OpenAI 的格式。

## 参考来源

- [Introducing MedGemma 2（Google Research 博客）](https://research.google/blog/introducing-medgemma-2-our-most-capable-open-model-for-health-ai-developers/)
- [MedGemma 2 发布公告（blog.google）](https://blog.google/innovation-and-ai/technology/health/medgemma-2)
- [MedGemma 2 模型卡](https://developers.google.com/health-ai-developer-foundations/medgemma/model-card)
- [MedGemma 2 上手指南](https://developers.google.com/health-ai-developer-foundations/medgemma/get-started)
- [MedGemma 2 on LiteRT-LM](https://developers.google.com/edge/litert-lm/models/medgemma-2)
- [HAI-DEF Terms of Use](https://developers.google.com/health-ai-developer-foundations/terms)
- [Poixe AI 模型列表接口](https://api.poixe.com/v1/models)
