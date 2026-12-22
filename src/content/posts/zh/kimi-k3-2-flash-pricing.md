---
title: "Kimi K3.2 Flash 价格：每百万 Token $0.30/$1.20、缓存输入 $0.006，API 还要再等几周（2026 年 12 月）"
pubDatetime: 2026-12-22T03:15:00Z
modDatetime: 2026-12-22T03:15:00Z
description: "月之暗面 12 月 22 日发布 Kimi K3.2 Flash：首个 Flash 模型，1M 上下文、原生图片和视频输入，API 定价每百万输入 $0.30、输出 $1.20，缓存输入 $0.006（省 98%）。Kimi Code 和 Kimi App 今天就能用，API 和开源权重官方说「未来几周」——Kimi API 平台价格页 12 月 22 日仍写着 kimi-k3.2-flash 未开放。"
tags: [kimi, moonshot, api-pricing, model-launch, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/kimi-k3-2-flash-pricing-cover.webp"
---

![Kimi K3.2 Flash 官方发布封面](../../../assets/images/blog/kimi-k3-2-flash-pricing-cover.webp)

*月之暗面 Kimi 官方博客的 Kimi K3.2 Flash 发布封面（2026 年 12 月 22 日发布）。*

月之暗面 12 月 22 日在 Kimi 博客发布 **Kimi K3.2 Flash**——Kimi 家族第一个「Flash」模型，不追旗舰，主打速度和便宜。关键数字：1M Token 上下文、原生图片和视频输入，API 定价 **每百万输入 Token $0.30、输出 $1.20**，缓存输入 **$0.006**（官方口径：比未命中缓存输入便宜 98%）。

先泼一盆冷水：**API 还没开。** 官方说 API 和开源权重都在「未来几周」（in the coming weeks）开放；12 月 22 日查 Kimi API 平台价格页，`kimi-k3.2-flash` 一栏仍写着「尚未在 Kimi API 平台上线，请联系销售获取访问」。

## Kimi K3.2 Flash 多少钱

以下都是每百万 Token 的官方美元价，来自发布博客和随文定价卡：

| 项目 | 价格（每百万 Token） |
|---|---|
| 输入（未命中缓存） | $0.30 |
| 输出 | $1.20 |
| 缓存输入 | $0.006 |
| 5 分钟缓存写入 | $0.30 |
| 1 小时缓存写入 | $0.60 |

博客正文只列了输入、输出、缓存输入三项，两行缓存写入价来自同一篇发布里的定价卡。做 Agent 的注意缓存这一行：命中率 90% 时，100 万输入 Token 的账单从 $0.30 降到约 $0.03。

## 和现有模型比一比

按官方标价，跑一次「100 万输入 + 100 万输出」：

| 模型 | 输入 / 输出（每百万） | 100 万入 + 100 万出 | 90% 缓存命中 + 100 万出 |
|---|---|---|---|
| Kimi K3.2 Flash | $0.30 / $1.20 | $1.50 | $1.24 |
| Kimi K3.1 Pro | $2 / $10 | $12.00 | $10.38（缓存命中 $0.20） |
| DeepSeek-V4.1-Flash-1214（高峰） | $0.30 / $1.20 | $1.50 | — |
| DeepSeek-V4.1-Flash-1214（低谷） | $0.15 / $0.60 | $0.75 | — |

也就是说，Kimi 把 Flash 档定在了 DeepSeek 的**高峰**价上，不是低谷价；单次任务成本约为自家 K3.1 Pro 的八分之一。官方也没把它吹成旗舰：博客原话是 K3.1 Pro「在更难的任务上仍然更强」，「K3.2 Flash 与头部前沿模型之间仍有差距」。它建议的用法是 K3.1 Pro 当主控、Flash 当并行执行的子 Agent，去做翻代码库、跑测试、做验证这类活。

## 12 月 22 日哪些地方能用

| 入口 | 状态 |
|---|---|
| Kimi.com 和 Kimi App（iOS / Android / 鸿蒙） | 陆续推送，最多 12 小时 |
| Kimi Work 桌面端（Windows / macOS） | 陆续推送 |
| Kimi Code | 用 `/model` 切换到 Kimi K3.2 Flash |
| Kimi API 平台 | 未开放，价格页写「联系销售」，没有公开模型 ID |
| 开源权重 | 官方说「很快」（shortly），没给日期和许可证 |
| Poixe AI | 未上架：12 月 22 日 `/v1/models` 共 186 个 ID，没有 K3.2 Flash |

官方还提到，模型在多种芯片上做过适配优化，包括**华为昇腾 950DT** 和**平头哥真武 M890**。这对关心国产算力的人是个信息点，但官方没说训练用的是哪些卡。

## 基准表怎么读

![Kimi K3.2 Flash 官方基准测试表](../../../assets/images/blog/kimi-k3-2-flash-pricing-2.webp)

*发布博客里的官方基准表：32 行，全部在 max 推理档位下测。*

对比对象是 DeepSeek-V4.1-Flash-1214、MiniMax M4、GPT 6.2 Sol 和 Claude Opus 5.5。赢的部分集中在 Agent 和文档处理：**APEX-Agents 76.2**（Opus 5.5 为 73.5）、**AutomationBench-AA 76.0**（Opus 5.5 为 64.7）、**GDP.pdf v1.1 49.0**（GPT 6.2 Sol 为 44.8）。输的地方也符合便宜模型的定位：**Terminal-Bench 4.1 60.6**（Opus 5.5 为 66.4）、**SWE-marathon v1.2 48.3**（Opus 5.5 为 72.5）。

读这张表要提醒三件事：部分是 Kimi 内部基准；编程类跑的是 Claude Code harness；个别对手分数取自 MiniMax 自家博客。目前没有独立第三方复现。

## 官方自己列的毛病

- **话多。** 官方原话：「有时你要一句话，它给你一篇小作文。」提示词里把长度和格式写清楚。
- **在 `Max` 档想太多。** 官方建议日常用 `Low` 或 `High`，`Max` 只留给最难的题。
- **越界探索。** 模型「偶尔会看任务范围之外的文件或目录」。如果你让它当 Agent 跑，就在提示词或 `AGENTS.md` 里划边界，再加沙箱、目录权限或审批控制——这一条别当客套话。

## API 没开之前：Poixe 上现在能用的 Kimi 模型

12 月 22 日实测 Poixe AI 的 `/v1/models` 返回 186 个 ID，没有 `kimi-k3.2-flash`。已经在上面的 Kimi 模型，按统一 8 折（×0.8）算完：

| 模型 ID | 官方价 输入 / 输出（每百万） | Poixe 输入 / 输出（每百万） |
|---|---|---|
| kimi-k2.7-code | $0.96 / $3.97 | $0.77 / $3.18 |
| kimi-k2.7-code-highspeed | $1.91 / $7.94 | $1.53 / $6.35 |
| kimi-k2.6 | $0.96 / $3.97 | $0.77 / $3.18 |
| kimi-k2.5 | $0.59 / $3.09 | $0.47 / $2.47 |

两个迁移坑：月之暗面计划**在 2026 年 12 月底前下线整个 K2 系列**，上面这些 K2 ID 只是临时过渡；另外 `kimi-k3` 仍在 Poixe 的模型列表里，但 Kimi App 和 Kimi Code 里的 K3 在 12 月 18 日就退役了。Poixe 的 Anthropic 兼容入口是 `https://api.poixe.com`（不带 `/v1`），OpenAI 兼容入口是 `https://api.poixe.com/v1`，$5 起充。

## 常见问题

**Kimi K3.2 Flash 免费吗？** 没有公布免费 API 档。发布博客只给了付费单价，而且 API 还没开。

**什么时候能调用？** 官方只说 API 和开源权重「未来几周」，没有具体日期。在它出现在模型列表之前，别把模型 ID 写死——12 月 22 日价格页上还没有 API 条目。

**缓存输入多少钱？** 每百万 Token $0.006，比未命中缓存的 $0.30 便宜 98%；5 分钟缓存写入 $0.30，1 小时缓存写入 $0.60。

## 参考来源

- [Kimi 博客：Meet Kimi K3.2 Flash, Our First Flash Model for Everyday Work](https://www.kimi.com/en/blog/kimi-k3-2-flash)（2026 年 12 月 22 日发布）
- [Kimi API 平台：模型定价](https://platform.kimi.ai/docs/pricing/chat)（12 月 22 日查：`kimi-k3.2-flash` 尚未开放）
- [Kimi API 平台：K2 系列下线通知](https://platform.kimi.ai/docs/pricing/chat)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)（186 个 ID）与 [价格页](https://poixe.com/pricing)，12 月 22 日核对
- [DeepSeek-V4.1-Flash-1214 高峰/低谷价（Poixe 博客）](https://poixeai.github.io/blog/posts/zh/deepseek-v4-1-flash-1214-api/)
