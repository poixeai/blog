---
title: "Claude 5.6 结构化输出不再保证 JSON：schema_enforcement_failed 报错、失败照收费与迁移清单（2026 年 12 月）"
pubDatetime: 2026-12-25T03:10:00Z
modDatetime: 2026-12-25T03:10:00Z
description: "Claude Opus 5.6 和 Sonnet 5.6 启用 Structured Outputs v2：HTTP 200 但 stop_reason 是 schema_enforcement_failed、失败的响应照样计费、JSON 之前的文字也计费且吃掉 max_tokens，非标准 schema 关键字直接 400。怎么判断、怎么恢复，以及一段故意触发失败的测试写法。"
tags: [claude, structured-outputs, api-errors, json-schema]
draft: false
ogImage: "../../../assets/images/blog/claude-structured-outputs-v2-cover.png"
---

![Claude 更新日志（2026-12-21）：Claude Opus 5.6 与 Sonnet 5.6 上的结构化输出变更](../../../assets/images/blog/claude-structured-outputs-v2-cover.png)

*截图：claude.com/changelog/structured-outputs-v2，2026-12-25 抓取。*

Anthropic 12 月 21 日那篇更新日志只有四句话，但会打碎不少代码：Claude Opus 5.6 和 Sonnet 5.6 上，结构化输出不再保证返回内容符合你给的 schema。JSON 输出（`output_config.format`）和 strict tool use 都受影响。任何 `json.loads(response.content[0].text)` 一把梭、从不看 `stop_reason` 的流水线，现在离一次静默失败只差一次坏调用——而且这次调用照样收钱。

## Structured Outputs v2 改了什么，没改什么

- **分界线是版本号，不是发布日期。** 版本高于 5.5 的模型（目前就是 Opus 5.6 和 Sonnet 5.6）走新行为；Claude 5.5 及更早保持原来的保证，Fable 5.2、Mythos Preview 按版本号也属于「更早」，虽然它们发布于最近。
- **必须点名模型。** 带 schema 的请求只有把模型写进 `model` 或写成 `fallbacks` 里的条目，才会落到新模型上。用别名、或者 `fallbacks: "default"`，不会把请求从旧模型挪到新模型。
- **请求格式没变。** 还是 `output_config.format` + `type: "json_schema"`，还是 `strict: true`，还是那几个 SDK helper。请求一行都不用改，所以这个坑特别难发现。

## 失败长什么样

| 看哪里 | 你会拿到什么 |
|---|---|
| Claude API | HTTP 200，`stop_reason: "schema_enforcement_failed"`，`stop_details` 为 `null` |
| 响应体 | `content` 可能为空，或者 JSON 被截断；Claude 在 JSON 之前写的普通文字不会返回 |
| strict tool | 没对齐的那个调用，连同它之后的调用一起被丢掉；流式下这个 block 可能一直开着 |
| 流式 | 停止原因在 `message_delta` 事件里 |
| Amazon Bedrock | 改成 400 报错（大意是「响应无法完成以匹配 schema」）；流式下是 `error` 事件，原因可能不写 |
| OpenAI SDK 兼容层 | `finish_reason` 是 `length`，和撞到 Token 上限一模一样 |
| Batch | 结果类型仍然是 `succeeded` |

`finish_reason: length` 是坑里套的坑。用 OpenAI 形状的 SDK 调 Claude，它最可能提示你「把 max_tokens 调大」，但调大没有用。要看 stop_reason，不要看状态码，也不要信 SDK 的总结。

## 失败的响应照样计费

Anthropic 文档把成本写得明明白白：

- 以 `schema_enforcement_failed` 结束的响应照常计费，也有 `usage`，批处理里也一样。
- 没返回给你的输出也算钱。JSON 输出时，Claude 在 JSON 或工具调用之前写的文字会算输出 Token 并且不返回；这些 Token 还占 `max_tokens` 额度，所以 `content` 可能很短甚至为空，而请求在真正到上限之前就报 `max_tokens` 结束。
- JSON 输出会自动附加一段 system prompt，通常会把 schema 的键名列进去，每次请求的输入 Token 都略涨一点。

官方现在建议按「预期输出的两倍」留 `max_tokens`，thinking 也要算进去。另外，5.5 之后的模型在真正生成前要先编译 schema：短时间内发很多不同的 schema 会耗尽组织的编译额度，返回 429 `rate_limit_error`，错误码 `schema_compilation_rate_limit_exceeded`——额度用完之后，连之前编译成功过的 schema 都可能被拒。编译繁忙时是 529 `overloaded_error`。Google Cloud 和 Bedrock 把前者报成 529。遇到就稍后重试，并减少不同 schema 的数量。

