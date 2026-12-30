---
title: "Claude Code 报错「Connection lost mid-response. The response above may be incomplete」是什么意思，怎么修（2026）"
pubDatetime: 2026-12-30T02:00:00Z
modDatetime: 2026-12-30T02:00:00Z
description: "这条 API Error 不是让你重来：Claude Code 会保留已经收到的文字和工具调用，只告诉你后面可能缺了。六种 mid-response 变体各代表什么、走中转时是哪几个超时在掐你，以及动手前要做的两件事。"
tags: [claude-code, api-errors, troubleshooting, api-relay]
draft: false
ogImage: "../../../assets/images/blog/claude-code-connection-lost-mid-response-cover.png"
---

![Claude Code 官方报错参考页：The response above may be incomplete](../../../assets/images/blog/claude-code-connection-lost-mid-response-cover.png)

*Claude Code 官方报错参考页的「The response above may be incomplete」一节，2026-12-30 截取。*

回答写到一半，流式连接断了。Claude Code 不会把这一轮整个丢掉：它已经收到的文字块和工具调用都留着，末尾加一行提示，然后把话交还给你：

```text
API Error: Connection lost mid-response. The response above may be incomplete.
```

这句话是状态报告，不是让你从头再来。重发整个请求可能让同一个工具调用执行两遍，所以 CLI 不会自动重放。

## 六种 mid-response 变体

提示一样，原因不一样。看 `API Error:` 后面那个词就知道你碰上哪种。

| 变体 | 发生了什么 | 怎么办 |
|---|---|---|
| `Server error mid-response` | 流中途遇到服务端过载或 5xx（v2.1.199+） | 回 `continue`；反复出现就去看服务商状态页 |
| `Connection lost mid-response` | 连接断了；**代理或网关在响应结束前自己把响应体干净地收尾，也会报这条** | 回 `continue`；反复出现就查代理或中转 |
| `Your computer went to sleep mid-response` | 笔记本在流式输出时休眠 | 回 `continue` |
| `The response stopped arriving` | 连接还在但不来数据，被流式空闲看门狗掐了 | 回 `continue`，再调下面的空闲超时 |
| `Part of the response never arrived` | 丢了一个流事件，后续事件引用了没到的内容 | 回 `continue`（v2.1.281 之前会报 `Content block not found`） |
| `The response stream was malformed` | 事件指向已经结束的内容块，或事件本身损坏 | 回 `continue`（v2.1.284 之前会直接抛解析器的 `JSON Parse error`） |

## 第一步：打个 `continue`

交互式会话里直接回 `continue`。Claude Code 会把已写出的半段一起放进下一次请求，模型从最后一个完成的块接着写，不用把提示词重新粘一遍。

无头模式略有差别：

- **`-p` 默认文本输出**：它会先打印手里最后一段文字，再打这条提示。用 `--output-format json` 或 `stream-json` 时，这句话出现在 `result` 字段里。
- **接着跑 `-p` 会话**：连接稳定后 resume 会话，再发一次 `continue`，和普通的无头续聊一样。
- **自动续写**：v2.1.246 起，非交互会话里被截断、有文字但没有工具调用的响应，Claude Code 会自动续最多三次，用尽才显示这条提示；子智能体在 v2.1.257 获得同样处理。

## 为什么它不自己重试

自动重试最多 10 次、指数退避，但只覆盖「流还没吐出任何内容」的失败，加上「思考完了、还没写出文字或工具调用」这两种窄情况。一旦已经有文字块或工具调用，重放就不安全了，于是它停下来、把已有的存住，让你决定。

## 走中转时，是哪几个超时在掐你

从 `ANTHROPIC_BASE_URL` 走第三方中转时，这条报错多半是某个超时预算到点了。下面这几个定时器都来自 Claude Code 官方文档：

