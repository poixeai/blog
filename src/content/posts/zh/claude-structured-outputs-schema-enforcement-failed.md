---
title: "Claude 5.6 结构化输出不再保证符合 schema：schema_enforcement_failed 是什么、失败了还扣费怎么处理（2026 年 12 月）"
pubDatetime: 2026-12-24T06:38:00Z
modDatetime: 2026-12-24T06:38:00Z
description: "Claude Opus 5.6 和 Sonnet 5.6 带来了 Structured Outputs v2，官方明说这是破坏性变更：API 不再保证返回结果符合你的 JSON schema，对不上时返回 HTTP 200 + stop_reason schema_enforcement_failed，而且照常计费。本文整理 5.5 与 5.6 的行为差异、Bedrock/批处理/OpenAI SDK 兼容层的不同表现、官方四步恢复流程，以及切模型前必须加的 stop_reason 检查。"
tags: [claude, structured-outputs, json-schema, anthropic, api-tips]
draft: false
ogImage: "../../../assets/images/blog/claude-structured-outputs-schema-enforcement-failed-cover.png"
---

![Anthropic 更新日志配图：Python 代码检查新的 schema_enforcement_failed stop_reason](../../../assets/images/blog/claude-structured-outputs-schema-enforcement-failed-cover.png)

*Anthropic 关于 Structured Outputs v2 的官方更新日志配图，2026 年 12 月 21 日。*

2026 年 12 月 21 日发布的 Claude Opus 5.6 和 Claude Sonnet 5.6，菜单里最该被开发者注意的不是跑分，而是一条更新日志：两个模型启用 **Structured Outputs v2**，官方直接标注为破坏性变更——**API 不再保证返回结果符合你的 schema**，JSON 输出（`output_config.format`）和严格工具调用（`strict: true`）都受影响。对不上时，接口会在响应里给出一个新的 `stop_reason: "schema_enforcement_failed"`，而且这次调用照常计费。

如果你的代码里 `messages.create()` 后面直接接 `json.loads()`，没有检查 stop reason，那这就是升级 5.6 之前要改的地方。

## 5.5 和 5.6 到底差在哪

官方文档现在拆成两套行为：「Structured outputs on Claude 5.5 and earlier」页面写明这些模型**不会返回 `schema_enforcement_failed`**；新 stop reason 只出现在「Claude 5.5 之后」的模型上。

| | Claude 5.5 及更早 | Claude Opus 5.6 / Sonnet 5.6 |
|---|---|---|
| 是否保证符合 schema | 正常使用下保证 | 不再保证（官方口径：罕见情况） |
| 失败信号 | 无专门信号 | `stop_reason: "schema_enforcement_failed"` |
| HTTP 状态码 | 200 | 200（直连 API 不算报错） |
| 失败调用是否计费 | — | 计费 |

更新日志还特别标注：目前在 **Amazon Bedrock** 上是返回 400 错误而不是这个 stop reason（"for now"），同时对接两边的客户端要能处理两种形态。

## 一次 schema 失败长什么样

