---
title: "英伟达开源 Dory2.0 4B：52 层里 24 层循环算 1–4 遍，AIME25 从 74.8 涨到 94.6（2026 年 12 月）"
pubDatetime: 2026-12-25T03:10:00Z
modDatetime: 2026-12-25T03:10:00Z
description: "英伟达 Nemotron Labs 于 2026 年 12 月 22 日开源 Dory2.0 4B（OpenMDW-1.1）：52 层里有 24 层按请求循环 1–4 遍，参数不变、算力可调。AIME25 从 74.8 升到 94.6，SWE-bench Verified 47.1 升到 65.5，输出 token 少 34–44%。数字怎么看、vLLM 为什么还在分支上、以及为什么下载最多的是 GGUF。"
tags: [open-weights, model-release, nvidia, reasoning]
draft: false
ogImage: "../../../assets/images/blog/nvidia-dory-2-0-4b-looped-cover.png"
---

![Hugging Face 上的 nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-BF16 模型卡，Dory 标志与 4B 参数摘要表](../../../assets/images/blog/nvidia-dory-2-0-4b-looped-cover.png)

*2026-12-25 的模型卡：210 个赞、上月 1,970 次下载，4B 参数，OpenMDW-1.1。*

「小模型多想一会儿就能更准」是今年每个小模型发布都会说的话。英伟达 Nemotron Labs 于 **2026 年 12 月 22 日**放出的 Dory2.0 4B，把这件事做成了机械结构：整个模型一共 **52 个独立的层**——14 层输入块、24 层循环块、14 层输出块——中间那 24 层在**每次请求里被执行 1 到 4 遍**。参数还是 4B，每多循环一次，每个 token 就多走 24 层。

权重已经在 Hugging Face 上，有 BF16、NVFP4 和 GGUF 三种格式，许可证是 OpenMDW-1.1。方法来自 10 月挂出的论文《One Model to Loop Them All: Elastic Latent Recurrence for Language Models》（arXiv 2610.12582）。

![Dory2.0 架构图：token embedding、14 层输入块、循环 k 次的 24 层共享块、14 层输出块、LM head](../../../assets/images/blog/nvidia-dory-2-0-4b-looped-2.png)

*官方架构图（模型卡，2026-12-25）：52 个独立层，24 层循环块每一遍复用同一套权重，每一遍都会加入循环条件 `c_i` 和输入块输出 `h_in`。*

## 每一遍循环到底变了什么

循环块不是简单重复：每一遍都会拿到一个表示「这是第几遍」的条件向量 `c_i`，并把输入块的输出 `h_in` 再加回状态。四遍循环时，一个 token 实际经过 14 + 96 + 14 = 124 层计算，但没有多加载任何权重。循环次数是请求级参数（`n_recurrent_loops`），同一个 checkpoint 就能覆盖整条「精度—算力」曲线。

成本那一侧和分数一样重要。英伟达报的是：相比只循环一遍，两遍、三遍、四遍循环时输出 token 分别**少 34%、42%、44%**（跨基准平均，数学和 Agent 类任务约少 50%）。单位解出任务成本在**两遍时 13 个基准里有 10 个**低于单遍，SciCode、GDPval、Terminal-Bench 2.1 直接降了一半以上；四遍时仍有 6 个更低。

支撑这套计费的两个推理技巧：**末轮 KV 缓存**（每个循环注意力层只留一份缓存、每遍覆盖，四遍循环时 KV 显存仍是一遍的水平，而不是默认的 2.5 倍），以及**自投机解码**（同一个 checkpoint 用一遍循环起草、用目标循环数校验）。

## 基准表：厂商数据，每档只跑一次

下表全部是英伟达的数字，统一 harness（NeMo Gym / NeMo Evaluator SDK），每个设置单次运行。对照模型也是英伟达自己挑的：Qwen3.5 4B、Qwen3.5 9B、Gemma4 12B、Gemma4 26B-A4B、Qwen3.6 35B-A3B。

| 基准 | K=1 | K=2 | K=3 | K=4 | Qwen3.5 4B | Gemma4 26B-A4B | Qwen3.6 35B-A3B |
|---|---:|---:|---:|---:|---:|---:|---:|
| AIME25 | 74.8 | 91.4 | 93.2 | **94.6** | 78.3 | 88.5 | 92.0 |
| AIME26 | 72.8 | 89.6 | 91.4 | **93.4** | 80.9 | 87.0 | 92.1 |
| IMO-AnswerBench | 59.2 | 76.6 | 81.4 | **82.8** | 65.5 | 76.0 | 80.4 |
| GPQA | 65.7 | 72.5 | 74.6 | 75.6 | 77.7 | 80.4 | 85.4 |
| τ³-Banking | 10.7 | 18.4 | 20.0 | **19.7** | 5.0 | 13.7 | 9.5 |
| AA-LCR（长上下文） | 57.0 | 69.2 | 72.2 | **73.0** | 64.7 | 64.6 | 68.5 |
| SWE-bench Verified | 47.1 | 61.5 | 64.1 | 65.5 | 54.7 | 57.5 | 69.9 |
| LiveCodeBench v6 | 57.8 | 72.8 | 76.0 | 77.4 | 56.7 | 79.9 | 79.3 |
| Terminal-Bench 2.1 | 14.5 | 25.8 | 30.8 | 30.1 | 14.9 | 35.1 | 43.4 |
| SciCode | 20.3 | 32.4 | 35.2 | 35.2 | 25.8 | 40.3 | 37.2 |
| GDPval（Elo） | 651 | 878 | 941 | 943 | 424 | 752 | 987 |
| HLE | 8.5 | 13.7 | 15.7 | 15.8 | 11.3 | 17.8 | 19.2 |