| 定时器 | 默认值 | 量的是什么 | 作用范围 |
|---|---|---|---|
| `API_TIMEOUT_MS` | 600000（10 分钟） | 每次尝试等响应头的时间，不限制拿到响应头之后的流式时长；`0` 表示不限（v2.1.305+） | 所有连接 |
| 首字节截止 | 直连 180 秒；自定义 `ANTHROPIC_BASE_URL` 300 秒 | 完全没等到响应头 | 流式请求，变量 `CLAUDE_STREAM_FIRST_BYTE_TIMEOUT_MS`（10 秒–30 分钟） |
| 事件级看门狗 | 300 秒 | 解析不出响应事件；保活字节可有限地重置 | 所有厂商 |
| 字节级看门狗 | 自定义 `ANTHROPIC_BASE_URL` 为 300 秒 | 线上一个字节都没来，包括 SSE ping | 直连和网关 |
| 响应体空闲超时 | 5 分钟 | 等到响应头也算在里面 | 非 Anthropic 直连的厂商，也就是中转 |

中转在两块数据之间停很久时要调的三个变量：`CLAUDE_STREAM_IDLE_TIMEOUT_MS`（同时设两个看门狗，低于 5 分钟按 5 分钟算，字节看门狗上限 30 分钟）、`CLAUDE_BYTE_STREAM_IDLE_TIMEOUT_MS`（10 秒–30 分钟，只覆盖字节看门狗）、`API_FORCE_IDLE_TIMEOUT=0`（给慢网关关掉 5 分钟响应体空闲超时）。

邻近的两个报错也认一下：`API Error: No response from API (waited 3m, then 10m on the retry)` 表示连响应头都没有——网关会把响应攒到生成完才发时，调大 `API_TIMEOUT_MS`。`Streaming response ended before any complete data was received. Retrying without streaming.` 表示你和上游之间有人把 SSE 响应体吃掉或改写了。

## 反复出现时按这个顺序查

1. **先 `claude update`。** 2.1.222 修过走 `ANTHROPIC_BASE_URL` 网关时误报 `The response stopped arriving` 的问题，当时看门狗只数解析事件、无视保活 ping。
2. **`/status`，再 `claude --debug`。** 先确认当前会话真的在用哪个 base URL 和模型，再怪网络。
3. **盯中转，不是盯模型。** 官方文档写得很直白：代理或网关在响应结束前干净地结束响应体，就会产生这一条。
4. **看保活间隔。** 中转自己的空闲切断时间比它的 ping 间隔还短时，长的思考轮次会被它掐死。

## 中转这边长什么样

Poixe 的 Claude Code 指南用的是 Anthropic Messages 协议端点，base URL 不带 `/v1`：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-6
```

![Poixe Docs 的 Claude Code 页面](../../../assets/images/blog/claude-code-connection-lost-mid-response-2.png)

*Poixe 文档的 Claude Code 页面，2026-12-30 截取。在控制台建一个令牌，然后导出这三个变量。*

一把 key 后面挂着 Claude、Gemini、GPT、Qwen、Kimi 等多家模型：价格页在官方价旁边标 `8.0 折` 徽章，即官方价 80%；要确认当天哪些模型 ID 在线，直接看 `/v1/models` 最快。不管用哪家中转，长的 Claude Code 轮次断在回答中间时，处理顺序都一样：先打 `continue`，再去量超时，最后才考虑换供应商。

## 参考来源

- Claude Code 文档 — [Error reference: The response above may be incomplete](https://code.claude.com/docs/en/errors#the-response-above-may-be-incomplete)
- Claude Code 文档 — [Error reference: Automatic retries](https://code.claude.com/docs/en/errors#automatic-retries)、[No response from API](https://code.claude.com/docs/en/errors#no-response-from-api)
- Claude Code 文档 — [Network configuration: Streaming idle watchdogs](https://code.claude.com/docs/en/network-config#streaming-idle-watchdogs)
- Claude Code 文档 — [Environment variables](https://code.claude.com/docs/en/env-vars)（`API_TIMEOUT_MS`、`CLAUDE_STREAM_IDLE_TIMEOUT_MS`、`CLAUDE_BYTE_STREAM_IDLE_TIMEOUT_MS`、`API_FORCE_IDLE_TIMEOUT`）
- Poixe 文档 — [Claude Code 接入](https://docs.poixe.com/en/use-cases/code/claude-code)、[接口地址（Base URL）](https://docs.poixe.com/en/api-reference/introduction/base-url)
- Poixe — [价格页](https://poixe.com/pricing)（8.0 折，2026-12-30 查看）
