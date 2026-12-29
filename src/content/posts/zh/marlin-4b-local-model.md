---
title: "Marlin-4B 上手：2.6 GB 的本地小模型凭什么压过 24B，怎么用 Ollama 免费跑（2026 年 12 月）"
pubDatetime: 2026-12-29T18:15:00Z
modDatetime: 2026-12-29T18:15:00Z
description: "Simeron Technologies 12 月 29 日开源的 Marlin-4B，基于 Qwen3.5-4B，Q4_K_M 只有 2.6 GB，六项考试平均 66.0%，在 M4 Max 上跑到 114.9 tok/s。本文给 Ollama / llama.cpp 命令、评测表怎么读、官方说法里没提的部分，以及不想本地装的时候调 API 要多少钱。"
tags: [local-llm, open-weights, ollama, llama-cpp, model-release]
draft: false
ogImage: "../../../assets/images/blog/marlin-4b-local-model-cover.png"
---

![simeronAI/marlin 的 GitHub 仓库页，79 星，单次提交](../../../assets/images/blog/marlin-4b-local-model-cover.png)

*GitHub 上的 `simeronAI/marlin` 仓库，2026-12-30 截图：79 星、只有一个 commit、Apache-2.0。*

2.6 GB 的小模型分数压过 24B，这种标题在 Hacker News 上一次能挂一天。**Marlin-4B** 是 Simeron Technologies（Konstantinos Sarantinos 与 Gregory Sarantinos）12 月 29 日放出的模型，当天就冲上 HN 首页；仓库 12 月 24 日才建、Hugging Face 模型卡 12 月 29 日才传，论文是 [arXiv:2612.39723](https://arxiv.org/abs/2612.39723)。

一句话说清楚：能下、能在笔记本上跑、评测是自己报的，而它真正赢的是**单位分数上的速度**，不是总分第一。

## Marlin-4B 是什么

整个 Marlin 家族只围绕一个想法：*给 looped 语言模型加一套不带参数的循环 KV 记忆*。不堆层、不加 head，而是复用输入 embedding 表——前向跑完后把中间状态用 top-k soft decoding 加 RMS 匹配投影回 `E_in`，再作为 latent slot 写在 BOS token 后面。效果是模型在固定的思考预算（`B=512` 个 slot）内"想完"，然后直接给短答案，架构参数零增加。

Marlin-4B 基于 **Qwen3.5-4B** 训练，一共三个型号，除 Dory 版外都是 Apache-2.0：

| 模型 | 底座 | 4-bit 体积 | 官方数字 |
|---|---|---|---|
| Marlin-4B | Qwen3.5-4B | 2.6 GB（Q4_K_M） | 六项平均 66.0%，M4 Max 上 114.9 tok/s |
| Marlin-9B | Qwen3.5-9B | 5.3 GB | GPQA 62.1、HumanEval 90.8、GSM8K 93.2 |
| Marlin-4B-Dory | NVIDIA Dory 2.0-4B | 2.5 GB | 六项平均 61.1%，OpenMDW-1.1 许可 |

![Hugging Face 上的 Marlin-4B 模型卡，Apache-2.0 许可与 Qwen3.5-4B 底座](../../../assets/images/blog/marlin-4b-local-model-2.png)

*Hugging Face 的 SimeronAI/Marlin-4B 页面（2026-12-30 截图）：Apache-2.0、基于 Qwen/Qwen3.5-4B、GGUF 与 Safetensors 双格式，3 个 like，下载量还没统计出来。*

## 那张评测表要横着看

六项考试、zero-shot、贪心解码、`temperature=0.0`，原始 JSON 日志都放在仓库 `eval_results/` 里：

| 项目 | Marlin-4B | Gemma 3 12B | Qwen3.5-9B（原版） |
|---|---|---|---|
| GPQA Diamond | **54.0** | 35.4 | 49.5 |
| MATH-500 | 71.8 | 77.4 | **78.4** |
| HumanEval | 86.6 | 84.2 | **88.4** |
| MBPP | 77.8 | 80.9 | **82.1** |
| IFEval（prompt strict） | 78.4 | 80.6 | **81.9** |
| LiveCodeBench v6 | 27.4 | 25.1 | **32.6** |
| **六项平均** | 66.0 | 63.9 | **68.8** |
| 4-bit 体积 / 100 GB/s 下解码耗时 | **2.6 GB / 11.2 s** | 7.5 GB / 37.9 s | 5.3 GB / 40.8 s |

先看最后一列再复述标题：**原版 Qwen3.5-9B 六项平均其实是 68.8，比 Marlin-4B 的 66.0 高**，Qwen3-14B 也有 68.1。Marlin 赢的是解码时间（11.2 秒对 40.8 秒，约 3.6 倍）和 GPQA Diamond 这一项。"赢 11 个 3B–24B 开源模型"指的是它自己选的那批对手——Mistral Small 3.2 24B、Phi-4 14B、Gemma 3 12B、Qwen3-8B、Qwen3.5-4B 原版、Llama 3.1 8B——而且是六项平均，不是每一项。

还有一个容易被忽略的点：它是靠"少说话"换速度。模型卡写的可见输出只有 **5.0 个 token**（GPQA）和 8.4 个（MATH-500），原版 Qwen3.5-9B 是 1,656.5 和 979.9。

## 本地免费跑起来

一行（自带精简 system prompt、`temperature=0.0`）：

```bash
ollama run hf.co/SimeronAI/Marlin-4B --hidethinking
```

用 `llama.cpp` 想把作者那套加速全开上：

```bash
llama-cli -hf SimeronAI/Marlin-4B:Q4_K_M \
  -ngl 99 -c 16384 -fa on -ctk q8_0 -ctv q8_0 \
  --reasoning-format deepseek --reasoning-budget 512 \
  --spec-type ngram-simple --temp 0 \
  -sys "Think concisely and directly inside <think>. Give a clear final answer."
```

注意版本要求：Qwen3.5 的 GGUF 需要 **llama.cpp 1.2.0 以上**（build 13368+），否则会卡在融合后的 `ssm_beta_alpha` 张量上。另外还有 Hugging Face Space 在线 demo、作者说免费 T4 上约 60 tok/s 的 Colab 笔记本，GGUF 也能直接进 LM Studio 和 PocketPal。

## 官方说法里没提的部分

- **评测是自报的。** 基线给 `max_tokens=2048`，Marlin 用固定 `B=512` 的 slot 预算，跑的是作者自己的 harness。日志公开算是比大多数项目厚道，但目前没有任何第三方独立评测。
- **项目很新。** 仓库 2026-12-24 建、只有一个 commit、写作时 79 星（2026-12-30 查）；HF 上 3 个 like，下载量还是空的。
- **小模型调 API 也很便宜。** Poixe AI 上 `qwen3-4b` 官方价 $0.04 输入 / $0.16 输出每百万 token，8 折后 **$0.032 / $0.128**（2026-12-30 查 `price_v2`），`qwen3-8b` 是 $0.08 / $0.27。一百万字进去、一百万字出来，`qwen3-4b` 大约 **$0.16**；本地跑是免费，但按 115 tok/s 要跑约 2.4 小时。Marlin 真正卖的是隐私、离线、零边际成本，不是跟一个三分钱的小模型打价格战。

顺便确认过：Poixe 上没有 Marlin。2026-12-30 的 `/v1/models` 是 188 个 ID，既没有 Marlin，也没有任何 Qwen3.5 系列。

## 参考来源

- [simeronAI/marlin — GitHub](https://github.com/simeronAI/marlin)（星数、许可、快速上手，2026-12-30 读取）
- [Marlin-4B 模型卡 — Hugging Face](https://huggingface.co/SimeronAI/Marlin-4B)
- [Marlin: Recurrent KV Memory for Looped Language Models — arXiv:2612.39723](https://arxiv.org/abs/2612.39723)
- [Poixe AI 价格数据（`price_v2`）与 `/v1/models`，2026-12-30 查询](https://poixe.com/pricing)
