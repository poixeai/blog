---
title: "/v1/models 每次调用顺序都不一样：created 永远是当前时间、?limit 被忽略，单个模型查询直接 404（2026-12 实测）"
pubDatetime: 2026-12-27T02:15:00Z
modDatetime: 2026-12-27T02:15:00Z
description: "同一分钟内调 4 次 api.poixe.com/v1/models，188 个模型 ID 出现 4 种不同顺序，每条记录的 created 都等于你发请求那一秒的时间。?limit 和 ?offset 不起作用，GET /v1/models/gpt-5.2 返回纯文本 404，而且这个接口根本不需要 API Key。"
tags: [api-gateway, openai, model-list, api-design]
draft: false
ogImage: "../../../assets/images/blog/models-list-rotates-every-call-cover.png"
---

![Poixe 文档 List Models 页：GET https://api.poixe.com/v1/models 与 JSON 响应示例](../../../assets/images/blog/models-list-rotates-every-call-cover.png)

*截图：docs.poixe.com，Extension APIs → List models。注意响应示例里每个模型的 `created` 都是同一个值 `1769695549`。2026-12-27 截。*

`GET /v1/models` 是每个 OpenAI 兼容客户端打开时第一个调的接口：Cline、Continue、Cherry Studio、OpenCode，还有你自己写的模型选择器。它的返回结构完全正确——`{"object":"list","data":[{"id","created","object","owned_by"}]}`——但有三处行为很容易踩。

**2026 年 12 月 27 日 10:04–10:05（北京时间）**，我在同一台机器上、带 key 和不带 key 各调了 7 次。

## 一、created 就是你发请求的那一刻

一次响应里 188 条记录的 `created` 全部相同，而且这个值就是当前 Unix 时间：

| 第几次 | `created` | 实际时间 | ID 数 |
| :--- | ---: | :--- | ---: |
| 1 | 1798337072 | 10:04:32 CST | 188 |
| 2 | 1798337073 | 10:04:33 CST | 188 |
| 3 | 1798337074 | 10:04:34 CST | 188 |
| 4 | 1798337074 | 10:04:34 CST | 188 |

文档写 `created` 是「模型创建时间（Unix 时间戳，秒）」。实测没有任何东西在被创建：整张列表每次请求都按当前时钟重新生成，`gpt-4o-mini` 和 `gpt-6.3-astra` 的「创建时间」一模一样。文档自己的示例也印证了这点——里面 6 个模型共用 `1769695549`，换算过来是 2026-01-29 14:05:49 UTC。

![Poixe 文档 List Models 响应结构：created integer — The model creation time (Unix timestamp in seconds)](../../../assets/images/blog/models-list-rotates-every-call-2.png)

*截图：docs.poixe.com，List Models → Response structure（`data[]` 的字段说明默认折在「Show data[] fields」里）。文档说 created 是模型创建时间；实测是请求时间。*

## 二、顺序每次都不一样

列表按 8 个家族分块，这 8 块的循环顺序是固定的：

`kimi → openai → deepseek → claude → gemini → grok → doubao → qwen →（回到 kimi）`

变的是从哪一块开始，以及块内部 ID 的排列。同一分钟内 4 次调用，4 种序列：

| 第几次 | 从哪个家族开始 | 前 5 个 ID |
| :--- | :--- | :--- |
| 1 | qwen | `qwen-max-2025-01-25`、`qwen-plus`、`qwen-plus-latest`、`qwen-turbo`、`qwen3-235b-a22b-instruct-2507` |
| 2 | grok | `grok-2-1212`、`grok-4-latest`、`grok-4.5`、`grok-3-mini`、`grok-3-mini-beta` |
| 3 | gemini | `gemini-helium`、`gemini-3.5-flash`、`gemini-3-pro-image`、`nano-banana-2`、`nano-banana` |
| 4 | gemini | `gemini-4-hydrogen`、`gemini-3.8-flash`、`gemini-3.5-flash-lite`、`gemini-4-carbon`、`gemini-3.6-flash` |

4 次 ID 序列的哈希全是不同的。之后几秒又调了 3 次，分别从 `kimi`、`claude`、`grok` 开始，每次还是 188 条。

## 三、不用鉴权、不能分页、查不了单个模型

- **不需要任何 Key。** 不带任何请求头 `curl https://api.poixe.com/v1/models` 就是 200；带 `Authorization: Bearer sk-invalid-test` 也是 200。文档里明写着「This endpoint does not require authentication」。
- **`?limit` 和 `?offset` 被忽略。** `?limit=2`、`?limit=5`、`?offset=10`、`?limit=2&offset=10` 每次都照样返回 188 条。
- **`GET /v1/models/gpt-5.2` 是 404**，响应体是纯文本 `404 page not found`，不是 OpenAI 风格的 JSON 错误。OpenAI 官方接口有这个端点（`GET /v1/models/{model}`），所以 `client.models.retrieve("gpt-5.2")` 这类 SDK 调用在这里会直接失败。
- **只有四个字段。** 没有价格、没有上下文窗口、没有模态、没有 `:free` 标记。只靠这个接口搭的模型选择器，这些都显示不出来。

## 会因此出什么问题

**「新模型」提醒每次轮询都会响。** 拿整份响应体（或 ID 顺序）做 diff 的监控脚本，每次都会判定「有变化」——顺序在变，`created` 也在动。要把排序后的 ID 集合拿来比：

```python
import json, pathlib, requests

ids = sorted(m["id"] for m in requests.get("https://api.poixe.com/v1/models").json()["data"])
p = pathlib.Path("models.json")
old = set(json.loads(p.read_text())) if p.exists() else set()
new = set(ids)
print("added:", sorted(new - old), "removed:", sorted(old - new))
p.write_text(json.dumps(ids))
```

**「按最新排序」等于抛硬币。** 每条 `created` 都相同，排序会退化成输入顺序，而输入顺序是随机的。按别的稳定字段排，或者自己留一份快照。

**分页循环停不下来。** 客户端用 `?limit=100&offset=0,100,200…` 反复请求，每一轮拿到的都是 188 条；不去重的实现会堆出一堆重复项，靠「返回条数小于 limit 就结束」的逻辑则永远结束不了。

**校验模型名只能靠全量列表。** 没有单模型查询端点，想知道一个模型名是否存在就得拉全量再搜——能做，但要缓存，因为这份列表不适合每次 diff。

## 想稳定用，就自己固化一份

拉一次、排序、缓存、定时重查：文档说「列表会随着模型上下架变化」，而响应里真正稳定的只有 `id` 和 `owned_by`。价格根本不在这个接口里——在 poixe.com/pricing（官方价 8 折，$5 起充）以及站点自己用的那份价格源里。

## 参考来源

- Poixe 文档，List models（`GET /v1/models`、响应结构、「does not require authentication」）：https://docs.poixe.com/cn/api-reference/extension-api/models/overview
- Poixe 模型列表：https://api.poixe.com/v1/models（7 次调用，2026-12-27 10:04–10:05 CST，每次 188 个 ID）
- OpenAI API 参考，List models（对应本接口缺失的 `GET /v1/models/{model}` 行为）：https://platform.openai.com/docs/api-reference/models/list
- Poixe 价格与充值：https://poixe.com/pricing —— 官方价 8 折，$5 起充
