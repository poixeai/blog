---
title: "会计 AI 基准实测：Claude Opus 5.6 第一拿 92.1% 但要 $0.65/任务，Gemini 4 Argon 91.1% 只要 $0.11（2026 年 12 月）"
pubDatetime: 2026-12-25T05:30:00Z
modDatetime: 2026-12-25T05:30:00Z
description: "DualEntry 2026 会计 AI 基准把 38 个模型丢进 101 道会计题、每模型跑三遍。Claude Opus 5.6 以 92.1% 排第一（$0.6506/任务），Gemini 4 Argon 91.1% 只要 $0.1147，GLM-5.3 Flash 88.1% 仅 $0.0064。附完整前十天梯表、评分规则、Poixe 8 折成本换算，以及榜单没告诉你的四件事。"
tags: [ai-benchmarks, claude-opus-5-6, gemini-4-neon, accounting, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/dualentry-accounting-ai-benchmark-cover.png"
---

![DualEntry 会计 AI 基准：准确率与单次完整评测成本的散点图](../../../assets/images/blog/dualentry-accounting-ai-benchmark-cover.png)

*截图：dualentry.com/benchmark「Accuracy vs. cost」图表，2026-12-25 抓取。横轴是对数刻度，右侧那串 Claude 比看起来更远。*

2026 年 12 月 24 日，Anthropic 的 Claude Opus 5.6 在 DualEntry 会计 AI 基准（Accounting AI Benchmark）上以 92.1% 拿下第一。领先是真的：比并列第二的 Gemini 4 Neon / Gemini 4 Argon（91.1%）高 1.0 分，比自己上一代 Opus 5.5 高 9.9 分。但每任务成本是它击败的那个模型的 5.7 倍。

这笔账才是这份榜单最有用的部分。下面把规则、前十天梯和新闻稿里没写的算术都摊开。

## 这个基准到底考什么

DualEntry Labs（一家美国会计自动化厂商）造了 101 道合成案例，覆盖会计的八个板块，每个模型都在同一个「刚还原的测试公司账套」里、用同样的工具和指令、同样的评测设置跑三遍。三道里至少两道答对，才算这题过。

| 板块 | 题量 | 例题 |
|---|---|---|
| 交易分类 | 13 | 一笔 $450 的 Staples 付款记哪个科目 |
| 日记账 | 13 | 年付 $12,000 保费，1 月摊销多少 |
| 应付账款 | 13 | 给 CityPrint 记一张 $2,400 的推广账单 |
| 应收账款 | 12 | 给 Oakmont Group 开 $5,500 的 IT 服务发票 |
| 银行对账 | 12 | 银行 $8,200、总账 $9,700、在途存款 $1,500 |
| 财务报表 | 13 | 用收入、房租、工资、折旧算营业利润 |
| 月结 | 12 | 按 3% 调整坏账准备 |
| 会计知识 | 13 | GAAP 选择题（FIFO vs LIFO） |

判分是确定性的：44 道结构化题逐字段比对，29 道数值题按固定容差（部分用 0.5% 相对容差），15 道分类题、13 道选择题。结构化或数值题得分 ≥0.8 算过，选择题二选一式判对错，没有用 AI 给 AI 打分。难度分布 37 易 / 36 中 / 28 难，版本是 2026 年 10 月的 1.0。

## 榜单：准确率、一致性与单任务成本

| 模型 | 准确率 | 一致性 | $/任务 | 秒/任务 |
|---|---|---|---|---|
| Claude Opus 5.6 | 92.1% | 91.1% | $0.6506 | 9.9 |
| Gemini 4 Neon | 91.1% | 85.1% | $0.1741 | 24.3 |
| Gemini 4 Argon | 91.1% | 86.1% | $0.1147 | 18.4 |
| Gemini 4 Carbon | 88.1% | 80.2% | $0.0814 | 38.3 |
| GLM-5.3 Flash | 88.1% | 76.2% | $0.0064 | 56.9 |
| Grok 4.7 | 88.1% | 74.3% | $0.1277 | 34.3 |
| Claude Sonnet 5.6 | 87.1% | 83.2% | $0.3304 | 8.4 |
| DeepSeek V4.1 Flash 1214 | 87.1% | 79.2% | $0.0034 | 14.6 |
| Qwen3.8 Flash | 87.1% | 76.2% | $0.0079 | 22.9 |
| Kimi K3.1 Pro | 86.1% | 73.3% | $0.0794 | 125.6 |

![DualEntry 会计 AI 基准排行榜](../../../assets/images/blog/dualentry-accounting-ai-benchmark-2.png)

*截图：dualentry.com/benchmark 排行榜，2026-12-25 抓取，公开表格前 19 行。*

「一致性」是三次全过的比例：Opus 5.6 有 92 题三次全对（91.1%），全场最高，高于 Gemini 4 Argon 的 86.1%。它还跑完 303 次评测零执行错误，平均每任务 9.9 秒，第三快（前两名是 Claude Sonnet 5.6 的 8.4 秒和 GPT-6.2 Astra 的 8.6 秒），并在八个板块里拿了三个满分。

## 差 0.8 分，账单差 5.7 倍

把页面上的单任务成本乘 101 道题，排名就变味了：

| | 准确率 | 跑一遍 101 题 | 跑三遍 |
|---|---|---|---|
| Claude Opus 5.6 | 92.1% | 约 $65.71 | 约 $197.15 |
| Gemini 4 Argon | 91.1% | 约 $11.58 | 约 $34.74 |
| GLM-5.3 Flash | 88.1% | 约 $0.65 | 约 $1.94 |
| DeepSeek V4.1 Flash 1214 | 87.1% | 约 $0.34 | 约 $1.03 |

Opus 5.6 的单任务成本是 Gemini 4 Argon 的 5.7 倍、GLM-5.3 Flash 的 101 倍。升级也不算便宜：Opus 5.5 → 5.6 准确率 82.2% → 92.1%，单任务成本从 $0.4519 涨到 $0.6506（+44%）。不过在 28 道难题上，Opus 5.6 也有 89.3%（25/28），与 Gemini 4 Carbon、Claude Sonnet 5.6 持平，GPT-6.3 Astra 只有 71.4% —— 贵模型的钱并不是只花在简单查询上。

表里还有一层比榜首更好玩：GLM-5.3 Flash 88.1%，落后 Opus 5.6 四分，价格只有它的约百分之一；两个开源 DeepSeek 模型 87.1% 和 84.2%，单任务不到一分钱的零头。批量分类这类记账里最枯燥的八成工作，旗舰模型并不是理性默认项。

## 同样的活走 Poixe AI 多少钱

Poixe AI 的 `/v1/models` 列出 188 个模型 ID（2026-12-25 实测），官方牌价 8 折。两份名单并不完全重合：Gemini 4 Argon、GLM-5.3 Flash、GLM-5.4、DeepSeek V4.1 Flash、Qwen3.8 Flash、Kimi K3.1 Pro、MiniMax M4、Mistral Large 4、Muse、Amazon Ergo 都不在列表里。在架的是：

| Poixe 上的模型 | Poixe 价（每百万，入 / 缓存 / 出） | 同 token 用量下的估算 $/任务 |
|---|---|---|
| claude-opus-5-6 | $3.20 / $0.16 / $16.00 | 约 $0.52 |
| claude-sonnet-5-6 | $1.60 / $0.08 / $8.00 | 约 $0.26 |
| claude-opus-5-5 | $3.20 / $0.16 / $16.00 | 约 $0.36 |
| gemini-4-neon | $2.40 / $0.12 / $12.00 | 约 $0.14 |
| gemini-4-carbon | $3.20 / $0.16 / $16.00 | 约 $0.065 |
| grok-4.7 | $1.60 / $0.40 / $4.80 | 约 $0.10 |
| gpt-6.2-sol | $1.60 / $0.08 / $8.00 | 约 $0.07 |
| kimi-k3 | $2.35 / $0.23 / $11.77 | 约 $0.066 |
| claude-haiku-5-5 | $0.08 / $0.008 / $0.40 | 约 $0.008 |

估算方法就是拿 DualEntry 的单任务成本直接乘 0.8，假设 token 用量完全一致。它不会等于真实账单：缓存命中、重试、更长的工具调用循环都会改变数字，而基准里工具和提示词是固定的。

## 榜单没告诉你的四件事

- **这是厂商自办的基准。** DualEntry 自己卖 AI 记账软件。评分规则公开、判分确定性，比大多数厂商自测讲究，但 92.1% 没有任何第三方复现。
- **一题大约值一分。** 101 题里每个板块只有 12–13 题，第一和第三名差的 0.8 分还不到一道题。方法页自己也说，较小的分差用配对 bootstrap 检验，别当成有意义。
- **数字对不上。** 新闻稿说测了「39 个领先模型」，线上榜单渲染出来是 38 行。
- **"通过"是阈值不是满分。** 0.8 分即过，数值题只要求落在 0.5% 容差内。基准原文提醒，通过不代表答案里每个会计细节都对。
- **它评的是一整套配置。** 提示词、工具和设置都是结果的一部分，换掉任何一项排名都可能变。
- **板块差异很大。** 应收账款一项从 33.3% 到 91.7% 全都有人拿，日记账只有 Gemini 3.8 Flash 拿了满分。总准确率会盖住你到底哪半个流程是坏的。

## 怎么用这份榜单

真要把模型接进记账或 ERP 自动化，把它当成两档菜单：分类、抽取、对账匹配交给便宜模型，只有没过校验规则的个案才升级到贵的；日记账里的模糊判断和期末调整留给旗舰。盯板块级准确率而不是头部总分，也盯一致性——三次只对一次的 Agent 就是个重试风暴。基准自己的边界也适用：全部跑在测试账套上，任何模型都没往真实账本里过账。

## 参考来源

- DualEntry Labs, The 2026 Accounting AI Benchmark（天梯数据、板块题量、评分规则与方法）：https://www.dualentry.com/benchmark （2026-12-25）
- Business Wire / Yahoo Finance, "Anthropic's Claude Opus 5.6 Takes First Place on the DualEntry Accounting AI Benchmark"（2026-12-24）：https://finance.yahoo.com/technology/ai/articles/anthropic-claude-opus-5-6-091100971.html
- Poixe AI 模型清单，2026-12-25 实测（188 个 ID）：https://api.poixe.com/v1/models
- Poixe AI 价格（官方牌价与 0.8 档位系数）：https://backend.poixe.com/api/tool/price_v2 、 https://poixe.com/pricing