读法是：四遍循环时，Dory2.0-4B 在模型卡点名的那 5 项里是六个模型中最高（τ³-Banking、AIME25、AIME26、IMO-AnswerBench、AA-LCR），但在编程、终端 Agent、GPQA、HLE 上输给总参数量好几倍的对手。和同量级开源模型比就很清楚了：K=4 时对 Qwen3.5 4B 是 12 项赢 11 项（只有 GPQA 输），对 Gemma4 12B 同样 12 项赢 11 项（SciCode 输）。表里跨度最大的一步是从一遍到两遍——大半收益在第二遍就拿到了。

## 怎么跑：vLLM 还在分支上

模型卡自己写得很直白：**vLLM 对 Dory2.0 的支持还在 review 中**（vllm-project/vllm#69214），所以现在装的是 fork 分支，不是官方 release：

```bash
VLLM_USE_PRECOMPILED=1 VLLM_PRECOMPILED_WHEEL_COMMIT=0b5a44fe08c86883a71223ec2920865ca5c1a227 \
  pip install "git+https://github.com/fladhak/vllm.git@dory2-rebase-20261103"
```

起服务时把循环数写进 `--hf-overrides`，上下文 256K 是验证过的：

```bash
vllm serve nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-BF16 --dtype bfloat16 \
  --max-model-len 262144 \
  --hf-overrides '{"n_recurrent_loops": 4, "recurrent_kv_cache_mode": "per_loop"}' \
  --speculative-config '{"method": "loop_draft", "num_speculative_tokens": 3, "draft_loops": 1}' \
  --enable-prefix-caching --reasoning-parser nemotron_v3 --tool-call-parser qwen3_coder
```

GGUF 有专门的 `llama.cpp-dory` 构建（Apple Silicon 和 CUDA 都给命令），用 `--override-kv "dory2.num_loops=int:2"` 调循环数。下载量也说明了大家怎么用：2026-12-25 查，BF16 仓库 210 赞、上月 1,970 次下载，NVFP4 仓库 46 赞、951 次下载，而 GGUF 仓库是 **283 赞、26,381 次下载**——真被人拉走的是笔记本版。

英伟达自己的建议是**默认两遍循环**，省算力时用一遍，要 Agent 精度时用四遍。这和表一致：第二遍买到绝大部分收益，第三、第四遍买的是最后两分 AIME 和更短的输出。

## 看待那个标题数字的反面视角

- **全是厂商单次自测**：模型卡写明单次运行、英伟达自己的 harness、英伟达自己挑的基准。94.6 目前没有第三方复现，而且 Dory2.0 属于「静悄悄」发布——只有权重和研究页，没有发布博客也没有托管 API，看的人本来就不多。
- **循环让每个 token 更慢，不只是更短**：四遍循环一个 token 最多走 124 层。厂商那套「单位任务成本更低」的算术前提是你被 token 数卡住；交互式场景的延迟可能反向变化。
- **两遍不等于四遍**：AIME25 的 94.6 是 K=4 那一列。榜单上引用的数字可能是最好的一列，不是默认档。
- **只支持英文**，上下文 256K，许可是 **OpenMDW-1.1** 而不是 Apache 2.0——进产品前先看条款。
- **没有托管 API 也没有价格**：现阶段这是纯权重发布，GPU 得自己租。

Poixe AI 目前上架 188 个模型（2026-12-25 查），其中没有 Dory 也没有 Nemotron-Labs 系列，所以真正有意义的对照是 Poixe 上 0.8 折的小模型每百万 token 多少钱：

| 模型 | Poixe 0.8 折 输入 / 输出 | 说明 |
|---|---|---|
| `qwen3-4b` | $0.032 / $0.128 | 最近的托管同尺寸 |
| `qwen3-8b` | $0.064 / $0.216 | |
| `qwen3-30b-a3b` | $0.08 / $0.328 | 30B MoE，激活 3B |

在这个价位上，托管 4B 模型便宜到让 Dory2.0 更像一个研究样本——它干净地证明了「深度可以是每次请求拨一档的旋钮」——而不是「更便宜地拿到一个 4B 回答」的手段。

## 参考来源

- Hugging Face 模型卡 `nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-BF16`（架构、发布日期、基准表、许可、部署说明），2026-12-25 取：https://huggingface.co/nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-BF16
- Hugging Face API 记录（BF16 / GGUF / NVFP4 三个仓库的点赞、下载、创建时间），2026-12-25 查：https://huggingface.co/api/models/nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-BF16 · https://huggingface.co/api/models/nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-GGUF · https://huggingface.co/api/models/nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-NVFP4
- 模型卡里的官方图片（架构图、基准表）：https://huggingface.co/nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-BF16/blob/main/dory_arch_overview.png
- NVIDIA Nemotron Labs 研究页《Dory2.0 4B: A Looped Language Model That Teaches Itself》：https://research.nvidia.com/labs/nemotron/dory2.0/
- 论文《One Model to Loop Them All: Elastic Latent Recurrence for Language Models》（arXiv:2610.12582，2026-10-08）：https://arxiv.org/abs/2610.12582
- vLLM 支持 PR（2026-12-25 仍在 review）：https://github.com/vllm-project/vllm/pull/69214
- Poixe AI 模型列表（188 个 ID）与 `price_v2` 价格数据（0.8 折），2026-12-25 查：https://api.poixe.com/v1/models · https://poixe.com/pricing
