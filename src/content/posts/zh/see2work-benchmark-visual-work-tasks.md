---
title: "See2Work 基准：120 个真实工作任务，最强的 Agent 只完整交付 14 个（2026 年 12 月）"
pubDatetime: 2026-12-26T06:25:00Z
modDatetime: 2026-12-26T06:25:00Z
description: "12 月 23 日挂上 arXiv 的 See2Work 给 Agent 出了 120 道跨九个职业领域的真实工作题，只按最终交付物评分。最好的组合 Opus 5.5 + Claude Code 评分点通过率 68.9%，但 120 题里只有 14 题全部要求达标。完整成绩表、错误类型拆解、评委与方法的坑，以及这些模型里哪些在 Poixe AI 上有。"
tags: [benchmarks, ai-agents, see2work, claude-code]
draft: false
ogImage: "../../../assets/images/blog/see2work-benchmark-visual-work-tasks-cover.png"
---

![See2Work 总览图：九个职业领域共 120 道任务的环形图、带视频输入的示例任务卡、支撑材料与要求交付的专业成品](../../../assets/images/blog/see2work-benchmark-visual-work-tasks-cover.png)

*See2Work 论文的 Figure 1：120 道任务、九个职业领域，输入是图片和视频，交付物是 PDF、表格、幻灯片、3D 场景、HTML 应用和音频。图源：arXiv:2612.39200。*

