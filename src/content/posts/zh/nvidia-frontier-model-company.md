---
title: "英伟达说它要做前沿模型公司：Nemotron 4、三个合作伙伴，和榜单上 13 分对 65 分的差距（2026 年 12 月）"
pubDatetime: 2026-12-24T17:10:00Z
modDatetime: 2026-12-24T17:10:00Z
description: "12 月 22 日黄仁勋在 No Priors 播客上说「Nvidia 要做前沿 AI 模型公司」：物理 AI、机器人、自动驾驶、生物都说自己在前沿，只有语言承认落后。这篇拆开他的原话、与 Mistral、Perplexity、Cognition 的分工、Nemotron 在 Artificial Analysis 上 13 分的真实位置，以及开发者现在哪里能调用。"
tags: [nvidia, nemotron, open-weights, model-release]
draft: false
ogImage: "../../../assets/images/blog/nvidia-frontier-model-company-cover.png"
---

![英伟达新闻室：NVIDIA Open Models Advance Frontier for Enterprises and Industries，2026 年 12 月 1 日](../../../assets/images/blog/nvidia-frontier-model-company-cover.png)

*截图：nvidianews.nvidia.com，2026 年 12 月 1 日。这场访谈建立在 Nemotron 4 的这次发布之上。*

过去两个月，黄仁勋要回答的问题基本是两件事：芯片对华销售，以及和一位被指为中国情报人员的女性的婚外情。这周他换了个题目：英伟达到底算一家什么公司？12 月 22 日上线的 No Priors 播客里，他的回答是——现在也算模型公司了，「Nvidia 要做一家前沿 AI 模型公司」。

这段话 12 月 24 日在 Hacker News 拿到 210 分。口号之外，细节其实更有意思。

## 他到底说了什么

黄仁勋列了五条开源模型线，说其中四条自己就在前沿：

| 模型线 | 领域 | 他的说法 |
|---|---|---|
| Nemotron | 语言 | 落后前沿，是这次要补的短板 |
| Cosmos | 物理 AI / 世界模型 | 前沿 |
| GR00T | 人形与关节机器人 | 前沿 |
| Alpamayo | 自动驾驶与导航 | 前沿 |
| BioNeMo | 生物 | 前沿 |

原话是：「除了语言，我们都在前沿。其他每个领域的前沿都是我们定义的。现在我们要把自己推到语言的前沿。」

语言这条线的打法是联盟，不是做聊天机器人：英伟达训基座，合作伙伴做后训练。他点名 Perplexity、Mistral 和 Cognition，「我们做底层核心，他们去做微调、做强化学习，把它拉到极高的水平」，并预测「Nemotron 4 会让我们非常接近前沿」。他并不指望在通用模型上赢 OpenAI、Anthropic、Google 或 xAI：「我们的目标是接近，然后靠后训练做到超强。」

## 现成的证据：Mistral 5

Mistral 12 月 17 日放出了 Mistral 5 Nano 和 Flash 的预览版。英伟达的 Bryan Catanzaro 说这两款模型是「基于 Nemotron 4 Lightning 和 Super 基座模型」做出来的，属于 Nemotron 联盟的产物。但 Mistral 自己的发布博文从头到尾没提 Nemotron 4，VentureBeat 还报道两款模型是从零预训练的。iTWire 的解释是：两家一起训出来的基座，就是英伟达以后要挂自己名字发的模型。两边都没明说，所以「Mistral 5 就是 Nemotron 4」目前只能当合理推测。Mistral 自己 API 的定价是 Nano 每百万 token $0.105/$0.30、Flash $0.21/$0.60，Nano 一张 H100 或 H200 就能跑。

Nemotron 4 本身是 12 月 1 日在 GTC 华盛顿宣布的：首发 Nemotron 4 Super，时间点是 2027 年初，后面还有 Ultra 和 Lightning；同批还有 Nemotron 3.5 Decision、Model Risk Bench、GR00T 2、Alpamayo 2 Edge 和 CodonFM 5B。英伟达称 CrowdStrike、Microsoft、Rockwell Automation 和 Salesforce 用自己的数据对 Nemotron 做后训练后，准确率最高提升 60%、推理最快 3 倍——这些是合作伙伴自报的数字，不是独立测试。

## Nemotron 的真实位置

Artificial Analysis 测过 23 个英伟达模型。语言模型最高分是 Nemotron 3.5 Super VL，在 Intelligence Index（v5.1.1）上拿 **13 分**，每个测试任务成本 $0.88。

