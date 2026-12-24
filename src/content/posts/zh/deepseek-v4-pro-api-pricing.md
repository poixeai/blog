---
title: "DeepSeek V4 Pro API 价格多少钱：官方 $1.32/$3.96、错峰半价，Poixe 折后 $1.07/$3.22（2026 年 12 月）"
pubDatetime: 2026-12-24T16:10:00Z
modDatetime: 2026-12-24T16:10:00Z
description: "DeepSeek V4 Pro（deepseek-v4-pro）官方峰时价 $1.32/百万输入、$3.96/百万输出，错峰直接半价 $0.66/$1.98，上下文 1M、最大输出 384K。Poixe AI 打 8 折后是 $1.0746/$3.2239：峰时便宜 18.6%，错峰时段反而比直连贵 63%。"
tags: [deepseek, api-pricing, api-gateway, llm-api]
draft: false
ogImage: "../../../assets/images/blog/deepseek-v4-pro-api-pricing-cover.png"
---

![DeepSeek API 文档 Models & Pricing 页，2026 年 12 月 24 日截图](../../../assets/images/blog/deepseek-v4-pro-api-pricing-cover.png)

*DeepSeek 官方 Models & Pricing 页面，2026-12-24 截图：两个模型的峰时/错峰价格表都在第一屏。*

DeepSeek 现在真正值得算账的就两个型号：`deepseek-flash`（已经由 V4.1-Flash-1214 提供服务）和 **`deepseek-v4-pro`**（DeepSeek-V4-Pro-0813）。Pro 看起来贵，但很多人没算错峰那一列，也忘了它有 1M 上下文。

这篇把三个价格摆在一起：官方峰时价、官方错峰价、Poixe AI 折后价，再讲三个迁移前必须知道的坑。

## deepseek-v4-pro 是什么

API 里的模型名是 `deepseek-v4-pro`，官方文档标明的版本是 **DeepSeek-V4-Pro-0813**，也就是取代 V4 Pro 预览版的正式版。权重在 Hugging Face 上，MIT 许可，1.7T 参数，还带了一个 DSpark 投机解码模块。

| 规格（DeepSeek 官方文档，2026-12-24） | `deepseek-v4-pro` |
|---|---|
| 上下文长度 | 1M tokens |
| 最大输出 | 384K tokens |
| 思考模式 | 支持非思考与思考（默认）；`reasoning_effort` 有 low / high / max 三档 |
| 视觉 | 不支持（只有 Flash 支持） |
| 协议 | OpenAI Chat Completions、Responses API、Anthropic Messages |
| 工具调用 / JSON 输出 | 支持 / 支持 |
| 并发上限 | 500 |
| 权重 | MIT，Hugging Face `deepseek-ai/DeepSeek-V4-Pro-0813` |

![Hugging Face 上 deepseek-ai/DeepSeek-V4-Pro-0813 模型卡](../../../assets/images/blog/deepseek-v4-pro-api-pricing-2.png)

*Hugging Face 上的 DeepSeek-V4-Pro-0813 模型卡：1.7T 参数、MIT 许可，下面是对照 V4 Pro 预览版、Kimi K3、Opus 4.8 的评测表。*

## 每百万 Token 三种价

DeepSeek 按时段计费。**峰时是 UTC 01:00–04:00 和 06:00–10:00 的工作日**（北京时间周一至周五 9:00–12:00、14:00–18:00，中国法定节假日除外）；其余时间（包括整周末）都是错峰，价格正好是峰时的一半。

| 每百万 Token | 官方峰时 | 官方错峰 | Poixe AI（8 折后） |
|---|---|---|---|
| 输入，未命中缓存 | $1.32 | $0.66 | $1.0746 |
| 输入，命中缓存 | $0.044 | $0.022 | $0.0358 |
| 输出 | $3.96 | $1.98 | $3.2239 |

注意 Poixe 那一列并不是 DeepSeek 列表价 × 0.8。Poixe 的 `price_v2` 给 `deepseek-v4-pro` 存的基准价是 $1.3433 / $0.0448 / $4.0299，再乘 0.8 才得到 $1.0746 / $0.0358 / $3.2239。基准价本身就比 DeepSeek 峰时价高约 1.8%，所以 8 折实际是**比峰时价便宜 18.6%**，不是整整 20%。

按两种常见请求量算：

| 请求 | 官方峰时 | 官方错峰 | Poixe |
|---|---|---|---|
| 10 万输入（未缓存）+ 2 万输出 | $0.2112 | $0.1056 | $0.1719 |
| 100 万输入 + 100 万输出 | $5.28 | $2.64 | $4.30 |

