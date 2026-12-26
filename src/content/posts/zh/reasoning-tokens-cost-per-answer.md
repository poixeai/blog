---
title: "思考 Token 占了账单的 79–98%：同一个问题，7 个模型各花了多少钱（2026 年 12 月实测）"
pubDatetime: 2026-12-26T10:20:00Z
modDatetime: 2026-12-26T10:20:00Z
description: "同一段 Python 小陷阱代码、同一把 Poixe AI Key，实测 7 个模型的 reasoning_tokens、计费 Token 和单次回答成本（8 折价）——顺便说明为什么 max_tokens 拦不住思考，以及该怎么设上限。"
tags: [推理token, api成本, 价格, api网关]
draft: false
ogImage: "../../../assets/images/blog/reasoning-tokens-cost-per-answer-cover.png"
---

![Poixe Docs 模型价格页的三步计费说明](../../../assets/images/blog/reasoning-tokens-cost-per-answer-cover.png)

*截图：docs.poixe.com/en/docs/models-pricing/pricing，2026-12-26——先算官方费用，再打折，最后扣余额。*

你以为自己花钱买的是「读到的那个答案」。其实账单算的是答案之前那一整段思考过程，按输出 Token 计费。

为了看清这个差距有多大，我在 **2026 年 12 月 26 日 18:05–18:15（CST）** 用同一把 Poixe AI Key，把**同一段短提示词**发给了 7 个模型，逐条读取响应里的 `usage`，再用当天的 Poixe 8 折价换算成美元。结果：思考 Token 占了计费补全 Token 的 **78.8% 到 98.3%**；有一个模型的实际花费是「只算可见答案」的 **40 倍**。

## 测试方法

```
What exact output does this Python 3.12 program print? Answer with the output only, no explanation.

def f(a, b=[]):
    b.append(a)
    return b

print(f(1), f(1, []), f(2))
```

- 接口：`POST https://api.poixe.com/v1/chat/completions`，非流式，每个模型一次请求。
- 上限：`max_completion_tokens: 1500`（`gpt-5.6-luna` 例外，见下文——它拒绝 `max_tokens`，但接受这个名字）。
- 成本公式：`prompt_tokens × 折后输入价 + completion_tokens × 折后输出价`，价格取自当天 Poixe 价格后台。
- 思考 Token 读自 `usage.completion_tokens_details.reasoning_tokens`。

## 同一个问题，七份账单

| 模型 | 输入 Token | 补全 Token | 思考 Token | 思考占比 | 单次成本 | 答对了吗 |
|---|---|---|---|---|---|---|
| gpt-6.3-astra | 59 | 85 | 67 | 78.8% | $0.0031 | 错 |
| gpt-6.2-sol | 59 | 121 | 100 | 82.6% | $0.0011 | 对 |
| gpt-5.6-luna | 59 | 95 | 77 | 81.1% | $0.0001 | 错 |
| gemini-4-neon | 94 | 582 | 未返回 | — | $0.0072 | 对 |
| deepseek-v4-pro | 137 | 326 | 313 | 96.0% | $0.0012 | 错 |
| deepseek-v4-flash | 84 | 201 | 185 | 92.0% | $0.0002 | 对 |
| qwen3-32b | 62 | 758 | 745 | 98.3% | $0.0017 | 错 |

如果只按可见答案计费，同一批请求大概是：`gpt-6.3-astra` $0.00095（省 3.3 倍）、`gpt-6.2-sol` $0.00026（省 4.1 倍）、`deepseek-v4-pro` $0.00019（省 6.3 倍）、`qwen3-32b` $0.00004（**省 40 倍**）。这个差额，就是「看不见的那半段输出」的价格。

`qwen3-32b` 这个数要单独说明：Poixe 价格表里它有一行「thinking 模式」，输出 $2.74/M，标准行是 $1.10/M。上表的 $0.0017 按 thinking 行 8 折（$2.192/M）算；如果按标准行计费是 $0.00068。不管用哪一行，它的 758 个输出 Token 里有 745 个是思考。

