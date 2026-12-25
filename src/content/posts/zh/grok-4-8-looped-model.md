---
title: "Grok 4.8 改用 1.8T 循环模型：Musk 圣诞夜改了计划，1.7T 被换下"
pubDatetime: 2026-12-25T10:25:00Z
modDatetime: 2026-12-25T10:25:00Z
description: "Musk 12 月 24 日在 X 上说，Grok 4.8 改用 1.8T 的循环模型，理由是它「远超」原定的 1.7T 非循环模型；没有基准分数、没有模型卡、没有 API 标识符、没有价格。循环模型是什么、哪些还没公布、现在能在 Poixe AI 上怎么用 Grok。"
tags: [grok, xai, model-release, looped-model]
draft: false
ogImage: "../../../assets/images/blog/grok-4-8-looped-model-cover.jpg"
---

![Elon Musk 在 X 上发布的训练损失曲线：橙色 xGift - 1p8T 与白色 1p7T、白色虚线 1p7T final 的对比](../../../assets/images/blog/grok-4-8-looped-model-cover.jpg)

*Musk 12 月 18 日公布路线图时贴出的曲线图：橙色是 `xGift - 1p8T`，白色是 `1p7T`，白色虚线是 `1p7T final`，测试设置为 pre-ai-coding 32k。来源：[@elonmusk](https://x.com/elonmusk/status/2133743338071212488)，2026 年 12 月 18 日。*

Grok 4.8 在发布前几天换了「身体」。**2026 年 12 月 24 日 22:08 UTC**，Elon Musk 在 X 上发帖说，xAI 决定让 Grok 4.8 用 1.8 万亿参数的**循环（looped）**模型，而不是 12 月 17 日他点名给这个版本号的 1.7T 非循环模型。到 12 月 25 日 UTC 上午，这条帖有 534 万浏览、4.16 万点赞。

> 「We decided to go with the 1.8T looped model for Grok 4.8, as it far outperformed the 1.7T unlooped. The 1.8T is now in RL and climbing. Will release at least a beta version of it shortly after Christmas. The 3.6T looped model has started training and has a lot more unique training data. About 20 days to completion.」

这是换方案，不是发布。两次发帖之间改了什么，看表最清楚：

| 模型 | 12 月 18 日 01:57 UTC 帖 | 12 月 24 日帖 |
|---|---|---|
| 1.7T 非循环 | 「下周作为 Grok 4.8 发布」，「比 Grok 4.7 大幅提升，但还不是领先模型」 | 被移出 4.8，没交代去哪 |
| 1.8T 循环 | 「约 3 到 4 周后作为 Grok 4.9 发布」 | 变成 Grok 4.8，正在 RL（「还在涨」），圣诞后至少发一个 beta |
| 3.6T 循环 | 「圣诞夜开始训练」 | 已开始训练，约 20 天完成 |

换方案前两天（12 月 22 日），Musk 已经在一条回复里说过「1.8T 循环模型这周训练完，是真的（It's legit）」；同一条里他把 3.6T 循环模型形容为「太大、没法高效服务，但它会是个很好的老师 / RL 评估器」。

## 循环模型是什么

普通模型把每个 token 送进一长串**各不相同**的层里算一遍。循环模型把同一个层块**重复算好几遍**：参数量不涨，每个 token 的计算量涨。代价也很直接——每次回答要花更多算力，所以 Musk 才会说 3.6T 循环模型「没法高效服务」。

同一周就有一个公开可跑的例子。NVIDIA 的 Nemotron Labs 在 2026 年 12 月 22 日放出 **Dory2.0 4B**：共 52 个独立层，14 层输入块 + 24 层循环块（每个请求跑 1 到 4 遍）+ 14 层输出块，循环次数是请求参数。按 NVIDIA 自己的数字，从 1 遍到 4 遍，AIME25 从 **74.8 升到 94.6**，SWE-bench Verified 从 **47.1 升到 65.5**，同时输出 token 比 1 遍少 34%–44%。方法来自 10 月的论文 *One Model to Loop Them All: Elastic Latent Recurrence for Language Models*（arXiv 2610.12582）。

但那是 NVIDIA 的 4B 模型，不是 xAI 的。xAI 没有公布任何循环 Grok 的架构细节：循环多少层、跑几遍、推理时能不能调遍数，全都不知道。

## 还没公布的：几乎所有关键信息

「远超 1.7T」是 xAI 内部测试的说法，Musk 没给数字，也没有第三方实验室跑过这个 1.8T 模型。纸面上两个候选很接近——1.8T 对 1.7T，只差 0.1T 参数（约 6%），真要是大幅胜出，只能靠重复计算和 Musk 从 12 月 18 日就在夸的「好得多的数据」。

截至 12 月 25 日仍没公布的有：确切的 beta 日期、基准分数、模型卡、API 模型 ID、价格，以及 beta 先在 App、网页还是 API 上线。「圣诞后不久」是目前唯一的说法。

![xAI 文档 Models 页面：GROK 4.7 带着 Latest 标签，500k 上下文，输入 $2.00 / 输出 $6.00 每百万 token](../../../assets/images/blog/grok-4-8-looped-model-2.png)

*xAI 文档的 Models 页面（2026 年 12 月 25 日截图）：`grok-4.7` 仍带着 Latest 标签，500k 上下文、$2.00 输入 / $6.00 输出每百万 token。页面上还没有 Grok 4.8。*

## 这期间在 Poixe AI 上用什么

Poixe AI 的模型列表（`https://api.poixe.com/v1/models`）在 **2026 年 12 月 25 日**返回了 **188 个模型 ID**，其中最新的 Grok 还是 `grok-4.7`，没有 `grok-4.8`。等 xAI 放出 beta 的 ID，切换只是改一个 `model` 字段——但先回 `/v1/models` 确认准确写法。

`grok-4.7` 官方价是每百万 token 输入 $2.00、缓存输入 $0.50、输出 $6.00；Poixe 当前按 **8.0 折**计费：

| `grok-4.7` | 官方价 | Poixe AI（8.0 折） |
|---|---|---|
| 输入 | $2.00 | $1.60 |
| 缓存输入 | $0.50 | $0.40 |
| 输出 | $6.00 | $4.80 |
| 提示 ≥ 20 万 token（输入 / 缓存 / 输出） | $4.00 / $1.00 / $12.00 | $3.20 / $0.80 / $9.60 |

Base URL 是 `https://api.poixe.com/v1`（OpenAI 兼容），最低充值 $5，请求 120 秒超时。最小验证：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"grok-4.7","messages":[{"role":"user","content":"hi"}]}'
```

还有一个要留意的地方：如果 xAI 给循环的 1.8T 定价时按各家给推理算力定价的惯例来，那每百万 token 的标价不是账单，**每个成功任务的成本**才是。Dory2.0 的模型卡说的就是这件事——两遍循环时，它在 13 项基准里有 10 项的单任务成本比 1 遍更低，尽管每个 token 的计算量变大了。在 xAI 拿出数字之前，别先按「一定便宜」做预算。

## 参考来源

- Elon Musk 的 X 帖，2026-12-24 22:08 UTC：https://x.com/elonmusk/status/2136222634945790377
- Elon Musk 的 X 帖，2026-12-18 01:57 UTC（路线图与曲线图）：https://x.com/elonmusk/status/2133743338071212488
- Elon Musk 的 X 回复，2026-12-22 05:30 UTC：https://x.com/elonmusk/status/2135246488980639990
- xAI 文档 Models 页（2026-12-25 核对）：https://docs.x.ai/developers/models
- xAI 文档 Grok API 定价：https://docs.x.ai/developers/pricing
- NVIDIA Nemotron Labs Dory2.0 4B 模型卡：https://huggingface.co/nvidia/NVIDIA-Nemotron-Labs-Dory2.0-4B-BF16
- 论文 *One Model to Loop Them All: Elastic Latent Recurrence for Language Models*：https://arxiv.org/abs/2610.12582
- Poixe AI 模型列表（188 个模型，2026-12-25 核对）：https://api.poixe.com/v1/models
- Poixe AI 价格页：https://poixe.com/pricing
- Poixe AI 计费文档（官方成本 × 平台折扣）：https://docs.poixe.com/en/docs/models-pricing/pricing
