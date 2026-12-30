---
title: "蚂蚁 inclusionAI 开源 LLaDA3.0-Air-Preview：125B 视觉语言模型，块扩散起草 + 自回归一次验证，端到端加速 3.27 倍"
pubDatetime: 2026-12-30T19:25:00Z
modDatetime: 2026-12-30T19:25:00Z
description: "inclusionAI 12 月 30 日在 Hugging Face 发布 LLaDA3.0-Air-Preview（MIT）：125B MoE 视觉语言模型，基于 Ling-3.2-Air，用自投机解码——块扩散并行起草、一次自回归整段验证，不需要单独的草稿模型。官方口径：通用任务端到端加速 3.27 倍、Terminal-Bench 2.1 得 73.03、AIME 2026 得 93.33；但要 4 张 GPU、233 GiB 权重，目前没有托管 API。"
tags: [open-source, multimodal, diffusion, llm-inference, ant-group]
draft: false
ogImage: "../../../assets/images/blog/llada-3-0-air-preview-cover.png"
---

![inclusionAI 官方 LLaDA3.0 页面：标题、中文副标题与芯片热源反演演示卡片](../../../assets/images/blog/llada-3-0-air-preview-cover.png)

*inclusionAI 的官方模型页，2026-12-31 截图：「千亿参数级视觉语言模型 · 块扩散并行起草，自回归整段验证」。*

蚂蚁集团旗下 inclusionAI 于 2026 年 12 月 30 日 08:16 UTC 在 Hugging Face 发布了 **LLaDA3.0-Air-Preview**，MIT 许可。它是一个百亿参数级以上的视觉语言模型——safetensors 索引里数出来是 125B——基于 Ling-3.2-Air，一个 124B-A5.5B、混合注意力（KDA + Gated MLA）的 MoE，每 Token 激活约 55 亿参数。

和其他这个月开源的 VLM 不一样的地方在解码方式：没有单独的草稿模型，同一份权重自己起草、自己验证。

## Self-Spec：块扩散起草，一次自回归验证

LLaDA3.0-Air-Preview 训练时同时优化两个目标：下一个 Token 预测，以及掩码块重建。正是这一点让同一份权重既能一次生成一个 Token，也能整块并行生成。

- **块扩散（BD）** 并行提出若干个 Token；
- **一次自回归（AR）前向**验证整段草稿：起草者与验证者共用主干和输出头，没有额外模型要加载、训练或对齐；
- **BiKDA** 让 Token 在块内双向看上下文，块与块之间保持因果顺序；
- **SOLDIFF** 在训练时学会先揭示哪些被掩码的 Token；
- **修正头（correction head）** 用前面的草稿 Token 给后面的候选重新打分，不用再过一遍主干。

模型卡的架构图展示的是 top-1 验证，实际推荐的采样预设用的是拒绝采样。修正头只在 `temperature > 0` 且 `top_k = 20` 时启用，贪心解码、纯 AR 和单独跑 BD 都会绕过它。

![LLaDA3.0-Air-Preview 模型卡的简介段落与三条核心指标，2026-12-31 从 Hugging Face 截取](../../../assets/images/blog/llada-3-0-air-preview-2.png)

*模型卡自己的总结（2026-12-31 截图）：通用任务端到端 3.27×、智能体 2.44×、视觉语言 2.58×。*

## 加速比是拿什么比出来的

官方给的加速比是**和同一个 BF16 模型的自回归解码**比，不是和更小的模型比：

| 场景 | 基准数 | 解码阶段 | 端到端 |
| :--- | ---: | ---: | ---: |
| 通用 | 6 | 3.38× | 3.27× |
| 智能体 | 6 | 3.35× | 2.44× |
| 视觉语言 | 4 | 2.65× | 2.58× |

逐项数据里端到端从 2.18×（BFCL v4）到 3.86×（OlympiadBench）不等；另外在 6 个数学与代码基准的单请求测试中，端到端加速从 2.29×（LiveCodeBench v6）到 4.05×（MATH-500）。智能体那两列之间的差距就是诚实的地方：模型步快了 3.35 倍，但工具延迟没变，所以整段任务只快 2.44 倍。

## 基准分数

共 19 个基准：8 个通用、6 个智能体、5 个视觉语言。模型卡上的重点数字：