| 模型 | 智能指数 | 备注 |
|---|---|---|
| Claude Opus 5.6 (max) | 65 | 榜单第一 |
| Kimi K3.1 Pro (Max) | 43 | 开源权重最高分 |
| DeepSeek V4.1 Flash 1214 (Max) | 40 | 开源第二 |
| Nemotron 3.5 Super VL | 13 | 英伟达最高，120B 总参 / 12B 激活，1M 上下文，OpenMDW-1.1 |

Sulat 读同一张榜时指出，前五名（59 到 65 分）全部来自 Anthropic、OpenAI 和 Google。所以黄仁勋那句话的老实版本是：在自家那几项（大多数由自己发布的）领域测试里，英伟达确实在前沿；在文本上，差着大概一代。

## 现在哪里能调用 Nemotron

英伟达自己的仓库已经挂在 Hugging Face（BF16 权重，抓取时近一个月下载 75,212 次）；OpenRouter 上有 9 个 `nvidia/*` 端点，其中 4 个带 `:free` 变体：`nemotron-3.5-super-vl`、`nemotron-3.5-lightning`、`nemotron-3-ultra-550b-a55b`、`nemotron-3-nano-omni-30b-a3b-reasoning`。

![OpenRouter：Nvidia Nemotron 3.5 Super VL 的定价与路由，2026 年 12 月 25 日](../../../assets/images/blog/nvidia-frontier-model-company-2.png)

*截图：openrouter.ai/nvidia/nemotron-3.5-super-vl，2026-12-25 抓取。页面显示每百万 token $0.06/$0.35、1.0M 上下文；免费端点会按 NVIDIA 的试用条款记录提示内容。*

Poixe AI 目前没有 Nemotron 也没有 Mistral，188 个模型 ID 集中在 OpenAI、Anthropic、Google、xAI、Qwen、Kimi、DeepSeek 和豆包。不过榜单上的开源头部都在：`kimi-k3`、`deepseek-v4-flash`、`deepseek-v4-pro` 以及 Qwen3 系列，按标价 0.8 折、$5 起充。

## 访谈的另一半

- **芯片**：凡是终端用途有疑问的地方，「我们会在整条供应链上保留技术的所有权」（Axios 报道）——也就是从卖变成租。
- **安全监管**：Sulat 报道黄仁勋说董事会将监管 AI 安全，因为英伟达已经是模型公司；Vector Wire 报道公司招了美国情报界老兵、将设向董事会汇报的首席合规官（单一信源）。
- **行业组织**：12 月 21 日，英伟达和 SpaceXSI 一起加入 Frontier Model Forum，成员包括 Anthropic、Google、Meta、Microsoft 和 OpenAI。
- **值得质疑的地方**：一家给 OpenAI、Anthropic、Google 卖算力的公司，同时做后训练去下游和它们竞争，等于在跟自己的客户抢生意；它承诺的「接近前沿」的基座模型，至今没公布参数规模、许可证和任何评测分数。

## 参考来源

- No Priors 播客，黄仁勋与 Gavin Baker，2026-12-22 发布：https://www.youtube.com/watch?v=RW2ExRs1U3o
- Axios，Huang admits hurting "the American public" with affairs（2026-12-22）：https://www.axios.com/2026/12/22/nvidia-huang-interview-no-priors
- NVIDIA Newsroom，NVIDIA Open Models Advance Frontier for Enterprises and Industries（2026-12-01）：https://nvidianews.nvidia.com/news/nvidia-open-models-advance-frontier-for-enterprises-and-industries
- Artificial Analysis，NVIDIA Models 与 Intelligence Index v5.1.1：https://artificialanalysis.ai/models/creators/nvidia（2026-12-25 访问）
- Hugging Face，`nvidia/NVIDIA-Nemotron-3.5-Super-VL-120B-A12B-BF16`：https://huggingface.co/nvidia/NVIDIA-Nemotron-3.5-Super-VL-120B-A12B-BF16
- OpenRouter models API 与 `openrouter.ai/nvidia/nemotron-3.5-super-vl`（2026-12-25）
- Frontier Model Forum，NVIDIA and SpaceXSI join（2026-12-21）：https://www.frontiermodelforum.org/updates/announcement-nvidia-and-spacexsi-join-the-frontier-model-forum/
- iTWire，Mistral 5 arrives with NVIDIA's fingerprints（2026-12-18）；Vector Wire、Sulat AI 报道（2026-12-24）
- Poixe AI `GET https://api.poixe.com/v1/models` → 188 个 ID，无 Nemotron、无 Mistral（2026-12-25）
