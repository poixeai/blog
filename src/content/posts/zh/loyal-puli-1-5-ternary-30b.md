---
title: "Loyal Puli 1.5 开源：30B 三值模型只剩 6.9 GB，Mac / 单卡 / vLLM 怎么跑，以及那份禁止接 Claude 的许可证（2026 年 12 月）"
pubDatetime: 2026-12-25T23:12:00Z
modDatetime: 2026-12-25T23:12:00Z
description: "Loyal Puli 1.5 是 Meta Muse Glimmer 1.5 30B 的三值（ternary）版本：27.85B 参数、6.98 GB 下载、131K 上下文，比 16 位的 55.74 GB 小 8 倍，七项测试平均保留 90%。含 Apple 芯片 MLX 跑法、单卡 CUDA 跑法、GGUF 与 vLLM 部署命令，以及 No Anthropic License 第 11 条明确禁止接入 Claude / Claude Code。"
tags: [open-weights, local-llm, ternary, quantization, gguf, vllm]
draft: false
ogImage: "../../../assets/images/blog/loyal-puli-1-5-ternary-cover.png"
---

![Loyal Puli 1.5 官方模型卡封面：6.9 GB 对比 55.7 GB，以及与 Muse Glimmer 1.5 30B、初代 Puli 的测试对比表](../../../assets/images/blog/loyal-puli-1-5-ternary-cover.png)

*Loyal 官方模型卡封面：6.9 GB 的三值版对上 55.7 GB 的 16 位基座，右侧是七项测试的保留率。*

Loyal AI 在 **2026 年 12 月 24 日**发布 **Loyal Puli 1.5**（Hugging Face 仓库创建时间为当天 12:33 UTC）。它是 Meta **Muse Glimmer 1.5 30B** 的**三值（ternary）**转换版：27.85B 参数，磁盘占用 **6.98 GB**（16 位是 55.74 GB），上下文 131,072 token，架构不变、体积小 8 倍。

模型卡写得很不客气：七项测试平均保留完整版 **90%**；而许可证里那几条英文，让它成了本周唯一不能合法接进 Claude Code 的模型。

## 三值到底存了什么

几乎所有权重按 **-1、0、+1** 存。三值化覆盖 52 层的 query、attention output、attention gate 和三个 MLP 投影；KV 投影保持 4 bit，输出头 4 bit，词嵌入 3 bit。

| 组成 | 存储形式 | Puli 1.5 | 16 位时 |
|---|---|---:|---:|
| 312 个 attention / MLP 投影，24.99B 权重 | 三值 | 5.59 GB | 49.97 GB |
| Key / Value 投影 | 4-bit | 0.10 GB | 0.35 GB |
| 输出头 | 4-bit | 0.71 GB | 2.69 GB |
| 词嵌入 | 3-bit | 0.55 GB | 2.69 GB |
| 归一化权重、tokenizer、loader | BF16 + 文本 | 0.03 GB | 0.03 GB |
| **合计** | | **6.98 GB** | **55.74 GB** |

每 128 个权重配一个对数 scale 和八个 2 bit 增益，每个矩阵都存在旋转基下。所以它不是普通的 int2 量化：文件格式叫 `glimmer-ternary-v1`，只有仓库里自带的 loader 能读。基座的视觉部分被砍掉，Puli 1.5 纯文本。

## 测试：6.9 GB 在哪里掉分

Loyal 用同一套 harness、同样的提示词和随机种子分别跑 16 位基座和 Puli 1.5，每个回答都允许跑到 64K token。

| 能力 | 测试 | Muse Glimmer 1.5 30B | 初代 Puli | Puli 1.5 | 保留 |
|---|---|---:|---:|---:|---:|
| 一次多工具调用 | Underdog Tool Bench | 92.0 | 64.0 | 91.0 | 99% |
| 工具调用 | Underdog Bench | 91.7 | 78.3 | 87.5 | 95% |
| 指令遵循 | IFEval | 93.7 | 84.3 | 88.2 | 94% |
| 解决用户问题 | τ²-bench v0.2.0 | 91.0 | 80.6 | 82.4 | 91% |
| 写代码 | HumanEval+ | 93.9 | 76.2 | 82.9 | 88% |
| 长文本推理 | MuSR | 79.4 | 61.8 | 65.5 | 83% |
| 完成任务 | τ³-bench v1.0.1 | 81.8 | 62.0 | 66.3 | 81% |

规律很一致：**工具调用保得最好，推理和多步任务掉得最多。** HumanEval+ 从 93.9 掉到 82.9（164 题里过 136 题，完整版 154 题），τ³-bench 掉 15 分，τ²-bench 少解决 278 题里的 24 题。如果你的场景就是助手连着调几个工具，这笔交换划得来；要做长链条规划，那 8 倍的体积省得有代价。

## 怎么跑

### Mac（Apple 芯片）

```bash
hf download LoyalAI/Loyal-Puli-1.5-30B --local-dir Puli1.5
pip install mlx-lm
python Puli1.5/puli_mlx.py 'Answer in one sentence. Why does ice float?'
```

`puli_mlx.py` 在内存里把三值权重按每词 2 bit 存。Loyal 实测 M5 Max 上首 token 0.5 秒，163 token 提示词换来 94 token 回答、**54 token/s**，峰值内存 **9.6 GB**；在他们两个测试提示词上，贪心解码的输出与 16 位模型逐 token 一致。`--strength` 调推理强度，`--max-tokens` 限长度，`--file` 从文件读提示词；不调 `--temperature` 就永远取最高分 token。