## 会直接 400 的 schema 关键字

非标准关键字是新出现的硬报错来源。大部分不属于 JSON Schema 的关键字会返回 400，并在错误里点出名字：OpenAPI 的 `nullable`、自定义 `x-order`、Pydantic 的 `json_schema_extra`、Zod 的 `.meta()`、ArkType 的 `.configure()`，以及作为 strict tool 发过去的 MCP 服务端 schema。Python/TypeScript 的 helper 在 JSON 输出场景会把它们挪进 `description`；strict tool 和裸 schema 不会，得自己删。

- `nullable: true` 改成类型列表：`"type": ["string", "null"]`。
- 遇到 `enum`、`const`、`allOf`，把可空分支做 `anyOf` 的一支，另一支放 `{"type": "null"}`。
- `example`、Pydantic 的 `ge/gt/le/lt` 和 `multiple_of/max_digits/decimal_places`，出现在对象上或紧挨 `anyOf`/`$ref` 时报 400；其它位置接受但不强制校验。

行为上还有些安静的变化：输入里没给的值，Claude 可能自己编一个；你明明给了的可选字段，它可能跳过；每一行最后一项是长自由文本时，JSON 数组可能只有第一个元素。改法：关键字段保持 required 并允许 `null`；在长文本字段后面补一个短的 required 字段。JSON 要从**最后一个** `text` block 取（SDK 的 parse helper 读第一个），取值按 key 不按顺序；流式结构化输出是一块一块来的，期间 `ping` 事件最长可能隔 30 秒，idle timeout 要调高。结构化输出和内置 web search 一起用时请求会成功，但 JSON 里没有引用。

## 守卫、恢复，以及一段故意触发失败的测试

```python
response = client.messages.create(..., output_config={"format": {
    "type": "json_schema", "schema": schema}})

if response.stop_reason == "end_turn":
    data = json.loads([b.text for b in response.content if b.type == "text"][-1])
elif response.stop_reason == "schema_enforcement_failed":
    log_and_escalate(response)   # 不要执行它的工具调用，也不要盲目重试
else:
    raise RuntimeError(response.stop_reason)
```

按官方文档的恢复顺序：丢掉这次响应（不执行工具调用，也不写进对话历史）→ 服务端工具可能已经跑过，从自己的代码重新发请求 → 再失败就核对 prompt 和 schema 是不是要同样的键和值 → 是一致的就记日志或转人工，不要继续重试。SDK helper 不会对 `schema_enforcement_failed` 重试：JSON 被截短时 `client.messages.parse()` 抛 `pydantic.ValidationError`（TypeScript 是 `AnthropicError`），而且错误信息不会告诉你 stop reason 是什么。

想验证自己的处理逻辑，可以发一个「每个对象里必须再套一个对象」的 schema，任何 JSON 都不可能满足：

```json
{"type": "object", "properties": {"next": {"$ref": "#"}}, "required": ["next"], "additionalProperties": false}
```

递归 schema 本身不受支持，但官方说这个用于测试的 schema API 会接受。`max_tokens` 设到 1024 以上，否则会先撞 Token 上限。这次调用同样照常计费。

## 在 Poixe 上

`claude-opus-5-6` 和 `claude-sonnet-5-6` 都在 Poixe 的模型列表里（2026-12-25 查得 188 个 ID），价格是官方价的 8 折：

| 模型 ID | 输入 | 缓存读取 | 输出 |
|---|---|---|---|
| claude-opus-5-6 | $3.20 / M | $0.16 / M | $16.00 / M |
| claude-sonnet-5-6 | $1.60 / M | $0.08 / M | $8.00 / M |

Anthropic Messages 协议的 base 是 `https://api.poixe.com`（不带 `/v1`）；OpenAI 兼容是 `https://api.poixe.com/v1`。起充 $5。不管走哪家中转，上面那条计费规则都成立：200 但 `content` 为空也照样扣费，所以判断成功要看 `stop_reason`。还在迁移窗口里的，Sonnet 5.5 与 Opus 5.5 保留旧保证，价格同样是 $1.60/$8.00 和 $3.20/$16.00 每百万 Token。

## 参考来源

- claude.com/changelog/structured-outputs-v2（2026-12-21）
- platform.claude.com/docs/en/build-with-claude/structured-outputs/output-that-never-matches
- platform.claude.com/docs/en/build-with-claude/structured-outputs/later-models
- platform.claude.com/docs/en/build-with-claude/structured-outputs/troubleshooting
- api.poixe.com/v1/models 与 backend.poixe.com/api/tool/price_v2（均 2026-12-25 读取）
- docs.poixe.com（Anthropic Messages 入口、充值）
