---
title: "中国电信开源 Xing4.1-Flash：8192 张昇腾 910C 训出 285B MoE，SWE-Bench ProMax 65.6，原生 1M 上下文（2026-12-30）"
pubDatetime: 2026-12-30T21:15:00Z
modDatetime: 2026-12-30T21:15:00Z
description: "2026 年 12 月 30 日 Hugging Face 上出现 XingChen-AGI/Xing4.1-Flash：Apache 2.0、285B 总参数 / 17B 激活、原生 1M 上下文、MLA + DSA + IndexShare，用 MindSpore 在 8192 张昇腾 910C 上训练。规格、模型卡评测表（SWE-Bench ProMax 65.6）、8×80GB 怎么跑起来，以及现在走 API 要多少钱。"
tags: [china-telecom, open-weights, ascend, agentic-coding, model-release]
draft: false
ogImage: "../../../assets/images/blog/xing4-1-flash-open-weights-cover.png"
---

![Hugging Face 上 XingChen-AGI/Xing4.1-Flash 模型卡，2026-12-31 截图：8192 张昇腾 910C + MindSpore，285B 总参 / 17B 激活，原生 1M 上下文](../../../assets/images/blog/xing4-1-flash-open-weights-cover.png)

*Hugging Face 模型卡，2026-12-31 截图：285B 总参 / 17B 激活，8192 张昇腾 910C 训练。*

中国电信人工智能科技 **12 月 30 日**在 Hugging Face 上放出了 **Xing4.1-Flash**——没有发布会，只有 `XingChen-AGI` 组织下一个 07:27 UTC 出现的仓库，白天慢慢把模型卡填完。它是一个 **285B 总参、每 token 激活 17B 的稀疏 MoE**，面向智能体编程和长程 Agent 任务，**原生 1M 上下文**，**Apache 2.0** 权重；比跑分更值得看的一句话是：它用 **8192 张华为昇腾 910C 芯片**加国产 **MindSpore** 框架训练。

按 Hugging Face API 的数字（2026-12-31 读取），仓库文件共 **572.3 GB**，safetensors 元数据里参数合计 2861 亿（模型卡写 285B）。仓库提供的是从 MindSpore 原生格式转换来的 PyTorch safetensors，可直接用 Transformers、SGLang、vLLM 加载。

## 规格（来自模型卡）

| 项目 | 值 |
| :--- | :--- |
| 研发方 | 中电信人工智能科技（北京）有限公司 |
| 许可 | Apache 2.0 |
| 架构 | 稀疏 MoE：285B 总参 / 17B 激活；45 层、Hidden Size 4096、Dense FFN 18432 |
| 注意力 | MLA + DeepSeek Sparse Attention（DSA）+ IndexShare（每 4 层共享一组 Top-K 索引，Indexer 执行次数减少 75%） |
| 上下文 | 原生 1M tokens |
| 训练 | 8192 张昇腾 910C + MindSpore；面向芯片做软硬件协同设计（矮胖型布局、「超节点内分片、超节点间复制」并行） |
| 词表 | 面向 Agent 与 Coding 定制：Agent 场景 token 压缩率 +16%，Coding 场景 +23% |
| 格式 | MindSpore（原生）+ PyTorch safetensors（仓库提供） |
| 能力 | 思考模式开/关（不分档）、结构化输出、函数调用（OpenAI 兼容接口） |

模型卡写明它在 Codex、OpenCode、Pi、Claude Code、WorkBuddy 等多个 Agent Harness 下做过适配测试。

## 模型卡评测表（厂商自测，注意脚注）

三列分别是 Xing4.1-Flash、DeepSeek-V4.1-Flash-1017、GLM-5.3；带 † 的分数引自 Artificial Analysis，其余是内部评测。

| 基准 | Xing4.1-Flash | DeepSeek-V4.1-Flash-1017 | GLM-5.3 |
| :--- | ---: | ---: | ---: |
| Terminal-Bench 4.1（AA） | 50 † | 32.3 † | 40.9 † |
| Terminal-Bench-Science 0.1（AA） | 32 † | 13.8 † | 9.5 † |
| SWE-Bench ProMax | 65.6 | 45 | 61.8 |
| SWE-Bench Science | 56.3 | 30 | 42.9 |
| CyberGym | 89.8 | 84.8 | 82.8 |
| BlenderWorld | 57.39 | 61.9 | 46.87 |
| MMLU-Pro | 86.8 | 87.8 | 88 |
| IMOAnswerBench-Verified | 94 | 95.25 | 75.25 |

引用这些数字前先看脚注：SWE-Bench ProMax 用 `mini-swe-agent 2.4.6`、200K 上下文、300 轮；SWE-Bench Science 用 `OpenCode 1.14.50`、512K 上下文、单题 2 小时；Active-SWE 用 Claude Code 2.1.318；多行由其他模型判分（gpt-5.4、gpt-6.1-sol、Claude Opus 5.5）。只有 5 行带 †，所以**大部分是自测成绩**，不是独立榜单。MMLU-Pro 和 BlenderWorld 上它也落后于两个对比模型。