| 基准 | 分数 |
| :--- | ---: |
| AIME 2026 | 93.33 |
| GPQA Diamond | 86.11 |
| OlympiadBench | 87.41 |
| LiveCodeBench v6 | 79.52 |
| HLE（纯文本） | 27.34 |
| Terminal-Bench 2.1 | 73.03 |
| SWE-bench Pro | 51.98 |
| BrowseComp | 82.57 |
| BFCL v4 | 71.81 |
| MMMU-Pro Vision | 75.66 |
| OmniDocBench 1.5 | 90.82 |
| GDPval-AA v2.1 | 1496.90 |

都是厂商标数，且不同模型的测试设置并不一致。模型卡注明 SciCode 用 step-level 计分、SWE-bench Pro 用 Claude Code harness、AutomationBench v1.0.6 用 AA-partial 计分。

## 跑起来要什么

这不是笔记本上跑的模型。快照约 **233 GiB**，快速上手需要 **4 张支持 BF16 和 FlashAttention-3 的 GPU**、Linux，以及 SGLang 的 `asahi/llada3_moe` 分支。官方给的启动命令是四路张量并行、`--max-running-requests 1`、`--llada3-fast self-spec`，也就是说这套预设**一次只服务一个活跃请求**——单请求速度和吞吐量在这是两个问题。

- **上下文**：原生 262,144 Token；默认命令在关闭 YaRN 时只服务到 73,728。加 4× YaRN 覆盖可到 1,048,576（输入输出合计），但模型卡写明接近 100 万 Token 时的多模态准确度还没验证。
- **默认参数**：chat template 默认开 thinking；推荐的 thinking 预设是 `temperature=1.0`、`top_p=0.95`、`top_k=20`。贪心或 `top_k=1` 会关掉修正头。
- **观测**：`usage.tpf` 报告每次前向生成的 Token 数（含起草与验证）。
- **模态**：image-text-to-text，中英文；`--disable-llada3-vision` 可切纯文本。

## 坑

- **这是 Preview。** 据 OrcaRouter 的记录，Hugging Face 仓库在上传 6 小时后（14:20 UTC）还在被编辑。其他实验室的预览版在转正前改过权重。
- **没有托管 API。** 截至 2026 年 12 月 31 日，`api.poixe.com/v1/models` 的 188 个模型 ID 里没有任何 LLaDA 模型，所以今天你在中转上还调不到它，只能自建或等。
- **速度和能力是分开测的。** 模型卡的限制一节自己说，加速比随工作负载、硬件和服务配置变化，并提醒视觉任务里的小标签、单位和计算要复核。
- **4 卡、单请求**是文档给的配置。任何吞吐说法都得换一套服务方案，而模型卡并没有给。
- **块扩散不是新东西**——两天前同一系列刚发了 LLaDA3.0-Live 全双工语音模型，Air-Preview 是这条线的视觉语言分支。

## 参考来源

- [Hugging Face：inclusionAI/LLaDA3.0-Air-Preview](https://huggingface.co/inclusionAI/LLaDA3.0-Air-Preview)（模型卡与 README，2026-12-31 读取；仓库创建于 2026-12-30 08:16 UTC，MIT）
- [inclusionAI 官方 LLaDA3.0 页面](https://www.inclusion-ai.org/LLaDA3.0)（架构与自投机解码说明）
- [SGLang LLaDA3 预设（asahi/llada3_moe 分支）](https://github.com/AsaHIXx/sglang/blob/d3506c46fcf6362205f06a840058de0072a613b7/examples/llada3/README.md)
- [OrcaRouter：LLaDA3.0-Air-Preview: Ant's Open VLM With 3.27x Speedup](https://www.orcarouter.ai/blog/llada-3-0-air-preview-release)（仓库元数据、参数量、编辑时间）
- [alfw.ai：LLaDA3.0-Air: 3.27× Speedup, Four-GPU Serving Setup](https://alfw.ai/article/llada30-air-preview-124b-self-spec-233gib)（加速比口径与单请求预设）
- `https://api.poixe.com/v1/models`，2026-12-31 读取（188 个 ID，无 LLaDA 模型）
- [poixe.com/pricing](https://poixe.com/pricing)