一句话结论：Poixe **比 DeepSeek 峰时便宜 18.6%，比 DeepSeek 错峰贵 62.8%**。因为 Poixe 公布的是不带时段的单一单价，你永远按"峰时那一档"付；折扣只在 DeepSeek 峰时窗口才划算。如果你的批量任务能挪到 UTC 10:00 到次日 01:00 之间跑，直连 DeepSeek 是最省钱的。

## 怎么调用

直连 DeepSeek，OpenAI 兼容：

```bash
curl https://api.deepseek.com/chat/completions \
  -H "Authorization: Bearer $DEEPSEEK_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"deepseek-v4-pro","messages":[{"role":"user","content":"hi"}]}'
```

走 Poixe AI，模型名不变，OpenAI 兼容地址是 `https://api.poixe.com/v1`：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"deepseek-v4-pro","messages":[{"role":"user","content":"hi"}]}'
```

要接 Claude Code 就用 Poixe 的 Anthropic 兼容地址 `https://api.poixe.com`（**不带** `/v1`，填到 `ANTHROPIC_BASE_URL`）；DeepSeek 自己的 Anthropic 地址是 `https://api.deepseek.com/anthropic`。2026-12-24 查 Poixe `/v1/models` 共 188 个 ID，`deepseek-v4-pro` 在列，$5 起充，8 折是按用量打折、不是充值时打折。

## 迁移前要知道的坑

- **两个模型同名不同价。** 腾讯云 TokenHub 价格页上同时有「DeepSeek-V4-Pro 0813 GA」（`deepseek/deepseek-v4-pro-0813`，峰时 $1.32/$3.96）和一个旧的「DeepSeek-V4-Pro」（`deepseek-v4-pro`，$1.74/$3.48，不区分时段）。从价格页复制模型 ID 前先看版本那一行，抄错就多付 32%。
- **各家的错峰定义不一样。** DeepSeek 直连按 UTC 窗口算，腾讯云按北京时间工作日 9:00–12:00、14:00–18:00 算，两者有重叠但不完全一致；中国法定节假日在两边都算错峰。
- **Poixe 的单价不带时钟。** 在 Poixe 上拿不到 $0.66/$1.98 的错峰价，全天都是 $1.0746/$3.2239。做预算要按负载运行时段来算，别只看列表页截图。
- **不支持图片。** `deepseek-v4-pro` 不收图像输入。会在对话里贴截图的编码 Agent（比如 Claude Code 贴 UI 图、computer-use 循环）会报错或静默丢图，这类场景用 `deepseek-flash` / `deepseek-v4.1-flash-1214`。
- **`reasoning_effort` 的 max 很能吃输出。** high/max 档官方建议把最大输出放宽到 384K，一次跑飞的思考回合，输出费用可能比你想省下的输入费更贵。

## 常见问题

**DeepSeek V4 Pro 每百万 Token 多少钱？** 峰时 $1.32 输入（未命中缓存）、$0.044 命中缓存输入、$3.96 输出；错峰正好一半：$0.66 / $0.022 / $1.98。

**DeepSeek V4 Pro 在 Poixe AI 上更便宜吗？** 峰时便宜 18.6%：$1.0746 输入、$0.0358 缓存输入、$3.2239 输出。DeepSeek 错峰时段则贵 63%。

**模型 ID 是什么？** DeepSeek 和 Poixe AI 都是 `deepseek-v4-pro`；腾讯云的正式版 ID 是 `deepseek/deepseek-v4-pro-0813`。

**DeepSeek V4 Pro 支持图片吗？** 不支持。目前官方表里只有 Flash 支持视觉。

## 参考来源

- [DeepSeek API Docs — Models & Pricing](https://api-docs.deepseek.com/quick_start/pricing)（模型 ID、1M 上下文、384K 最大输出、峰错峰价、并发、视觉支持），2026-12-24 读取
- [Hugging Face — deepseek-ai/DeepSeek-V4-Pro-0813](https://huggingface.co/deepseek-ai/DeepSeek-V4-Pro-0813)（MIT 许可、1.7T 参数、DSpark、评测表）
- [腾讯云 — LLM Service TokenHub：Model pricing](https://www.tencentcloud.com/document/product/1300/78937)（2026-12-24 更新，两行 DeepSeek-V4-Pro 都在）
- Poixe AI `price_v2` 接口（`https://backend.poixe.com/api/tool/price_v2`）与 [`/v1/models`](https://api.poixe.com/v1/models)，188 个 ID，2026-12-24 快照
- [Poixe 文档 — 计费与折扣](https://docs.poixe.com/cn/docs/models-pricing/pricing)、[Poixe 价格页](https://poixe.com/pricing)
- 站内相关：[DeepSeek-V4.1-Flash-1214 API](/blog/posts/zh/deepseek-v4-1-flash-1214-api/)、[Poixe API base URL 指南](/blog/posts/zh/poixe-base-url-guide/)