放到 Terminal-Bench 4.1 上看得更清楚：50 分距离领先者还差很远——第三方追踪站 2026-12-30 的快照里，Claude Code 配 Claude Opus 5.6 是 70.3%，Codex 配 GPT-6.3 Astra 是 68.18%。它卖的是权重免费和国产硬件，不是 SOTA。

![Xing4.1-Flash 模型卡里的评测表，2026-12-31 截图](../../../assets/images/blog/xing4-1-flash-open-weights-2.png)

*模型卡的评测表，2026-12-31 截图。只有带 † 的行来自 Artificial Analysis，其余为内部评测。*

## 怎么跑起来

Hugging Face 的 Inference Providers 一栏写着「This model isn't deployed」，官方没有附带托管推理。自部署是文档给的路线：

- **vLLM**：官方 out-of-tree 插件 `XingChen-AGI/xing4-vllm-plugin`；启动参数里带 `--tensor-parallel-size 8 --trust-remote-code --reasoning-parser xing4_0 --tool-call-parser xing4_0`。
- **SGLang**：PR #63234（2026-12-30），需基于该 PR 源码编译；`--tp-size 8 --reasoning-parser xing4_0 --tool-call-parser xing4_0`。
- **昇腾 NPU**：按 Preview 仓库教程走 vLLM-Ascend。

模型卡提示 BF16 精度下光权重就要约 **8×80 GB** 显存（TP=8），上下文拉长还要相应加资源。服务起来后是 OpenAI 兼容接口 `http://localhost:8000/v1`，模型名 `Xing4.1-Flash`。推荐采样：Agent / Code 用 temperature 0.8、top_p 0.95、repetition_penalty 1.05；Reasoning 用 1.0 / 0.95 / 1.05；General 用 0.6 / 0.95 / 1.05。

## API 现在要多少钱？

模型卡链到中国电信天翼 AI 开放平台，但卡里**没有列每 token 价格**；截至 2026-12-31 我们也没找到 `Xing4.1-Flash` 的公开价目。它同样**不在 Poixe AI 的模型清单里**：`https://api.poixe.com/v1/models` 当天返回 188 个 ID，没有 Xing / TeleChat 系列。

如果你现在就想用 API key 调一个开源编程模型，Poixe 清单上是这几个，按 8.0 折后的价格为：

| Poixe 模型 ID | 官方原价（入 / 出，每 1M） | 8.0 折（入 / 出） |
| :--- | :--- | :--- |
| `deepseek-v4-flash` | $0.30 / $1.20 | $0.24 / $0.96 |
| `qwen3-coder-480b-a35b-instruct` | $0.82 / $3.28 | $0.66 / $2.62 |
| `kimi-k2.7-code` | $0.96 / $3.97 | $0.77 / $3.18 |
| `kimi-k3` | $2.94 / $14.71 | $2.35 / $11.77 |

（数字来自 2026-12-31 的 `price_v2` 与 `/v1/models`；Base URL `https://api.poixe.com/v1`，$5 起充。）

## 几个要注意的点

- **许可是 Apache 2.0，免责声明不是。** 模型卡要求不得用于危害国家安全、公共安全或「未经安全审查备案的互联网服务」——国产模型的常规措辞，但真要做公开产品前值得读一遍。
- **大部分跑分是自测。** SWE-Bench ProMax 的 65.6 在 Artificial Analysis 或第三方收录之前只能当厂商数字看。
- **训练硬件才是真正的新闻。** 8192 张昇腾 910C + MindSpore，加上针对「矩阵算力强、向量算力受限」做的架构协同设计，这部分竞争对手短期内抄不走；权重 Apache 2.0 是加分项，不是头条。
- **572 GB 不是笔记本模型。** 仓库里已经能看到 1 个量化分支，但主仓库没有第一方 INT4 或小尺寸版本。

## 参考来源

- [Hugging Face — XingChen-AGI/Xing4.1-Flash](https://huggingface.co/XingChen-AGI/Xing4.1-Flash)（模型卡中英文两版，2026-12-31 读取）
- [Hugging Face API — 模型元数据](https://huggingface.co/api/models/XingChen-AGI/Xing4.1-Flash)（572.3 GB 存储、safetensors 参数量；2026-12-31 读取）
- [arXiv:2611.22115 — TeleChat to Xing4: Advancing Frontier Agentic Models on Domestic Chips and Frameworks](https://huggingface.co/papers/2611.22115)（模型卡引用的技术报告）
- [arXiv:2603.12201 — IndexShare](https://arxiv.org/abs/2603.12201)（模型卡引用的跨层索引复用）
- [AIModelRace — agent updates](https://aimodelrace.com/agents/updates/)（2026-12-30 的 Terminal-Bench 4.1 榜单快照）
- [Poixe Docs — 模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing.md) 与 `https://api.poixe.com/v1/models`（188 个 ID）、`https://backend.poixe.com/api/tool/price_v2`（8.0 折），2026-12-31 读取
- [Poixe AI 价格页](https://poixe.com/pricing)
