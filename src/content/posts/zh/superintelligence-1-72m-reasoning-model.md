---
title: "Superintelligence 1：72.9M 参数、2048 上下文、GSM8K 19%，「比它大 2400 倍」的对手是 GPT-3（2026 年 12 月）"
pubDatetime: 2026-12-26T18:20:00Z
modDatetime: 2026-12-26T18:20:00Z
description: "2026 年 12 月 22 日冒出一个叫 Superintelligence-1 的仓库：72.9M 参数、2048 token 上下文，README 拉着 GPT-3 175B 比分数。我们读了它的 config、权重文件和训练数据表：数字到底说明了什么，微调数据里有什么，以及为什么 73M 模型的榜单分数不是重点。"
tags: [open-weights, tiny-models, reasoning, huggingface, benchmarks]
draft: false
ogImage: "../../../assets/images/blog/superintelligence-1-72m-reasoning-model-cover.png"
---

![Hugging Face 上的 plasmova/Superintelligence-1 模型卡：72.9M 参数、F32、Apache-2.0、176 次下载，以及一张 GSM8K 柱状图](../../../assets/images/blog/superintelligence-1-72m-reasoning-model-cover.png)

*Hugging Face 模型卡，2026-12-27：176 次下载、0 个赞，一张 GSM8K 柱状图里这个 72.9M 的模型排在最上面。截图：本站。*

一个叫 `CyberTofue/Superintelligence-1` 的仓库创建于 **2026 年 12 月 22 日**，离这篇稿子只有五天。到 12 月 27 日凌晨，它已有 **125 个 star、75 次提交、两个 release**，最新标签 `v1.1.0`。一句话简介写着：*"72.9M SOTA frontier reasoning language model."*

名字很用力，README 也是。副标题宣称它「在数学与科学推理上超过比它大 **2400 倍**的十亿级模型」，并且「树立了 100M 以下的推理 SOTA」。

还是精确一点，看看盒子里到底装了什么。

![GitHub 仓库页 CyberTofue/Superintelligence-1：125 star、75 次提交、最新 release v1.1.0](../../../assets/images/blog/superintelligence-1-72m-reasoning-model-2.png)

*2026-12-27 02:20 CST 的仓库页：125 star、75 次提交、两个 release。截图：本站。*

## 文件里写了什么

Hugging Face 仓库（`plasmova/Superintelligence-1`）是 Apache-2.0，最后修改于 2026-12-26，**176 次下载、0 个赞**。它的 `model.safetensors` 是 F32、**291,646,188 字节**，也就是每个参数 4 字节下的 72.9M 参数——这个头条数字对得上。

config 小到一屏读完：

| 字段 | 值 |
| :--- | :--- |
| 参数量 | 72.9M（F32） |
| 隐藏层 / 层数 | 512 / 20 |
| 注意力 | 8 个头、2 个 KV 头，滑动窗口 1,024，每 4 层一次全局注意力 |
| 前馈 | 1,408 |
| 词表 | 32,064——分词器借自 `microsoft/Phi-3-mini-4k-instruct` |
| 上下文 | **2,048 token**（max positions） |
| 架构 | `ReasoningLMForCausalLM`，自带自定义代码（`trust_remote_code`） |

2,048 这个数字要记住。一篇 1,500 词的英文提示大约就是 2,000 个 token，剩下的才轮得到回答。

## 分数（自报）

| 基准 | Superintelligence 1 | 它在表里列的对照 |
| :--- | ---: | :--- |
| GSM8K | 18.95%（8 次投票 23.58%） | MobileLLM-R1 140M 16.3%、GPT-3 175B 15.6%、Qwen1.5 0.5B 12.2%、SmolLM2 360M 7.4%、TinyLlama 1.1B 1.4% |
| MATH-500 | 4.00%（maj@8 7.20%） | Llama-2 13B 3.9%、PaLM 8B 1.5% |
| ARC-Challenge | 27.30% | BLOOM 1.7B 26.9%、Pythia 1B 26.5% |
| ARC-Easy | 47.52% | OPT-350M 44.0% |
| SciQ | 79.40% | OPT-125M 75.1% |
| WinoGrande | 50.91% | BLOOM 560M 50.4% |
| HellaSwag | 31.79% | OPT-125M 31.3% |
| PIQA | 58.71% | Pythia 70M 53.2% |

