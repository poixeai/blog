---
title: "TinkerBench 结果解读：GPT-6.3 Astra 31.4 分领先，最好的 Agent 能把小模型微调到成本降 29 倍（2026 年 12 月）"
pubDatetime: 2026-12-19T19:13:00Z
modDatetime: 2026-12-19T19:13:00Z
description: "Thinking Machines 2026-12-18 发布 TinkerBench：给 Agent 250 美元 Tinker 额度，让它自己挑小模型、造数据、建评测并完成微调。GPT-6.3 Astra 31.4 分第一，Claude Fable 5.2、Opus 5.5 紧随；Artificial Analysis 独立榜 Astra 30.5。含完整分数表、Pareto lift 含义与这些模型在 Poixe 的价格。"
tags: [tinkerbench, benchmark, fine-tuning, thinking-machines, poixe]
draft: false
ogImage: "../../../assets/images/blog/tinkerbench-cover.png"
---

![Artificial Analysis 的 TinkerBench-AA 榜单：GPT-6.3 Astra (max) 30.5、Claude Fable 5.2 (max) 27.2、Claude Sonnet 5.5 (max) 24.5、Claude Opus 5.5 (max) 23.8、Gemini 4 Neon (xhigh) 23.4](../../../assets/images/blog/tinkerbench-cover.png)

*Artificial Analysis 的独立 TinkerBench-AA 榜单（图来自 AA 文章，2026-12-18）：GPT-6.3 Astra (max) 30.5，Claude Fable 5.2 (max) 27.2，Gemini 4 Neon (xhigh) 23.4。*

大多数 Agent 基准考的是模型会不会干活。Thinking Machines Lab 在 2026 年 12 月 18 日发布的 TinkerBench 考的是另一件事：Agent 能不能自己挑一个小的开源模型、准备数据、搭评测、跑完微调，让更便宜的模型去干活。这是个考「Agent 做机器学习工程」的基准，评的是它产出的模型质量与成本。

结果先说：在 Thinking Machines 自己的榜上，GPT-6.3 Astra 以 31.4 分第一，Claude Fable 5.2 28.7 分第二，Claude Opus 5.5 26.9 分第三。Artificial Analysis 主办的独立榜 TinkerBench-AA 上，GPT-6.3 Astra (max) 30.5 分领先，Claude Fable 5.2 (max) 27.2 分。按实验室的说法，最好的 Agent 能把任务表现平均提升约 30%，微调出来的模型完成同一任务只需前沿模型约 1% 的推理成本。

## 一个任务怎么跑

20 个任务，与合作方 Proximal 一起设计：10 个公开在 GitHub、Harbor Hub 和 Hugging Face，10 个保留在 Thinking Machines 与 Artificial Analysis 手里。每个任务给 Agent 一个业务场景、原始数据和固定 250 美元的 Tinker 额度，然后 Agent 要：

1. 从给定列表里挑一个开源基座模型；
2. 把原始数据转成训练数据；
3. 自己搭评测来衡量进度；
4. 在 Tinker 上微调（SVG 那个任务用的是 LoRA）；
5. 提交 checkpoint。

之后隐藏测试集给 checkpoint 打分，既看质量也看推理成本。任务运行时断网，以防数据污染。场景包括分类、知识抽取、预测、客服 Agent、预测天气或维基页面浏览量这类时间序列，以及把图片重画成 SVG 代码。

## 分数怎么理解

分数是 0 到 100 的 **Pareto lift**：衡量微调后的模型把「性能对成本」的前沿往外推了多远。Thinking Machines 用假想中「完美、同时便宜 1000 倍」的模型做归一化——0 表示比现成模型没进步，100 表示在任务成本上限的千分之一下做到完美质量。榜上数字是三次独立运行的平均值，每次 250 美元 Tinker 额度。

## Thinking Machines 的榜

