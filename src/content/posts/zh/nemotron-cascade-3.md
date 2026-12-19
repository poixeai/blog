---
title: "英伟达开源 Nemotron-Labs Cascade-3：30B 总参只激活 3B，Terminal Bench 2.1 追平 Qwen4（2026 年 12 月）"
pubDatetime: 2026-12-19T08:45:00Z
modDatetime: 2026-12-19T08:45:00Z
description: "英伟达 12 月 18 日开源 Nemotron-Labs Cascade-3-30B-A3B：MoE、3B 激活、100 万上下文、OpenMDW 1.1 许可；附 Qwen4 35B-A3B 对比表格、架构参数和 vLLM 启动命令。"
tags: [nvidia, nemotron, open-weights, coding-agent]
draft: false
ogImage: "../../../assets/images/blog/nemotron-cascade-3-cover.png"
---

![Nemotron-Labs Cascade-3 模型卡上的基准测试图](../../../assets/images/blog/nemotron-cascade-3-cover.png)

*NVIDIA 模型卡里的对比图（2026-12-18）：青绿色为 Cascade-3，对手是 Qwen3.6 35B-A3B、Qwen3.8 27B、Qwen4 35B-A3B、Inkling 2 Mini 和 Muse Glimmer-30B。*

英伟达的 Nemotron 实验室在 2026 年 12 月 18 日又放出一个开源编程模型：**Nemotron-Labs Cascade-3-30B-A3B**。总参数约 300 亿的 MoE，每个 token 只激活约 30 亿，从 Cascade-2 同一个基座继续后训练，以 OpenMDW 1.1 协议在 Hugging Face 放出权重。

它想解决的场景很单一：Agent 写代码。英伟达说这次建了近一百万个环境和任务，覆盖软件工程、终端操作、前端编码、网络安全和 3D 创作，再用 Cascade RL 和多域 on-policy 蒸馏（MOPD）训练。技术报告还在"即将发布"的状态，所以下面的数字全部来自模型卡和研究页。

![Hugging Face 上的 Nemotron-Labs Cascade-3-30B-A3B 页面（2026-12-19 截图）](../../../assets/images/blog/nemotron-cascade-3-2.png)

*Hugging Face 模型页（2026-12-19 截图）：OpenMDW 1.1 协议，Safetensors 显示 32B 参数，有 8 个量化版本，111 个赞。*

## 基准测试：赢在哪些项，输在哪些项

下面全部是英伟达自测数字，取自 2026-12-18 发布的模型卡。

| 基准 | Cascade-3 30B-A3B | Qwen3.6 35B-A3B | Qwen4 35B-A3B | Muse Glimmer-30B |
|---|---|---|---|---|
| SWE Verified | 75.7 | 73.4 | — | 76.0 |
| SWE Pro V1 | 59.4 | 49.5 | — | 51.2 |
| SWE Multilingual | 73.1 | 67.2 | — | 66.9 |
| DeepSWE v1.1 | 55.4 | — | 61.8 | — |
| Terminal Bench 2.1 | 85.3 | 44.9 | 85.7 | 51.7 |
| Terminal Bench 4.0 | 19.1 | 0 | 19.9 | — |
| Terminal Bench 4.1 | 18.5 | 0 | 21.2 | — |
| NL2Repo | 55.6 | 29.4 | 51.7 | — |
| CyberGym | 74.5 | 38.5 | — | — |
| GPQA-Diamond | 84.8 | 86.0 | — | 83.5 |
| HLE（不带工具） | 15.4 | 21.4 | — | 22.0 |

看表要仔细，别只看标题。Cascade-3 在 Terminal Bench 2.1 上和 Qwen4 35B-A3B 基本打平（85.3 对 85.7），比同体量的 Qwen3.6 35B-A3B 在大多数项目上明显领先；但它**输给** Qwen4 的地方不少：DeepSWE v1.1 是 55.4 对 61.8，Terminal Bench 4.0 是 19.1 对 19.9，4.1 是 18.5 对 21.2；不带工具的 HLE 也落后于 Qwen3.6 和 Muse Glimmer（15.4 对 21.4、22.0）；SWE Verified 低于 Muse Glimmer-30B，GPQA-Diamond 低于 Qwen3.8 27B（89.2）。英伟达说的"best-in-class"指的是 3B 激活这一档，不是每一列都第一。

表里的"—"不是失败，是对方厂商没公布该项成绩，模型卡统一用短横线标出。

