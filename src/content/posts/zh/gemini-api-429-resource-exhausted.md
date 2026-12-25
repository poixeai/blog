---
title: "Gemini API 429 报错怎么解决：RPM、TPM、RPD 到底哪个超了，多久重置，以及能用的修复办法（2026）"
pubDatetime: 2026-12-25T05:05:00Z
modDatetime: 2026-12-25T05:05:00Z
description: "Gemini API 的 429 其实是四个不同的限制共用一个状态码：RPM、TPM、RPD 和按金额算的消费限额。怎么从 error.code 分辨、各自多久重置、用量等级怎么抬天花板、可以直接抄的退避重试代码，以及通过中转（如 Poixe AI）调用时 429 到底是谁的锅。"
tags: [gemini, api-errors, rate-limits, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gemini-api-429-resource-exhausted-cover.png"
---

![Google AI Studio 的 Gemini API 速率限制文档页面](../../../assets/images/blog/gemini-api-429-resource-exhausted-cover.png)

*Google Gemini API 速率限制文档，2026-12-25 截图：RPM、TPM、RPD 三个维度，按项目而非按 API Key 计算。*

`429 RESOURCE_EXHAUSTED` 是大多数人用 Gemini API 撞上的第一个报错，而且报错信息本身几乎不告诉你原因。一个 HTTP 状态码，背后是三套官方错误码、四种完全不同的限制。重试 5 秒后成功，和重试到太平洋时间早上 8 点还失败，是两件完全不同的事。

Google 文档里其实都写了，只是分散在几个页面。这篇把它们拼在一起：每种 429 的含义、各自的窗口和重置时间、用量等级怎么抬上限，以及中转调用时怎么判断 429 是谁的问题。

## 一个 429，三个 error.code

Gemini 的错误码页面把三个不同的 `error.code` 都映射到 HTTP 429，响应体保持各自的错误结构，而不是统一成一种：

| error.code | HTTP | Google 文档的解释 | 建议处理 |
|---|---|---|---|
| `rate_limit_exceeded` | 429 | 超过每分钟或每秒的请求数 / Token 数限制 | 等待后指数退避重试 |
| `quota_exceeded` | 429 | 超过每日配额 | 等配额重置，或申请提高配额 |
| `too_many_requests` | 429 | 短时间内请求过多 | 等待后指数退避重试 |

日志里一定要记 `code` 字段，而不只是 429——它是响应里唯一能把「歇十秒」和「明天再来」区分开的信息。Live API 里同样的限流会表现为 WebSocket close code `1011`，和 `500 INTERNAL`、`503 UNAVAILABLE` 同一档。

## 429 背后的四种限制

Gemini 按三个请求维度限速，再加一个按金额算的第四维：

| 限制 | 统计什么 | 窗口 / 重置 | 先改什么 |
|---|---|---|---|
| RPM | 每分钟请求数 | 滚动分钟 | 放缓请求节奏，加退避 |
| TPM | 每分钟输入 Token 数 | 滚动分钟 | 缩短上下文，别重复发长 prompt |
| RPD | 每天请求数 | 太平洋时间零点重置 | 分散任务，换 RPD 更高的模型 |
| 消费限额（spend-based） | Token 折算的美元金额 | 滚动 10 分钟 | 缩小上下文、缩短输出 |

最容易踩的几条规则：

- **按项目算，不按 Key 算。** 官方明确写限速按 project 生效。同一个项目里新开一把 Key 没有任何用。
- **任一维度超了都会失败。** 文档举的例子：RPM 上限是 20，那一分钟里的第 21 个请求就会报错，哪怕 TPM 还远没到。
- **缓存命中的输入 Token 按 1:1 计入 TPM，但按折扣后的缓存价计入消费限额。** 所以开了 prompt caching 的长 system prompt 在钱上便宜，在 TPM 上照样贵。
- **有些限制是模型或工具专属的。** 图像模型有 IPM（每分钟图片数），部分模型有 TPD（每天 Token 数）；Gemini 3 及以后的 Google Search Grounding，在 Gemini Developer API 上默认每项目每天 1,500 次。
- **预览模型更紧。** 文档说 experimental 和 preview 模型的限速更严格，而且「列出的限额不保证」。

按金额的消费限额取决于账单和用量等级：Free 写成 N/A，Tier 1 每 10 分钟上限 $10，Tier 2 和 Tier 3 都是 $200。撞上它返回的同样是 `429 RESOURCE_EXHAUSTED`，官方建议是等一会儿、把贵的请求改小，持续撞就去申请提额。

## 用量等级：天花板是怎么抬高的

| 等级 | Prepay 条件 | Postpay 条件 | 该等级消费上限 |
|---|---|---|---|
| Free | 有活跃项目或试用；部分项目需要验证 | 同 Prepay | N/A |
| Tier 1 | 开通账单并完成最低 Prepay 充值（通常 $5） | 开通并绑定有效账单账户 | $250 |
| Tier 2 | Prepay 累计充值 $100 | 已付 $100 且距首次付款满 3 天 | $2,000 |
| Tier 3 | Prepay 累计充值 $1,000 | 已付 $1,000 且距首次付款满 30 天 | $20,000–$100,000+ |

达标的等级是自动升级的。Free 到 Tier 1 通常立刻生效，之后几级一般在 10 分钟内反映，刷卡当场到账、银行转账要几天。超过 Tier 3 要填表申请，官方写明不保证批准。各模型实时的 RPM / TPM / RPD 只在 AI Studio 里能看到，文档页只给了跳转链接，没有打印固定表格。

## 当 429 不是你的 Google 项目发出来的

如果你是通过中转（比如 Poixe AI）调 Gemini，上面的等级表不适用于你——你的 Key 不挂在某个 Google 项目下。Poixe 文档把自己的速率限制描述成**用户级别的全局限额**：账号下所有模型、所有接口共享同一份额度，与账户额度和权益档位挂钩，权益变化后即时生效。

![Poixe AI 文档的速率限制页面](../../../assets/images/blog/gemini-api-429-resource-exhausted-2-zh.png)

*Poixe AI 的「速率限制」文档页，2026-12-25 截图：一套全局限额，而不是每个模型一套。*

给出的建议和 Google 同一思路——指数退避、并发排队限流、高并发找团队评估配额——但有一个值得记下来的差别：错误响应头。所有格式化非 200 响应都带 `Poixe-Error-Source`（`system` 或 `upstream`）和 `Poixe-Request-Id`。如果 `source` 是 `upstream`，说明是厂商错误透传，且文档提到短暂的过载/限流可能已经自动重试过；如果写的是 `system`，就去看账户余额和令牌状态。找支持时第一个要的就是 Request ID。

截至 2026-12-25，`/v1/models` 共 188 个 ID，其中 20 个是 `gemini-*`，价格一律按官方价打 8 折：

| 模型 ID | 输入 $/M（官方 → Poixe） | 输出 $/M（官方 → Poixe） |
|---|---|---|
| `gemini-3.1-flash-lite` | 0.25 → 0.20 | 1.50 → 1.20 |
| `gemini-3.8-flash` | 0.75 → 0.60 | 3.75 → 3.00 |
| `gemini-helium` | 1.50 → 1.20 | 7.50 → 6.00 |
| `gemini-4-neon` | 3.00 → 2.40 | 15.00 → 12.00 |
| `gemini-4-carbon` | 4.00 → 3.20 | 20.00 → 16.00 |

价格读自 `backend.poixe.com/api/tool/price_v2`（2026-12-25 快照），折后列 = `price_config` × 0.8 档位系数。起充 $5。

## 一份尊重 429 的重试代码

大部分「429 修复」只是睡一觉再试。真正重要的是：哪些状态码该重试、等多久、以及什么时候该意识到这是每日配额而不是每分钟限速：

```python
import random, time
from openai import OpenAI

client = OpenAI(base_url="https://api.poixe.com/v1", api_key="YOUR_KEY")

def ask(model: str, prompt: str, tries: int = 5):
    for i in range(tries):
        try:
            return client.chat.completions.create(
                model=model,
                messages=[{"role": "user", "content": prompt}],
                max_tokens=512,
            )
        except Exception as e:
            status = getattr(e, "status_code", None)
            if status not in (429, 500, 502, 503, 504) or i == tries - 1:
                raise
            wait = min(60, 2 ** i) + random.random()
            print(f"{status} — retrying in {wait:.1f}s")
            time.sleep(wait)
```

- 400 / 401 / 403 不要重试，那是请求内容或鉴权的问题，重试只会继续扣额度。
- 日志里保留请求 ID，`Poixe-Request-Id` 响应头就是提工单时的凭据。
- 退避跑完还在 429，而且已经过去好几分钟，那大概率是 `quota_exceeded`（RPD）而不是 RPM。继续猛试没用，去 AI Studio 看限速视图，或者等太平洋时间的零点重置。

## 几个常见疑问

- **换个新 API Key 能重置配额吗？** 不能。限速按项目算，不按 Key 算。
- **为什么我看到的限额和文档写的不一样？** 限额随模型、等级以及是不是预览模型变化，而且官方写明不保证。实时数字看 AI Studio。
- **429 还是 503？** 429 是你撞了限额；`503 UNAVAILABLE` 是 Google 侧容量问题，重试策略不一样（可看这篇 [Gemini API 503 指南](/blog/posts/zh/gemini-api-error-503-unavailable/)）。
- **升了等级还是 429？** 升级可能延迟几分钟（银行转账要几天），消费限额是按 10 分钟滚动窗口算的，TPM 和 RPM 也是两堵独立的墙。
- **走中转掉 429，但 Google 控制台里一片安静？** 那可能是中转自己的账号或上游池子在限流。先看 `Poixe-Error-Source`；另外注意 Poixe 请求超过 120 秒会返回一张 HTML 页面而不是 JSON，那个不是 429。

## 参考来源

- Google AI Studio — Rate limits：https://ai.google.dev/gemini-api/docs/rate-limits
- Google AI Studio — API errors：https://ai.google.dev/gemini-api/docs/api-errors
- Google AI Studio — Troubleshooting guide：https://ai.google.dev/gemini-api/docs/troubleshooting
- Poixe AI 文档 — 速率限制：https://docs.poixe.com/cn/docs/models-pricing/rate-limits
- Poixe AI 文档 — 错误类型概览：https://docs.poixe.com/cn/api-reference/introduction/errors/overview
- Poixe AI 文档 — 上游错误：https://docs.poixe.com/cn/api-reference/introduction/errors/upstream
- Poixe AI 定价：https://poixe.com/pricing · 模型列表：https://api.poixe.com/v1/models（188 个 ID，2026-12-25 核对）· 价格表：`backend.poixe.com/api/tool/price_v2`（2026-12-25 快照）
