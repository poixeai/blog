---
title: "Redwood 报告：偷代码和 IP 比偷权重更要命——美中 AI 差距约 8 个月，拿到全面网络访问「4 个月就能追上」（2026-12-30）"
pubDatetime: 2026-12-31T12:20:00Z
modDatetime: 2026-12-31T12:20:00Z
description: "Redwood Research 12 月 30 日发了一篇 33 分钟的长文：守住模型权重不够。如果对手拿到某家美国实验室的全面网络访问（代码库、Slack、小数据集），它给出的中位估计是「大约 4 个月追上，之后几乎没有持续落后」。背后的数字：多数实验室不到 10% 的算力用于前沿训练、中国开发者合计约有最强美国开发者 40% 的算力、当前美国领先约 8 个月。"
tags: [ai-policy, security, ip-theft, redwood, news]
draft: false
ogImage: "../../../assets/images/blog/redwood-ip-theft-us-ai-lead-cover.png"
---

![Redwood Research 的图：偷窃开始后，全面网络访问一家美国开发者几乎追上前沿，拼接所有美国开发者的 IP 甚至能反超；今天的差距是 8 个月](../../../assets/images/blog/redwood-ip-theft-us-ai-lead-cover.png)

*Redwood Research 的示意图：今天的差距约 8 个月；虚线「不偷」一直落后，橙色（一家全面访问）几乎追上，紫色（拼接多家）越过前沿。*

