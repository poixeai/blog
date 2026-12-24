---
title: "APUS Reflex4-10M 开源：1000 万 Token 记忆、单卡 96GB 起步，还有一个不写思维链的决策头（2026 年 12 月）"
pubDatetime: 2026-12-25T02:20:00Z
modDatetime: 2026-12-25T02:20:00Z
description: "APUS 于 2026 年 12 月 21 日把 Reflex4-10M 以 Apache 2.0 开源：Qwen4-35B-A3B 微调，加了一个 6400 万参数的决策头、六槽位潜循环，以及把 1M 原生窗口撑到 10M 文本 Token 的 NVMe KV 分层存储。规格、硬件账、基准差距和 10M 背后的四个前提。"
tags: [open-source, long-context, local-llm, decision-model]
draft: false
ogImage: "../../../assets/images/blog/reflex4-10m-cover.png"
---

![APUS Reflex4 10M 官方头图：Decide Faster. Think Deeper. Remember Longer.](../../../assets/images/blog/reflex4-10m-cover.png)

*图：Hugging Face 模型卡里的官方头图。*

APUS AI Lab 在 2026-12-21 把 Reflex4-10M 挂上 Hugging Face，Apache 2.0 许可，权重和推理运行时打在一个包里。它不是新预训练：底座是阿里的 Qwen4-35B-A3B（总参数 35B，每 Token 激活约 3B），改动集中在第 28–39 层加的决策投影、一个 6400 万参数的 Transformer 决策头、六槽位潜循环，以及所有全局注意力层上的稀疏记忆选择器。宣传语浓缩成图上一句话：不写思维链就能做决定，还能记住最多 1000 万 Token 的文本。

有意思的是，模型卡把「哪些地方不成立」写得异常清楚。

## 它实际能做五件事

| 能力 | 机制 | 你能得到什么 |
|---|---|---|
| 通用生成 | 共享多模态主干 | 正常对话、文档问答、写代码 |
| 即时决策 | 6400 万参数决策头 | 一次前向给出选项概率，不生成思维链 Token |
| 潜循环推理 | 六槽位潜循环，T1/T2/T3 三档深度 | 回头重看证据重新打分，仍然不生成思维链 Token |
| 多模态决策 | 共享决策模块 | 给文本、一张截图或六帧有序画面打分 |
| 可扩展记忆 | APUS-HASA 检索 + APUS-FlashKV 分层 | 最多 1000 万 Token 文本上下文的证据检索 |

决策这条路径是最不一样的地方：不是先生成理由再给答案，而是读取上下文后直接输出每个选项的校准概率。深度 2 和 3 会借助六个请求内的记忆槽位回看证据、更新分数；服务默认深度 3，但模型卡自己提醒——多跑几遍可能把对的答案改错，所以留了 `depth=1` 做即时打分。

## 10M 这个数有四个前提

1. **原生窗口是 1M。** 后面那 900 万 Token 来自 APUS-FlashKV：prefill 阶段把原始 BF16 KV 块写到 NVMe，读取先查内存缓存，缺的再从 SSD 取。满长度时大约 200 GiB 的 KV 数据不用全塞进显存——代价是 245 GiB 本地 NVMe 暂存盘，外加 256 GB 以上主机内存。
2. **只吃文本，而且每次请求都是新上下文。** 模型卡写明 10M 容量适用于文档问答和长决策，检索质量取决于文档和任务。
3. **短生成的上限低得多。** 短生成与原生决策默认 8,192 Token，可调到 65,536。
4. **OpenAI 兼容的推理后端只到 1M。** `vllm` 和 `sglang` 提供 `/v1/chat/completions`（APUS-HASA HotSwap，默认 131,072 Token，`APUS_CONTEXT` 可配到 1,048,576）；决策头、潜循环和 1M→10M 的 NVMe 卸载只在 `unified` 运行时里。独立的 APUS-FlashKV-Engine（完整 1M–10M 服务，带 continuous batching、prefix caching 和 tool calling）目前只是路线图。

## 硬件的账

