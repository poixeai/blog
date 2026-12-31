---
title: "LeCun 说「举一个我说错的例子」，有人做了 yann.ml 列了 18 条，还顺带实测了模型（2026-12）"
pubDatetime: 2026-12-31T09:32:00Z
modDatetime: 2026-12-31T09:32:00Z
description: "LeCun 12 月 5 日在 X 上让人举例，Mikhail Samin 做了 yann.ml：18 条有日期的「LLM 做不到」判断，逐条配反例。LeCun 12 月 28 日回了三点，网站又用 IntPhys 2（GPT-6.3 Astra 98.3%）和一道自造的推桌子题（GPT-6.1 Sol、Claude Opus 5.6 各 20/20）回了回去。"
tags: [yann-lecun, llm, ai-safety, benchmark, model-testing]
draft: false
ogImage: "../../../assets/images/blog/yann-ml-lecun-predictions-cover.png"
---

![yann.ml/table：LeCun 2022 年 1 月关于「推桌子」的说法，和 2010 年就写过同一个例子的百科页面](../../../assets/images/blog/yann-ml-lecun-predictions-cover.png)

*截图：yann.ml/table，2026-12-31 — 左边是 LeCun 2022 年的说法，中间是他举的黄色示意图，下面是 2010 年就写过同一个例子的百科页。*

2026 年 12 月 5 日，Yann LeCun 在 X 上发了一句挑战：「举一个你认为我说错了的例子，我会告诉你你是怎么完全误解了我的话。」三周后，AI Governance and Safety Institute 的 Mikhail Samin 用一个网站回答了他：**yann.ml**。上线时列了 11 条，当天扩到 18 条。12 月 28 日它上了 Hacker News 首页，当晚马斯克转发配文只有一个「lol」。

这个网站不是情绪输出：每一条都是 LeCun 某年某月说过的原话，配日期、原始出处（演讲录像、PPT 页码、论文、推文）和后来发生的事，每条下面还专门有一栏「他还能怎么辩」。它也主动承认有三条判断至今仍成立。

## 18 条，分四组

网站把清单分成「物理世界」4 条、「思考」6 条、「数学与科学」6 条、「自主行动」2 条。几条最硬的：

| LeCun 说过 | 时间 | 网站给的反例 |
|---|---|---|
| 世上没有任何文字能解释推桌子时桌上的东西会跟着动，GPT-5000 也学不会 | 2022-01 | 16 个月后 GPT-4 答对了（而且 2010 年一篇百科就用了同一个例子） |
| LLM 没有任何物理直觉 | 2023-01 | 两年后 ChatGPT 通过了他自己出的物理测试 |
| 自回归 LLM 不可能推理，换什么架构都一样 | 2024-06 | 不到 12 周 OpenAI o1 发布；他后来也写了「你们描述的系统确实会推理」 |
| 自回归 LLM 无法规划 | 2023-09 | 26 个月后追平顶尖的经典规划器 |
| 长回答注定出错（PPT 写到 2025 年 12 月） | 2023–2025 | DeepSeek-V3.2 在 AIME 上拿到 94%，每题输出约 1.5 万 token |
| AI Agent 十年内写不出被顶会接收的论文 | 2025-01 | 不到五个月 |
| LLM 无法为新问题发明解法 | 2025-03 | 八周后 Google AlphaEvolve 做到了 |
| LLM 不擅长用搜索、计算器（2023-04 起的 PPT） | 2023-04 | Meta 自家 Toolformer 团队十周前就做出来了 |

网站认为至今仍成立的三条：LLM 还是会幻觉；AI 还不能像青少年那样 20 小时学会开车；机器人还不能打扫房间、做饭、修马桶。它也撤掉了自己的一条例子——去听了演讲录音、不只看了 PPT 之后，承认 LeCun 确实说过 LLM 可以扩展成会用工具的。

## 「按他自己的规则，DeepSeek 还是 LLM」

最有意思的不是某个 benchmark，而是一个定义。LeCun 的防守一直是：能做到这些的系统「已经不是自回归 LLM 了」。但 2026 年 8 月 4 日他自己立了判据：经过强化学习微调的自回归 LLM，**「仍然是自回归 LLM」**；只有生成多个序列再挑最好的那个，才算不是。

yann.ml 说 DeepSeek 的 R1、V3.2 恰恰绕不过这条：它们是 RL 微调的，推理代码逐个 token 只采样一条序列，而它们会推理。12 月 LeCun 自己还点名 RLVR（可验证奖励的强化学习）是今天助手会推理的两种方式之一。所以按他本人的规则，自回归 LLM 可以推理。

## LeCun 的回复，和对回复的回复

LeCun 12 月 28 日回了一帖（网站截的那张图显示 50.8K 浏览、317 赞）。开头是「我不会浪费时间逐条回应」，然后三招：他说的一直是「纯」自回归 LLM；今天的助手强是因为外面套了 harness、搜索和工具；物理直觉仍然没有，并甩了一篇视频训练的非 LLM 论文（arXiv 2502.11831），「It's JEPA, not an LLM」。他也说从没讲 LLM 不擅长数学，说的是不擅长算术。结尾是：「很遗憾你没有更有产出的事情可以度过你的人生。」

