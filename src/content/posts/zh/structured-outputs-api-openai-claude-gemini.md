---
title: "结构化输出 2026 对照：OpenAI、Claude、Gemini 的 json_schema 写法与 400 报错原因"
pubDatetime: 2026-12-17T18:20:00Z
modDatetime: 2026-12-17T18:20:00Z
description: "三家 API 现在都能保证返回符合 schema 的 JSON，但支持的 JSON Schema 子集完全不同：OpenAI 要求所有字段 required，Claude 不支持 oneOf 和数值约束，Gemini 会悄悄删掉 minLength。写法、限制与 6 个常见报错对照。"
tags: [structured-outputs, json-schema, api-tips, openai, anthropic, gemini]
draft: false
ogImage: "../../../assets/images/blog/structured-outputs-api-cover.png"
---

![Claude Platform Docs：Structured outputs 文档页](../../../assets/images/blog/structured-outputs-api-cover.png)

*Anthropic 的 Structured outputs 文档页，JSON 输出已经改到 `output_config.format`。截图 2026-12-17。*

「结构化输出」现在三家都在卖同一个承诺：给一份 JSON Schema，还你一份符合 schema 的 JSON。但三家接受的 JSON Schema 子集并不一样。在 GPT-6.3 Astra 上能跑通的 schema，换到 Claude 可能直接 400；在 Claude 上能过的 schema，换到 Gemini 可能悄悄丢掉你写的长度限制，连报错都没有。

下面所有细节都在 **2026 年 12 月 17 日** 对照了 OpenAI、Anthropic、Google 的官方文档。同一份发票 schema 分四种写法、真正会踩的差异表、复杂度上限，以及最常见的 6 个报错。

## 同一份 schema，四种请求体

先看一份三家通用的最小 schema：

```json
{
  "type": "object",
  "properties": {
    "vendor": { "type": "string" },
    "total": { "type": "number" },
    "paid": { "type": ["boolean", "null"] }
  },
  "required": ["vendor", "total", "paid"],
  "additionalProperties": false
}
```

**OpenAI Responses API** 放在 `text.format` 里：

```json
{ "text": { "format": { "type": "json_schema", "name": "invoice", "strict": true, "schema": { /* ... */ } } } }
```

**OpenAI Chat Completions** 换成 `response_format.json_schema`，里面同样是 `name`、`strict`、`schema`。Python / JavaScript SDK 可以直接用 `client.responses.parse()` 传 Pydantic 或 Zod。

**Claude（Anthropic Messages）** 用 `output_config.format`：

```json
{ "output_config": { "format": { "type": "json_schema", "schema": { /* ... */ } } } }
```

还在传旧字段 `output_format` 的代码现在必须带 `structured-outputs-2025-11-13` beta header，否则 400。用 `client.messages.parse()` 传 Pydantic 模型，SDK 会自动发新结构。

**Gemini** 在 Interactions API 上用 `response_format`：

```json
{ "response_format": { "type": "text", "mime_type": "application/json", "schema": { /* ... */ } } }
```

老的 `generateContent` 接口则是 `responseMimeType: "application/json"` 加 `responseSchema`。

## 三家规则对照

| 规则 | OpenAI | Claude | Gemini |
|---|---|---|---|
| 可选字段 | 不允许：所有字段必须进 `required`，可选就用 `null` 联合类型 | 允许，单请求最多 24 个可选参数 | 通过 `required` 数组控制 |
| `additionalProperties` | 必须 `false` | 必须 `false` | 布尔值或一份 schema |
| `oneOf` / `allOf` | 不支持 `allOf`、`not`、`if/then/else`；`anyOf` 可以，但不能在根层 | 不支持 `oneOf`（改用 `anyOf`）；`allOf` 受限 | 忽略 `allOf`，`oneOf` 当 `anyOf` 处理 |
| 数值 / 长度约束 | 支持 | 直接 400 | `minLength`、`maxLength`、`minProperties` 等被静默剥离 |
| 递归 schema | 支持 | 不支持 | 支持 |
| 复杂度上限 | 5000 个属性、10 层嵌套、属性名与枚举共 12 万字符 | 20 个 strict 工具、24 个可选参数、16 个联合类型参数，编译超时 180 秒 | 过大或过深的 schema 返回 400 `INVALID_ARGUMENT` |
| 默认入口 | `text.format` / `response_format` | `output_config.format` | `response_format` |