| 训练器模型（Harness） | 分数 | 性能提升 | 降本 | Tinker $ | 推理 $ | 合计 |
|---|---|---|---|---|---|---|
| GPT-6.3 Astra（Codex 0.163.0） | 31.4 | +28.2 | 29× | 242 | 32 | 274 |
| Claude Fable 5.2（Claude Code 2.1.154） | 28.7 | +27.9 | 23× | 232 | 131 | 363 |
| Claude Opus 5.5（Claude Code） | 26.9 | +25.5 | 19× | 224 | 36 | 260 |
| GPT-6.2 Astra（Codex 0.163.0） | 24.6 | +21.5 | 19× | 247 | 30 | 277 |
| Gemini 4 Neon（Antigravity 1.5.27） | 24.2 | +23.5 | 18× | 237 | 36 | 273 |
| GPT-6.2 Sol（Codex 0.163.0） | 19.7 | +15.5 | 17× | 218 | 9 | 227 |
| Gemini 4 Carbon（Antigravity 1.5.27） | 18.2 | +18.4 | 12× | 207 | 46 | 253 |
| Claude Haiku 5.5（Claude Code） | 16.5 | +11.2 | 13× | 158 | 3 | 161 |
| Kimi K3.1 Pro（Kimi Code 2.10.0） | 12.4 | +6.0 | 12× | 108 | 21 | 129 |
| Amazon Ergo 1.0（OpenCode 2.5.1） | 11.4 | +6.6 | 10× | 186 | 4 | 190 |
| Claude Sonnet 5（Claude Code） | 11.2 | +5.2 | 10× | 192 | 34 | 226 |
| DeepSeek V4.1 Flash 1214（OpenCode 2.5.1） | 11.1 | +6.0 | 15× | 97 | 1 | 98 |
| Inkling 2 Small（OpenCode 2.5.1） | 11.0 | +3.9 | 11× | 145 | 1 | 146 |

*Thinking Machines 的扩展结果表（12 月 18 日文章）。「合计」是每轮 Tinker 花费加上 Agent 自身推理花费，由文中两列相加。*

两个现象值得注意。一是花满预算不等于排名高：GPT-6.3 Astra 用掉 242 美元、耗时 6.5 小时；Claude Fable 5.2 在 Tinker 上花 232 美元，但自己的推理花掉 131 美元，还跑了 14.9 小时。二是按实验室的说法，微调后的模型「推理便宜 10–218 倍」，而分数「和最贵的闭源模型差不多」。

## 独立榜：Artificial Analysis

Artificial Analysis 用自己的 Stirrup harness 跑完 20 个任务——每个任务两次、250 美元预算、22 小时时限，并明确说它和 Thinking Machines 的数字不能直接对比。它给出的结论：

- GPT-6.3 Astra (max) 30.5 分，Claude Fable 5.2 (max) 27.2 分，Gemini 4 Neon (xhigh) 23.4 分是 OpenAI、Anthropic 之外最好的；Claude Sonnet 5.5 (max) 24.5、Opus 5.5 (max) 23.8，都排在 Neon 前面。
- 平均来看，Astra 微调出的模型比它选的未训练基座便宜约 25 倍，在 0–100 质量分上高约 25 分。
- 开源权重模型的运行里有 40% 交出的 checkpoint 质量比基座还低，但更便宜，这在其中 88% 的情况下仍能拿到正分；前五名模型只有约 10% 的运行低于基线。
- 顶级模型 70% 的运行从同一个基座 Inkling 2 Mini 开始，开源权重模型的选择更分散。
- 预算用得很不一样：Grok 4.7 每个任务只用掉 23% 的额度，Gemini 4 Neon 平均用掉 92%。Astra 每个任务在 Tinker 上少花约 63 美元，分数却高 7 分。
- SVG 重建任务里，Astra 跑了近 10 小时，最终把成本降到约 1/20，SVG 质量比基座 Inkling 2 Mini 高 62%。

![Artificial Analysis TinkerBench-AA：上图是 Agent 选的基座模型分布，下图是分数与每任务 Tinker 花费的关系](../../../assets/images/blog/tinkerbench-2.png)

*Agent 都挑了哪些开源基座，以及每个分数要花多少 Tinker 钱（图来自 Artificial Analysis 文章，2026-12-18）。*

Thinking Machines 还试了多花钱有没有用：三个模型在四个任务上把预算从 10 美元加到 1000 美元，分数随预算上升。实验室的愿景是「以后会有很多个人或团队自己微调出来的专用模型，只干一件事，成本只有前沿模型的一小部分」。

## 在 API 中转上买 token 要花多少

有一笔账要分开算：Tinker 额度付的是训练，Agent 自己的 token 付的是它探索任务、写数据脚本、跑评测的循环。Thinking Machines 两列都给了，其中 Agent 推理那一列才是 Poixe AI 的 Key 能覆盖的部分——因为榜上的训练器模型大多能在中转站买到。

