---
title: "OpenFrogNano-4B 开源：Tiiny AI 把 4B 编程 Agent 的整套训练配方放出来了，纯 RL 拉到 SWE-bench Verified 61.33%（2026）"
pubDatetime: 2026-12-25T07:30:00Z
modDatetime: 2026-12-25T07:30:00Z
description: "微软 FrogNano-4B 只放了权重，Tiiny AI 的 OpenFrogNano-4B 放的是配方：三轮 RL 的 checkpoint、794 个合成 SWE 任务、TaskPilot 造题流水线和 RL 代码，全部 Apache-2.0。它把 Qwen3.5-4B 在 SWE-bench Verified 上从 40.73% 拉到 61.33%，花了 5,330 H20 GPU 小时——这篇讲清数字、坑，以及怎么跑。"
tags: [openfrognano, open-weights, coding-agent, reinforcement-learning, swe-bench]
draft: false
ogImage: "../../../assets/images/blog/openfrognano-4b-loop-rl-cover.png"
---

![OpenFrogNano-4B 官方 model card 里的 benchmark 总览图](../../../assets/images/blog/openfrognano-4b-loop-rl-cover.png)

*OpenFrogNano-4B 官方 model card 里的总览图：左栏 SWE-bench Pro V2，右栏 SWE-bench Verified 与更大模型的参考线。*

一个 40 亿参数的模型，本来不该跟 120B 的模型出现在同一张仓库级编程榜单上。Tiiny AI 的 **OpenFrogNano-4B** 偏要这么比：从 `Qwen/Qwen3.5-4B` 出发，**SWE-bench Verified 61.33%（avg@3）**、**SWE-bench Pro V2 51.61%**，基座分别是 40.73% 和 31.93%。论文（`arXiv:2612.14924`）12 月 9 日就挂出来了，12 月 24 日整套代码被 InfoQ 报道之后才真正传开——而容易被忽略的恰恰是「整套」这两个字。

## 到底开源了什么