## OpenAI：全部必填，根节点必须是 object

OpenAI 的 strict 模式要求**所有字段都写进 `required`**；想表达「可选」，就写 `"type": ["string", "null"]` 并在 enum 里加 `null`。注意这样同时允许空字符串，介意的话按官方建议再加 `pattern`。

第二个常踩的坑是根节点。Structured Outputs 允许在对象属性里用 `anyOf`，但**顶层 `anyOf` 会被拒绝**——而 `z.discriminatedUnion()` 生成的正是顶层 `anyOf`。解决办法是把它包进一个对象属性，或者改成带 `kind` 字段的普通对象。

另外，安全拒答现在可以被程序识别，不会变成解析错误；官方也明确建议优先用 Structured Outputs 而不是 JSON mode——后者只保证「是合法 JSON」，不保证符合你的 schema。

## Claude：语法编译一次，缓存 24 小时

Claude 把同一个能力做成两种形式：`output_config.format` 控制 JSON 回答，工具定义上的 `strict: true` 校验工具入参，两者共用一条语法编译管线。不支持的 schema 写法会直接返回**带说明的 400**，不会悄悄吞掉，所以第一次请求就能发现问题。

有两个容易忽略的成本项。第一，schema 会被编译成语法：新 schema 的第一次请求更慢，之后语法从最后一次使用起缓存 24 小时。第二，Claude 会额外注入一段说明输出格式的系统提示，进你的输入 token；而修改 `output_config.format` 会让该对话线程的**提示词缓存失效**。在靠缓存省钱的 Claude Code 循环里，这一下可能比 schema 本身还贵。

例外也有：`stop_reason` 为 `refusal` 或 `max_tokens` 时，返回内容可能仍不符合 schema；枚举值的大小写也可能和 schema 差一个字母（比较时忽略大小写）。

## Gemini：管不了的约束，直接删

Gemini 的写法类似，但处理「无法强制」的约束时像个沉默的编辑：`minLength`、`maxLength`、`minProperties`、`maxProperties`、`uniqueItems`、`contains` 以及对应的 snake_case 写法，在请求归一化阶段就被移除，不报错。也就是说，Pydantic 的 `Field(min_length=...)` 或 Zod 的 `.min()` 在 Gemini 上不生效，除非你自己在解析后校验。`minItems` 和 `maxItems` 是会强制执行的。

## 6 个 400 与「JSON 坏了」的修法

1. **对象少了 `additionalProperties: false`**——OpenAI 和 Claude 都要求，且 Claude 只接受字面量 `false`。
2. **可选字段没进 `required`**（OpenAI）——挪进去，类型改成可空。
3. **给 Claude 传 `oneOf`、数值上下限或 `minLength`**——删掉，或用 SDK 的 `transform_schema()` 把约束挪进字段 description。
4. **联合类型生成的顶层 `anyOf`**——OpenAI 只在根层拒绝这件事。
5. **指望 Gemini 强制长度或属性个数**——它不会，自己校验。
6. **输出被截断**——撞上 `max_tokens` 只会返回半个 JSON，且不报错；解析前先看 stop reason。

## 走中转站会怎样

换成网关，这些差异一个都不会消失，因为没有哪一层会替你重写：在 Poixe AI 上，三种协议各有自己的入口，OpenAI 兼容入口（`https://api.poixe.com/v1`）原样接收 `text.format` 或 `response_format`；Anthropic Messages 入口（`https://api.poixe.com`，**不带 `/v1`**）把 `output_config` 原样转发给 Anthropic。列表里所有模型按官方价 8 折计费，$5 起充。如果把 Claude Code 的工作流改成结构化输出，别忘了前面那条提示词缓存失效——这是中转站也补不回来的成本。

## 参考来源

- OpenAI — Structured model outputs: https://developers.openai.com/api/docs/guides/structured-outputs
- Anthropic — Structured outputs: https://platform.claude.com/docs/en/build-with-claude/structured-outputs
- Google — Structured outputs (Gemini API): https://ai.google.dev/gemini-api/docs/structured-output
- Google AI Studio — Structured outputs: https://aistudio.google.com/docs/structured-output
- Poixe 文档 — 接口地址（Base URL）: https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe 文档 — 文本接口协议兼容性: https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe AI 价格页: https://poixe.com/pricing
- 模型列表: https://api.poixe.com/v1/models（2026-12-17 核对）
