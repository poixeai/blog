---
title: "Claude Code 之父说我们正在进入「软件奇点」：那些数字，我们逐条核对了一遍（2026 年 12 月）"
pubDatetime: 2026-12-22T16:15:00Z
modDatetime: 2026-12-22T16:15:00Z
description: "Claude Code 团队创始人在 2026 年 12 月 21 日发了一篇《我们正在进入软件奇点》：模型能连续自主工作 30 到 40 小时，Claude 写了 Anthropic 合并代码的将近 100%，一个工程师顶过去 10 到 100 个。我们拿 Anthropic、Google、METR 的原始数据逐条核对，看看哪几条站得住、哪条只是作者自己的估计。"
tags: [claude-code, anthropic, software-engineering, ai-agents, metr]
draft: false
ogImage: "../../../assets/images/blog/software-singularity-boris-cherny-cover.jpg"
---

![Anthropic 12 月 21 日研究文章的封面：左边是手工织布，右边是打孔卡织机示意图](../../../assets/images/blog/software-singularity-boris-cherny-cover.jpg)

*Anthropic 在 12 月 21 日《AI 正在如何改变 AI 研究》一文中用的封面图：左边手工穿线，右边是打孔卡织机（anthropic.com）。*

**2026 年 12 月 21 日**，Claude Code 团队的创始人 Boris Cherny 发了一篇博客，标题叫[《我们正在进入软件奇点》](https://borischerny.com/ai/2026/12/21/software-singularity.html)。同一天他和 Katelyn Lesse 上了 Lex Fridman 播客。到 22 日，这篇文章成了这周开发圈转发最多的一篇，主要因为里面三个数字。

他对「奇点」的定义比通常的说法窄得多，值得原文照抄：**「软件构建的速度已经快过规划的速度」**。它不要求机器比人聪明，只要求把想法变成能跑的软件，比团队决定下一个做什么更快。

## 几条核心说法，对着原始数据看

| Cherny 的说法 | 背后的来源 | 站得住吗 |
|---|---|---|
| 2025 年 2 月 Claude 写的代码只占 Anthropic 合并量的个位数；15 个月后超过 80%；「今天接近 100%」 | 他的文章；Anthropic [12 月 21 日的研究文章](https://www.anthropic.com/research/ai-changing-ai-research)写的是**11 月 30 日 96.4% 的合并变更是内部 Agent 提交的** | 站得住。Anthropic 自己的措辞是「几乎全部合并变更」 |
| 模型能连续自主工作 **30 到 40 小时**，2025 年 3 月还只有 50 分钟左右 | [METR 2025 年 3 月的论文](https://arxiv.org/abs/2503.14499)（50% 时间视界约 50 分钟）、[METR 第四季度更新](https://metr.org/blog/2026-11-20-q4-2026-capability-update/)（Opus 5.5 约 39 小时） | 方向站得住；但 95% 置信区间是 12 到 1253 小时，METR 自己也说任务集已经饱和 |
| 「在 Google，AI 写的新代码占比一年半翻了三倍，到了四分之三」 | Sundar Pichai 的 Cloud Next 2026 文章；Alphabet 2024 年 Q3 财报电话会说的是「超过四分之一」 | Google 这条站得住。微软更低：2025 年 4 月纳德拉说 20%–30%，今年 DX 一项自报调查是 27.4% |
| 一个产品工程师的产出，等于两年前 **10 到 100 个**工程师 | Anthropic Institute：人均合并变更约 16 倍、AI 研究工作流中位数产出约 9 倍；按代码行数算 150 倍，但 Anthropic 自己说这「几乎肯定是高估」 | 下限站得住。除了 Anthropic 自己都不认的代码行数，没有哪个口径能到 100 倍 |
| 「上线缺陷明显减少了」 | 没给数字。[4 月复盘](https://www.anthropic.com/engineering/april-23-postmortem)写了一个 3 月 26 日到 4 月 10 日的 bug，穿过了人工审查、自动审查、单测和内部试用；事后回放 Opus 4.6 没看出来，Opus 4.7 看出来了 | 没有量化 |

规律很清楚：结构性判断有公司自己的数据兜底，最大的那个倍数只是作者自己的估计。Sulat 的[逐条事实核查](https://news.sulat.com/2026/12/22/cherny-software-singularity/)也得出同样的结论。

![Anthropic 图表：内部 Agent 提交的合并变更占比，从 2026 年 2 月的 0% 涨到 11 月 30 日的 96.4%](../../../assets/images/blog/software-singularity-boris-cherny-2.png)

*Anthropic 内部 Agent 提交的合并变更占比，数据来自 2026 年 12 月 21 日的研究文章：2 月从 0% 起步，11 月 30 日到 96.4%。*

## 真正新鲜的部分：路线图不再画了

这篇文章里最实在的变化不是指标，是习惯。Cherny 说 Claude Code 团队的第一份六个月路线图花了 4 到 6 个月做完，第二份 2 到 3 个月，第三份 1 个月——然后他们干脆放弃了长期路线图。团队定一个目标、对齐方法，怎么走到那一步交给个人和小团队。

他的解释，做 API 的人应该很熟悉：「写软件的大部分工作已经不再是写代码，而是**把要做什么讲清楚**」。这和 Anthropic 自己那篇「把 Messages API 迁到 Rust」的工程文章结尾那句「现在的新瓶颈是验证」是同一个意思。

## 人还在哪些地方握着笔

同日 Anthropic 的研究文章是给这种标题党最好的对冲。它的研发自动化指数把 542 条工作流从 AL0（无 AI）打到 AL5（全自动）。到 11 月底：

- 约 **51%** 的 AI 研发工作处在 AL4（人当经理、AI 推着任务走完），2 月还不到 1%。
- 十月，分析和构建类任务（写代码、解释实验）有 **75%** 在 AL4 及以上，而「决定做什么」类任务只有 **14%**。
- 跨工作流看，Agent 拿到 96% 的授权范围、66% 的访问权，但真正有拍板权的只有 **19%**。
- **没有任何一条工作流到 AL5**。另外，中位数研究者今年在 Agent 上的花费大约涨了 100 倍（按内部模型价格假设不同，区间 60 倍到 350 倍）。

所以：代码是 Agent 写的，放不放行还是人决定。Cherny 自己在局限那一段说的也是同一件事——大型基础设施迁移仍要几个月，跨非工程部门协调照样拖，把模型「指导对」这件事他也还在挣扎。

## 反方证据同样真实

这篇里证据最薄的是生产力倍数，最有力的反证来自 METR。它 2025 年的随机对照试验里，有经验的开源开发者用 AI 反而慢 **19%**。2026 年 2 月的更新说回归的开发者用时少了约 18%，但置信区间从「少 38%」到「多 9%」，新开发者没有收益。Anthropic 自己的测量落在 8 到 16 倍——撑住了 Cherny 10–100 倍的下限，撑不住上限。

## 如果你付 Token 费，这意味着什么

96.4% 的代码由 Agent 提交，直接的后果是审查量跟着涨。用托管工具审，还是用自己的 API Key 审，现在都是一条账目——我们把 12 月的价格和按次核算放在另一篇里：[2026 年 AI 代码审查多少钱](/blog/posts/zh/ai-code-review-pricing-2026/)。

要是想用你自己的 Key 跑 Claude Code 和它的 `/security-review`，[Poixe AI](https://poixe.com/pricing) 的 Anthropic Messages 入口是 `https://api.poixe.com`（不带 `/v1`），OpenAI 兼容入口是 `https://api.poixe.com/v1`。按 2026 年 12 月 22 日的价格表，Claude Sonnet 5.6 每百万输入 $1.60、输出 $8，Opus 5.6 是 $3.20 / $16——官方价 8 折，$5 起充。

## 参考来源

- Boris Cherny, "We are entering the software singularity"（2026-12-21）: https://borischerny.com/ai/2026/12/21/software-singularity.html
- Lex Fridman Podcast #507, Boris Cherny 与 Katelyn Lesse（2026-12-21）: https://www.youtube.com/watch?v=Ghu6Od2nCuA · 文字稿: https://lexfridman.com/boris-cherny-katelyn-lesse-transcript
- Anthropic, "How AI is changing AI research"（2026-12-21）: https://www.anthropic.com/research/ai-changing-ai-research
- Anthropic Institute, "Recursive self-improvement": https://www.anthropic.com/institute/recursive-self-improvement
- Anthropic Engineering, "April 23 postmortem": https://www.anthropic.com/engineering/april-23-postmortem
- Anthropic Research, "Migrating the API to Rust": https://www.anthropic.com/research/migrating-api-to-rust
- METR, "Measuring AI Ability to Complete Long Tasks"（2025-03）: https://arxiv.org/abs/2503.14499
- METR, "Q4 2026 capability update"（2026-11-20）: https://metr.org/blog/2026-11-20-q4-2026-capability-update/
- METR, developer productivity update（2026-02-24）: https://metr.org/blog/2026-02-24-uplift-update
- Google, Sundar Pichai Cloud Next 2026: https://blog.google/innovation-and-ai/infrastructure-and-cloud/google-cloud/cloud-next-2026-sundar-pichai/
- DX, "AI-generated merged code holds steady at 30%": https://getdx.com/blog/ai-generated-merged-code-holds-steady-at-30
- Sulat, "Boris Cherny on the software singularity, checked against the data"（2026-12-22）: https://news.sulat.com/2026/12/22/cherny-software-singularity/
- Poixe AI 价格与文档（价格快照 2026-12-22）: https://poixe.com/pricing · https://docs.poixe.com
