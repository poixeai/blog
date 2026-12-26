---
title: "logprobs 实测：13 个模型只有 4 个真返回概率，Gemini 直接 400（2026 年 12 月）"
pubDatetime: 2026-12-26T13:30:00Z
modDatetime: 2026-12-26T13:30:00Z
description: "logprobs 不生效怎么办？同一句 logprobs: true 的请求发给 13 个模型，走同一个中转 API：只有 gpt-4o-mini、gpt-5.4-mini、deepseek-v4-flash、deepseek-v4-pro 真返回了 token 概率。GPT-6.3 Astra、GPT-6.2 Sol 返回 200 但响应里没有 logprobs 字段，gpt-5.4-mini 的 top_logprobs 上限只有 5，Gemini 两条路径都是 400。"
tags: [api-reference, api-relay, testing, logprobs, 实测]
draft: false
ogImage: "../../../assets/images/blog/logprobs-api-test-cover.png"
---

![Google Cloud Gemini 文档：logprobs 参数，取值 1-20，必须先开 responseLogprobs，且标注 Gemini 3.x 模型即将弃用](../../../assets/images/blog/logprobs-api-test-cover.png)

*Google 的 GenerationConfig 文档，2026-12-26 截图：Gemini 要同时开 `responseLogprobs` 和 `logprobs`（1–20），还标了 Gemini 3.x 模型即将弃用。*

想知道模型对答案有多确定，`logprobs` 是唯一诚实的办法——API 会把每个输出 token 的概率一起给你。实际用下来，能不能拿到全看你调的是哪个模型、中间的中转站有没有原样透传。

2026 年 12 月 26 日 21:10–21:25（CST），我把同一句提示词发给 13 个模型，走 `https://api.poixe.com/v1/chat/completions`：

> Reply with exactly one word: the color of a ripe banana.

`max_completion_tokens: 30`，配四种参数形态：`logprobs: true` + `top_logprobs: 3`；只给 `logprobs: true`；只给 `top_logprobs: 3`；以及故意越界的 `logprobs: true` + `top_logprobs: 25`。

## 哪些模型真的返回了 logprobs

| 模型 | `logprobs: true` | `logprobs.content` 里有几个 token | `top_logprobs` 上限 | 备注 |
|---|---|---|---|---|
| gpt-4o-mini | 返回 | 2（`Yellow`、`.`） | 20 | 字段：`content`、`refusal` |
| gpt-5.4-mini | 返回 | 1（`Yellow`） | **5** | logprob −0.201 |
| deepseek-v4-flash | 返回 | 1 | 20 | 字段：`content`、`reasoning_content` |
| deepseek-v4-pro | 返回 | 1 | 20 | logprob −0.001 |
| gpt-6.3-astra | **没有该字段** | — | 不校验 | 200，choice 里没有 `logprobs` |
| gpt-6.2-sol | **没有该字段** | — | 不校验 | 200，同上 |
| gpt-5.6-luna | **没有该字段** | — | 不校验 | 200，同上 |
| gemini-4-neon | 400 | — | — | Google：Unknown name `logprobs` |
| gemini-3.8-flash | 400 | — | — | 同上 |
| qwen3-32b | 不可用 | — | — | 3 次 503，1 次 200 空内容 |
| kimi-k2.6、claude-haiku-5-5、claude-sonnet-5-6 | 不可用 | — | — | 各 4 次 503（heavy load） |

13 个里有 4 个给出数据。但每种失败的原因都不一样，半夜撞上时看起来像四个不同的 bug。

## 最坑的一种：200 OK，但字段没了

最新的三个 GPT——`gpt-6.3-astra`、`gpt-6.2-sol`、`gpt-5.6-luna`——收下了 `logprobs` 和 `top_logprobs`，返回 200 和一段正常答案，只是 choice 里没有 `logprobs` 这个键。choice 的字段是 `finish_reason`、`index`、`message`、`native_finish_reason`，message 里带 `reasoning_content: null` 和 `tool_calls: null`。响应 `id` 以 `resp_` 开头，看上去中转的上游走的是 Responses API——那个接口根本没有 Chat Completions 的 `logprobs` 字段，于是参数被丢掉，而不是报错。

只判断 `response.status_code == 200` 的代码永远发现不了。真按 `choices[0]["logprobs"]["content"][0]["logprob"]` 去取，拿到的是 `TypeError`，报错还会写成「logprobs is None」，不像「这个模型不支持」。

它还是间歇的：`gpt-5.6-luna` 不带 temperature 发 `logprobs` 时返回过一次 `400 Unsupported parameter: 'logprobs' is not supported with this model.`，下一分钟同样的请求就 200（依旧没有该字段）；`gpt-6.2-sol` 也返回过一次 400，提示 reasoning effort 相关、要求保持默认的 `temperature: 1`。同一份 payload，差一分钟。中转上游如果有多个渠道，能力就取决于那一分钟谁接的。

## 报错最直接的一种：Gemini 两条路都 400

`gemini-4-neon` 和 `gemini-3.8-flash` 是 Google 自己在参数校验阶段就挡了：

