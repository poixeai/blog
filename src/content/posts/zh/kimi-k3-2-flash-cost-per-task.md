---
title: "Kimi K3.2 Flash 成本实测：一个任务平均吐 27.7 万输出 Token，单价便宜 8 倍、按任务算只省 2.4 倍（2026 年 12 月）"
pubDatetime: 2026-12-22T23:10:00Z
modDatetime: 2026-12-22T23:10:00Z
description: "Kimi K3.2 Flash 在 Artificial Analysis 智能指数 v5.1 上拿到 43 分，和 Kimi K3.1 Pro 打平，但平均每个任务要输出 27.7 万 Token，是 K3.1 Pro 的 3.4 倍。按每百万输出 $1.20 算，一个任务约 $0.33，K3.1 Pro 是 $0.81。单价便宜 8.3 倍，按任务只便宜约 2.4 倍——算一遍账，再看好日期和渠道。"
tags: [kimi, moonshot, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/kimi-k3-2-flash-cost-per-task-cover.png"
---

![Artificial Analysis 智能指数 v5.1 排行榜，Kimi K3.2 Flash 以 43 分被高亮](../../../assets/images/blog/kimi-k3-2-flash-cost-per-task-cover.png)

*Artificial Analysis 智能指数 v5.1 排行榜（各家报道 Kimi K3.2 Flash 发布时引用的一张）：深蓝柱是 Kimi K3.2 Flash，43 分，与 Kimi K3.1 Pro、MiniMax M4（max）同分，比 DeepSeek V4.1 Flash 1214 高 5 分，比 Claude Opus 5.6 的 65 分低一截。图表：Artificial Analysis，经 The Decoder 于 2026 年 12 月 22 日发布。*

只看价目表，Kimi K3.2 Flash 像是这个月最划算的模型：每百万输入 $0.30、输出 $1.20，缓存输入 $0.006，1M Token 上下文，**Artificial Analysis 智能指数 v5.1 拿到 43 分**——和 Kimi K3.1 Pro 一模一样。官方说 API 和开源权重还要「未来几周」。

真正影响决策的数字不在价目表上，在输出量里：**Artificial Analysis 实测 K3.2 Flash 平均每个任务要输出 277,000 个 Token，是 K3.1 Pro 的 3.4 倍**，也是该指数里输出 Token 最多的模型之一。把这个数乘进价格，「便宜 8 倍」的说法立刻缩水。

## 价目表之后，再看账单

以下为每百万 Token 的官方美元价，来自月之暗面发布博客与 Kimi API 平台价格页（2026 年 12 月 22 日查询）：

| 每百万 Token（官方价） | Kimi K3.2 Flash | Kimi K3.1 Pro |
|---|---|---|
| 输入（未命中缓存） | $0.30 | $2.00 |
| 缓存输入 | $0.006 | $0.20 |
| 输出 | $1.20 | $10.00 |

再把实测 Token 数套进「一个平均任务」：

| 一个平均任务 | 输出 Token | 官方价算输出成本 | 按 8.0 折算 |
|---|---|---|---|
| Kimi K3.2 Flash | 277,000 | $0.33 | $0.27 |
| Kimi K3.1 Pro | 约 81,500（277,000 ÷ 3.4） | $0.81 | $0.65 |

输出单价差 8.3 倍，Token 消耗差 3.4 倍，两者一除：**按任务算，Flash 比 K3.1 Pro 便宜约 2.4 倍**——依然是划算的，只是没有标价暗示的 8 倍那么多。输入是另一条线，通常更小：5 万 Token 的提示词按 $0.30/百万 算是 $0.015；如果是缓存前缀，按 $0.006/百万 算，50 万缓存输入才 $0.003。

这套账有两个前提要说清。第一，8.0 折一栏假设 Poixe AI 的统一折扣（官方美元标价 × 80%）适用于 K3.2 Flash——12 月 23 日查 `GET https://api.poixe.com/v1/models` 共 188 个 ID，里面没有 `kimi-k3.2-flash`。第二，277,000 是指数任务集的平均值，不是你手上那个任务的实测值。

## 为什么 Token 数比单价更重要

在 Agent 循环里，输出 Token 就是预算，不只是答案长度。月之暗面给 Flash 的定位是「并行执行者」：K3.1 Pro 负责拆解和检查，多个 Flash 实例并行去翻代码库、改代码、跑测试。如果每个子代理的输出量都是上一代的 3.4 倍，并行就把这份消耗成倍放大。这就是要看「每任务成本」而不是「每 Token 价格」的现实原因。

月之暗面自己也没藏着：官方列的问题包括「有时问一句话给你一篇小作文」、在 `Max` 推理档位容易过度思考，以及「可能偶尔探索任务范围之外的文件或目录」。官方建议是：提示词里写清长度和格式，日常用 `Low` 或 `High` 档，能改文件的场景加目录权限或沙箱。

## 基准成绩怎么读，读不到什么

除了 43 分打平，Artificial Analysis 还给了一组数：

| 指标 | Kimi K3.2 Flash |
|---|---|
| AA 智能指数 v5.1 | 43（K3.1 Pro 43、MiniMax M4 max 43、DeepSeek V4.1 Flash 1214 max 38） |
| AA-Briefcase Elo（多步办公与研究任务） | 1,747（GPT-6.3 Astra 1,750） |
| GDP.pdf | 49% |
| FrontierCode-AA 2.0 | 30%（比上一代 Flash 高 5 个百分点） |
| FrontierPhysics | 10%（翻倍） |
| 平均每任务输出 Token | 277,000（K3.1 Pro 的 3.4 倍） |

厂商自己也是这个读法：Flash 在指数上和 Pro 打平，但月之暗面仍建议难任务用 K3.1 Pro。一个基准分不开 Flash 和旗舰、而旗舰只用三分之一的 Token，说明的不只是模型，还有基准本身。

## 12 月 23 日能在哪里用

Kimi K3.2 Flash 已进入 Kimi App（iOS、Android、鸿蒙）、Kimi Work 桌面端，Kimi Code 里用 `/model` 切换，官方提醒铺开最多要 12 小时。API 还没开：价格页仍没有这一条，开源权重也没放。

Poixe AI 上的 Kimi 系列今天是 `kimi-k3`（标价 $3/$15，8.0 折后 $2.40/$12.00）、`kimi-k2.7-code`、`kimi-k2.7-code-highspeed`、`kimi-k2.6` 和 `kimi-k2.5`。如果 K3.2 Flash 也按 8.0 折上架，输出价是每百万 $0.96，一个 27.7 万输出 Token 的任务在中转站上约 **$0.27**（官方价 $0.33）。被 Flash 打平的 `kimi-k3.1-pro` 同样不在 Poixe 这 188 个 ID 里。

## 常见问题

**Kimi K3.2 Flash 跑 Agent 比 K3.1 Pro 便宜多少？** 按实测平均值算，每任务约便宜 2.4 倍，不是每 Token 的 8 倍。你能压住输出长度（提示词限长、`Low` 档、简短总结），差距会拉大；放它在 `Max` 档自由发挥，差距就缩小。

**43 分这一档还有更便宜的模型吗？** Artificial Analysis 的表里 MiniMax M4（max）也是 43 分，DeepSeek V4.1 Flash 1214 是 38 分。DeepSeek 那个 Flash 峰时价同样是 $0.30/$1.20，谷时半价，所以谷时段按 Token 算可能比 Kimi 更便宜，代价是分数低 5 分。

**什么时候能调 API？** 官方口径是 API 和权重都在「未来几周」，没有日期也没有许可证信息。模型 ID 出现在你实际用的模型列表之前，别写死。

## TL;DR

- Kimi K3.2 Flash：每百万 Token $0.30/$1.20，缓存输入 $0.006，AA 智能指数 v5.1 得 43 分，和 K3.1 Pro 打平。
- 坑在输出量：平均每任务 277,000 个输出 Token，是 K3.1 Pro 的 3.4 倍。
- 每任务成本：Flash 约 $0.33，K3.1 Pro 约 $0.81（8.0 折后约 $0.27 对 $0.65），便宜 2.4 倍而非 8.3 倍。
- API 和权重都还没开；12 月 23 日 Poixe 的 188 个模型 ID 里没有 `kimi-k3.2-flash`。

## 参考来源

- [The Decoder：Moonshot's Kimi K3.2 Flash matches Pro in benchmarks but burns through far more tokens](https://the-decoder.com/moonshots-kimi-k3-2-flash-matches-pro-in-benchmarks-but-burns-through-far-more-tokens/)（2026 年 12 月 22 日，引用 Artificial Analysis 在 X 上的 43 分与 27.7 万 Token 平均值）
- [Kimi 官方博客：Meet Kimi K3.2 Flash, our first Flash model for everyday work](https://www.kimi.com/en/blog/kimi-k3-2-flash)（2026 年 12 月 22 日）
- [Kimi API 平台：模型推理价格](https://platform.kimi.ai/docs/pricing/chat)（2026 年 12 月 22 日查询，无 `kimi-k3.2-flash` 条目；K3.1 Pro $2/$10）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)（188 个 ID，2026 年 12 月 23 日查询）与 [价格页](https://poixe.com/pricing)
- [Poixe 博客：Kimi K3.2 Flash 价格与可用渠道](https://poixeai.github.io/blog/posts/zh/kimi-k3-2-flash-pricing/)