## 正确答案是个陷阱，想得多也不一定对

本地跑一下，Python 打印的是：

```
[1, 2] [1] [1, 2]
```

不是笔误。第一次和第三次调用共用同一个默认列表对象，`print` 真正格式化输出时两个位置指向同一份已变成 `[1, 2]` 的列表；只有中间那次传了自己的 `[]`。

- **答对**：`gpt-6.2-sol`、`gemini-4-neon`、`deepseek-v4-flash`。
- **答错**（多数模型给的 `[1] [1] [1, 2]`）：`gpt-6.3-astra`、`gpt-5.6-luna`、`deepseek-v4-pro`、`qwen3-32b`。

也就是说，思考占比最高的两个模型（98.3%、96.0%）都答错了，而最便宜的正确答案来自 `deepseek-v4-flash`，单次 $0.0002。同一个系列、同一段提示词，两个 OpenAI 模型结论相反：`gpt-6.3-astra` 花了 67 个思考 Token 答错，`gpt-6.2-sol` 花了 100 个答对。思考 Token 买的是算力，不是正确率。

## 思考 Token 藏在哪、又藏不到哪

7 个响应里有 5 个返回了 `usage.completion_tokens_details.reasoning_tokens`。`gemini-4-neon` 完全没有这个字段：一个 12 Token 的答案，输出统计是 582 Token，既没有细分，消息里也没有 `reasoning_content`。这部分开销只能从补全总数里看出来。

