---
title: "GLM Coding Plan 多少钱：Lite $18 / Pro $80 / Max $168，额度和按量 API 哪个划算（2026 年 12 月）"
pubDatetime: 2026-12-25T09:25:00Z
modDatetime: 2026-12-25T09:25:00Z
description: "Z.ai 的 GLM Coding Plan 每月 $18、$80、$168，买的其实是 credits 而不是 token。这里把 2026 年 12 月的价目表、决定每百万 Token 实价的倍率，以及三个坑（额度用完不回退、Key 类型、支持工具白名单）算清楚，再对比按量 API 和聚合平台。"
tags: [glm-5-4, z-ai, api-pricing, coding-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/glm-coding-plan-price-cover.png"
---

![Z.ai GLM Coding Plan 官方额度表：Lite 2,000/10,000、Pro 12,000/60,000、Max 28,000/140,000 credits，以及各模型的倍率](../../../assets/images/blog/glm-coding-plan-price-cover.png)

*Z.ai 官方 GLM Coding Plan 额度表与 credit 倍率，来自 docs.z.ai/devpack/overview（2026 年 12 月 25 日截图）。*

GLM-5.4 在 12 月 23 日放出了开放权重，但大多数人真正会用到它，还是靠 Z.ai 的订阅套餐而不是按量 API。GLM Coding Plan 标价 **Lite $18、Pro $80、Max $168 每月**，按年付折算下来是 **$12.60 / $56 / $117.60 每月**。价目页没直说的是：三档计量的都是 **credits**，而 credit 换算成 token 的比例每个模型都不一样。下面把 12 月的账算完，再看决定「订阅还是按量」的三个规则。

## GLM Coding Plan 价格和额度

| 套餐 | 月付 | 年付折后（每月） | 5 小时 credits | 每周 credits |
|---|---|---|---|---|
| Lite | $18 | $12.60 | 2,000 | 10,000 |
| Pro | $80 | $56.00 | 12,000 | 60,000 |
| Max | $168 | $117.60 | 28,000 | 140,000 |

价格取自 z.ai/subscribe（2026 年 12 月 25 日核对），额度与文档里的 Usage Credit Allowance 表一致。三档拿到的模型完全一样：**GLM-5.4、GLM-5.3、GLM-5.3-Flash**，外加 Vision、Web Search、Web Reader、Zread 四个 MCP 服务。5 小时额度用完 5 小时后自动恢复，每周额度从下单那天起按 7 天重置。

## 一个 credit 到底值多少

Z.ai 给的公式是：模型 credits =（输入 token × 输入倍率 + 缓存输入 token × 缓存倍率 + 输出 token × 输出倍率）/ 10,000。价格就藏在倍率里：

| 模型 | 输入 | 缓存输入 | 输出 |
|---|---|---|---|
| GLM-5.4 | 4.6 | 1.1 | 16 |
| GLM-5.3 | 6.9 | 1.7 | 24 |
| GLM-5.3-Flash | 1.15（原 2.3） | 0.28（原 0.56） | 4（原 8） |

MCP 工具调用按每次 1.2 credits 计。换算一下：**100 万 GLM-5.4 输入 token = 460 credits，缓存输入 = 110 credits，输出 = 1,600 credits**。还有两个叠加的优惠：非高峰时段按 50% 计费（高峰只有周一到周五 UTC+8 的 14:00–18:00），以及 2026 年 11 月 24 日至 2027 年 1 月 31 日 GLM-5.3-Flash 的 50% 折扣。

## 把额度用满时，每百万 Token 多少钱

用套餐价除以一个月实际拿到的 credits（每周上限 × 4.29 周），再乘每百万 token 的 credits 数：

| 套餐 | 每千 credits | 输入 / 百万 | 缓存 / 百万 | 输出 / 百万 |
|---|---|---|---|---|
| Lite | $0.420 | $0.193 | $0.046 | $0.672 |
| Pro | $0.311 | $0.143 | $0.034 | $0.498 |
| Max | $0.280 | $0.129 | $0.031 | $0.448 |

同一个模型 Z.ai 按量 API 的标价是 **输入 $1.40 / 缓存 $0.26 / 输出 $4.40**，也就是说套餐每周都用满的话，每 token 比 API 便宜约 **6.5 到 10 倍**；非高峰再打五折（Lite 的输出能压到约 $0.336 / 百万）。Z.ai 自己的估算（95% 缓存命中）是 Lite 每周能跑 **72–146M GLM-5.4 token**，也就是一个月 310–625M，混合成本约 **每百万 3–6 美分**。

## 坑一：用不满，单价就翻倍

上面那个单价只有在额度全用掉时才成立。Lite 只用 25%，$18 就只买到 $4.50 的标价 token，相当于每「等效月」花了 **$72**，而且额度不结转。

更麻烦的是它不会优雅降级。Z.ai 的 FAQ 写得很清楚：额度用完就等下个 5 小时窗口，系统**不会**从账户余额扣钱，并且**订阅用户的套餐外 API 调用不可用**——Coding Plan 的 key 不能悄悄变成按量付费。订阅也不退款，同档升级（月付转年付）要等当前周期结束才生效。

## 坑二、坑三：工具白名单和 Key 类型

1. **只能在官方支持的工具里用，而且必须配对 Base URL。** Anthropic 协议的 Claude Code、Goose 用 `https://api.z.ai/api/anthropic`；其他 OpenAI 兼容工具用 `https://api.z.ai/api/coding/paas/v4`；Responses API 是 `https://api.z.ai/api/v1`。用错客户端或不配 endpoint，得到的是「1113 Insufficient Balance」，或者直接扣账户余额。
2. **2026 年 10 月 16 日起，套餐 key 和普通 API key 分开管理。** 把普通 Z.ai key 填进 Claude Code，不会消耗套餐额度，而是走按量计费。Key 要在 Coding Plan 页面里创建。
3. **只有三个模型。** GLM-5.4、GLM-5.3、GLM-5.3-Flash；12 月 23 日开放权重不改变套餐的工具和模型限制。

![Z.ai GLM Coding Plan Quick Start 里的三个 Base URL：Anthropic Messages、OpenAI Chat Completions、OpenAI Responses](../../../assets/images/blog/glm-coding-plan-price-2.png)

*docs.z.ai/devpack/quick-start 的 endpoint 表（2026 年 12 月 25 日截图）。*

## 订阅、按量、还是聚合平台？

- **订阅**适合工作日都在 Claude Code 或 Codex 里写、且真能把 5 小时和每周额度用光的场景。Max 每千 credits $0.28 只比 Pro 便宜 10%，除非高峰时段容量卡脖子，Pro 更划算。
- **按量**适合突发的大重构、跑批、视觉或文档流水线——这些不在套餐的工具白名单里；也是你在自己代码里要 GLM-5.4 的 1M 上下文时唯一的选择。
- **聚合平台目前没有 GLM。** 2026 年 12 月 25 日查 `GET https://api.poixe.com/v1/models`，返回 **188 个模型 ID，没有一个 GLM**。所以 Poixe 的官方价 8 折和免费模型覆盖不到 Z.ai 的模型；如果你同时用 Claude、GPT、Gemini、DeepSeek，那部分一个 key 就够，GLM 得单独再养一个。GLM 各条价格通道的对比见 [GLM 5.4 API 价格](/blog/posts/zh/glm-5-4-api-pricing/)，权重发布见 [GLM-5.4 开放权重](/blog/posts/zh/glm-5-4-open-weights/)。

结论：按标价算，GLM Coding Plan 给天天写代码的人是划算的，给「偶尔用一下」的人是贵的。先上 Lite 跑两周，在 Z.ai 控制台看自己真实的每周消耗，再决定升 Pro 还是换回按量 key。如果之后你想换成聚合平台，选站的检查清单在 [Claude Code 中转站怎么选](/blog/posts/zh/claude-code-china-relay-guide/)。

## 参考来源

- Z.ai — GLM Coding Plan Overview（额度、倍率、非高峰规则，2026-12-25 抓取）：https://docs.z.ai/devpack/overview
- Z.ai — Quick Start（endpoint 表，2026-12-25 抓取）：https://docs.z.ai/devpack/quick-start
- Z.ai — Coding Plan FAQ（额度耗尽、1113 Insufficient Balance、退款，2026-12-25 抓取）：https://docs.z.ai/devpack/faq
- Z.ai — API Key Management Guide（2026-10-16 起 key 分开管理）：https://docs.z.ai/devpack/notice/api-key-management
- Z.ai — GLM Coding Plan 订阅页（2026 年 12 月价格）：https://z.ai/subscribe
- Z.ai — GLM-5.4 按量价格 $1.40/$4.40：https://docs.z.ai/guides/overview/pricing
- Poixe AI — 模型列表 `GET https://api.poixe.com/v1/models`（188 个 ID，无 GLM，2026-12-25 核对）：https://poixe.com/pricing