微软的 [FrogNano](https://github.com/microsoft/FrogNano) 放的是权重，Tiiny 放的是配方。`Tiiny/OpenFrogNano-4B` 全部 Apache-2.0，包含：

- **三个连续的 checkpoint**：Round 0、Round 1、最终的 Round 2（`step 70`），RL 曲线能自己看，不用只信最后一个数；
- **794 个来自真实仓库的 Python 任务**，带隐藏测试补丁和评分元数据（`Tiiny/OpenFrogNano-Tasks`），覆盖 412 个仓库；
- **TaskPilot**，造题流水线：为每个任务生成 issue 描述、参考补丁和隐藏测试；
- **RL 代码**（`OpenFrogNano-RL`），改自 NVIDIA 的 MOLT-RL / OpenRLHF，以及**执行运行时**（`OpenFrogNano-Hermes`），改自 Nous Research 的 Hermes Agent，用来在 Docker 里跑多轮 rollout。

训练规模小到可以逐项审视：三轮合计 370 个优化步，端到端 5,330 H20 GPU 小时，没有 SFT，也没有从更强教师模型蒸馏。Round 0 和 Round 1 是 64K 上下文、75 轮上限；Round 2 放开到 96K、150 轮。算法是 DPPO 配 GRPO 式优势估计，每步 32 个 prompt × 8 条 rollout，Adam 固定 lr 1e-6，BF16 计算 + FP32 主权重，视觉编码器冻结。

## 数字，以及 harness 那个星号

SWE-bench Verified（500 题，每题三次无种子尝试）：

| Checkpoint | RL 轮数 | 任务数 | 步数 | avg@3 |
|---|---:|---:|---:|---:|
| `Qwen/Qwen3.5-4B`（基座） | 0 | — | — | 40.73% |
| OpenFrogNano-4B Round 0 | 1 | 194 | 120（step 100） | 51.41% |
| OpenFrogNano-4B Round 1 | 2 | 累计 494 | 200（step 200） | 57.61% |
| **OpenFrogNano-4B Round 2** | **3** | **累计 794** | **121（step 70）** | **61.33%** |

![Hugging Face model card 里的 SWE-bench Verified 表格，2026-12-25 截图](../../../assets/images/blog/openfrognano-4b-loop-rl-2.png)

*model card 上的 SWE-bench Verified 表格（含参考行），2026-12-25 截图。*

再看它主打的对比：SWE-bench Pro V2（642 题 × 3 = 1,926 次 rollout），`microsoft/FrogNano-4B-2609` 在 Tiiny 的 harness 下是 **49.22%**，OpenFrogNano-4B 是 **51.61%**——5 轮、约 1,500 个任务对 3 轮、794 个任务。但微软自己报的是 Verified 上 **61.5%**，那是它原生 Leaf harness 下的成绩，同一个基座在那边只有 39.4%；换成 Tiiny 的 harness 去跑 FrogNano，只有 **57.98%**。同一个模型，光评测脚手架就能差出 3.5 个百分点。这个圈子的头条数字，都得连 harness 一起看。

横向参考：`gpt-oss-120b` 官方卡 62.4%，Qwen3.5-35B-A3B 69.2%，Qwen3.5-27B 72.4%。4B 做到 61.33% 是个漂亮的结果，但别当成 120B 杀手。

## 值得抄进笔记的几条坑

- **自己跑的分（vendor-reported）**。评测是 Tiiny 自己跑的，`--network none` 的 Docker 沙箱、Qwen3.5 原生 tool-calling 格式、131,072 上下文、8,192 token/轮、最多 150 轮、temperature 0.6；794 个训练任务里有 5 个（0.6%）和 SWE-bench Verified 共享两个仓库。还没有独立盲测。
- **截断算 0 分**。Verified 上有 3.8% 的 rollout 被截断；「截断严格零奖励」同时也是他们把截断率压下去的手段。
- **基座是图文模型**。`Qwen3.5-4B` 本身带图像编码器，这次冻结没动，也没测多模态任务。它是个文本 + 工具调用的编程 Agent。
- **61.33% 是 harness 调出来的**。Qwen3.5 的 tool-calling 模板 + 沙箱，才是这个分数的前提。你自己的仓库不会长得像 SWE-bench。

## 怎么跑，以及托管 API 帮不上忙的地方

启动就一条命令，抄自 model card：

```bash
vllm serve Tiiny/OpenFrogNano-4B \
  --dtype bfloat16 \
  --max-model-len 131072
```

Hugging Face 标的是 5B 参数、BF16/F32（含视觉编码器），BF16 权重约 10GB，加 KV cache 之前就是这个数——一张 24GB 卡是现实的门槛。过去一个月 1,850 次下载，说明上手的人在变多。`SGLang` 和 `Transformers` 的用法 card 里都有。

还有一句通过 API 中转站看到这篇文章的人需要知道的实话：Poixe 上现在租不到 OpenFrogNano-4B。2026-12-25 查 `api.poixe.com/v1/models` 共 188 个模型，没有 Qwen3.5 系列，最接近的 4B 是上一代 `qwen3-4b`，同一起跑线附近最接近的分数是 `gpt-oss-120b`（官方卡 62.4%）。如果坚持走托管 API，该拿这一行比：

| Poixe 上的模型 id | 官方价（输入 / 输出，每百万 token） | Poixe 8 折后 |
|---|---|---:|
| `gpt-oss-120b` | $0.15 / $0.60 | $0.12 / $0.48 |
| `qwen3-coder-480b-a35b-instruct` | $0.82 / $3.28 | $0.656 / $2.624 |
| `qwen3-4b` | $0.04 / $0.16 | $0.032 / $0.128 |
| `qwen3-8b` | $0.08 / $0.27 | $0.064 / $0.216 |

Poixe 5 美元起充、按官方价 8 折计费；上面价格是 2026-12-25 从 `backend.poixe.com/api/tool/price_v2` 读的快照。4B 权重本身不要钱，跑它要花的是 GPU 小时，这也正是这次开源的意义。想省事用托管的小模型，`qwen3-4b` 每百万 token 几美分；想要 61% 的 SWE-bench 成绩，那就得下 10GB。

## 参考来源

- [Hugging Face — Tiiny/OpenFrogNano-4B](https://huggingface.co/Tiiny/OpenFrogNano-4B)：model card、benchmark 表、训练配方、vLLM/SGLang/Transformers 快速上手（月下载 1,850、12 个 like、最后修改 2026-12-07）
- [Hugging Face — 数据集 Tiiny/OpenFrogNano-Tasks](https://huggingface.co/datasets/Tiiny/OpenFrogNano-Tasks)：794 个任务，含隐藏测试补丁与评分元数据
- [arXiv:2612.14924 — OpenFrogNano: Training 4B Coding Agents via Loop RL](https://arxiv.org/abs/2612.14924)：2026-12-09 提交；评测协议、消融、仓库重叠审计
- GitHub：[OpenFrogNano-RL](https://github.com/Tiiny-AI/OpenFrogNano-RL) · [OpenFrogNano-SDK](https://github.com/Tiiny-AI/OpenFrogNano-SDK) · [OpenFrogNano-TaskPilot](https://github.com/Tiiny-AI/OpenFrogNano-TaskPilot) · [OpenFrogNano-Hermes](https://github.com/Tiiny-AI/OpenFrogNano-Hermes)：Apache-2.0（Hermes 运行时含 MIT 与 Apache-2.0 上游代码）
- [github.com/microsoft/FrogNano](https://github.com/microsoft/FrogNano)：只放权重的那个参考版本
- [InfoQ — OpenFrogNano-4B is a tiny coding agent built using Loop RL](https://infoq.com/news/2026/12/openfrognano-4b-coding-agent)，2026-12-24
- Poixe AI：[模型列表](https://api.poixe.com/v1/models) · [价格页](https://poixe.com/pricing)：188 个模型、8 折与各渠道报价，2026-12-25 核对
- 本站相关：[同一周开源的另一个模型 Sage-NCP-Preview-9B](/blog/posts/zh/sage-ncp-preview-9b/)
