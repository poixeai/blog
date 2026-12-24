---
title: "Gemini API 报错 503 UNAVAILABLE 怎么解决：重试退避代码、429 的三种限流与 402/403 排查（2026）"
pubDatetime: 2026-12-25T05:30:00Z
modDatetime: 2026-12-25T05:30:00Z
description: "Gemini 的 503 UNAVAILABLE 是容量问题，不是你配额用完了。附官方错误体、Google 推荐的重试策略（官方 SDK 默认 4 次、1 秒起、上限 60 秒）、429 背后到底在限什么（每分钟 / 每日 / 10 分钟消费上限）、402 payment_required 与 403 permission_denied 的新含义，以及那些根本不报错的坑。"
tags: [gemini-api, api-errors, rate-limit, api-gateway, google-gemini]
draft: false
ogImage: "../../../assets/images/blog/gemini-api-error-503-unavailable-cover.png"
---

![Google AI Studio 文档「API troubleshooting」里的 Retry strategy 一节](../../../assets/images/blog/gemini-api-error-503-unavailable-cover.png)

*截图：ai.google.dev/gemini-api/docs/troubleshooting 的 Retry strategy 一节，2026-12-25 抓取。*

Gemini 的 `503 UNAVAILABLE` 意思是：你要的这个模型，Google 此刻没有余量。跟配额、Key、参数都没关系。官方把重试策略写得很清楚，真正容易踩的是「把所有 Gemini 报错当成同一回事」——因为你现在调哪个端点，得到的错误码根本来自两套体系。

## 两套 Gemini API，两套错误码

Google 已经把参考文档搬去 `aistudio.google.com/docs`。新的 **Interactions API** 返回下划线小写码，放在 `error.code` 里：`service_unavailable`、`rate_limit_exceeded`、`quota_exceeded`、`too_many_requests`、`payment_required`、`permission_denied`、`deadline_exceeded`。经典的 **`generateContent`**（`POST /v1beta/models/{model}:generateContent`）还是数字 `error.code` + gRPC 风格大写的 `error.status`：`INVALID_ARGUMENT`、`RESOURCE_EXHAUSTED`、`UNAVAILABLE`。

HTTP 状态一样，字符串不一样，所以 grep 日志前先确认自己调的是哪套。`generateContent` 的 503 长这样（来自 Google 开发者论坛和 gemini-cli issue 里抓到的实际响应）：

```json
{"error":{"code":503,"message":"The model is overloaded. Please try again later.","status":"UNAVAILABLE"}}
```

其中 `message` 的具体文字 Google 没写进文档，是社区抓包；但 `code: 503` 配 `status: UNAVAILABLE` 是 troubleshooting 页明确提到的组合。Interactions API 里同一个状况叫 `service_unavailable`，文档描述是「服务临时过载或下线」。

要注意 503 **不是**限流：从 Free 升到 Tier 1 只会改变 429，对 503 一点用都没有。它还是按模型算的——一个模型忙，同门的另一个模型可能照常回。官方没公布任何恢复时间，所以网上那些「等 30 秒」全是经验之谈。

## 能用的重试写法

Google troubleshooting 页把 `429 RESOURCE_EXHAUSTED`（即 Interactions 里的 `rate_limit_exceeded` 等）和 `503 UNAVAILABLE` 归为可重试，指定用带 jitter 的指数退避。官方 Python SDK 默认就带这套：瞬时错误最多重试 **4 次**，首次等待约 **1 秒**，上限 **60 秒**。直连 REST 的规则也来自同一页：

- 指数退避（1s、2s、4s、8s…），加随机 jitter，别让整个集群同时重试
- 只重试 `429`、`408` 和 `5xx`；`400`、`402`、`403` **不要**重试
- 设重试上限

