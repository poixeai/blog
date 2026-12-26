---
title: "最快的 LLM API 实测（2026 年 12 月）：8 个模型首字延迟对比，还有 2 个 Claude 直接 503"
pubDatetime: 2026-12-26T07:20:00Z
modDatetime: 2026-12-26T07:20:00Z
description: "一个 key 实测 8 个模型的流式首字延迟与输出速度：DeepSeek V4 Flash 1.1 秒出首字、GPT-6.3 Astra 2.6 秒、Gemini 走 Chat Completions 根本不流式、Qwen3-32B 无视 max_tokens；claude-sonnet-5-6 和 haiku-5-5 全程 503 model_overloaded。"
tags: [llm-api, latency, benchmark, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/fastest-llm-api-latency-benchmark-cover.png"
---

![Poixe 文档里的 503 model_overloaded 报错页](../../../assets/images/blog/fastest-llm-api-latency-benchmark-cover.png)

*Poixe 文档对 `503 model_overloaded` 的说明——本次实测里两个 Claude 模型返回的就是这个（2026-12-26 截图）。*

"最快的 LLM API" 榜单基本都在比每秒输出多少 token，但写字 Agent 的人真正感觉到的是**首字延迟**：按下回车到屏幕上有反应之间那几秒。所以这次两个都测了，同一个 key、同一个下午、同一段提示词。

## 怎么测的

- **时间与地点**：2026-12-26 15:05–15:15（北京时间），本机到 `https://api.poixe.com/v1/chat/completions`。
- **请求**：`stream: true`、`stream_options: {include_usage: true}`、`max_tokens: 120`，提示词固定为「写一个合并两个有序链表的 Python 函数，再用两句话解释」。
- **次数**：每个模型 3 次，间隔 1.5 秒。首字延迟取第一个带正文或思考内容的 SSE chunk；速度 = 输出 token ÷（总耗时 − 首字延迟）。
- **模型**：从当天 `/v1/models` 返回的 188 个 id 里挑的 10 个候选，其中 2 个完全没回。

## 首字延迟与输出速度

| 模型 | 首字延迟（中位） | 跑满 120 token | token/s | 首个 chunk |
|---|---|---|---|---|
| deepseek-v4-flash | 1.12 秒 | 1.56 秒 | 261 | 思考 |
| deepseek-v4-pro | 2.04 秒 | 4.15 秒 | 60 | 思考 |
| gpt-6.3-astra | 2.65 秒 | 4.02 秒 | 80 | 正文 |
| gemini-4-hydrogen | 无流式 | 3.32 秒 | 36 | 整块返回 |
| gemini-4-neon | 无流式 | 5.44 秒 | 22 | 整块返回 |
| gpt-5.6-luna | 2.98 秒 | 3.99 秒 | 119 | 正文 |
| gpt-6.2-sol | 3.32 秒 | 4.55 秒 | 97 | 正文 |
| qwen3-32b | 2.41 秒 | 29.28 秒 | 39 | 思考 |
| claude-sonnet-5-6 | — | — | — | 503 |
| claude-haiku-5-5 | — | — | — | 503 |

三次取中位数。`gpt-6.2-sol` 有一次 15.1 秒的离群值被中位数盖掉了；`qwen3-32b` 根本没按 120 输出，所以总耗时不具可比性。

## 表格没告诉你的四件事

**1. 最快的首字全是「思考」。** DeepSeek V4 Flash 先流 `reasoning_content`，所以 1.12 秒是开始思考的时间，不是开始回答。三次里有两次 120 token 全被思考吃掉，可见的 `content` 字段是空的。给推理模型设 `max_tokens: 120`，你可能拿到一个没法打印的东西。

**2. Gemini 走 Chat Completions 根本不流式。** `gemini-4-neon` 和 `gemini-4-hydrogen` 都返回 200，但增量 delta 是 **0 个**——整段答案在最后一个 chunk 里一次吐出来。对聊天界面来说就是「卡住直到全部结束」，这也是它们排在末尾的原因：它们的「首字延迟」其实就是总耗时。要流式就改用 Gemini 原生协议；按 Poixe [协议兼容页](https://docs.poixe.com/en/api-reference/introduction/protocols)的说法，网关不做协议转换，每条路由都是厂商自己的实现。

![Poixe 文档：四种文本协议兼容性](../../../assets/images/blog/fastest-llm-api-latency-benchmark-2.png)

*四种文本协议、一个 base URL，彼此不转换——容量也不是共享的。*

**3. Qwen3-32B 无视 `max_tokens`。** 要 120 个输出 token，三次分别给了 1,714、840、1,025 个（其中 86%–93% 是思考），每次 27–38 秒。按 Poixe 8 折输出价 $0.88/百万 token 算一次还不到 0.002 美元，但指望短回答的 Agent 循环会在这里被延迟拖死。

**4. 两个 Claude 都是容量不足。** `claude-sonnet-5-6`、`claude-haiku-5-5` 返回 `503 model_overloaded`——不是限流，也不是账单问题。二十分钟后，同一个 key 走 **Anthropic Messages** 路由（`/v1/messages`）请求 `claude-sonnet-5-6` 返回 200。这就是文档写的情形：容量按通道算，协议之间不均匀，某条路由 503 不等于模型挂了。先退避重试、换模型、取消固定厂商走 `default`，或者换协议。

## 价格放在速度旁边

以下为 2026-12-26 从 Poixe 价格接口取到的官方价，乘 0.8 即实际支付价（单位：美元/百万 token）：

| 模型 | 输入（8 折） | 输出（8 折） | 输出 token/s |
|---|---|---|---|
| gpt-5.6-luna | $0.16 | $0.96 | 119 |
| deepseek-v4-flash | $0.24 | $0.96 | 261 |
| qwen3-32b | $0.22 | $0.88 | 39 |
| gpt-6.2-sol | $1.60 | $8.00 | 97 |
| gpt-6.3-astra | $6.40 | $32.00 | 80 |
| gemini-4-hydrogen | $1.20 | $6.00 | 36 |
| gemini-4-neon | $2.40 | $12.00 | 22 |
| deepseek-v4-pro | $1.07 | $3.22 | 60 |

交互式写码 Agent 最值得注意的是 `gpt-5.6-luna`：首字约 3 秒、每秒 119 token，输出价 $0.96/百万，只有 GPT-6.3 Astra 的 1/33。`deepseek-v4-flash` 首字快 2.5 倍、跑完也快差不多 2.5 倍，但要给它留思考 token，别把 `max_tokens` 卡太紧。任务难到「重试一次比 token 还贵」的时候，再换 GPT-6.3 Astra 或 DeepSeek V4 Pro。

## 自己跑一遍

```python
import time, requests
t0 = time.perf_counter()
r = requests.post("https://api.poixe.com/v1/chat/completions",
    headers={"Authorization": f"Bearer {KEY}"},
    json={"model": "gpt-5.6-luna", "stream": True,
          "stream_options": {"include_usage": True},
          "max_tokens": 120,
          "messages": [{"role": "user", "content": "从 1 数到 100"}]},
    stream=True)
for line in r.iter_lines(decode_unicode=True):
    if line and line.startswith("data:") and line[5:].strip() != "[DONE]":
        print(round(time.perf_counter() - t0, 3), line[:90]); break
```

单机、单下午的一次测量，不是全网基准：调整 fallback 顺序前，建议在自己的高峰时段重跑一遍。那两个 503 和 Gemini 不流式的现象，当天在同一批接口上都能复现。

## 参考来源

- Poixe 文档 — 模型过载（503）：https://docs.poixe.com/en/api-reference/introduction/errors/common/model-overloaded
- Poixe 文档 — 文本协议兼容性：https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe 文档 — 提示词缓存（缓存亲和性路由）：https://docs.poixe.com/en/api-reference/introduction/prompt-caching
- Poixe 价格接口 `/api/tool/price_v2`（2026-12-26 查询）与 `GET https://api.poixe.com/v1/models`（188 个 id）
- 原始数据：每模型 3 次流式请求，2026-12-26 15:05–15:15（北京时间）
