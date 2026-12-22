---
title: "Anthropic 给 AI 自我改进装了个 14 天限速：能力研究算力占比从 12% 降到 0.3%，还有一条规则没守住（2026 年 12 月）"
pubDatetime: 2026-12-22T03:25:00Z
modDatetime: 2026-12-22T03:25:00Z
description: "Anthropic 12 月 21 日公布了第一次 14 天等待期试点的结果：新内部模型在等待期内只有 0.3% 的算力用于被叫停的能力研究，而上一代模型头 14 天约 12%，降了约 98%。这篇讲清楚它停了什么、放行什么、发现了哪三个漏洞，以及那条因为追不到结果流向而被迫取消的规则。"
tags: [anthropic, ai-safety, rsi, policy, claude]
draft: false
ogImage: "../../../assets/images/blog/anthropic-speed-limit-pilot-cover.jpg"
---

![Anthropic「给 AI 自我改进装限速」文章封面：一条乱画的线落到方格纸上](../../../assets/images/blog/anthropic-speed-limit-pilot-cover.jpg)

*Anthropic 政策文章《Piloting a speed limit on AI self-improvement》的封面（2026 年 12 月 21 日发布）。*

12 月 21 日，Anthropic 公布了它对「AI 递归自我改进」（RSI）的第一次「限速」试点结果：一个新训练完成的前沿模型要被「关 14 天」——这 14 天里能用来做安全研究，但不能拿来做「能力研究」。官方给出的核心数字：等待期内，新模型只有 **0.3%** 的算力流向了它想叫停的那类能力研究；上一代模型在头 14 天约为 **12%**，降了约 98%。

试点是 11 月 30 日宣布的。Anthropic 12 月 3 日训完一个新模型，内部代号 Model 8；政策 12 月 4 日生效，14 天从 12 月 3 日算起。Model 8 是内部模型，没有公开的 API ID 和价格。

![Anthropic 示意图：14 天等待期改变了什么](../../../assets/images/blog/anthropic-speed-limit-pilot-2.png)

*文章配图：安全类工作第一天就能用新模型；能力研究只能继续用旧模型，等 14 天。*

## 停了什么，放行了什么

| 停 14 天（能力研究） | 第一天就能做 |
|---|---|
| 算力倍率研究——算法、训练数据优化、实验、新理论 | 数学和科学研究（理论上结果不进训练集） |
| 加速训练——为更快、更大规模训练写 kernel 和优化 | 修安全问题，修可靠性和推理服务 |
| 为提升能力搭强化学习环境、造数据集 | 做产品；评估 Model 8 本身 |
| 指挥别的模型去做上面这些事 | 修 reward hack、代码审查（不能提「让未来模型更强」的改动）、可解释性研究 |

划分标准是任务的「主要目的」，不是按团队：目的是让未来模型更强、训练更便宜，就要等；目的是防危害、让 Claude 按预期行事，就不用等。有些工作踩在线上，比如修 RL 环境里的 reward hack——它既是对齐工作，也可能间接让下一代模型更强，这类被列为「允许但有限定」。

## Model 8 为什么会被「限速」

Anthropic 说它一开始并不确定 Model 8 够不够得上「推进能力前沿」这条线。多数早期评测里，它整体能力和 Model 7（Anthropic 12 月风险更新里提到的内部模型）差不多，但在机器学习研究上略强、写 kernel 明显更强。因为这两项都直接服务于训下一代模型，公司说它「选择了保守」，事后看这个判断是对的。

## 0.3% 和 12% 怎么来的，排除了什么

| 估算 | Model 8（等待期） | Model 7（头 14 天） |
|---|---|---|
| 流向被叫停能力研究的算力占比 | 0.3%（95% CI：0.1%–1.1%） | 12%（95% CI：11%–14%） |

两个数字都来自一个用 Agent 做的分类：随机抽取对话记录和研究任务，按项目耗算力加权。Anthropic 排除了评估这个模型、训练新版本所花的算力（政策本来就允许，而且这部分量波动大，会让对比失真）。它也说明这个估算没算那些被允许的工作，比如科学研究——它们的结果之后仍可能进训练。

