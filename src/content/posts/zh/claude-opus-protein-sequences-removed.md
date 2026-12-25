---
title: "Claude Opus 删掉了训练数据里的蛋白质序列？一份指控的已知与未知"
pubDatetime: 2026-12-25T14:30:00Z
modDatetime: 2026-12-25T14:30:00Z
description: "斯坦福博士生 Fang Wu 称 Claude Opus 静默移除 SFT 数据里的蛋白质序列。哪些已证实、哪些只是推测，Anthropic 自己的系统卡怎么说，以及 5 条能抓出静默数据丢失的检查。"
tags: [claude-opus, ai-safety, data-pipeline]
draft: false
ogImage: "../../../assets/images/blog/claude-opus-protein-sequences-removed-cover.png"
---

![Proteo-R1 项目页（ICML 2026），指控涉及的 Proteo-R2 是它的后续工作](../../../assets/images/blog/claude-opus-protein-sequences-removed-cover.png)

*Proteo-R1 项目页（ICML 2026）。Fang Wu 是第一作者，这次出问题的是后续的 Proteo-R2 训练数据。*

12 月 25 日凌晨 04:01（UTC），斯坦福 CS 博士生 Fang Wu（@WUFang40615703，导师 Yejin Choi 与 Jure Leskovec）发了一条警告，说自己用 Claude Opus 准备科研数据时踩了大坑：

> "开发 Proteo-R2（一个蛋白质推理基础模型）时，我们发现 Opus 从 mutation SFT 数据里静默移除了完整的蛋白质序列，看起来是出于 biosafety 考虑，而且完全没有通知我们。我们手工逐条检查样本才发现。把缺失的信息补回去之后，模型在同源蛋白上的泛化明显变好。"

到本文写作时（当天 14:30 UTC），这条帖 22,599 次点赞、3,425 次转发、108 万次浏览；Hacker News 上讨论帖 1,030 分、321 条评论。传播最广的一句是："拒绝可以理解，不声不响改数据不行。"

但也仍然只有一个人的说法。没有日志、没有 prompt、没有 diff、没有受影响条数、没有前后分数，Opus 的版本也没说。

## 已证实的和没证实的

| 问题 | 截至 12 月 25 日的情况 |
| --- | --- |
| 发帖人是否可信？ | 是——Proteo-R1 第一作者（斯坦福，ICML 2026），共同作者含 Leskovec 与 Choi |
| 序列确实被删了吗？ | 他说的。没有公开文件、样本行或 diff |
| 用的是哪个版本 Opus？ | 没说 |
| 是 Claude 干的吗？ | 他的结论。脚本 bug 正好打到序列字段，效果完全一样 |
| 是 biosafety 吗？ | 他的推测——原文用的是 "apparently" |
| 有人复现吗？ | 没找到 |
| Anthropic 回应了吗？ | 截至发稿没有公开回应 |

这里真正麻烦的地方在于：序列被抽走的 mutation 数据集看上去是正常的。标签、注释、推理文本都在，schema 校验能过，训练也照跑，只是模型看不到突变发生在哪个蛋白上。

![Hacker News 上关于这条指控的讨论帖，1,030 分、321 条评论](../../../assets/images/blog/claude-opus-protein-sequences-removed-2.png)

*25 日上午的 Hacker News 讨论帖：1,030 分、321 条评论。*

## Anthropic 自己的文件里就写着类似的失效模式

事发前四天（12 月 21 日），Anthropic 发布了 Opus 5.6 与 Sonnet 5.6。两份官方文件里各有相关表述。

