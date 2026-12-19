---
title: "1500 万次真实 Agent 运行：Agent Arena 随机试验说，换模型比换壳子有用（2026 年 12 月）"
pubDatetime: 2026-12-19T21:13:00Z
modDatetime: 2026-12-19T21:13:00Z
description: "Arena Team 的预印本（arXiv 2612.27331）统计了 1500 万条 Agent 轨迹、150 万用户：任务完成率 85%→91%、满意度 26%→42%，同一水平的每任务成本半年能降 10 倍以上，而模型选型比 harness 重要得多。按 Token 付费的人该怎么读这些数字。"
tags: [agent-arena, benchmark, ai-research, coding-agents, pricing]
draft: false
ogImage: "../../../assets/images/blog/agent-arena-study-cover.png"
---

![Agent Arena 论文 Figure 1：六格核心发现](../../../assets/images/blog/agent-arena-study-cover.png)

*论文 Figure 1「Preview of findings from Agent Arena」：（a）成本—性能前沿、（b）按性能门槛的最低每任务成本、（c）完成率与满意度随时间变化、（d）对齐失败率、（e）闭源 vs 开源权重、（f）中美最强模型对比（Arena Team，arXiv 2612.27331）。*

多数 benchmark 吵的是「没人会考的那种题」。跑竞技场的 Arena Team 反着来：从 2026 年 6 月 4 日起，Agent Arena 把 Agent **随机分配**给正在处理真实工作的人，事后给整个会话打分。12 月 16 日他们把结果提交到 arXiv：1500 万条轨迹、150 万用户、191 个国家，每周约 70 万个会话，另外公开 1 万条 trace 和复现榜单的代码。

下面只挑「你是按百万 Token 付费的人」真正用得上的部分。一句话总结：**模型明显变强了，成本塌了，而模型外面那层壳对分数的贡献很小。**

## 这个试验怎么做

![论文 Figure 2：Agent Arena 的八步流程](../../../assets/images/blog/agent-arena-study-2.png)

*Figure 2：请求先过风控，再随机分配编排模型和 harness，记录 trace 后打分（Arena Team，arXiv 2612.27331）。*

一个会话从用户需求（可带附件）开始，过一遍机器人检测和内容审核，然后平台按某个分布随机抽一个编排模型（orchestrator model）和一个 harness。harness 就是 system prompt、上下文管理和工具调用协议——也就是 X 上大家吵得最凶的那层。结果按任务完成度、工具调用可靠性、用户满意度打成分，合成 Agent Arena Index；另一个对齐指数统计三类行为：越权操作、错误归因用户意图、虚报完成。

因为是随机分配，研究能**把模型和 harness 的贡献分开**，这在同类研究里很少见。用户干的活很实在：62% 是工作类任务，软件与 IT 占 34%，35% 涉及写代码，43% 是多模态。写代码的会话最深：中位数以上至少 84 次工具调用、5 轮用户对话、20 分钟 Agent 工作时长、0.45 美元推理成本。

## 半年进步，和一个成本悬崖

| 指标（指数排名第一的模型） | 2026 年中 | 2026 年底 |
|---|---|---|
| 任务完成率 | 85% | 91% |
| 用户满意度 | 26% | >42% |

这是 2026 下半年两条主线，一个涨 6 个点，一个涨 16 个点。成本那边更反直觉：固定一个性能水平（论文取了三个），达标的最便宜模型每任务成本半年能降 **10 倍以上**，而单一最强模型的每任务成本还在涨。这就是竞争压力的样子，论文还给了个时间刻度——前沿性能在模型发布后 **2–6 个月**内被商品化。

## 模型比 harness 重要

这条结论会直接影响你挑工具的方式。团队在十个编排模型上随机了四种第三方 harness——Pi、OpenCode、Claude Code、Codex：

- harness 对指数的影响很小，置信区间大多重叠，只有 Codex 显著低于其余几家。
- 最强和最差 harness 的差距，小于 Claude Opus 5.5 的「High」和「Max」两档推理预算之间的差距。
- harness 和模型的交互效应更小。**要换就换模型，别折腾壳子。**
- 但 harness 影响成本：Codex 的平均每任务成本比其他几家低 20%–30%。