```js
async function generate(model, body, tries = 5) {
  let wait = 1000;
  for (let i = 0; i < tries; i++) {
    const res = await fetch(`https://api.poixe.com/v1beta/models/${model}:generateContent`, {
      method: "POST",
      headers: { "x-goog-api-key": process.env.POIXE_API_KEY, "Content-Type": "application/json" },
      body: JSON.stringify(body),
    });
    if (res.ok) return res.json();
    const err = await res.json().catch(() => ({}));
    const retryable = res.status === 429 || res.status === 408 || res.status >= 500;
    if (!retryable || i === tries - 1) throw new Error(`${res.status} ${JSON.stringify(err)}`);
    await new Promise(r => setTimeout(r, wait + Math.random() * 500));
    wait = Math.min(wait * 2, 60000);   // 1s → 2s → 4s → 8s，上限 60s
  }
}
```

兜底名单要短而真：`gemini-4-neon` 连续两次 503，把同一段 prompt 发给 `gemini-4-carbon` 或 `gemini-3.8-flash`，通常比等容量恢复快。

## 429 其实是三种问题

| 错误码（Interactions API） | `generateContent` 的 status | 用完了什么 | 怎么恢复 |
|---|---|---|---|
| `rate_limit_exceeded` | `RESOURCE_EXHAUSTED` | 每分钟 / 每秒请求数或 token | 退避、降速 |
| `quota_exceeded` | `RESOURCE_EXHAUSTED` | 每日配额（RPD） | 等重置，或申请提额 |
| `too_many_requests` | `RESOURCE_EXHAUSTED` | 短时突发 | 退避 |
| — | `RESOURCE_EXHAUSTED` | 档位消费上限，滚动 10 分钟：Tier 1 为 $10，Tier 2/3 为 $200 | 等窗口过去，砍掉贵请求 |

在怀疑自己的 Key 之前先记三件事：限流是**按项目**算而不是按 Key 算（同项目里再建一把 Key 不会多出一条通道）；每日配额在**太平洋时间午夜**重置；Google 明说公布的限额「不保证，实际容量会波动」。而在 `generateContent` 上四种原因共用 `RESOURCE_EXHAUSTED`，唯一线索就是 message：配额型 429 会带 `"You exceeded your current quota…"`、一个像 `GenerateRequestsPerDayPerProjectPerModel-FreeTier` 的 `quotaId`，以及 `RetryInfo` 里的 `retryDelay`（比如 `"48s"`）。读 `retryDelay` 比猜强；如果 quotaId 以 `PerDay` 结尾，退避只是在浪费重试次数。

## 402 / 403 / 404 / 500 / 504

![Google AI Studio 文档 API errors：标准错误码表](../../../assets/images/blog/gemini-api-error-503-unavailable-2.png)

*截图：aistudio.google.com/docs/api-errors 里的 429 三行与 503 `service_unavailable`、504 `deadline_exceeded` 两行，2026-12-25 抓取。*

| 错误码 | HTTP | 含义 | 该做什么 |
|---|---|---|---|
| `payment_required` | 402 | 预付费余额用光 | 充值或开自动充值 —— 不要重试 |
| `permission_denied` | 403 | Key 权限不足、项目被限、需验证、账单异常，或 Key 被标记泄露 | 查权限、验证状态和账单 |
| `model_not_found` | 404 | 模型名写错或该模型不可用 | 改 ID，或换一个模型兜底 |
| `api_error` | 500 | 服务端意外错误 | 重试一两次，仍不行联系支持 |
| `deadline_exceeded` | 504 | 请求没在 deadline 内跑完 | 调大或去掉客户端超时 |

两个 403 的坑：项目不符合免费档资格时返回 `403 PERMISSION_DENIED` 并带 `FREE_TIER_VERIFICATION_REQUIRED`，在同一个项目里新建 Key 完全没用——资格按 Google Cloud 项目评估，解法是绑账单。Key 被判定泄露时返回 `403` + `"Your API key was reported as leaked. Please use another API key."`。另外 Google 提醒：`models.list` 返回 `200 OK` 只证明 Key 存在，不代表这个项目能跑 `generateContent`。

## 根本不报错的坑

- **采样参数被静默忽略。** Gemini 3.5 Flash、3.5 Flash-Lite、3.6、3.7、3.8 Flash 和所有 Gemini 4 模型，会把范围内的 `temperature`、`top_p`、`top_k` 直接丢掉并返回 HTTP 200，没有任何警告；超范围才回 400，Interactions API 的 `top_k` 则一律 400。觉得「调温度没用」，原因在这。
- **thinking 让账单变厚。** Gemini 3.x 默认开启思考，在吐出第一个字之前就开始算延迟和 token。任务简单就调低 thinking level。
- **流式会吞掉 503。** `streamGenerateContent` 的错误可能出现在 SSE 流里：`data: {"error":{"code":503,...}}`，而不是 HTTP 状态码。`@ai-sdk/google` 的 issue 里就有流中错误被解析成空 chunk、整条流却报告成功的案例——流式返回空内容时，先查有没有 error 事件再重试。
- **工具检索的 400 是配置问题**（deferred 工具没配服务端 `tool_search`、缺 `thought_signature`、无状态历史不全），跟容量无关。

## 走中转时，先看响应头再看 body

在 Poixe AI 上，Gemini 原生端点是 `https://api.poixe.com/v1beta/models/{id}:generateContent`，鉴权用 `x-goog-api-key`；OpenAI 兼容 base 是 `https://api.poixe.com/v1`。错误来自上游（包括厂商 503）时，Poixe 会保留上游原始错误结构，并在响应头标 `Poixe-Error-Source: upstream` 与 `Poixe-Request-Id`。平台自己生成的错误是固定信封，`error.source: "system"`（例如 `{"error":{"message":"Token is expired.","type":"forbidden","source":"system",...}}`），头里同样是那一对。文档说平台会按错误类型判断短暂的过载或限流是否值得自动重试，所以 `source: system` 的错误重发同一请求不会好——该换 Key 或看余额。12-25 实测在架 188 个模型 ID，官方价 8 折，$5 起充。

