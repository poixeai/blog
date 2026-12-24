---
title: "GLM-5.4 权重正式开源：780GB MXFP8、许可门槛从 100 亿美元降到 10 亿，自己跑需要什么硬件"
pubDatetime: 2026-12-24T10:40:00Z
modDatetime: 2026-12-24T10:40:00Z
description: "Z.ai 在 12 月 23 日放出 GLM-5.4 权重：Hugging Face 上三个官方仓库（MXFP8 780GB、FP8 757GB、BF16 1.5TB），自定义 GLM-5.4 许可把「模型即服务」的收入门槛从 100 亿美元降到 10 亿美元，vLLM 官方配方仍要求 nightly 版本和 Blackwell / MI350X 硬件。"
tags: [glm-5-4, z-ai, open-weights, self-hosting, license]
draft: false
ogImage: "../../../assets/images/blog/glm-5-4-open-weights-cover.png"
---

![Hugging Face 上的 zai-org/GLM-5.4 模型页](../../../assets/images/blog/glm-5-4-open-weights-cover.png)

*Hugging Face 的 `zai-org/GLM-5.4` 模型页截图（2026-12-24 抓取）：754B 参数、`License: other`，当时 684 个赞、328 次下载。*

**12 月 23 日 15:49 UTC**，Z.ai 在 X 上发了两行话：「GLM-5.4 is now open-weight.」三周前这个模型已经进了自家 Coding Plan 和 API，当时官方说法是会「负责任地」开源，但没给日期；Amazon Bedrock 的模型卡还补了一句：在 GLM-5.4 的许可落到 Hugging Face 之前，沿用 GLM-5.3 的许可。

现在权重来了。这篇只讲三件事：Hugging Face 上到底有什么、许可怎么变、自己跑要什么条件——都以 2026 年 12 月 24 日抓到的官方仓库和 vLLM 配方为准。

## Hugging Face 上有什么

`zai-org` 名下三个官方仓库：

| 仓库 | 权重格式 | 磁盘占用 | 备注 |
|---|---|---|---|
| `zai-org/GLM-5.4` | 默认 MXFP8（`F8_E4M3`） | 780.3 GB（780,272,037,940 字节，282 个 safetensors 文件） | 官方推文里指向的就是这个 |
| `zai-org/GLM-5.4-FP8` | FP8 | 757.0 GB | 体积略小的变体 |
| `zai-org/GLM-5.4-BF16` | BF16 | 1.51 TB | 全精度，体积差不多翻倍 |

模型卡显示 **754B 参数**（含视觉编码器和 MTP 层）。`config.json` 里是 `glm_loop` 架构：**78 个解码层，拆成 26 层 prelude + 复跑两遍的 28 层 + 24 层 coda**（`loop_cycles: 2`），256 个路由专家、每个 token 取 8 个，上下文 1,048,576 token，注意力是 MLA + DSA 稀疏（循环层 top-k 2048）。Z.ai 的说法是用 106 次有效层遍历达到「2T–3T 参数模型」的水平，而不是继续堆参数。

早期热度看数字：12 月 24 日查主仓库是 684 个赞、328 次下载，官方发布推文 9,974 个赞。除了默认 MXFP8，Z.ai 还放了 FP8 和 BF16 两个仓库——开始下一份 1.5TB 之前先看清楚，别下错。

![Z.ai 随开源权重发布的 GLM-5.4 Loop Transformer 架构图](../../../assets/images/blog/glm-5-4-open-weights-2.jpg)

*Z.ai 随开源权重公告发布的官方架构图：Prelude（L1–26）、L27–54 共享权重跑两遍、Coda（L55–78），两次 Loop Pass 之间有 Damp Gate，逐层 KV 缓存在第二遍复用。*

## 许可：结构没变，门槛降了 10 倍

GLM-5.4 用自己的 **GLM-5.4 License**（Hugging Face 上标 `license: other`），不是 MIT 也不是 Apache。授权本身很宽：使用、复制、修改、微调、分发、售卖都行，只有一条对商业化有约束：

- 如果你或关联方**运营「模型即服务」业务**，且**任意连续 12 个月累计收入超过 10 亿美元**，在把权重或衍生作品用于商业用途之前，**须通过 Z.AI 的安全审查**。
- 同一条款在 **GLM-5.3** 里的阈值是 **100 亿美元**——GLM-5.4 把它降到了十分之一。
- 许可对「模型即服务」的定义是：让第三方对输入、参数或训练数据有实质性控制地使用推理或微调服务；明确**不包含**把模型能力嵌入功能的终端用户产品，也**不包含**单纯转发请求到别人托管的模型。

说人话：小团队拿它做产品基本不受影响；体量大的 API 转售方这次被收进了审查范围，而且门槛只有原来的十分之一。打算拿 GLM-5.4 给别人托管推理的，先读第 2 条再买卡。

## 自己跑：官方 vLLM 配方的前提

Z.ai 说权重支持 **SGLang、vLLM、TokenSpeed、Transformers** 四种框架。vLLM 配方页把要求写得最清楚：

