---
title: "Claude API 529 overloaded_error 是什么意思：和 429 的区别、Claude Code 其实已经重试了 10 次、重试参数怎么调（2026）"
pubDatetime: 2026-12-25T02:20:00Z
modDatetime: 2026-12-25T02:20:00Z
description: "529 overloaded_error 表示 Claude API 对所有用户都容量不足：不是你的限流，也不扣额度。本文讲清 529 和 429/503/500 的区别、Claude Code 的 10 次自动重试和 5 个重试环境变量怎么设、什么时候切模型或配 fallback 链，以及走中转站时会看到什么（Poixe 返回 503 model_overloaded）。"
tags: [claude-api, claude-code, api-errors, 错误排查]
draft: false
ogImage: "../../../assets/images/blog/claude-api-529-overloaded-error-cover.png"
---

![Claude Code 文档：API Error: Repeated 529 Overloaded errors 的处理建议](../../../assets/images/blog/claude-api-529-overloaded-error-cover.png)

*Claude Code 错误参考（2026-12-25 查）：529 是容量问题，不是你的额度——而且看到这行字时客户端已经重试过了。*

任务跑到一半，转圈停了，终端甩出一行 `API Error: Repeated 529 Overloaded errors`。第一反应通常是换 Key 或者怀疑中转站。先别急：529 是 Claude API 在说这个模型对所有用户都容量不足，而 "Repeated" 说明 Claude Code 已经把自动重试的次数用完了才报给你。

## 529 overloaded_error 到底是什么

Anthropic 的错误参考把 529 定义为 `overloaded_error`：「The API is temporarily overloaded.」响应体和其它 Claude API 错误一样：

```json
{"type":"error","error":{"type":"overloaded_error","message":"Overloaded"}}
```

文档里有两个容易被忽略的点。一是 529 可能在「所有用户流量都很高」时出现——跟你的 Key、提示词、套餐都无关。二是 529 也可能是 API 当下编译不了你的 JSON 输出 schema，这种情况同样是稍后重试，而不是去改 schema。

## 529、429、503、500 先看数字

| 状态码 | `error.type` | 是谁的问题 | 怎么办 |
|---|---|---|---|
| `529` | `overloaded_error` | Anthropic 全体容量不足 | 退避重试，然后换模型 |
| `503` | `overloaded_error` | 带 overloaded 的 503 按 5xx 处理，不算 529 | 重试，看 `x-should-retry` |
| `429` | `rate_limit_error` | 你自己组织的 RPM/TPM 或消费上限 | 等 `retry-after`；消费上限型 429 重试也没用 |
| `500` | `api_error` | 内部错误 | 重试并带上 request ID 反馈 |
| `504` | `timeout_error` | 长请求超时 | 改流式，或用 Batches API |

Claude Code 文档写得很直白：「A 529 is not your usage limit and doesn't count against your quota.」所以遇到 529 之后切便宜模型「省额度」是无效动作。

## 你看到报错之前，Claude Code 已经重试了 10 次

Claude Code 对临时性失败会做最多 **10 次**指数退避重试，用完了才显示错误。重试期间转圈行显示 `retrying in Ns · attempt x/y`。从 v2.1.198 起，倒计时下面会写明该去哪看状态：走 Anthropic 官方就写 `status.claude.com`，把 `ANTHROPIC_BASE_URL` 指向网关就写网关的主机名。

还有两个读日志时要知道的细节：在 Claude 思考完、但还没输出文字或工具调用之前遇到的 5xx/过载，只额外重试两次（v2.1.284 之前这种情况直接结束回合）；流式响应中途过载时，v2.1.199+ 会显示 `API Error: Server error mid-response. The response above may be incomplete.`，保留已输出的内容，而不是整回合丢弃。

## 改变 529 行为的 5 个环境变量

| 变量 | 默认值 | 作用 |
|---|---|---|
| `CLAUDE_CODE_MAX_RETRIES` | `10`（上限 15） | 重试总次数。脚本里调小可以快速失败；v2.1.199+ 开了 watchdog 后这个上限不再生效 |
| `CLAUDE_CODE_RETRY_WATCHDOG` | 未设置 | 设为 `1` 给无人值守任务用：429/529 容量错误会一直重试，不受次数上限限制 |
| `CLAUDE_CODE_RETRY_WATCHDOG_MAX_WAIT_MS` | 未设置（无上限） | watchdog 模式下单个请求等待容量恢复的最长时间（v2.1.295+） |
| `CLAUDE_CODE_OVERLOADED_RETRY_BASE_DELAY_MS` | `500` | 529 退避的起始延迟，最高可调到 32000 拉开重试窗口（v2.1.292+）；watchdog 或 fast mode 下无效 |
| `CLAUDE_CODE_OVERLOADED_RETRY_MAX_DELAY_MS` | `32000` | 退避上限，可调到 300000，超过 64000 需要 v2.1.323+（v2.1.296+） |