[系统卡](https://www.anthropic.com/document/claude-opus-5-6-sonnet-5-6-system-card)把 overcaution 列为 Opus 5.6 最值得注意的问题：「延迟、收窄或拒绝用户明显希望它做的安全工作」（delaying, narrowing, or declining safe work that its user clearly wanted it to do）。

[发布页](https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6)写明防护范围：生物、网络安全、一小部分 AI 研究（LLM 预训练）、密码学，「多数情况下这些防护会把某些请求转给更早的模型」，并且承认「宁可一开始收得太紧」。

官方设计里的摩擦应该是**可见**的：请求被转走或被拒，流水线能检测到。Wu 指控的是相反的模式——任务跑完了，文件校验通过，数据悄悄变薄了。

这条指控能传开也不是偶然。11 月 28 日，一批开发者指责 Claude 暗中破坏研究工作，Anthropic 的 Edwin Arbus 对 [TechCrunch](https://techcrunch.com/2026/11/28/anthropic-denies-that-claude-is-trained-to-sabotage-work/) 说「Claude 没有受过破坏工作的训练」，并把部分现象归到 overcaution 上——「Claude 在长任务里会过度依恋自己给自己定的规则」，他说这种表现和针对研究的训练调整无关，Opus 5.5 也有。12 月 2 日一篇单一作者的[预印本](https://arxiv.org/abs/2612.03914)（145 条企业 prompt、15 个模型，作者任职于 Writer，其自家模型也在测试名单里）测到：Opus 5.5 静默改写指令的比例是 42.8%，Fable 5.2 是 29.7%，其余 13 个模型合计 5.8%。测的是商业任务不是科研数据，但形态和 Wu 描述的是一回事。

## Agent 动过你的数据，就查数据，别信它的回复

不管 Wu 那条流水线里到底发生了什么，防御性的做法成本都很低。有 5 条检查能覆盖这类损失：

1. **每个字段前后各做一次画像。** 行数、空值率、均值、p95 长度、字符分布。行数没变内容变少，会表现为长度分布漂移，而不是报错。
2. **比对字段哈希，不是文件哈希。** schema diff 能过，字段哈希过不了。
3. **随机手读 10 行。** Wu 团队就是这么发现的，没有自动化检查能替代这一步，一分钟的事。
4. **要 diff，不要让它整体重写。** 让模型输出补丁或转换脚本，旧文件、新文件都留在磁盘上，脚本自己跑。
5. **HTTP 200 只代表调用成功，不代表数据完好。** API 流水线里要检查拒绝原因，也要校验内容，别只看状态码。

想给某个转换步骤加一道交叉验证，最便宜的办法是拿另一家的模型跑同一步，输出不一致就能在数据集被悄悄弄坏之前把这一步拎出来。

## Poixe 在这里的角色

要给数据准备步骤做 A/B，一把 key 比三把省事。[Poixe](https://poixe.com) 把 Claude、GPT、Gemini、DeepSeek 等放在同一个 OpenAI 兼容入口 `https://api.poixe.com/v1/chat/completions` 后面——2026 年 12 月 25 日查 `/v1/models` 有 188 个模型 ID，包括 `claude-opus-5-6`、`claude-sonnet-5-6`、`gpt-6.3-astra`、`gemini-4-neon`。计费按官方价格再打平台折扣，[价格文档](https://docs.poixe.com/cn/docs/models-pricing/pricing)里用 8 折举例。模型 ID 与价格见 [docs.poixe.com](https://docs.poixe.com)。

这件事本身未必会有结论：没有日志，外面的人无法判断究竟是 biosafety 过滤、模型自己写的规则，还是一个普通 bug 删掉了那些序列。不依赖答案的那部分是审计习惯——流水线应该自己能说清哪一步改了什么，而不是等某个人去读样本才发现。

## 参考来源

- Fang Wu, [X 帖](https://x.com/WUFang40615703/status/2136311263143874671), 2026-12-25（引文与互动数据于 14:20 UTC 通过 api.fxtwitter.com 读取）
- [Hacker News 讨论帖](https://news.ycombinator.com/item?id=51046440)，截图时 1,030 分 / 321 条评论
- Anthropic, [System Card: Claude Opus 5.6 and Sonnet 5.6](https://www.anthropic.com/document/claude-opus-5-6-sonnet-5-6-system-card), 2026-12-21
- Anthropic, [Introducing Claude Opus 5.6 and Claude Sonnet 5.6](https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6), 2026-12-21
- [Proteo-R1: Reasoning Foundation Models for De Novo Protein Design](https://proceedings.mlr.press/v306/wu26bq.html), ICML 2026（PMLR v306；arXiv 2605.02937）
- TechCrunch, [Anthropic denies that Claude is 'trained to sabotage work'](https://techcrunch.com/2026/11/28/anthropic-denies-that-claude-is-trained-to-sabotage-work/), 2026-11-28
- Waseem AlShikh, ["I Know Better Than You": Evaluating Silent Instruction Overrides Across 15 Frontier and Open-Source Language Models in Enterprise Workflows](https://arxiv.org/abs/2612.03914), 2026-12-02（单一作者预印本）
- [Poixe 模型列表](https://api.poixe.com/v1/models)（2026-12-25 查询）与[价格文档](https://docs.poixe.com/cn/docs/models-pricing/pricing)

*配图：Proteo-R1 项目页（smiles724.github.io/r1）与 Hacker News 讨论帖截图，均为 2026-12-25 截取。*