## 60 秒排查清单

1. 先看 `error.status`（或 Interactions API 的 `error.code`）：503 是容量，429 是限额，402 是钱，403 是权限。
2. 503：带 jitter 退避，最多 4–5 次，然后换模型 ID。
3. 429：分清是每分钟、每日还是 10 分钟消费上限；有 `retryDelay` 就照它等。
4. 402：停止重试，去充值。
5. 403：查账单和验证状态，看 Key 是否被标记泄露；确认项目真的在你想的档位上。
6. 参数像没生效：确认是不是 Gemini 3.5+ Flash 或 Gemini 4 模型——它们静默丢弃 `temperature`/`top_p`/`top_k`。
7. 流式没内容：去 SSE 负载里找 `error` 事件。
8. 走中转时记下 `Poixe-Error-Source` 和 `Poixe-Request-Id`：这一对决定你是该重试还是该开工单。

## 参考来源

- Gemini API troubleshooting guide（重试策略、SDK 重试默认值、参数范围、403/泄露 Key、`models.list` 提示）：https://ai.google.dev/gemini-api/docs/troubleshooting （2026-12-25）
- Google AI Studio docs, API errors（Interactions API 错误码、HTTP 映射、建议动作）：https://aistudio.google.com/docs/api-errors （2026-12-25）
- Google AI Studio docs, Rate limits（RPM/TPM/RPD、按项目限流、太平洋午夜重置、消费上限）：https://aistudio.google.com/docs/rate-limits （2026-12-25）
- Google AI developers forum，503 UNAVAILABLE 与 429 RESOURCE_EXHAUSTED 的响应体：https://discuss.ai.google.dev/t/gemini-503-apierror-503-unavailable-and-gemini-quota-exceeded-429-resource-exhausted/109678
- vercel/ai issue #24318，Gemini SSE 错误事件被解析成空 chunk：https://github.com/vercel/ai/issues/24318
- Poixe AI docs, Error Types Overview / Upstream Errors / System Errors：https://docs.poixe.com/en/api-reference/introduction/errors/overview.md 、.../upstream.md 、.../system.md （2026-12-25）
- Poixe AI docs, Google Gemini Content 协议：https://docs.poixe.com/en/api-reference/text-api/google-gemini-content/overview.md
- Poixe AI 模型清单（188 个 ID，2026-12-25 实测）：https://api.poixe.com/v1/models ；价格：https://poixe.com/pricing