据[结构化输出排错文档](https://platform.claude.com/docs/en/build-with-claude/structured-outputs/troubleshooting)：

- HTTP 200，`stop_reason: "schema_enforcement_failed"`，`stop_details` 为 null；流式响应里，`message_delta` 事件带上这个 stop reason。
- `content` 可能是空的，JSON 可能被截断或干脆没有。
- **这次响应照常计费。**
- 对不上的严格工具调用会被丢掉，排在它后面的调用也一起丢；它之前的调用可能保留。流式响应里那个 block 可能一直不关闭。
- 官方 SDK **不会自动重试**。Python / TypeScript 的 `client.messages.parse()` 在 JSON 被截断时抛校验异常，但异常里不会说明是 stop reason 的问题。要么自己查 stop reason，要么继续用 `messages.create()`。

![Claude 平台文档截图：The stop reason is schema_enforcement_failed 标题与四条编号恢复步骤](../../../assets/images/blog/claude-structured-outputs-schema-enforcement-failed-2.png)

*排错页里针对 `schema_enforcement_failed` 给的四个恢复步骤；platform.claude.com 截图，2026 年 12 月 24 日。*

同页还列了各平台表现差异：

| 平台 / 功能 | 你实际收到什么 |
|---|---|
| Amazon Bedrock | 返回 400，或流式以 error 结束；JSON 输出的 400 文案是 "the response could not be completed to match the schema" |
| Message threads | 失败响应可能留在对话线程里——要开一个不含它的新线程；流式已发出半个工具调用时会以 `error` 事件结束 |
| 批处理结果 | 结果类型照样是 `succeeded` |
| OpenAI SDK 兼容层 | `finish_reason` 是 `length`，和撞到 token 上限一模一样 |

## 官方四步恢复流程

1. **丢弃这个响应**：不执行它的工具调用，也别把它写进对话历史。
2. **由自己的代码重发一次**：服务端工具可能已经跑过、也可能再跑，但请求本身合法，新发一个 create 请求可能就成功；在线程里就开新线程。
3. **如果还失败，对照 prompt 和 schema**：确认两边要的 key 和值一致。
4. **一致就记日志或转人工**：输入里缺 schema 要求的字段、或者这个场景 schema 表达不了，再重试也没用。

官方建议的关卡就一行：只有 `stop_reason` 是 `end_turn` 时才解析 JSON，只有 `tool_use` 时才执行严格工具调用。

```python
r = client.messages.create(
    model="claude-opus-5-6",
    max_tokens=2048,
    messages=[{"role": "user", "content": "Extract the name: John Smith wants a demo."}],
    output_config={"format": {"type": "json_schema", "schema": schema}},
)
if r.stop_reason == "end_turn":
    data = json.loads(next(b.text for b in r.content if b.type == "text"))
else:
    raise RuntimeError(f"no usable output: {r.stop_reason}")
```

## 顺手一起改的几个坑

- **测失败路径**：文档给了一个自引用 schema（`{"next": {"$ref": "#"}}`），生产环境不支持递归 schema，但这个测试 schema 会被接受；`max_tokens` 设 1024 以上，每次都会撞 `schema_enforcement_failed`，可以拿来验证你的分支。
- **`max_tokens` 留够余量**：建议给预期输出的大约两倍；thinking token 和没有返回给你的输出都算在这个上限里。
- **429 / 529**：schema 编译阶段就可能被限流，稍后重试。
- **拒答优先于 schema**：安全拒答返回 200 + `stop_reason: "refusal"`，照样计费，输出也可能不满足 schema。
- **旧字段已弃用**：`output_format` 迁到 `output_config.format`；不带旧 beta 头时旧字段直接 400，Python SDK v1 里把 schema dict 传给 `output_format` 会抛 `TypeError`。
- **引用冲突**：`output_config.format` 与 citations 同开会返回 400。
- **枚举大小写**：从来不保证，老模型也一样。

## 换模型前算一下 Poixe 这边的价

两个模型在 Poixe 都能调，按官方价 8 折计费（2026 年 12 月 24 日快照，`GET https://api.poixe.com/v1/models` 当天返回 188 个模型）：

| 模型 | 官方价 输入 / 缓存 / 输出 | Poixe 8 折 |
|---|---|---|
| `claude-opus-5-6` | $4 / $0.20 / $20 | $3.20 / $0.16 / $16 |
| `claude-sonnet-5-6` | $2 / $0.10 / $10 | $1.60 / $0.08 / $8 |

Anthropic 原生协议入口是 `https://api.poixe.com`（Messages API，不带 `/v1`），$5 起充。因为失败响应也计费，费用不再只跟"有效输出"成正比，前面那个 `stop_reason` 关卡同时也是个省钱开关。还没切 5.6 的话不必急着切——5.5 系列仍按旧行为；但任何新写的 JSON 解析代码，都该按 v2 的契约来写。

## 参考来源

- Anthropic，[Structured outputs change on Claude Opus 5.6 and Claude Sonnet 5.6](https://claude.com/changelog/structured-outputs-v2)（更新日志，2026-12-21）
- Claude Platform Docs，[Structured outputs](https://platform.claude.com/docs/en/build-with-claude/structured-outputs) 与 [Troubleshooting structured outputs](https://platform.claude.com/docs/en/build-with-claude/structured-outputs/troubleshooting)（2026-12-24 读取）
- Claude Platform Docs，[Structured outputs on Claude 5.5 and earlier](https://platform.claude.com/docs/en/build-with-claude/structured-outputs/earlier-models)（2026-12-24 读取）
- Poixe AI，`GET https://api.poixe.com/v1/models`、`POST https://backend.poixe.com/api/tool/price_v2` 与 [价格页](https://poixe.com/pricing)（2026-12-24 核对）
- 本站相关：[OpenAI / Claude / Gemini 结构化输出 2026 对比](/blog/posts/zh/structured-outputs-api-openai-claude-gemini/)