Samin 注册了 lecun.ml，跳转到逐条回复页 **yann.ml/reply**（12 月 29 日）。最有力的是数字：

- **IntPhys 2**，FAIR 自家的直觉物理基准：瞎猜 50%，V-JEPA 2 拿 57.5%，人类 96.4%。Center for AI Safety 公开榜上 GPT-6.2 Astra 是 85.6%，一年前最好的模型是 63.4%。网站自己跑 GPT-6.3 Astra：**98.3%**，每个视频只看一次、只答一次、不用工具。
- **污染核查**：Meta 2026 年 11 月发论文说，把 IntPhys 1 里「不可能视频」中可见的剪辑点修掉之后，V-JEPA 2 / 2.1 从 87–92% 掉到 65–69%；而这些剪辑点本身就足以判断「不可能」，准确率 99.8%。
- **任务时长**：METR 的 50% 可靠度任务长度，从 GPT-4 的几分钟涨到 GPT-6 Astra 的约 **40 小时**（95% 区间 13–2,645 小时）。网站自己标注最新估计很粗。

这个页面是 advocacy，不是审稿——例子和测试都是 Samin 挑的，他也直说想拉 LeCun 一起认真谈 AI 风险。它还主动承认：LLM 是单视频判断，JEPA 是两两比较，给 LLM 的任务其实更难。

## 那道自造的推桌子题

为了回应「GPT-4 只是记住了」，网站编了一道网上没有的物理题：一张水平桌子，两条腿垫在冰块上、两条架在砖上，桌上放着弹珠、书和一杯满到边的水，隔天再看。**GPT-6.1 Sol 和 Claude Opus 5.6 各 20 次全对**；Gemini 3.1 Pro 90%，DeepSeek-V4 Pro 55%，Nvidia 的 Nemotron 3 Ultra 50%，Llama 3.1 只有 5%。120 条答案全部公开。

![Yann LeCun 12 月 28 日在 X 上的回复，yann.ml 截的图](../../../assets/images/blog/yann-ml-lecun-predictions-2.png)

*截图：LeCun 12 月 28 日的 X 回复，yann.ml 截取 —「I'm not going to waste my time responding to every example.」*

## 自己复现要多少钱

这些测试里的模型大多在 Poixe 上，想复现可以按 8 折价跑（价格源 2026-12-31 17:00 CST 抓取）：

| 模型 | Poixe ID | 折前（每百万 输入/输出） | 8 折 |
|---|---|---|---|
| Claude Opus 5.6 | `claude-opus-5-6` | $4 / $20 | $3.20 / $16 |
| GPT-6.3 Astra | `gpt-6.3-astra` | $8 / $40 | $6.40 / $32 |
| GPT-6.2 Astra | `gpt-6.2-astra` | $8 / $40 | $6.40 / $32 |
| GPT-6.1 Sol | `gpt-6.1-sol` | $2 / $10 | $1.60 / $8 |
| Gemini 3.1 Pro | `gemini-3.1-pro-preview` | $2 / $12 | $1.60 / $9.60 |
| DeepSeek-V4 Pro | `deepseek-v4-pro` | 高峰 $1.32 / $3.96（空闲 $0.66 / $1.98） | 高峰 $1.0746 / $3.2239（空闲 $0.5373 / $1.6119） |

唯一没法测的，是 LeCun 更大的那个主张：LLM 这条路走不到人类级智能。网站自己也承认，更有用的结论要小得多——那些「模型永远做不到某件事」的精确预测，保质期都很短。

## 参考来源

- yann.ml — https://yann.ml/ （18 条判断，2026-12-27 上线）
- yann.ml/reply — https://yann.ml/reply （逐条回复，2026-12-29）
- yann.ml/table 与那道更难的题 — https://yann.ml/table#harder
- yann.ml/intphys2 （GPT-6.3 Astra 98.3%） — https://yann.ml/intphys2
- Yann LeCun 的挑战帖，X，2026-12-05 — https://x.com/ylecun/status/2129340287189418026
- Yann LeCun 的回复帖，X，2026-12-28 — https://x.com/ylecun/status/2137661477037244685
- Center for AI Safety 公开榜 — https://dashboard.safe.ai/#vision
- METR 能力更新，2026-11-20 — https://metr.org/blog/2026-11-20-q4-2026-capability-update/
- OfficeChai，2026-12-31 — https://officechai.com/ai/yann-ml-and-lecun-ml-ai-researcher-mikhail-samin-launches-two-websites-to-fact-check-yann-lecuns-predictions-on-llms/
- Poixe `/v1/models` 与价格源 `backend.poixe.com/api/tool/price_v2`，2026-12-31 17:00 CST — https://poixe.com/pricing