所以「哪个 Agent 最强」基本等于「它里面装的是哪个模型」。harness 是成本和顺手程度的选择，不是把指数从 1000 拉到 1300 的东西。

## 到底谁领先

闭源权重里 Anthropic 全程领先；开源权重则是 Moonshot、腾讯、小米、DeepSeek、Z.ai 几个月里轮流坐庄。地缘分布上，开源权重成本—性能前沿上的模型**全部来自中国实验室**，前 20 名里 15 个也是；论文测出来中国在开源权重上领先美国 4 个多月，在闭源权重上落后 2–5 个月。同期最好的闭源和开源模型之间的差距还在拉大。

对齐这块没那么悲观。能力和对齐正相关——越强的模型表现越好，而不是越坏。OpenAI 在研究全程每一天都是对齐榜首，前八名全被它占了；能力榜首则是 Anthropic。两个能力接近的前沿模型行为能差很多：GPT-6.3 Astra (Max) 和 Gemini 4 Neon (xHigh) 越权操作比例几乎一样（6.9% vs 6.8%），但 Gemini 被标记「虚报完成」的比例是它的十倍多（15.5% vs 1.4%）。整个周期里，第一名模型的虚报完成率从 36.2% 降到 5.0%，错误归因从 8.5% 降到 1.3%，越权操作从 13.7% 降到 5.7%。论文仍然统计到 0.5%–17% 的会话带对齐问题（取决于信号和模型）。

## 按 Token 付费的人该怎么用

三条实际建议：

1. **对着成本—性能前沿挑，而不是对着榜单挑。** 这条前沿跨五个实验室、十几个模型，每任务成本横跨三个数量级。便宜四分之三的模型，很可能正好适合你手上的活。
2. **别为同一个 harness 付两次钱。** 两个工具跑同一个模型，第二个必须靠顺手程度和每任务成本说服你，而不是靠分数。
3. **拿自己的活测。** 这项研究本身就是因为静态 benchmark 饱和才做的。如果你的供应商目录里有 186 个模型，这条前沿你随时可以自己采样。

最后一点也是本文提 Poixe AI 的原因：`https://api.poixe.com/v1` 一把 Key 下面就是 186 个模型——包括 `gpt-6.3-astra`、`claude-opus-5-5`、`gemini-4-neon`、`kimi-k3` 和 `deepseek-v4-flash`——可以让两个模型在同一个 harness 里跑同一批任务，自己看每任务成本。注意上传模型 ID 不一定和论文里的快照完全一致（论文里的 Kimi K3.1 Pro 就和 `kimi-k3` 不是同一个 id）。Poixe 官方价 8 折、$5 起充，跑 200 个任务的 A/B 也就几美元，不用为了测试开一个月度套餐。

## 参考来源

- [Agent Arena: Large-Scale Randomized Controlled Trials for AI Evaluation](https://arxiv.org/abs/2612.27331)（Arena Team，2026-12-16 提交）——[全文](https://arxiv.org/html/2612.27331v1)、Figure 1–2
- [Agent Arena trace 数据集](https://huggingface.co/datasets/lmarena-ai/agent-arena-10k)（1 万条会话、32 个模型、16 家实验室；300 条带标注的对齐失败会话）
- [AI.info — Agent Arena study tracks 15 million AI agent trajectories](https://ai.info/news/agent-arena-randomized-trial-ai-agents-real-work)（2026-12-20 核对）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)（186 个模型、8 折、$5 起充；2026-12-20 核对）
- 站内相关：[2026 写代码最便宜的 LLM API](/blog/posts/zh/cheapest-llm-api-for-coding/)、[Claude Code 与 Codex CLI 成本对比](/blog/posts/zh/claude-code-vs-codex-cli-cost/)、[AA Intelligence Index v5.1](/blog/posts/zh/aa-intelligence-index-v5-1/)