Poixe 自己的日志页也不会拆开。文档[查看日志](https://docs.poixe.com/cn/docs/dashboard/logs)列出的 Token 统计只有**提示（prompt）、补全（completion）、缓存（cache）**，没有思考这一行，而且日志只保留最近 **3 天**（滚动更新）。所以想要逐次请求的思考成本，只能在自己客户端里记下 `usage`。

![Poixe Docs 查看日志页，列出每次请求记录的字段](../../../assets/images/blog/reasoning-tokens-cost-per-answer-2.png)

*截图：docs.poixe.com/en/docs/dashboard/logs，2026-12-26——Token 统计只有 prompt / completion / cache，日志保留 3 天。*

## 怎么真的把思考 Token 关小

### `max_tokens` 和 `max_completion_tokens` 不是一回事

把 `max_tokens` 发给推理模型可能直接报错。`gpt-5.6-luna` 在 0.76 秒内返回 400：

```
Unsupported parameter: 'max_tokens' is not supported with this model.
Use 'max_completion_tokens' instead.
```

只改字段名就解决了，同一个模型随后正常返回（补全 95 Token）。

### Qwen 上，错误的字段会被静默忽略

给 `qwen3-32b` 传 `max_tokens: 64` 什么也没拦住：它返回了 **2,848 个补全 Token**（其中 2,835 是思考），耗时 **49.88 秒**，`finish_reason: stop`。同一个模型改传 `max_completion_tokens: 64`，就精确截在 64 Token，`reasoning_tokens: 0`，答案是空的。

### 上限设太小的结果是钱花了、字没拿到

| 模型 | 传的值 | 结果 | 耗时 |
|---|---|---|---|
| qwen3-32b | `max_tokens: 64` | 2,848 Token，答案照给 | 49.88 s |
| qwen3-32b | `max_completion_tokens: 64` | 64 Token，空答案 | 3.31 s |
| deepseek-v4-flash | `max_tokens: 64` | 64 Token 全是思考，`finish=length`，空答案 | 1.23 s |
| gemini-4-neon | `max_tokens: 64` | 64 Token，空答案，`finish=length` | 3.58 s |

你为这 64 个 Token 付了钱，却一个字都没拿到。需要思考的提示词，预算至少留 ~1,000 个补全 Token；短查询就直接丢给不带思考的模型。

### `reasoning_effort` 在简单题上几乎不起作用

| 模型 | `reasoning_effort: low` | `high` |
|---|---|---|
| gpt-6.3-astra | 思考 63 Token，补全 81，2.85 s | 思考 80 Token，补全 98，3.45 s |
| gpt-6.2-sol | 思考 69 Token，补全 87，2.96 s | 思考 68 Token，补全 86，2.88 s |

`gpt-6.2-sol` 两个档位基本没区别，而且答案都是错的。把 effort 当成软旋钮，别当成本上限；真正的硬上限是 `max_completion_tokens`。

## 这张表缺的一角：四个 503

Claude 和 Kimi 没测成。18:05–18:15 之间，`claude-sonnet-5-6`、`claude-opus-5-6`、`claude-haiku-5-5`、`kimi-k2.7-code` 全部返回 **503 model_overloaded**，10 秒后重试四个还是 503。这是 Poixe 平台侧自己生成的容量错误，且错误体里指向的文档链接是 404——能打开的页面是 [模型过载](https://docs.poixe.com/cn/api-reference/introduction/errors/common/model-overloaded)（错误体里的链接少了一个 `d`）。顺便列出当天的 Claude 折后价：Sonnet 5.6 输入 $1.60/M、输出 $8.00/M；Opus 5.6 $3.20/$16.00；Haiku 5.5 $0.08/$0.40——也就是说，Claude 回答一次的成本很可能比这张表里其他所有模型都高。

## 用到的折后价格（2026-12-26，8.0 折）

| 模型 | 官方价 输入 / 输出（每百万 Token） | Poixe 8 折 |
|---|---|---|
| gpt-6.3-astra | $8.00 / $40.00 | $6.40 / $32.00 |
| gpt-6.2-sol | $2.00 / $10.00 | $1.60 / $8.00 |
| gpt-5.6-luna | $0.20 / $1.20 | $0.16 / $0.96 |
| gemini-4-neon | $3.00 / $15.00 | $2.40 / $12.00 |
| deepseek-v4-pro | $1.3433 / $4.0299 | $1.0746 / $3.2239 |
| deepseek-v4-flash | $0.2985 / $1.1940 | $0.2388 / $0.9552 |
| qwen3-32b | $0.27 / $1.10（thinking 行 $2.74） | $0.216 / $0.88（thinking $2.192） |

## TL;DR

| 问题 | 答案 |
|---|---|
| 账单里思考占多少 | 7 个模型中的 6 个：占补全 Token 的 78.8%–98.3% |
| 一个短答案多少钱 | 单次 $0.0001 到 $0.0072，看模型 |
| 想得多就答得对？ | 不，占比最高的两个模型都答错了那道陷阱题 |
| `reasoning_effort` 能控成本吗 | 不能，一个模型 63→80，另一个 69→68 |
| 真正能控的开关 | `max_completion_tokens`（不是 `max_tokens`），至少留 ~1,000 |
| 去哪对账 | `usage.completion_tokens_details.reasoning_tokens`；Poixe 日志只有 prompt/completion/cache，且只留 3 天 |

## 参考来源

- Poixe 文档 — 模型价格（官方费用 → 平台折扣 → 扣余额；8 折示例）：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe 文档 — 查看日志（字段只有 prompt/completion/cache；保留 3 天）：https://docs.poixe.com/cn/docs/dashboard/logs
- Poixe 文档 — 模型过载（503 `model_overloaded`，重试 / 换模型 / 走 default 路由）：https://docs.poixe.com/cn/api-reference/introduction/errors/common/model-overloaded
- Poixe AI 价格页（8.0 折，2026-12-26 快照）：https://poixe.com/pricing
- OpenAI — Reasoning 指南（`reasoning_effort` 与 reasoning token 计量）：https://developers.openai.com/api/docs/guides/reasoning
- Anthropic — Extended thinking（思考 Token 按输出计费）：https://platform.claude.com/docs/en/build-with-claude/extended-thinking
- Anthropic — Pricing（Claude Sonnet 5.6 / Opus 5.6 / Haiku 5.5 官方价）：https://platform.claude.com/docs/en/about-claude/pricing
- Poixe AI 在线模型列表（2026-12-26 抓取，188 个 ID）：https://api.poixe.com/v1/models