```
400 Invalid JSON payload received. Unknown name "logprobs": Cannot find field.
400 Invalid JSON payload received. Unknown name "top_logprobs": Cannot find field.
```

这是走 OpenAI 兼容端点、字段被原样转发的结果。Gemini 原生 API 其实有 logprobs（`generationConfig.responseLogprobs: true` 加 `generationConfig.logprobs: 1..20`，结果在 `candidate.logprobsResult`），所以我又试了原生路径 `https://api.poixe.com/v1beta/models/gemini-4-neon:generateContent`：

```
400 "Logprobs is not enabled for this model", status INVALID_ARGUMENT
```

也就是说在这个中转上，Gemini 两条路都拿不到 token 概率。Google 文档还额外写了这两个字段对 Gemini 3.x 已弃用、「soon be completely deprecated」。

![Google Cloud Gemini 文档：responseLogprobs 参数，必须先开它才能用 logprobs，并标注 Gemini 3.x 即将弃用](../../../assets/images/blog/logprobs-api-test-2.png)

*`responseLogprobs` 是 Gemini 用 `logprobs` 的前置开关，两个都挂着 Gemini 3.x 的弃用警告。*

## 各家报错原文不一样，写兜底时会用到

- **OpenAI（gpt-4o-mini、gpt-5.4-mini）**：只给 `top_logprobs` 不给 `logprobs`，报 `The 'top_logprobs' parameter is only allowed when 'logprobs' is enabled.`；超过上限报 `Invalid value for 'top_logprobs': must be less than or equal to 20.`——但 `gpt-5.4-mini` 同一请求报的是 `must be less than or equal to 5.`。文档写的「0 到 20」实际随模型变。
- **DeepSeek（v4-flash、v4-pro）**：只给 `top_logprobs` 报 `logprobs must be set to true if top_logprobs is used.`；越界报 `Invalid top_logprobs value, the valid range of top_logprobs is [0, 20].`
- **Gemini**：上面那两句 JSON payload 报错，出自 Google 侧，不是中转站自己编的。

还有数据结构差异：OpenAI 在 `logprobs` 里给 `content` 和 `refusal` 两个数组，DeepSeek 给的是 `content` 和 `reasoning_content`。看可见答案的置信度读 `content`；DeepSeek 的思考过程另有数组，按 OpenAI 写的解析器不会去找它。

## Anthropic 和其他模型

`claude-haiku-5-5`、`claude-sonnet-5-6`、`kimi-k2.6` 在测试时段四次请求全是 503「This model is currently under heavy load」，没有数据。另外 Anthropic 的 Messages API create 参考里根本没有 `logprobs` 这个参数（2026-12-26 核对），Claude 这边要不到这类概率数字。`qwen3-32b` 拿到过一次空内容的 200，其余三次 503，没法用。

## 能拿到的时候怎么用

```python
choice = resp["choices"][0]
lp = choice.get("logprobs")
if not lp or not lp.get("content"):
    # 模型或路线不支持 logprobs，走兜底
    ...
tokens = lp["content"]
avg = sum(t["logprob"] for t in tokens) / len(tokens)   # <= 0
p_avg = math.exp(avg)                                    # 0..1
```

三个实用场景：平均 logprob 低于自己标定过的阈值就拒答；按置信度路由（直接回 vs 升级到更大的模型）；不靠人工打分比较两版提示词或两个模型。这次实测有两条前提：不同厂商的 logprob 数值不可直接比（`gpt-5.4-mini` 的 `Yellow` 是 −0.201，DeepSeek 是 −0.001）；不返回该字段的模型，除了让模型自报置信度（那不是同一种测量）没有别的替代。

## 测试环境

`https://api.poixe.com/v1/chat/completions` 上 52 次请求，加 2 次 Gemini 原生调用，时间 2026-12-26 21:10–21:25（CST）。当天 Poixe AI 在架 188 个 model ID，按官方价 8 折计费，$5 起充。`logprobs` 字段本身不额外收费，成本在响应体多出来的那部分 token。

## 参考来源

- OpenAI Chat Completions 参考：`logprobs`、`top_logprobs`（0–20，必须同时开 `logprobs`）、响应结构 `{content, refusal}`（2026-12-26 核对）：https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create/
- Google Cloud《Generate content with the Gemini API》：`responseLogprobs`、`logprobs`（1–20）、Gemini 3.x 弃用提示（2026-12-26 核对）：https://docs.cloud.google.com/gemini-enterprise-agent-platform/reference/models/inference
- DeepSeek API 参考，Chat Completions：`logprobs`、`top_logprobs`（0–20）（2026-12-26 核对）：https://api-docs.deepseek.com/api/create-chat-completion
- Anthropic Messages API 参考（无 `logprobs` 参数，2026-12-26 核对）：https://platform.claude.com/docs/en/api/messages/create
- Poixe AI 文档（协议与端点）：https://docs.poixe.com
- Poixe AI 价格页（188 个模型、8 折、$5 起充）：https://poixe.com/pricing
