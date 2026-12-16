---
title: "2026 年 API 中转站倍率怎么看：0.1x、1x 和「官方 8 折」到底差在哪"
pubDatetime: 2026-12-16T15:00:00Z
modDatetime: 2026-12-16T15:00:00Z
description: "OpenPrice 公开数据显示：3,977 个在线中转站，Claude 中位倍率 0.6x、GPT 0.26x。这篇拆解怎么读这些倍率，才不会被最低价误导。"
tags: [pricing, api-gateway, industry]
draft: false
ogImage: "../../../assets/images/blog/api-relay-pricing-cover-zh.png"
---

![封面图：0.1x 到底要多少钱——各模型系列的中转站倍率](../../../assets/images/blog/api-relay-pricing-cover-zh.png)

API 中转站的报价通常是一个「倍率」：0.1x、0.5x、1x。这些数字很容易被误读，而且最低价和正常价之间的差距大得惊人。这篇用 OpenPrice 公开数据集（快照：2026-12-16 13:06 UTC）拆解倍率的含义，再说清楚像 Poixe AI 这种「官方价打折」的平台处在什么位置。

## 快照里是什么样

OpenPrice 每小时抓取各中转站公开定价接口来跟踪在线站点。截至本文写作时，它统计到 **3,977 个在线站点**（其中 3,595 个数据足够稳定），各模型系列的数据如下：

| 系列 | 跟踪站点数 | 有排名站点 | 最低 | 中位 |
|---|---|---|---|---|
| Claude | 2,619 | 1,966 | 0.1x | **0.6x** |
| GPT | 2,835 | 2,143 | 0.1x | **0.26x** |
| Gemini | 2,126 | 1,594 | 0.1x | **0.8x** |
| Grok | 1,752 | 1,303 | 0.1x | **0.3x** |
| DeepSeek | 2,234 | 1,668 | 0.05x | **0.5x** |
| GLM | 1,876 | 1,399 | 0.05x | **0.5x** |
| Kimi | 1,755 | 1,297 | 0.05x | **0.55x** |
| Qwen | 1,197 | 879 | 0.05x | **0.66x** |

*（数据来源：OpenPrice `open-data/relay.json`，更新时间 2026-12-16T13:06Z，CC BY-NC 4.0。）*

![图表：各模型系列的中转站倍率（Claude 0.6x、GPT 0.26x、Gemini 0.8x、Grok 0.3x、DeepSeek 0.5x、GLM 0.5x、Kimi 0.55x、Qwen 0.66x），竖线为最低报价](../../../assets/images/blog/api-relay-multiples-zh.png)

## 「倍率」究竟衡量什么

OpenPrice 把单位定义得很清楚：**每消耗 1 美元官方额度需要支付的人民币**，计算方式是 *充值倍率 × 分组倍率*。所以：

- `1x` ≈ 每消耗 $1 官方额度付 ¥1，即「面值」。
- `0.6x` = 每 $1 官方额度付 ¥0.6。
- `0.1x` = 每 $1 官方额度付 ¥0.1。

注意它不等于「官方美元标价的 X%」：这里把人民币定价和美元官方价混在一起算了。如果两家都写「0.6x」，但充值倍率不同，实际花的钱可能不一样——这正是 OpenPrice 要把充值倍率和分组倍率相乘的原因。

## 怎么读这张表才不骗自己

**最低价是异常值，不是市场价。** Claude 和 GPT 的最低价都到 0.1x，而中位数分别是 0.6x 和 0.26x。最低价通常来自活动档位、受限分组，或者模型覆盖/可用率很薄的站点。中位数才是更真实的「市场价」。

**不同系列差别很大。** GPT 中位数（0.26x）不到 Claude（0.6x）的一半，Gemini 最高（0.8x）。各系列的供给渠道很不一样——号池/Codex 类渠道让 GPT 更便宜，Claude 和 Gemini 的存货成本更高。在 GPT 上便宜的平台，不一定在 Claude 上便宜。

**要看覆盖和可用率，不只看倍率。** OpenPrice 只对约 75% 的站点给出排名（Claude 是 2,619 个里的 1,966 个）。一个站可以把少量模型的倍率标得很低，但很不稳定，或者缺你的工具需要的协议（Claude Code 要 Anthropic Messages，Codex CLI 要 OpenAI Responses）。

**大额充值前先小额实测。** 充 $5 跑一次冒烟测试的成本，远低于把 $100 余额丢给一个突然消失的站点。

## 「官方价打折」类平台在哪

并不是所有平台都在玩倍率游戏。Poixe AI 的定价是**所有上架模型统一官方美元价 8.0 折（比官方低 20%）**，而不是报「倍率」：

| 模型（示例） | 官方 输入 / 输出（每 1M） | Poixe AI |
|---|---|---|
| gpt-6-astra | $10 / $50 | $8 / $40 |
| gpt-6-sol | $2 / $10 | $1.60 / $8 |
| gpt-6-luna | $0.10 / $0.50 | $0.08 / $0.40 |

这是一个刻意的定位：同样的官方协议（OpenAI 兼容、Anthropic Messages、OpenAI Responses），一个 Key 覆盖 186 个模型，约 100 个免费模型用于测试，$5 起充（支付宝、信用卡、加密货币）。如果你追求某一系列绝对最低的倍率，需要仔细比价；如果你想要跨模型、跨协议、可预测的官方价折扣，8.0 折很好验证——官方价乘以 0.8 就是你付的钱。

## 充值前的快速检查清单

1. 确认单位：这个「x」是每 $1 官方额度付多少人民币，还是美元官方价的折扣？
2. 自己算一遍 充值倍率 × 分组倍率，别只看宣传数字。
3. 核对模型列表和可用率，尤其是你要用的那个模型。
4. 确认接口支持你的协议（Claude Code 用 Messages，Codex 用 Responses）。
5. 从最低充值额度开始，做一次真实冒烟测试。

## 参考来源

- OpenPrice 公开数据集（CC BY-NC 4.0，署名 OpenPrice / openprice.club）：https://openprice.club/open-data/relay.json
- OpenPrice 首页：https://openprice.club/
- Poixe AI 价格：https://poixe.com/pricing
- Poixe AI 免费模型：https://poixe.com/products/free
- Poixe AI 模型列表：https://api.poixe.com/v1/models