### 单卡 CUDA 直接跑打包权重

```bash
python Puli1.5/chat.py 'Answer in one sentence. Why does ice float?' --strength low --max-tokens 512
```

需要 Python 3.11+、PyTorch、safetensors、Triton，以及支持 Muse Glimmer 1.5 的 Transformers（Loyal 在 H200 上用 PyTorch 2.14、Transformers 5.25.1、Triton 3.8 构建，GPU 峰值显存 **7.4 GB**）。`--strength` 取 `low`/`medium`/`high`/`xhigh`，默认 `low`；不给 `--max-tokens`，一次回答能吃到 131,072 上下文的剩余部分。加载前会按 `SHA256SUMS` 校验每个文件；输出陷入精确复读时会回退、禁掉引向重复的那个 token 再继续，修五次还不行就用固定种子按 top-32 采样重试一次；要求逐字重复的提示词跳过这个检查。

### GGUF 与 llama.cpp

另有仓库 `LoyalAI/Loyal-Puli-1.5-30B-GGUF`。三值的 **TQ1_G** 文件把打包权重压在 **7.6 GB**，要配合该仓库里的 patch 才能在 llama.cpp 跑；标准 GGUF 是未旋转的普通数值，体积 7.6–29.6 GB。

### 用 vLLM 起服务

```bash
pip install torch safetensors
python Puli1.5/unpack.py ./Puli1.5-bf16
vllm serve ./Puli1.5-bf16 \
  --served-model-name puli1.5 \
  --language-model-only \
  --max-model-len 131072 \
  --host 127.0.0.1
```

解包要在下载之外再留 **56 GB** 空闲磁盘，因为等于还原成 16 位。之后就是普通的 OpenAI 兼容端点 `http://127.0.0.1:8000/v1`，推理强度放在 `chat_template_kwargs` 里：

```bash
curl http://127.0.0.1:8000/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{"model":"puli1.5","messages":[{"role":"user","content":"为什么冰会浮？"}],
       "chat_template_kwargs":{"reasoning_effort":"low"}}'
```

`generation_config.json` 的默认值是 temperature 1.0、top-p 0.95、top-k 64，并且不传 `reasoning_effort` 时推理强度默认 `xhigh`。KV 缓存放不下就把 `--max-model-len` 调小。

![Hugging Face 上的 LoyalAI/Loyal-Puli-1.5-30B 页面：27.85B 参数、131K 上下文、三值权重，上月下载 853 次](../../../assets/images/blog/loyal-puli-1-5-ternary-2.png)

*Hugging Face 模型页，2026-12-26 查：27.85B 参数、131K 上下文、三值权重、纯文本，66 个 like，上月下载 853 次。*

## 另一半重点是许可证

Loyal 对权重的改动采用自定义的 **No Anthropic License v1.0（NAL）**，Meta 的基座仍是 Apache 2.0。第 11 条写得很直接：

- Anthropic 及其子公司**不得**使用、复制、修改或分发 Puli 1.5，也不得代 Anthropic 做这些事。
- 不得明知地将 Puli 1.5 与 Anthropic 产品整合进自动化流程、不得向 Anthropic 或其产品提供权重，也不得用 Puli 1.5 或其输出去训练、评测、改进它们。模型卡明确点名 **Claude 和 Claude Code**。
- 第 10 条另有署名要求：原始发布要显示「Powered by Loyal Puli 1.5 by Loyal」，改过权重要写「Based on Loyal Puli 1.5 by Loyal」并说明改动。

所以如果你的打算是「把它塞进走 Claude Code 或 Anthropic Messages 的编程 Agent 里」，许可证说不。模型卡给的路线是像上面 vLLM 那样挂在本地 OpenAI 兼容服务后面。

如果压根不想自己跑 30B：这类需求也可以交给托管网关——[Poixe AI](https://poixe.com/pricing) 一个 key 覆盖 188 个模型，官方价 8 折、$5 起充（数字来自 `api.poixe.com/v1/models`，2026-12-26 查），OpenAI 兼容、Responses、Anthropic 三种入口的写法都在 [docs.poixe.com](https://docs.poixe.com)。

**一句话：** Puli 1.5 是第一个真正能用的三值版本：6.9 GB、131K 上下文，多工具调用保住 99% 的分数，推理重的任务在 81–88% 之间，首日就有 Mac 跑法和 GGUF。接进任何碰 Anthropic 的工具前，先读第 11 条。

## 参考来源

- Loyal AI，Loyal Puli 1.5 模型卡（Hugging Face，创建于 2026-12-24 12:33 UTC）：https://huggingface.co/LoyalAI/Loyal-Puli-1.5-30B
- GGUF 仓库：https://huggingface.co/LoyalAI/Loyal-Puli-1.5-30B-GGUF
- 基座模型 Muse Glimmer 1.5 30B（Apache 2.0）：https://huggingface.co/meta-models/Muse-Glimmer-1.5-30B
- Loyal AI，Puli 1.5 模型概览：https://loyal.ai/puli1.5
- XERJ，"Loyal Puli 1.5 2026: 30B ternary model in 6.9 GB"（2026-12-24）：https://xerj.org/science/loyal-puli-1-5-ternary
- Poixe AI 价格页与文档（188 个模型、官方价 8 折、$5 起充；2026-12-26 查）：https://poixe.com/pricing · https://docs.poixe.com