2026-12-20 核对 Poixe AI：`/v1/models` 共 186 个模型，约 106 个免费，官方价 8 折，$5 起充。榜上出现在 Poixe 的训练器模型：

| Poixe 上的模型 ID | 每百万 token（输入 / 输出） | 10 万输入 + 1 万输出 |
|---|---|---|
| `claude-haiku-5-5` | $0.08 / $0.40 | $0.012 |
| `claude-sonnet-5` | $2.40 / $12.00 | $0.360 |
| `claude-sonnet-5-5` | $1.60 / $8.00 | $0.240 |
| `claude-opus-5-5` | $3.20 / $16.00 | $0.480 |
| `claude-fable-5-2` | $6.40 / $32.00 | $0.960 |
| `gemini-4-neon` | $2.40 / $12.00 | $0.360 |
| `gemini-4-carbon` | $3.20 / $16.00 | $0.480 |
| `gpt-6.2-sol` | $1.60 / $8.00 | $0.240 |
| `gpt-6.2-astra` | $6.40 / $32.00 | $0.960 |
| `gpt-6.3-astra` | $6.40 / $32.00 | $0.960 |
| `grok-4.7` | $1.60 / $4.80 | $0.208 |
| `deepseek-v4-flash` | $0.24 / $0.96 | $0.034 |

2026-12-20 在 Poixe 上找不到的：Amazon Ergo 1.0、Kimi K3.1 Pro（Poixe 是 `kimi-k3`）、DeepSeek V4.1 Flash 1214（Poixe 是 `deepseek-v4-flash`），以及 Agent 们用来微调的开源基座几乎全部缺席——Inkling 2 Mini、Inkling 2 Small、Qwen3.5/3.6、Qwen3.8、Nemotron 3.5 都没有，`gpt-oss-120b` 是例外。Tinker 本身不在 Poixe 售卖，你微调出来的 checkpoint 也不是中转站能直接提供的模型，这部分要留在自己的机器上或用 Tinker。

所以目前现实的玩法是：用 Claude Code、Codex 或 OpenCode 指向中转站跑训练循环，训练费单独付 Tinker，然后自己部署微调出来的小模型。值不值取决于任务重复度——这个基准自己的论点就是：团队付一次训练的钱，之后每个任务都能用便宜 10–218 倍的模型。

## 保留意见

TinkerBench 一边是厂商自跑、一边是合作方跑，harness 不同（Codex、Claude Code、Antigravity、Kimi Code、OpenCode）、运行次数不同、每任务只有一份 250 美元预算。分数落在 0–100 的 11 到 31 之间，所以「31.4」不是「正确率 31%」，它是离未训练前沿的归一化距离。10 个公开任务可以重跑，另外 10 个暂时不行。

## 参考来源

- [Thinking Machines — TinkerBench: Measuring Agent Performance on Fine-Tuning Tasks](https://thinkingmachines.ai/news/tinkerbench/)（2026-12-18：任务设计、Pareto lift 定义、扩展结果表、预算实验、推理成本 10–218 倍的说法）
- [Artificial Analysis — TinkerBench-AA: how well AI agents fine-tune off-the-shelf models for real-world tasks](https://artificialanalysis.ai/articles/tinkerbench-aa)（2026-12-18：分数、harness、预算使用与基座选择统计；2026-12-20 核对）
- [thinking-machines-lab/tinkerbench on GitHub](https://github.com/thinking-machines-lab/tinkerbench) 与 [GitHub API](https://api.github.com/repos/thinking-machines-lab/tinkerbench)（Apache-2.0、Python、创建于 2026-12-18、21 star；2026-12-20 查询）
- [Poixe AI models](https://api.poixe.com/v1/models) 与 [Poixe pricing](https://poixe.com/pricing)（186 个模型、约 106 免费、8 折、$5 起充；2026-12-20 核对）
- 本站相关：[OpenAI 微调 API 关停](/blog/posts/zh/openai-fine-tuning-api-shutdown/)、[AA Intelligence Index v5.1](/blog/posts/zh/aa-intelligence-index-v5-1/)、[写代码最便宜的 LLM API](/blog/posts/zh/cheapest-llm-api-for-coding/)