## 这些分数是怎么跑出来的

模型卡公开了评测设置，这点比分数本身更值得看：

- SWE 类基准：`mini-swe-agent 2.1.0`，temperature 1.0，top_p 0.95。
- 终端类基准：`mini-swe-agent 2.4.6` 和 Claude Code 2.1.332，采样参数同上。
- 模型卡写明 Cascade-3 支持 mini-swe-agent、Claude Code、OpenCode 和 OpenHands 四种执行框架。

这些都是厂商自测，目前没有第三方复现；卡片自己也标注了不同模型使用的测试框架并不相同（Meta 的 SWE-Bench Pro 用原始 731 题，Qwen 用修正版题集）。所以跨厂商那几列只能当参考方向。

## 架构参数

| 项目 | 数值 |
|---|---|
| 架构 | `NemotronHForCausalLM`（`nemotron_h`） |
| 总参数 | 31,577,937,344（约 30B） |
| 激活参数 | 约 3B |
| 层数 | 52 层：23 层 Mamba、23 层 MoE、6 层注意力 |
| 隐藏维度 | 2,688 |
| 路由专家 | 128 个，每 token 选 6 个 |
| 共享专家 | 1 个 |
| 注意力头 / KV 头 | 32 / 2 |
| 词表 | 131,072 |
| 配置上下文上限 | 1,048,576 token |

混合结构——以 Mamba 和 MoE 为主，只有 6 层完整注意力——是为了把长上下文下的 KV cache 压小。注意 1,048,576 是配置上限，不等于模型在百万 token 长度下质量不掉；英伟达没有公布长上下文衰减数据。

## 怎么跑起来

模型卡的快速开始是 vLLM 0.25.1 以上、单卡服务，带 `--max-model-len 1048576`，并从仓库里下 `nano_v3` 推理内容解析器。核心命令：

```shell
MODEL_ID=nvidia/Nemotron-Labs-Cascade-3-30B-A3B
PARSER_PATH=$(hf download "$MODEL_ID" scripts/nano_v3_reasoning_parser.py)
vllm serve "$MODEL_ID" \
  --served-model-name nemotron-cascade-3 \
  --port 8000 --tensor-parallel-size 1 --dtype bfloat16 \
  --max-model-len 1048576 \
  --reasoning-parser nano_v3 --reasoning-parser-plugin "$PARSER_PATH" \
  --enable-auto-tool-choice --tool-call-parser qwen3_coder \
  --trust-remote-code
```

启动后在 `http://localhost:8000/v1` 暴露 OpenAI 兼容端点，凡是能改 Base URL 的 Agent（Codex CLI、OpenCode，或走兼容网关的 Claude Code）都能直接指过去。对话模板默认开思考模式，传 `enable_thinking=False` 得到空的推理块。

硬件要说实话：英伟达列出的测试硬件是 Hopper（1–8 张 H100 或 H200）和 Blackwell（GB200）。BF16 下光权重就约 63 GB（31.6B 参数 × 2 字节，还没算 KV cache），这不是笔记本模型——模型卡另列了量化版本，Hugging Face 的模型树里有 8 个量化版本，但官方测试配置都是数据中心卡。另外 Poixe 上暂时没有它：2026-12-19 查 `/v1/models`（185 个 ID）里没有 nemotron 条目，没有 H100 的话只能先找托管推理服务商。

## 值得关注的点

3B 激活参数做到和 35B 级开源 MoE 接近的终端与 SWE 成绩，说明"开源小模型"和"闭源前沿"在 Agent 编程上的差距确实在缩小。问题也和以前一样：评测依赖框架、成绩是自测、技术报告还没出。对本来就在 H100 上跑 vLLM 的团队来说，这是一个成本很低、值得拿自己业务题测一测的候选，而且英伟达把评测框架都点名了，测试可以复现。

## 参考来源

- NVIDIA Nemotron Labs，Nemotron-Labs Cascade-3（2026-12-18 发布）：https://research.nvidia.com/labs/nemotron/nemotron-cascade-3/
- Hugging Face 模型卡（基准表、架构参数、vLLM 启动命令）：https://huggingface.co/nvidia/Nemotron-Labs-Cascade-3-30B-A3B
- OpenMDW License Agreement 1.1：https://openmdw.ai/license/1-1/
- Poixe AI 模型列表（2026-12-19 查询，185 个 ID）：https://api.poixe.com/v1/models · 文档：https://docs.poixe.com/