**2026 年 12 月 30 日**，Redwood Research 发了一篇 33 分钟的长文《[Could Chinese IP theft destroy the US AI lead?](https://www.redwoodresearch.org/blog/could-chinese-ip-theft-destroy-the)》，作者是 James Lucassen 和 Buck Shlegeris。它正好在 Google 披露「攻击者从云端测试环境抄走了两个 Gemini 4 模型的代码」两天后发出，读起来像是对那件事的直接回应。

它的论点是：美国实验室用「国家安全」论证继续开发 AI，前提是美国要保持对中国的实质领先；而大部分安全努力都放在**保护模型权重**上。但值得偷的不只是权重。代码、数据管线、研究洞见——所谓「算法秘密」——可能就够了，而且这些东西比一个 checkpoint 难管得多。

## 两种情形，以及「4 个月」这个数字

- **严重情形：拿到某家美国开发者的全面网络访问。** 对手拿走代码库、Slack 和小数据集，但拿不到权重和大数据集。Redwood 的中位估计是：中国**约 4 个月**追上，时间包含适配偷来的 IP、搭集群、跑完一次训练。之后差距一直很小——因为持续能看，每个新想法一写下来就被看到。文中说中国「今天就能轻易达到这种访问级别」。
- **轻情形：只有内部人泄露的口头信息。** Redwood 的猜测是**约 7 个月**追上（比全面访问多 3 个月），此后长期落后约**1 个月**。这一档它自己标注置信度低得多，并给出一个反例：Meta 一次性招来大批研究者后，用了**九个月**才发出第一个模型。

「4 个月」不是单纯乐观的抄写速度，它已经包含 **2–4 个月的障碍**：预训练需要的密集网络（中国数据中心当初不是按这个建的；若能集中算力，单一马来西亚站点最好改）、异构硬件与数值差异——文中提到华为 910C 不支持 FP8 算术，所以针对 FP8 的量化技巧搬不过去。结论是：这些只增加追赶时间，不增加长期落后。

## 为什么算力不是障碍

| 数字 | 文中口径 |
|---|---|
| 实验室用于前沿训练运行的算力 | 多数实验室**不到 10%** |
| 中国开发者合计算力 | 最强美国开发者的**约 40%** |
| 当前美国 AI 领先 | **约 8 个月** |
| 全面网络访问下追上 | **约 4 个月** |
| 仅口头泄露下追上 | **约 7 个月**，之后落后约 1 个月 |
| 美国完全暂停后追上 | **中位 12 个月** |

实验室的大部分算力花在实验上，不是最后那次训练；不需要重做实验的一方，所需算力就少得多。所以算力差距并不能定论。

## 「拼接」与还能守住什么

Redwood 还估算了对手把**多家**美国开发者的秘密拼在一起的场景：拼接值 **1–3 个月的进展**（约四个 Epoch 能力指数点）；中位情形下，用「全美开发者 IP 合并」训练的模型比只用领先一家 IP 训练的模型领先两个月。它们认为拼接后反超美国前沿「可能但不太可能」。

对于偷不走、或偷了也没那么值钱的东西，文中也逐项压低了权重：大数据集（预训练数据几百 TB、后训练上百万个 RL 环境）难偷，但偷数据处理和合成数据生成的代码可以绕过去；用于 AI 研发的非公开模型会增加追赶时间、不影响长期落后；从没写下来的知识只占「很小且在缩小」的一部分。

## 这些数字没覆盖的地方

- **这是模型推演，不是已发生的事件。** 场景假设的访问权限在美国实验室并没有被证实过。它引的例子是 Google 的披露，而 Redwood 认为那句话本身有歧义：「copies of code from versions of two widely available AI models」既可能是权重，也可能是远没那么严重的东西。
- **「领先 8 个月」是估算。** 脚注用的是 Epoch 的 ECI：截至 2026 年 12 月 22 日，GPT-Ada（受限访问）177.4、GPT-6.3 Astra 174.8、Claude Fable 5.2 172.1。把 ECI 点换算成「月」本身是近似（文中说 8 个点约相当于 10 倍算力，这里又按 4 个点约等于两个月来折算）。
- **文中最好的反例就在文里。** Meta Superintelligence Labs 有约 280 万 H100 等效算力和几十位资深研究员，还是用了九个月才发布。如果由人带过去的知识传导得这么慢，仅口头泄露那一档就比标题数字弱——Redwood 自己也这么说。
- **作者有立场。** Redwood Research 是一家主张加强对前沿实验室安全与监管的 AI 安全机构。文章对立场是透明的，但它不是中立综述。

![Redwood 原文：「Could Chinese IP theft destroy the US AI lead?」，作者 James Lucassen、Buck Shlegeris 和 Robbie Thompson，2026 年 12 月 30 日](../../../assets/images/blog/redwood-ip-theft-us-ai-lead-2.png)

*文章开头就是算力论证：实验室不到 10% 的算力用于前沿训练，中国开发者合计约有最强美国开发者 40% 的算力。截图于 2026-12-31。*

## 对 API 用户意味着什么

这份报告今天不会改动任何价格。它能解释的是：为什么 API 市场两边在成本上差这么远——开放权重的 DeepSeek V4.1 Flash 输入价大概是 GPT-6.3 Astra 的 **1/27**、输出价的 **1/33**；而安全类基准测试也开始显示，在固定预算下，这个差价的影响大过前沿模型的精度优势。如果 IP 泄露把能力差距抹平，开发者最先感到的会是价格——而且就在同一个 key 上。

## 参考来源

- Redwood Research，[Could Chinese IP theft destroy the US AI lead?](https://www.redwoodresearch.org/blog/could-chinese-ip-theft-destroy-the)（James Lucassen、Buck Shlegeris，2026-12-30）
- Google，[Unauthorized exfiltration from a testing environment](https://blog.google/innovation-and-ai/technology/safety-security/unauthorized-exfiltration-testing-environment/)（2026-12-29）
- Epoch AI，[ECI](https://epoch.ai/eci)（文中引用的 2026-12-22 分数）
- Ramp Economics Lab，[Cheap, open-source models are a cost-effective option for enterprise cybersecurity](https://ramp.com/data/open-source-models-for-enterprise-cybersecurity)（2026-12-21）
- Poixe AI，[`/v1/models`](https://api.poixe.com/v1/models) 与 [poixe.com/pricing](https://poixe.com/pricing)（188 个模型 ID 与 8 折价，2026-12-31 核对）
