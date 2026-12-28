---
title: "Grok 4.8 的内部分数出来了：1.8T 候选在 AA 指数上 56.8 分排第 6，但发布日和 API 价格都没有"
pubDatetime: 2026-12-28T14:36:00Z
modDatetime: 2026-12-28T14:36:00Z
description: "马斯克 12 月 27 日贴出一张 Artificial Analysis Intelligence Index v5.1.1 图表，里面混进五个 xAI 内部检查点：1.8T frontrunner 56.8 分（AA 47 个已发布模型里第 6）、500B 候选 46.7、1.8T SFT base 38.1、1.7T SFT base 32.6；在售的 Grok 4.7 是同图的 34.4 分。一天过去，AA 公开榜和 xAI 官方文档都还没有 Grok 4.8 的条目、ID 和价格。"
tags: [grok, xai, artificial-analysis, benchmarks, model-release]
draft: false
ogImage: "../../../assets/images/blog/grok-4-8-aa-checkpoint-chart-cover.jpg"
---

![马斯克贴出的 Artificial Analysis Intelligence Index v5.1.1 图表，五个紫色斜纹柱是 xAI 内部检查点，分数分别为 56.8、46.7、43.1、38.1、32.6](../../../assets/images/blog/grok-4-8-aa-checkpoint-chart-cover.jpg)

*2026 年 12 月 27 日 05:07 UTC 马斯克上传到 X 的图。紫色斜纹柱是 xAI 内部检查点，其余是已发布模型；最上面是 Claude Opus 5.6 的 65.2 分，下方加了黑框的是在售的 Grok 4.7，34.4 分。*

从平安夜到现在，Grok 4.8 的公开数字几乎全是马斯克在自己账号上一张一张截图放出来的。最新一张是 27 日回复 Epic 创始人 Tim Sweeney 时贴的 Artificial Analysis Intelligence Index v5.1.1 图表：47 个已发布模型中间插了五个 xAI 内部检查点，配一句「这是最近一次 AA 基准，之后我们又做了很多改进」。