- **目前没有任何 vLLM 正式版支持 GLM-5.4。** 要么 nightly 版（≥ 0.37.0），要么直接用官方镜像 `vllm/vllm-openai:glm54`（AMD 用 `vllm/vllm-openai-rocm:glm54`）。
- **显卡：** Blackwell 或 AMD Instinct MI350X / MI355X。780GB 的 MXFP8 权重刚好塞进一个 **4 卡 GB300 托盘（每卡 288GB，TP4）**、一台 **8 卡 B300 节点（TP8）**，或者一台 **8 卡 MI350X / MI355X 节点**（DP8 + EP8）。
- **KV 缓存：** Blackwell 上用 NVFP4（`--kv-cache-dtype nvfp4_ds_mla`），AMD 用 FP8 + AITER 稀疏 MLA 内核。
- **思考模式一直开着。** `reasoning_effort` 可选 `low` / `high` / `max`，默认 `max`。

配方里的最小启动命令：

```bash
vllm serve zai-org/GLM-5.4 \
  --tensor-parallel-size 4 \
  --attention-backend FLASHINFER_MLA_SPARSE \
  --kv-cache-dtype nvfp4_ds_mla \
  --kernel-config '{"sparse_indexer_topk_backend":"flashinfer_gvr2"}' \
  --tool-call-parser glm47 --enable-auto-tool-choice --reasoning-parser glm47
```

## 自建还是调 API：这笔账很多人不算

hosted 版 GLM-5.4 的价格没变：Z.ai API 每百万输入 **$1.40**、输出 **$4.40**、缓存命中 **$0.26**（Bedrock 全球档和 Mistral Cloud 同为这个价，逐条对比见[上一篇定价稿](https://poixeai.github.io/blog/posts/zh/glm-5-4-api-pricing/)）。折算下来 1K token 的 prompt 大约 **$0.0014**。

一篇博客里不会给出「一台 8 卡 B300 多少钱」，因为那不是零售价，而是集群配额。真实的对比不是「$1.40 vs 0」，而是「$1.40 vs 自己持有或租用 Blackwell 级算力，外加 nightly 版 vLLM、780GB 下载和一个 1M token 的 KV 预算」。除非负载稳定到能把卡跑满，第一天算下来 API 更便宜。

## 几个会踩到的坑

- **叫「开放权重」是准确的。** Z.ai 自己的措辞就是 open-weight；许可带收入门槛，不是 OSI 认证的开源。
- **下载量还在早期。** 上线头几小时 328 次下载，更多说明 780GB 有多大，而不是没人关注——684 个赞和推文 9,974 个赞是另一回事。
- **社区量化一小时就出来了。** Hugging Face 上已经有 GGUF、NVFP4、INT8 以及「abliterated / uncensored」的 GLM-5.4 衍生版本，创建时间集中在发布后 1–3 小时内。这些都不是 Z.ai 官方产物，跑分和许可得自己核。
- **Poixe 目前没有 GLM-5.4。** 12 月 24 日查 `GET https://api.poixe.com/v1/models`，188 个模型 ID 里没有 GLM。想要一个 Key、一张账单接 Claude、GPT、Gemini、DeepSeek、Qwen、Kimi 并享官方价 8 折，Poixe 覆盖的是这些；要用 GLM-5.4，就得去 Z.ai、Bedrock、Mistral Cloud，或者自己那台 GB300。

## 参考来源

- Z.ai 官方 X 帖 — "GLM-5.4 is now open-weight"（2026-12-23 15:49 UTC）：https://x.com/Zai_org/status/2135764857261838341
- Hugging Face — `zai-org/GLM-5.4` 模型卡、文件与统计（2026-12-24 获取）：https://huggingface.co/zai-org/GLM-5.4
- Hugging Face — `zai-org/GLM-5.4` 的 `config.json`（loop 架构、1M 上下文、MoE 配置）：https://huggingface.co/zai-org/GLM-5.4/blob/main/config.json
- Hugging Face — `GLM-5.4 License`（模型即服务条款、10 亿美元门槛）：https://huggingface.co/zai-org/GLM-5.4/blob/main/LICENSE
- Hugging Face — `zai-org/GLM-5.3` 许可（原 100 亿美元门槛，用于对比）：https://huggingface.co/zai-org/GLM-5.3/blob/main/LICENSE
- Hugging Face — `zai-org/GLM-5.4-FP8` 与 `zai-org/GLM-5.4-BF16` 仓库元数据：https://huggingface.co/zai-org/GLM-5.4-FP8 · https://huggingface.co/zai-org/GLM-5.4-BF16
- vLLM recipes — `zai-org/GLM-5.4` 部署配方（nightly 要求、硬件、启动参数）：https://recipes.vllm.ai/zai-org/GLM-5.4
- Z.ai 文档 — GLM-5.4 API 指南（$1.40/$4.40 定价）：https://docs.z.ai/guides/llm/GLM-5.4
- Poixe AI 博客 — GLM 5.4 API 价格对比（2026-12-21）：https://poixeai.github.io/blog/posts/zh/glm-5-4-api-pricing/
- Poixe AI — 模型列表，2026-12-24 实测 188 个 ID：https://api.poixe.com/v1/models