## 三个漏洞，和那条没守住的规则

Anthropic 通报的违规「基本都是无心的小事」：有个团队在规则没讲清前，短暂用 Model 8 跑了一下训练环境模拟器；有员工把 Agent 任务迁到 Model 8 时，顺手把仍在进行的能力工作也带了过去；还有一位研究员开始用 Model 8 搭算力倍率的自动搜索，没意识到政策适用，被告知后停手。

更值得说的是关于「结果」的坦白。为了不让数学、科学研究结果加速下一代模型，Anthropic 本来允许做研究，但要求结果不进训练。这条卡在追踪上：「因为 AI Agent 能读取并基于彼此的结果继续做，很难可靠地追溯哪些结果来自 Model 8。」等待期结束时做的初步检查没发现受限结果混进训练数据，但公司没法保证以后也能守住，于是**等待期结束后就取消了这条结果隔离规定**，对 Model 8 作品的其他使用限制也一并解除。之后的模型可以用这些结果来训练。

代价是排期：官方说「很多研究员有整整两周拿不到这个本可以加速他们工作的模型」。

## 接下来

Anthropic 说下一次等待期可能改成按「信息隔离区」来划规则：在负责训练的团队里用更宽、更简单的定义（大部分与能力相关的数据生成都要等），别处纯粹的研究不受限；还在考虑「红队演练自己的政策」——让自己的研究员找不违规又能推进 AI 研发的办法。它同时公开了[脱敏后的内部政策 PDF](https://assets.claude.com/5138206ba4bff1f425c849a6198b806a4d962ad5.pdf)，并认为这次试点证明等待期「在实践中可行」，要求这类延迟的立法「有可能行得通、有效」。

同一天还有两个相关发布：更新版的 **Claude 宪法（v2）**，新增了和其他 AI Agent 协作、长任务中何时找人类批准、如何上报未授权行为等指引，以 CC0 协议公开；另外据 The Economic Times 报道，Anthropic 还发布了两份技术报告，讲它的对齐训练方法和安全评估流程。

## 对 API 用户有影响吗？

没有。等待期管的是 Anthropic 对内部模型的内部使用，Model 8 不是产品，Claude API 没变。截至 2026 年 12 月 22 日，Poixe AI 上的模型列表和价格也不受影响——`/v1/models` 共 186 个 ID，官方价统一 8 折，$5 起充，Anthropic 兼容入口是 `https://api.poixe.com`。

真正值得留意的是趋势：一家实验室刚刚用带置信区间的数据证明，它可以把自己的最新模型挡在「造下一代模型」的研究之外；而难的不是等这 14 天，是等完之后怎么追踪那些结果去了哪里。

## 参考来源

- [Anthropic：Piloting a speed limit on AI self-improvement](https://www.anthropic.com/news/piloting-a-speed-limit)（2026 年 12 月 21 日发布）
- [Anthropic：脱敏后的内部等待期政策（PDF）](https://assets.claude.com/5138206ba4bff1f425c849a6198b806a4d962ad5.pdf)
- [Anthropic：Updating Claude's constitution](https://www.anthropic.com/news/updating-claudes-constitution)（2026 年 12 月 21 日）
- [Anthropic：Expanding safeguards on AI research](https://www.anthropic.com/news/expanding-safeguards-ai-research)（2026 年 12 月 18 日）
- [The Economic Times：Anthropic opens Claude's safety training process](https://economictimes.indiatimes.com/tech/artificial-intelligence/anthropic-opens-claudes-safety-training-process-acknowledges-limits-in-ai-testing/articleshow/136936859.cms)
- [The Straits Times：Anthropic updates Claude's rules to better police AI](https://www.straitstimes.com/world/united-states/anthropic-updates-claudes-rules-to-better-police-ai)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)与[价格页](https://poixe.com/pricing)，2026 年 12 月 22 日核对
