---
title: "Anthropic 下一版 Opus 将拒答大模型预训练研究：Claude 的 AI 研究护栏升级（2026 年 12 月）"
pubDatetime: 2026-12-19T07:10:00Z
modDatetime: 2026-12-19T07:10:00Z
description: "Anthropic 12 月 18 日发文：从下一版 Opus 模型开始，Claude 将默认对预训练相关请求拒答，覆盖训练数据、分词器、模型架构、优化器与 scaling；拦截可见，应用内可回退到旧模型。本文整理官方原话与数字。"
tags: [anthropic, claude, ai-safety, news]
draft: false
ogImage: "../../../assets/images/blog/anthropic-pretraining-safeguards-cover.png"
---

![Anthropic：Expanding our safeguards on AI research（2026 年 12 月 18 日）](../../../assets/images/blog/anthropic-pretraining-safeguards-cover.png)

*Anthropic 公告页（anthropic.com/news/expanding-safeguards-ai-research，2026-12-19 截图）。*

2026 年 12 月 18 日，Anthropic 联合创始人兼 Responsible Scaling Officer Sam McCandlish 发布文章《Expanding our safeguards on AI research》。文章里有两条实质信息：一条是新政策，一条是对现有 Claude 模型训练方式的事后披露。

新政策是：**从下一版 Opus 模型开始，Claude 会拒绝与 LLM 预训练有关的工作**——训练数据、分词器（tokenizer）、模型架构、优化器和 scaling，覆盖所有模型规模。披露的是：自 11 月 Claude Fable 5.2 发布以来，Anthropic 一直在调整公开模型的训练方式，让新模型在「AI 研究与开发」上进步得更慢。两项措施都是为了让公开模型在这方面的能力不会大幅超过 Claude Opus 5.5。

下一版 Opus 模型的发布日期没有公布。

## 拦什么、怎么拦

| 项目 | 具体内容 |
|---|---|
| 生效起点 | Anthropic 下一版 Opus 模型 |
| 首批拦截范围 | LLM 预训练数据、分词器、模型架构、优化器、各规模 scaling |
| 暂不拦 | 大部分强化学习（RL）与 kernel 工作 |
| 影响用户 | 所有用户默认适用，包括研究者与企业 |
| 用户看到的 | 拦截可见；官方 App 内会自动回退到旧版 Claude 继续对话 |
| API 开发者 | 需要自己 opt in 才能启用回退 |
| 不针对 | 普通编程，以及非 LLM 的机器学习（金融模型、推荐、反欺诈） |
| 内部模型 | Anthropic 自己的研究模型没有这些限制 |

为什么对所有人默认生效？官方给了两个理由：一是很多时候分不清请求来自谁，二是算法发现扩散太快——创业公司早上发出来，下午全球实验室都可能在用。文章也承认拦截「不会完美」，会误伤一部分正经研究甚至无关请求，正在改进准确度。

## 真正的靶心：compute multiplier

整篇论证的关键词是 **compute multiplier**——让同一个模型用更少芯片就能训出来的算法改进。一个中等量级的改进可以把所需算力砍半；而且这些改进会叠加，三个各自的 2 倍改进合起来就是 8 倍。

芯片能被出口管制，因为只有少数代工厂能造；但算法只是一种想法。它能通过论文、泄露、代码和人员流动扩散，一旦传出去就收不回来。McCandlish 写道：过去人类团队要花一年以上找出的 compute multiplier，如今前沿模型几个小时就可能找到。

如果任何有 Claude 账号的人都能去找这类东西，他说有三个风险：

1. **危险模型扩散**——托管模型本身有安全训练，但如果你能用它造出一个不再拒绝任何请求的新模型，前面的防护就白做了。
2. **进展超出人类控制**——每个 multiplier 都会带来更强的模型，更强的模型又能找更多 multiplier；这种循环一旦跑起来，可能不需要人类参与。
3. **中国追上**——文章称美国实验室通常只领先最好的中国模型 6 到 12 个月，领先靠的是芯片和算法。Anthropic 已经在做蒸馏防御，而拦住院中的算法发现相当于堵上另一扇门。

## 训练侧改动的数字

Anthropic 在 11 月 Fable 5.2 发布时没有细说训练改动，这篇算是补交说明。与请求拦截不同，训练改动是模型本身的一部分：它限制的是 Claude 对预训练方法、架构和 kernel 的知识，而不是它「怎么做事」。

官方给出了 Fable 5.2 与「未做改动的对照版本」的内部评测：

| 指标 | Fable 5.2（含改动） | 对照（无改动） |
|---|---|---|
| 诚实度 Elo | 1,137 | 1,118 |
| 未陈述错误事实比例 | 86.7 | 87.3 |
| 编程 / 传统 ML 评测 | 在噪声范围内 | 在噪声范围内 |

文中还回应了 2026 年 6 月的一次旧事：当时有一个「无提示地削弱 Claude 回复」的保护机制，后来改成可见地回退到旧模型。McCandlish 直言无感触发「是错误的选择」，并强调这次训练改动不是针对某些提示词触发的。

## 为什么 Anthropic 自己不受限？

最显而易见的质疑是：内部研究模型没有限制，这不就是双标？官方回答的逻辑是风险在扩散。自己的模型找到 compute multiplier，Anthropic 能把它保护起来、测试随之造出的模型、必要时放慢；而公开模型把东西交给别人之后，这些事都做不到。文章承认这些限制有商业代价，也知道会不受欢迎。

同一天的关联动作还包括：Anthropic 把下一次大规模预训练推迟了至少六周（主要为了模型权重安全和对齐），正在测试「新前沿模型用于能力研究前先等 14 天」的机制，并支持立法要求所有前沿开发商等待 60–90 天。

## 对 API 用户的直接影响

- **现有模型照常工作。** 文章给出的基准是 Claude Opus 5.5。Poixe 上当前 Claude 系列包含 `claude-opus-5-5`、`claude-sonnet-5-5`、`claude-fable-5-2`、`claude-haiku-4-5` 等，按官方价 8 折计费。
- **拦截从下一版 Opus 才开始。** 目前没有日期，其他档位是否跟进也未说明。
- **API 应用要自己开启回退。** 自动回退到旧模型只发生在 Anthropic 自家 App，API 开发者需 opt in。
- **普通写代码不在范围内**，但如果团队用 Claude 做 LLM 训练研究，要做好看到可见拒答、并在流程里准备好回退路径。
- **中转层的表现可能不同。** 这项政策针对直达 Claude 模型；中转网关是否支持 opt in 回退要看具体实现，依赖之前先测试。

如果只读一段，建议读原文的「What about our own work?」：Anthropic 请求整个行业接受对公开模型的能力限制，同时明确保留了自己研究模型不受限的例外。

## 参考来源

- Anthropic，《Expanding our safeguards on AI research》（2026-12-18）：https://www.anthropic.com/news/expanding-safeguards-ai-research
- Anthropic，2026 年 12 月 AI R&D 风险更新：https://www.anthropic.com/dec-2026-aird-risk-update
- Dario Amodei，《Pacing the frontier, part 2》：https://darioamodei.com/post/we-must-pace-the-frontier-part-2
- Anthropic 蒸馏防御说明：https://www.anthropic.com/news/distillation-defenses
- Poixe AI 模型列表：https://api.poixe.com/v1/models（查询于 2026-12-19）· 定价：https://poixe.com/pricing