每一行在 Hugging Face 上都标着 **self-reported（自报）**，`model-index` 里写着 `"verified": false`。目前没有第三方复现。

## 「大 2400 倍」是跟谁比

2,400 × 72.9M 正好是 175B——对照的是 **2020 年的 GPT-3 175B** 在 GSM8K 上的 15.6%。头条那句话的对手就是它，外加 LaMDA 137B（14.3%）、LLaMA-1 13B（17.8%）、Llama-2 7B（14.6%）和 Gemma 1 2B（17.7%）。2026 年赢一个训练数据里根本没有这个榜单的 2020 年模型，门槛不高。

它自己表里的现代小模型也不怎么给面子：Gemma 3 270M 在这里是 1.4%，SmolLM2 135M 1.4%，SmolLM2 360M 7.4%。表里唯一像样的 200M 以下推理对手是 MobileLLM-R1 140M（16.3%），Superintelligence 1 领先它 2.6 个百分点——这是一个真实但很窄的宣称。至于 10 亿参数以下最该出现的 2025 年代基线 Qwen3-0.6B，表里没有。

## 训练流程里有什么

README 的训练部分意外地坦白，它改变了上面那张表的读法：

> **Supervised Fine-Tuning**: concise-CoT and multi-turn chat distillation (OpenMathInstruct-2, MetaMathQA, GSM8K, Hendrycks MATH, SciQ, OpenCodeReasoning, AI2 ARC, plus Llama-Nemotron Chat and SmolTalk2)

GSM8K、Hendrycks MATH、SciQ、AI2 ARC 就是它报告的四个基准。训练集和测试集在技术上当然是分开的，但一个 73M 的模型，用 20B token 预训练、又在 GSM8K / MetaMathQA 上做过显式 SFT，再去考同一族数据——18.95% 应当读作「它学会了这个格式、偶尔能凑出正确的那条链」，而不是一次推理能力测量。

## 那它还有看点吗

把名字去掉，有四件事值得看。72.9M 做到 **18.95% GSM8K**，比大它好几倍的 TinyLlama 1.1B 和 Gemma 3 270M 的 1.4% 高出一大截——就算扣掉数据重叠，这个差距也不是零。训练栈是完整且写出来的：20B token 预训练、SFT、一轮推理 RL（SAPO/Dr. GRPO/DAPO），然后 README 说 v1.1.0 的「polish」轮又加了 +1.44% GSM8K pass@1。推理深度可以用 system prompt 切（`none`/`low`/`medium`/`high`），输出带 `<think>` 块。另外有 GGUF 量化（F16、Q8_0、Q4_K_M），还有一个自定义 vLLM 插件，它的 README 已经在提「Superintelligence 1 through 4」。

它同时**自带建模代码**——`trust_remote_code` 会加载一个 20KB 的 `modeling_reasoning_lm.py`——所以请像对待任何你没审计过的仓库那样对待它。

## 不下载也想试小模型

Superintelligence 1 没上任何托管 API；模型卡的 Inference Providers 下面写着「This model isn't deployed」。如果你想用 OpenAI 兼容的 key 直接玩小模型、而不是克隆仓库，本站一直在测的这个中转站 12 月 27 日有 **188 个模型 ID**，其中包括 `qwen3-0.6b`、`qwen3-4b`、`gpt-oss-20b`，官方价 8 折、$5 起充。

但真要在本地跑 Superintelligence 1，请先看上下文：2,048 个 token 装不下一段 system prompt 加一个问题——只够一个问题。

## 参考来源

- [Hugging Face — plasmova/Superintelligence-1](https://huggingface.co/plasmova/Superintelligence-1)（config.json、model-index、模型卡；2026-12-27 读取）
- [GitHub — CyberTofue/Superintelligence-1](https://github.com/CyberTofue/Superintelligence-1)（README、releases；2026-12-27 为 125 star、75 次提交）
- [Superintelligence-1 GGUF](https://huggingface.co/plasmova/Superintelligence-1-GGUF)
- `https://api.poixe.com/v1/models` — 2026-12-27 共 188 个模型 ID
- [poixe.com/pricing](https://poixe.com/pricing) — 官方价 8 折、$5 起充