这和他一周前说的是同一批模型：Grok 4.8 用 1.8T 环路模型，更大的 3.6T 环路线路大约 24 日开训。架构那篇看介绍过的[上一篇](https://poixeai.github.io/blog/posts/zh/grok-4-8-looped-model/)。

## 图上有什么

| 马斯克图中的柱子 | 分数 | 图上的名次 |
| --- | --- | --- |
| 1.8T frontrunner（xAI 内部） | 56.8 | #6 |
| d47-500B front runner（xAI 内部） | 46.7 | #13 |
| d47-1224-soup (-a)（xAI 内部） | 43.1 | #17 |
| 1.8T SFT base（xAI 内部） | 38.1 | #20 |
| 1.7T SFT base（xAI 内部） | 32.6 | #29 |
| Grok 4.7 (xhigh)，今天在售 | 34.4 | #26 |

56.8 这根柱子两边的已发布模型：

| 模型 | 分数 | 名次 |
| --- | --- | --- |
| Claude Opus 5.6 | 65.2 | #1 |
| Claude Fable 5.2 | 61.9 | #2 |
| GPT-6.3 Astra (max) | 61.5 | #3 |
| Gemini 4 Neon (xhigh) | 59.4 | #4 |
| Claude Sonnet 5.6 (max) | 59.3 | #5 |
| **1.8T frontrunner** | **56.8** | **#6** |
| Gemini 4 Carbon (high) | 55.3 | #6 |
| Gemini Helium (xhigh) | 55.3 | #7 |
| Claude Opus 5.5 (max) | 55.1 | #8 |
| GPT-6.2 Sol (max) | 53.8 | #9 |

引用这张图之前，图里两个脚注比分数本身更值得读。名次写的是「对 AA 47 个已发布主力模型的真实排位」，并且「内部变体不会把已发布模型的名次往下挤」，所以 #6、#13、#17、#20、#29 各出现了两次。分数则是「待定任务区间的中点」——有些任务还没跑完，图上用黑色须线标出精确的最小/最大值（1.7T 那根柱子上能看到）。

## 这组数字实际说明了什么

- **同一个 1.8T 底座，SFT 到 RL：38.1 → 56.8，加 18.7 分。** 马斯克自己说 frontrunner 不是定稿：贴图时补了「之后我们又做了很多改进」，并且说 1.8T 当时还在强化学习里往上走。
- **1.7T SFT 32.6 对比 1.8T SFT 38.1：** 光是把参数从 1.7T 换成 1.8T、还没做后训练就已经 +5.5，这也正是他说的换掉 1.7T 非环路版本的理由。
- **500B 那个候选（d47-500B front runner）46.7 分**，落在 #13，在 GPT-6.1 Terra（47.1）和 Muse Wonder Full（46.5）之间，高于 Kimi K3.2 Flash（43.7）、MiniMax-M4（43.4）和 Kimi K3.1 Pro（43.2）。马斯克对它的评价是「那小个儿 500B 的 Baby Grok 真挺棒，快得离谱」。
- **跟在售模型比：** Grok 4.7 在同一张图上 34.4 分、第 26 名，也就是说 1.8T frontrunner 比 xAI 今天真正在卖的东西高 22.4 分。12 月 28 日 22:30 查 Artificial Analysis 的公开模型页，Grok 4.7 (xhigh) 显示 34.39，图上这些公开成绩对得上。

## 两条自报的说法，都没有测试集

27 日 18:24 UTC 马斯克又发了一条，没有数字也没有附件：「今早的最新结果显示，Grok 1.8T 在真实世界的芯片设计上已经达到或超过所有（公众可用的）前沿模型。」

没有任务集、没有对比名单、没有评分口径和原始输出，xAI 也没为 1.8T 发任何技术材料。

更早回复 Tim Sweeney 时他说，Grok 4.8 在多项基准上压着 Neon，但如果泄露的 Neon 2 数字准确，「我们可能需要 3.6T 才能追上 Neon 2」。那张 Neon 2 表本身就是重制图，底注把 Neon 2 的数字标成了预测值。

## 到 12 月 28 日为止还缺什么

- **Artificial Analysis 自己的榜：** 没有 Grok 4.8 也没有 1.8T 的条目，Grok 那栏还是 Grok 4.7 (xhigh) 34.39。AA 只排自己发布的版本，xAI 自己渲染的图进不了它的榜。
- **xAI 自己的文档：** `docs.grok.com/developers/models`（docs.x.ai 现在跳到这里）的 **Latest** 徽章仍然挂在 Grok 4.7 上：500k 上下文，输入 $2.00、缓存输入 $0.50、输出 $6.00 每百万 token，请求达到 20 万 token 按 $4 / $1 / $12 计。12 月 28 日 22:30 没有 `grok-4.8` 的 ID、价格或模型卡。
- **传言：** 28 日 testingcatalog 发帖问「是不是在暗示 Grok 4.8 明天终于要发了？」——535 个赞的猜测，不是官方口径。
- **有记录的：** 只有马斯克 24 日说「圣诞后不久至少出 beta」、27 日这张图和芯片设计那条帖，以及 24 日前后开训的 3.6T。别的没有。

![docs.grok.com 模型页，2026 年 12 月 28 日：Latest 仍在 Grok 4.7，500k 上下文，输入 $2.00、输出 $6.00 每百万 token](../../../assets/images/blog/grok-4-8-aa-checkpoint-chart-2.png)

*28 日的 docs.grok.com 模型页。侧栏的 Latest 徽章还在 Grok 4.7 上，500k 上下文、每百万 token $2.00 / $6.00，没有 Grok 4.8 的卡片、ID 或价格。*

## 想先用上 Grok 的话

今天真能应答的还是 Grok 4.7。它在 Poixe 的模型列表里（`grok-4.7`，28 日 `GET https://api.poixe.com/v1/models` 返回 188 个 ID 中的一条），Poixe 按 xAI 牌价 8 折计费、$5 起充：

| 每百万 token | xAI 牌价 | Poixe（8 折） |
| --- | --- | --- |
| 输入（<20 万 token 提示） | $2.00 | $1.60 |
| 缓存输入 | $0.50 | $0.40 |
| 输出 | $6.00 | $4.80 |
| 输入 / 缓存 / 输出（≥20 万 token） | $4.00 / $1.00 / $12.00 | $3.20 / $0.80 / $9.60 |

在官方放出 API ID 之前，4.8 没有可以自己测的东西。下一批分数大概还是同样的形式：一张没有模型卡的截图。

## 参考来源

- 图表帖（2026-12-27 05:07 UTC）：https://x.com/elonmusk/status/2137052839180681674
- 回 Tim Sweeney 谈 Neon 和 3.6T：https://x.com/elonmusk/status/2137043760143814680
- 谈 500B 小模型：https://x.com/elonmusk/status/2137056991436538192
- 芯片设计说法（2026-12-27 18:24 UTC）：https://x.com/elonmusk/status/2137253348294434837
- Artificial Analysis 公开模型页（2026-12-28 查）：https://artificialanalysis.ai/models
- xAI 模型文档：https://docs.grok.com/developers/models
- testingcatalog 的发布猜测：https://x.com/testingcatalog/status/2137318526696460621
- Poixe 模型列表与价格：`GET https://api.poixe.com/v1/models`、`https://backend.poixe.com/api/tool/price_v2`
