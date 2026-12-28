---
title: "Gemini 4 返回空内容怎么办：max_tokens 被 thinking 吃光，Carbon/Neon/Hydrogen/Helium 实测"
pubDatetime: 2026-12-29T00:30:00Z
modDatetime: 2026-12-29T00:30:00Z
description: "Gemini 4 系列可能返回 HTTP 200、finish_reason=length 且完全没有正文（连 content 字段都没有）。原因：max_tokens 同时装了 thinking 和回答。256 到 8192 四档实测、官方 thinking 档位表，以及走 API 真正有效的两种改法。"
tags: [gemini, api-troubleshooting, max-tokens, thinking, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-empty-response-cover.png"
---

![Google AI Studio 文档：max_output_tokens 包含 thinking token，撞上限会返回截断或空内容](../../../assets/images/blog/gemini-4-empty-response-cover.png)

*Google AI Studio 文档「Token limits and max_output_tokens」一节（2026-12-29 截图）。*

把 `gemini-4-carbon` 当普通模型调，返回 HTTP 200，`finish_reason` 是 `"length"`，`message` 里只有 `role` —— 没有 `content` 字段，也没有任何 error。这就是 **Gemini 4 空回复**：不是 Poixe 的 bug，Google 自己的文档写得明明白白。

一句话原因：Gemini 4 的 `max_tokens`（原生接口叫 `max_output_tokens`）**同时覆盖 thinking token 和正文 token**。上限给小了，模型把预算全花在思考上，撞顶后直接不给正文。解法只有两个方向——把上限开大，或者把思考档位调低；重试没有用。

## 空回复长什么样

2026-12-28 23:00–23:15 UTC 在 Poixe AI 的 OpenAI 兼容端点（`https://api.poixe.com/v1/chat/completions`）上，给 `gemini-4-carbon` 一个两位数时间计算题（126 prompt tokens）：

- HTTP 状态：**200**
- `finish_reason`：`"length"`
- `message` 的 key：`["role"]` —— `content` 字段**根本不存在**，不是空字符串
- `usage.completion_tokens`：**256**，正好等于上限

`gemini-4-neon` 在 256 下完全一样。`gemini-helium` 和 `gemini-4-hydrogen` 的 `finish_reason` 一样，但会把浪费掉的预算写进 `reasoning` 字段（256 那次分别是 529 和 646 个字符），并且 `usage.completion_tokens_details.reasoning_tokens = 256`。

所以判断依据不是 `content == ""`。Carbon 和 Neon 经常连 `content` 这个 key 都没有，`choice["message"]["content"].strip()` 会直接 `KeyError`；把 `None` 当正常答案的代码则会渲染出一个空白页面。

## 实测：256 / 2048 / 4096 / 8192

同一道题（两列火车追及，126 prompt tokens），两段窗口共 22 次请求：

| 模型 | max_tokens 256 | 2048 | 4096 | 8192 |
|---|---|---|---|---|
| gemini-4-carbon | length，0 字符（只有 role） | length，2,700 字符，公式中间被截断 | stop，2,772 字符 | stop，2,811 / 3,019 字符 |
| gemini-4-neon | length，0 字符（只有 role） | length，2,103 字符，中途截断 | stop，3,061 字符 | stop，2,565 字符 |
| gemini-4-hydrogen | length，0 字符，reasoning 529 字符 | stop，1,946 字符 | — | stop，2,335 字符 |
| gemini-helium | length，0 字符，reasoning 646 字符 | length，869 字符，reasoning 1,689 tokens | — | stop，2,428 字符 |

另外单独测了 Carbon `max_tokens: 512`：`content: null`，512 个 reasoning token —— 依然什么都看不到。也就是说这种题 **256 和 512 四个模型保证全空**，2048 看运气，**8192 是本次测试里四个模型都能给出完整答案的第一个档位**。

## Google 官方怎么说

Gemini 文档的 thinking 页面原话：`max_output_tokens` 设定的是响应能生成的 token 上限，**"including thought tokens"**。模型在推理过程中撞到上限，就会以 `"incomplete"` 状态停下，返回**截断或空输出**，而且**照样为已生成的 thinking token 计费**。文档给的建议正好相反：与其把 `max_output_tokens` 调小，不如把 `thinking_level` 降到 `low` 或 `medium`。

各模型默认档位解释了为什么 Neon 和 Helium 最容易出空回复：

| 模型 | 默认 thinking | 支持的档位 |
|---|---|---|
| gemini-4-carbon | medium | low, medium, high |
| gemini-4-neon | high | low, medium, high, xhigh |
| gemini-4-hydrogen | high | low, medium, high, xhigh |
| gemini-helium | high | minimal, low, medium, high, xhigh |

同一页还提醒：`xhigh` 在简单任务（比如文本或 JSON 抽取）上「可能过度思考或耗尽 `max_output_tokens`」—— 默认 high 遇上 256 的额度，就是这个结果。

## 三种改法，按实测效果排序

**1. 把上限开到 8192。** 笨办法，也是这次唯一让四个模型都完整回答的办法。

**2. 在 Gemini 原生路由下调 thinking 档位。** 按 Poixe 文档，原生入口是 `https://api.poixe.com/v1beta/models/<id>:generateContent`，带 `x-goog-api-key`，`generationConfig.thinkingConfig.thinkingLevel` 是官方支持的开关。测 `maxOutputTokens: 256`：

- `gemini-4-carbon` + `thinkingLevel: "low"` → 709 个字符的正文，`finishReason: "MAX_TOKENS"`（截断，但不再是空白）；
- `gemini-4-neon` + `thinkingLevel: "low"` → 依然是 0 字符，`thoughtsTokenCount: 256`。Neon 默认 high，即使 low 也需要更大空间。

**3. OpenAI 兼容路由传 `reasoning_effort: "low"`。** 部分生效：Carbon 在 `max_tokens: 256` 下返回 730 个字符（`finish_reason` 仍是 `length`），Neon 仍然什么都没有。**别** 传 OpenRouter 风格的 `reasoning: {"effort": "low"}` 对象，Gemini 会直接 400：`Invalid JSON payload received. Unknown name "reasoning": Cannot find field.`

## 空答案照样计费

256 那批请求里，`completion_tokens` 是 256，全部都是 reasoning —— 你为一个看不见的思路付了钱。按 Poixe AI 的 8.0 折价（官方刊例价 × 0.8，价格接口 2026-12-29 读取）：

| 模型 | 官方输入 / 输出（每百万） | Poixe 8.0 折 |
|---|---|---|
| gemini-4-carbon | $4 / $20 | $3.20 / $16 |
| gemini-4-neon | $3 / $15 | $2.40 / $12 |
| gemini-4-hydrogen | $1.50 / $7.50 | $1.20 / $6 |
| gemini-helium | $1.50 / $7.50 | $1.20 / $6 |

Carbon 一个 256 token 的空答案大约 $0.004 输出费。单次不心疼，上千次「HTTP 200 但没有产出」就心疼了。

## 抖动是另一个问题

上面 22 次请求里，有 1 次 Carbon 返回 **403**，而且是 JSON **数组**而不是常见的 `{"error": {...}}` 对象；另有 1 次 8192 的 Carbon 请求在 120 秒客户端超时。同样这道题，8192 档成功请求的耗时从 7.5 秒到 **114.5 秒**。所以：推理模型的客户端超时别低于 120 秒，403/5xx 要重试，而且拿到 200 不代表有答案 —— 先看 `finish_reason` 再解析正文。

## 一段最小护栏

```python
r = client.chat.completions.create(
    model="gemini-4-carbon",
    max_tokens=8192,                     # thinking 和正文共用这个额度
    messages=[{"role": "user", "content": prompt}],
)
choice = r.choices[0]
text = choice.message.content or ""
if choice.finish_reason == "length" or not text.strip():
    raise RuntimeError(f"empty or truncated: finish_reason={choice.finish_reason}")
```

结构化输出的管道更要把 `finish_reason == "length"` 当硬失败：截断的 JSON 片段能通过 `if content:`，然后在 `json.loads` 深处炸掉。

## 参考来源

- Gemini thinking 文档：《Token limits and `max_output_tokens`》《Controlling thinking》：https://ai.google.dev/gemini-api/docs/thinking
- Poixe AI 文档与模型列表：https://docs.poixe.com / https://api.poixe.com/v1/models
- Poixe AI 价格页：https://poixe.com/pricing
- 实测：2026-12-28 23:00–23:15 UTC，Poixe AI `POST /v1/chat/completions` 22 次 + 原生 `POST /v1beta/...:generateContent` 4 次