让 Agent「看完这段视频，出一份报告」，它通常能给你点东西。但这份东西有没有满足客户写下的每一条要求，是另一个问题——[See2Work](https://arxiv.org/abs/2612.39200) 就是为了量这个差距。论文 **2026 年 12 月 23 日**挂上 arXiv（中科大牵头，合作者来自字节跳动、香港中文大学等），头号数字并不好看：九个「模型 + Harness」组合里最强的那个，在 120 道题中只有 **14 题**拿到了全部评分点。

## 这个基准到底在考什么

- **120 道任务、九个职业领域、24 个场景。** 媒体与传播、医疗与照护、软件与交互、建筑与基础设施、商业与运营、法律与公共安全、教育与培训、科学环境与地理、产品与制造。
- **考交付物，不考回答。** 文档、电子表格、演示文稿、音视频成品、可编辑的 3D 工程、可交互应用。每题还附一份贴合流程的「production skill」。
- **以视觉证据为主。** Agent 从图片、视频和工作区文件里找依据；证据图、任务计划和评分标准都放在 Agent 拿不到的地方。
- **评分方式。** 要求的产物必须存在、能解析、能打开（文档能翻页、音视频能解码、应用能加载），任何必需产物校验失败整题 **0 分**。之后按正向、负向评分点评估内容，再加两个独立的 Agent 验证跑一遍，测被要求的功能是否真的能用。
- **运行设定。** 每个「模型 × 任务」跑一次；每次最多 2 小时、200 步；用模型最大上下文、默认推理强度。

## 成绩表

| 模型（Harness） | 评分点通过率 | 全部达标 | Poixe 列表价 / 8.0 折（每百万 token 输入 / 输出） |
| --- | --- | --- | --- |
| Opus 5.5（Claude Code） | 68.9% | 14 / 120（11.7%） | $4 / $20 → $3.20 / $16.00 |
| GPT-6-Astra（Codex CLI） | 66.7% | 12（10.0%） | $10 / $50 → $8.00 / $40.00 |
| GPT-6.1-Sol（Codex CLI） | 62.8% | 9（7.5%） | $2 / $10 → $1.60 / $8.00 |
| DeepSeek-V4.1-Flash（OpenCode） | 61.7% | 6（5.0%） | 未上架（最接近：deepseek-v4-flash $0.24 / $0.96） |
| Kimi K3（OpenCode） | 54.0% | 7（5.8%） | $2.94 / $14.71 → $2.35 / $11.77 |
| GLM-5.3-Flash（OpenCode） | 53.9% | 3（2.5%） | 未上架 |
| Qwen-3.8-27B（OpenCode） | 53.2% | 4（3.3%） | 未上架（最接近：qwen3-32b） |
| Opus 4.8（Claude Code） | 50.9% | 7（5.8%） | $5 / $25 → $4.00 / $20.00 |
| Sonnet 5（Claude Code） | 46.3% | 3（2.5%） | $3 / $15 → $2.40 / $12.00 |

*基准数字：See2Work 表 2（arXiv:2612.39200v1）。价格：Poixe `price_v2` 与 `/v1/models`，2026 年 12 月 26 日查询；九个模型里六个在 Poixe 上，另三个没有。*

## 评分点过 69%，和把活干完，是两回事

部分得分拉开 46.3% 到 68.9%，看着挺舒服。真正说明问题的是第二列：即使是第一名，**120 题里有 106 题**至少漏了一条要求；Opus 5.5 领先 GPT-6-Astra 的 2.2 个百分点，换算下来只是多做完了 2 道题。按领域看，Opus 5.5 在九个领域里拿下六个第一，GPT-6-Astra 拿下媒体、商业、产品三个。

两个指标的排名甚至会互相打脸。DeepSeek-V4.1-Flash 评分点通过率排第四，但整题只做完 6 道；Kimi K3 和 Opus 4.8 总分更低，却各做完 7 道——因为通过的点可以分散在很多题上，论文的原话就是「passed criteria can be distributed across many tasks」，没有一道被真正闭环。

错误类型的拆解（对象是 GPT-6.1-Sol 和 Kimi K3）说明问题出在哪：**「推理或结论缺乏支撑」是两者最大的错误类别，分别占 20.6% 和 28.8%**，其次是时间/状态推理错误，分别占 14.9% 和 17.8%。产物看着像样，不等于里面的事情真的成立。

![See2Work 五阶段构建流程：需求定义、工作区准备、证据落地、任务与评分标准构建、质量筛查，底部还有迭代精修回路](../../../assets/images/blog/see2work-benchmark-visual-work-tasks-2.png)

*120 道题怎么造出来的：需求 → 工作区 → 证据图 → 评分标准 → 人工复核。图源：arXiv:2612.39200。*

## 谁在打分

内容评委按产物类型分工：音频交给 Qwen-3.5-Omni-Plus，其余产物由 GPT-6.1-Sol 和 Haiku 5.5 独立打分，分歧由 GPT-6-Astra 在看不到前两位评委轨迹的情况下裁决。两个做功能验证的 Agent 分别是 Codex 里的 GPT-6.1-Sol 和 Claude Code 里的 Haiku 5.5。两位内容评委在裁决前有 **88.3%** 的评分点判断一致。

引用这个基准的结论时，有三点要一起带上：

1. **每题只跑一次。** 没有方差估计，所以 2 分的差距（Opus 5.5 对 GPT-6-Astra，或 DeepSeek 对 Kimi K3 的整题数）完全在噪声里。作者自己也说了，大差距才是大差距。
2. **Harness 也算成绩的一部分。** 比较单位是完整的「模型 + Harness」组合，Claude Code、Codex CLI、OpenCode 的工具和执行策略都不一样。
3. **评委里有厂商。** GPT、Claude、Qwen、Kimi 都参与打分或裁决。88.3% 的一致率并不排除共同的偏好。

## 真在用 Agent 的话，怎么看这份结果

把这类 Agent 当成「部分点很准的快速草稿」，把缺的那一步补回来：给 Agent 一份必须逐条打勾的需求清单，宣布完成前先做产物自检。See2Work 里挂掉的每一题，都是挂在**写明了的要求**上，而不是什么潜规则。

想自己跑一小批的话，九个基准模型里有六个共用一把 Key：`claude-opus-5-5`、`claude-opus-4-8`、`claude-sonnet-5`、`gpt-6-astra`、`gpt-6.1-sol`、`kimi-k3`。Claude Code 用 `ANTHROPIC_BASE_URL=https://api.poixe.com`，Codex CLI 和 OpenCode 用 `https://api.poixe.com/v1`；平台截至 2026 年 12 月 26 日有 **188 个模型 ID**，按 8.0 折计费，$5 起充。注意模型名别想当然：`deepseek-v4.1-flash`、`qwen-3.8-27b`、`glm-5.3-flash` 这三个都不在 Poixe 列表里——论文里排第四的 DeepSeek 不是 `deepseek-v4-flash`。

## 参考来源

- [See2Work: Benchmarking Working Agents in Realistic Visual Workspaces — arXiv:2612.39200](https://arxiv.org/abs/2612.39200) — 2026 年 12 月 23 日提交
- [See2Work 论文 HTML 版，表 2 与表 3.3](https://arxiv.org/html/2612.39200) — 评分点通过率、全部达标题数、错误构成、评审协议、裁决前 88.3% 一致率
- [Poixe AI 模型列表接口](https://api.poixe.com/v1/models) — 2026 年 12 月 26 日查询 188 个 ID
- [Poixe AI 价格页](https://poixe.com/pricing)、`price_v2` 各模型列表价与 0.8 折扣系数 — 2026 年 12 月 26 日
- [Poixe Claude Code 教程](https://docs.poixe.com/cn/use-cases/code/claude-code) 与 [接口地址](https://docs.poixe.com/cn/api-reference/introduction/base-url)