无人值守的长任务可以这样配：

```bash
export CLAUDE_CODE_RETRY_WATCHDOG=1
export CLAUDE_CODE_RETRY_WATCHDOG_MAX_WAIT_MS=600000
```

watchdog 也不是无脑重试：消费上限 429、额度用完的 429、以及带 `x-should-retry: false` 的 429/529 都会立刻停（v2.1.311+）——这些是明确结论，不是拥堵。

## 最快的办法：换模型或配 fallback 链

容量是按模型计算的，所以 `/model` 换一个 Claude 模型通常比干等更快。想自动切换就加 `claude --fallback-model sonnet,haiku`，或者写进 settings：

```json
{ "fallbackModel": ["claude-sonnet-5", "claude-haiku-5-5"] }
```

链去重后最多 3 个，只对当前回合生效，且不会因为限流或传输错误触发。`/status` 不显示这条链，发生切换时的提示是它存在的唯一征兆。

## 走中转站：你看到的可能不是 529

中转站决定透传什么。在 Poixe（Anthropic 协议地址 `https://api.poixe.com`，不带 `/v1`；官方价 8 折，$5 起充），如果某个模型所有渠道都忙，会返回自己的 **503** 而不是 Anthropic 的 529：

```json
{"error":{"message":"This model is currently under heavy load. Please switch to another model or try again later.","type":"model_overloaded","source":"system"}}
```

如果确实是上游 529，响应体会保留上游原始结构，同时带头 `Poixe-Error-Source: upstream` 和 `Poixe-Request-Id`。Poixe 文档给了四条路：指数退避重试、切换模型、不锁定厂商改用 `default` 路由让系统自动挑空闲渠道、换一种协议（OpenAI 兼容、Responses、Anthropic Messages 三条线容量并不均衡）。各模型当前容量可以在 `poixe.com/model` 看。

## 自己写重试循环的话

官方 SDK 默认重试两次（共 3 次尝试）、优先遵守 `retry-after`、听 `x-should-retry` 的话，否则按 0.5 到 8 秒指数退避。

![Anthropic 错误参考文档的 Retries 一节](../../../assets/images/blog/claude-api-529-overloaded-error-2.png)

*Anthropic 官方文档里的重试规则（2026-12-25 查）。*

手写调用就照抄这套：408、409、429、5xx 才重试，没有 `retry-after` 的消费上限 429 直接放弃，并把 `request_id` 打进日志——这是客服唯一能查的线索。

```python
for attempt in range(5):
    r = post(...)
    if r.status_code not in (408, 429, 500, 502, 503, 504, 529):
        break
    if r.headers.get("x-should-retry") == "false":
        break
    wait = int(r.headers.get("retry-after", 0)) or min(2 ** attempt, 30)
    time.sleep(wait + random.random())
```

一句话：529 不是你配置的错，重试已经发生过；真正有用的是换模型或配 fallback 链，而不是换 Key。

## 参考来源

- [Claude API errors — 状态码、529、重试](https://platform.claude.com/docs/en/api/errors) — Anthropic，2026-12-25 查
- [Claude Code error reference — Repeated 529 Overloaded errors、重试与环境变量](https://code.claude.com/docs/en/errors)、[LLM gateway 协议响应头](https://code.claude.com/docs/en/llm-gateway-protocol) — 2026-12-25 查
- [Claude Code 模型配置 — fallback model chains](https://code.claude.com/docs/en/model-config) — 2026-12-25 查
- [Poixe 文档 — 模型过载（503 model_overloaded）](https://docs.poixe.com/cn/api-reference/introduction/errors/common/model-overloaded)、[上游错误](https://docs.poixe.com/cn/api-reference/introduction/errors/upstream)、[速率限制](https://docs.poixe.com/cn/docs/models-pricing/rate-limits) — 2026-12-25 查
- [Poixe 价格页](https://poixe.com/pricing) — 官方价 8 折，$5 起充
