---
title: "「别按 Claude API 原价付费」在 HN 拿了 745 分：这笔成本账怎么算，8 折能改变什么（2026）"
pubDatetime: 2026-12-20T09:15:00Z
modDatetime: 2026-12-20T09:15:00Z
description: "12 月 15 日一篇博文说 Anthropic API 定价不在「成本-智能」前沿上：Claude Fable 5.2 每任务比 GPT-6.3 Astra 贵 4.3 倍，只多 0.74 分。帖子在 HN 拿到 745 分。本文核对了各家官方价，说清哪些站得住、哪些没提，以及中转 8 折能改和不能改的东西。"
tags: [claude, 价格, api-gateway, llm]
draft: false
ogImage: "../../../assets/images/blog/dont-pay-claude-api-rates-cover.png"
---

![Hacker News 帖子「Don't pay Claude API rates」，745 分，评论区已在按价格和智能指数排模型](../../../assets/images/blog/dont-pay-claude-api-rates-cover.png)

*Hacker News 讨论帖，2026-12-20 截图：745 分、343 条评论，最高赞评论已经开始按混合 $/M 给模型排表。*

2026 年 12 月 15 日，Lukas Schwab 发了一篇博文 [Don't Pay Claude API Rates](https://lukasschwab.me/blog/gen/dont-pay-claude-api-rates.html)（别按 Claude API 原价付费）。五天之后，它在 Hacker News 的帖子拿到 **745 分、343 条评论**。论点很短：同等能力下，Anthropic 的 API 每任务贵得离谱，按官方价付费像是冤大头。这话对任何按 Token 卖 Claude 的人都是正面挑战——包括中转站。所以我们去核了一遍。

## 这篇文章到底说了什么

- 尺子用的是 Artificial Analysis 的**智能指数**对**跑完这套评测的成本**——看每任务成本，不看每 Token 单价。
- Anthropic 唯一留在成本-智能虚线上的模型是 **Claude Fable 5.2**，而且只是因为它指数最高。
- Fable 5.2 比 **GPT-6.3 Astra 每任务贵 4.3 倍**，换来的只是 **+0.74 分**。
- OpenAI 和 Anthropic 这两款旗舰现在的 Token 单价一样：**输入 $8 / 输出 $40（每百万）**。（原文写成「$40/M input、$8/M output」，顺序写反了；两家的官方价目表都是输入 $8、输出 $40。）
- 差距来自**每任务 Token 数**：同样的活，Claude 花的 Token 更多。作者说自己因此把 Claude 从基准测试里删了。
- HN 评论区的跟进很自然：一位 LeoPanthera 直接按 OpenRouter 价格做了「每分智能多少钱」的表；pcthrowaway、iancarroll 两条回复指出 $/M 输出价看不出一个模型要花多少 Token 才能干完活。

![Artificial Analysis 智能指数与跑评测成本散点图，2026 年 12 月](../../../assets/images/blog/dont-pay-claude-api-rates-2.png)

*原文引用的那张图：Artificial Analysis 智能指数 vs 跑完整套指数评测的成本（artificialanalysis.ai，2026-12-15）。*

## 核对后站得住的部分

Anthropic 官方定价页（2026-12-20 查）跟原文的每 Token 数字一致，Poixe 价格表里这些模型列的「官方价」也是同一组数：

| 模型 | 输入 / 百万 | 5 分钟缓存写入 | 缓存命中 | 输出 / 百万 |
|---|---|---|---|---|
| Claude Fable 5.2 | $8 | $10 | $0.20 | $40 |
| Claude Opus 5.5 | $4 | $5 | $0.20 | $20 |
| Claude Sonnet 5.5 | $2 | $2.50 | $0.10 | $10 |
| Claude Haiku 5.5，≤100K 提示 | $0.10 | $0.125 | $0.01 | $0.50 |
| Claude Haiku 5.5，>100K 提示 | $0.50 | $0.625 | $0.05 | $2.50 |

Anthropic 自己的文档里还有一条脚注正好支持「每任务 Token」这个点：**Claude 4.7 及之后的模型换了新分词器，同样一段文字大约多出 30% 的 Token**。一个模型在 $/M 表上打平，在成本轴上照样可能差出很远。

也要说公道话：原文只用一个综合指数，它自己也承认换一套基准 Anthropic 可能排位不同；而且它用的成本轴是评测方给的估算，不是账单。

## 中转的 8 折能改什么、不能改什么

Poixe 的计费是先按厂商官方价算，再乘平台折扣。2026-12-20 付费模型折扣是 **8.0 折（× 0.8）**，$5 起充，一个 Key 186 个模型。套到上面的价目表：

| 模型 | 官方价 输入 / 输出（每百万） | Poixe 输入 / 输出 | 一次任务：100 万输入 + 20 万输出（官方 → Poixe） |
|---|---|---|---|
| Claude Fable 5.2 | $8 / $40 | $6.40 / $32.00 | $16.00 → $12.80 |
| Claude Opus 5.5 | $4 / $20 | $3.20 / $16.00 | $8.00 → $6.40 |
| Claude Sonnet 5.5 | $2 / $10 | $1.60 / $8.00 | $4.00 → $3.20 |
| GPT-6.3 Astra | $8 / $40 | $6.40 / $32.00 | $16.00 → $12.80 |
| GPT-6.1 Terra | $1 / $5 | $0.80 / $4.00 | $2.00 → $1.60 |
| Gemini 4 Neon | $3 / $15 | $2.40 / $12.00 | $6.00 → $4.80 |
| Gemini 4 Carbon | $4 / $20 | $3.20 / $16.00 | $8.00 → $6.40 |
| Gemini Helium | $1.50 / $7.50 | $1.20 / $6.00 | $3.00 → $2.40 |
| DeepSeek V4.1 Flash | $0.2985 / $1.194 | $0.24 / $0.96 | $0.54 → $0.43 |

两个诚实的结论：

1. **统一打 8 折不会改变前沿排序。** 如果原文的 4.3 倍成立，两边都乘 0.8，比值还是 4.3 倍。中转让 Claude 的绝对账单便宜 20%，但不会让 Claude 变成每任务最便宜的模型。
2. **更大的杠杆是路由。** 同样的活用 Gemini Helium，Token 单价只有 Fable 5.2 的五分之一（输入 $1.20 vs $6.40，输出 $6 vs $32）；DeepSeek V4.1 Flash 输入价约是它的 1/27。186 个模型共用一个 Key，把摘要、抽取这类子任务从 Fable 挪走没有额外操作成本——这才是原文真正建议的动作。

说明：本博客由 Poixe AI（中转平台）运营。上面的官方价和原文论点都是 Anthropic 与作者自己公布的数字，唯一属于我们的是那 8 折。

## 拿自己的流量测一遍

别在表格里比 $/M，要用自己的提示词比每任务 Token。同 20 个真实任务跑两个模型，记下每次的 `usage` 输出 Token，乘上折后单价再比。单价比人家便宜 2 倍的模型，每任务可能反而贵 4 倍。

在 Poixe 上最小化的对比调用：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-fable-5-2","messages":[{"role":"user","content":"重构这个函数并解释改动。"}]}'
```

把 `claude-fable-5-2` 换成 `claude-sonnet-5-5`、`gemini-4-neon` 或 `gemini-helium`，比 `usage` 那一块，别只比回答。

## 参考来源

- [Don't Pay Claude API Rates](https://lukasschwab.me/blog/gen/dont-pay-claude-api-rates.html) — Lukas Schwab，2026-12-15
- [Hacker News 帖 50971112](https://news.ycombinator.com/item?id=50971112) — 2026-12-20 时 745 分、343 评论
- [Anthropic 官方定价](https://platform.claude.com/docs/en/about-claude/pricing) — 2026-12-20 查
- [Artificial Analysis — Intelligence Index](https://artificialanalysis.ai/evaluations/artificial-analysis-intelligence-index)
- [Poixe 文档 — 模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing)
- 2026-12-20 实测：`GET https://api.poixe.com/v1/models` → 186 个 ID；上述模型的 price API 折扣均为 0.8