| 项目 | 要求 |
|---|---|
| 显卡 | 单张 NVIDIA 卡，96 GB 显存起（RTX PRO 6000 96 GB；官方验证配置为 H200 141 GB） |
| 主机内存 | 128 GB+（要跑 10M 上下文建议 256 GB+） |
| 显存占用 | unified 模式下约 65–70 GiB 权重；约 38 GiB 的 PLE 表留在主机内存 |
| 磁盘 | 权重约 115 GB；满长度请求另需 245 GiB NVMe 暂存 |
| 系统 / 环境 | Linux x86-64、Python 3.12、`uv`、Hugging Face CLI |

这是工作站和服务器级别的模型。模型卡还建议下载后先用 `sha256sum` 校验约 115 GB 的分片——也算是对部署成本的坦白提示。

## 基准：平均分只高一点，输的项直接写出来

![APUS Reflex4-10M 官方长上下文基准图：六项测试与等权平均](../../../assets/images/blog/reflex4-10m-2.png)

*图：官方模型卡上的长上下文基准图，厂商自测，631 道锁定题目。*

| 基准 | Reflex4-10M | Qwen4-35B-A3B | Qwen3.8-27B |
|---|---|---|---|
| AA-LCR（长推理） | **81.0** | 77.0 | 80.0 |
| MRCR v2（1M 多针） | **63.6** | 62.1 | 58.9 |
| LongBench-Pro | **67.0** | 66.0 | 65.2 |
| RULER-13 | 82.7 | 83.1 | **87.1** |
| LongMemEval | 81.1 | **83.3** | 73.3 |
| BEAM-1M | 44.2 | **45.4** | 45.0 |
| 六项等权平均 | **69.9** | 69.5 | 68.3 |

平均只比它微调前的 Qwen4 底座高 0.43 分，六项里还输了三项。真正对应训练目标的是那组成对评测：AutomationBench 1.5 任务通过率 90.0 对 80.0，Terminal-Bench 2.0 打成 87.5 平手，LiveCodeBench v6 74.3 对 73.7，AA-Briefcase 128K 63.5 对 60.3；HealthBench Pro 反而低（63.6 对 64.7），DeepSWE v1.1 也低（60.2 对 61.8）。全部是厂商自己用同一套 `xhigh 128K` 协议、和未改动的底座 1:1 对跑，没有第三方复现。

所以实话是：价值在决策头和 NVMe 记忆这套机制，不是一个新能力档位。要更强的长上下文分数，底座基本是同一个模型。

## 想试的话

```bash
hf download apus-ailab/APUS-Reflex4-10M --local-dir ./APUS-Reflex4-10M
cd ./APUS-Reflex4-10M
sha256sum -c --quiet SHA256SUMS
bash quickstart.sh doctor
bash quickstart.sh run --install
bash quickstart.sh check unified --wait 900 --depth 1
```

要 OpenAI 兼容服务而不是 unified 运行时，就跑 `bash quickstart.sh run vllm --install`，服务在 8000 端口。2026-12-25 查 Poixe AI 的 `/v1/models`（188 个 ID）里还没有 `apus` 或 `reflex4` 条目，所以现在只能自托管，或者等托管端点。想先找同门 Qwen 模型做对比，Poixe 上有 `qwen3-235b-a22b`、`qwen3-coder-480b-a35b-instruct` 这类，按官方价 8 折计费。

查的时候仓库是 21 个 like、186 次下载——对一个「得有 96GB 显卡才用得出意义」的模型来说，确实还早。

## 参考来源

- APUS-Reflex4-10M 模型卡（架构、限制、硬件、基准表）：https://huggingface.co/apus-ailab/APUS-Reflex4-10M（2026-12-25 访问）
- Hugging Face 模型元数据（`createdAt` 2026-12-21、license apache-2.0、下载与 like 数）：https://huggingface.co/api/models/apus-ailab/APUS-Reflex4-10M（2026-12-25 访问）
- AI.info，APUS releases Reflex4 with up to 10 million tokens of text memory（2026-12-24）：https://ai.info/news/apus-reflex4-10m-open-source-model
- Pandaily，APUS Releases and Open-Sources Reflex 4 Decision Model With Up to 10 Million Token Context（2026-12-22）：https://pandaily.com/apus-reflex-4-decision-model-open-source-10-million-token-context
- Poixe AI `GET https://api.poixe.com/v1/models` → 188 个 ID，无 apus/reflex4 条目；Qwen 模型 ID 2026-12-25 核对
- Poixe AI 文档，模型价格与 8 折示例：https://docs.poixe.com/cn/docs/models-pricing/pricing.md（2026-12-25 访问）
