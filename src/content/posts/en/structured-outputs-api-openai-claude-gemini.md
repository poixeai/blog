---
title: "Structured outputs 2026: json_schema in OpenAI, Claude and Gemini — and the rules that return 400"
pubDatetime: 2026-12-17T18:20:00Z
modDatetime: 2026-12-17T18:20:00Z
description: "Structured outputs are stable on all three big APIs now, but the JSON Schema subsets differ: OpenAI makes every field required, Claude rejects oneOf and numeric bounds, Gemini silently strips minLength. Request shapes, limits and six fixes side by side."
tags: [structured-outputs, json-schema, api-tips, openai, anthropic, gemini]
draft: false
ogImage: "../../../assets/images/blog/structured-outputs-api-cover.png"
---

![Claude Platform Docs: Structured outputs page](../../../assets/images/blog/structured-outputs-api-cover.png)

*Anthropic's Structured outputs page, where JSON outputs moved to `output_config.format`. Screenshot 2026-12-17.*

Every vendor now promises the same thing: send a JSON Schema, get back JSON that matches it. They just disagree on which parts of JSON Schema they accept. A schema that works on GPT-6.3 Astra can return a 400 on Claude, and a schema Claude accepts can come back missing the length limits you wrote for Gemini — without an error.

All of the details below were checked against the official OpenAI, Anthropic and Google documentation on **December 17, 2026**. Here is the same invoice schema written for each API, the differences that actually bite, and the six errors that show up most.

## One schema, four request bodies

A minimal schema, identical everywhere:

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

**OpenAI Responses API** carries it in `text.format`:

```json
{ "text": { "format": { "type": "json_schema", "name": "invoice", "strict": true, "schema": { /* ... */ } } } }
```

**OpenAI Chat Completions** uses `response_format.json_schema` instead, with the same `name`, `strict` and `schema` keys. The Python and JavaScript SDKs can build it from Pydantic or Zod via `client.responses.parse()`.

**Claude (Anthropic Messages)** uses `output_config.format`:

```json
{ "output_config": { "format": { "type": "json_schema", "schema": { /* ... */ } } } }
```

Old code that still sends `output_format` now needs the `structured-outputs-2025-11-13` beta header or it gets a 400. `client.messages.parse()` with a Pydantic model sends the new shape for you.

**Gemini** builds on the Interactions API with `response_format`:

```json
{ "response_format": { "type": "text", "mime_type": "application/json", "schema": { /* ... */ } } }
```

The older `generateContent` endpoint uses `responseMimeType: "application/json"` plus `responseSchema`.

## Where the schema rules differ

| Rule | OpenAI | Claude | Gemini |
|---|---|---|---|
| Optional fields | Not allowed: every field must be in `required`; use a `null` union instead | Allowed, max 24 optional parameters per request | Allowed through `required` |
| `additionalProperties` | Must be `false` | Must be `false` | Boolean or a schema |
| `oneOf` / `allOf` | `allOf`, `not`, `if`/`then`/`else` unsupported; `anyOf` ok, but not at the root | `oneOf` unsupported (use `anyOf`); `allOf` limited | `allOf` ignored; `oneOf` treated like `anyOf` |
| Numeric and length bounds | Supported | Rejected with 400 | `minLength`, `maxLength`, `minProperties` and friends stripped silently |
| Recursive schemas | Supported | Not supported | Supported |
| Complexity cap | 5,000 properties, 10 nesting levels, 120,000 characters of names/enums | 20 strict tools, 24 optional params, 16 union params, 180 s compile timeout | Very large or deep schemas rejected with 400 `INVALID_ARGUMENT` |
| Default endpoint | `text.format` / `response_format` | `output_config.format` | `response_format` |

## OpenAI: everything required, root must be an object

OpenAI's strict mode wants **all fields listed in `required`**; an optional field is expressed as `"type": ["string", "null"]` with `null` in the enum. On its own that also allows an empty string, so the docs suggest adding a pattern when blank values matter.

A second common surprise is the root. Structured Outputs accepts `anyOf` inside an object property, but a top-level `anyOf` is rejected — which is exactly what `z.discriminatedUnion()` produces. Wrap the union in an object property or convert it to a plain object with a `kind` field.

Refusals are programmatically detectable instead of a parse error, and the docs explicitly recommend Structured Outputs over JSON mode: JSON mode only promises valid JSON, not your schema.

## Claude: grammar compiled once, cached for 24 hours

Claude supports the same feature in two forms, `output_config.format` for JSON answers and `strict: true` on tool definitions for validated tool inputs, sharing one grammar pipeline. Unsupported schema features return a **400 with details** rather than being dropped, so mistakes surface on the first request.

Two cost notes are easy to miss. First, the schema compiles into a grammar: the first request with a new schema is slower, then the grammar is cached for 24 hours from last use. Second, Claude injects an extra system prompt describing the output format, which adds input tokens, and changing `output_config.format` **invalidates the prompt cache** for that conversation thread. In a cached Claude Code loop that change can cost more than the schema itself.

Exceptions still exist: a `stop_reason` of `refusal` or `max_tokens` can return output that does not match the schema, and enum values may differ in capitalization (compare case-insensitively).

## Gemini: it strips what it cannot enforce

Gemini takes a similar `json_schema` shape, but for unenforced constraints the server behaves like a silent editor: `minLength`, `maxLength`, `minProperties`, `maxProperties`, `uniqueItems`, `contains` and their snake_case variants are removed during request normalization instead of raising an error. That means Pydantic's `Field(min_length=...)` or Zod's `.min()` buy you nothing unless you validate the parsed output yourself. `minItems` and `maxItems` are enforced.

## Six fixes for 400s and broken JSON

1. **Missing `additionalProperties: false`** on an object — required by OpenAI and Claude, and Claude also must see it as `false`, not a schema.
2. **An optional field left out of `required`** on OpenAI — move it in and make the type nullable.
3. **`oneOf`, numeric bounds or `minLength` sent to Claude** — remove them, or run the schema through the SDK's `transform_schema()`, which moves the constraint into the field description.
4. **Top-level `anyOf`** from a discriminated union — OpenAI rejects it at the root only.
5. **Trusting Gemini to enforce string or object length** — it does not; validate after parsing.
6. **Truncated output** — a `max_tokens` cutoff returns half a JSON object with no error; check the stop reason before parsing.

## Through an API relay

None of this changes when you go through a gateway, because there is no rewriting to hide the differences: on Poixe AI, each protocol has its own endpoint, and the OpenAI-compatible one (`https://api.poixe.com/v1`) takes `text.format` or `response_format` as-is, while Anthropic Messages (`https://api.poixe.com`, no `/v1` suffix) passes `output_config` straight to Anthropic. Any model on the list is billed at official list price minus 20% (8.0 折), with a $5 minimum top-up. If you are switching a Claude Code workflow to structured outputs, remember the prompt-cache invalidation above — that is the one line item a relay cannot undo.

## Sources

- OpenAI — Structured model outputs: https://developers.openai.com/api/docs/guides/structured-outputs
- Anthropic — Structured outputs: https://platform.claude.com/docs/en/build-with-claude/structured-outputs
- Google — Structured outputs (Gemini API): https://ai.google.dev/gemini-api/docs/structured-output
- Google AI Studio — Structured outputs: https://aistudio.google.com/docs/structured-output
- Poixe docs — Base URL: https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe docs — Protocol compatibility: https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe AI pricing: https://poixe.com/pricing
- Model list: https://api.poixe.com/v1/models (checked 2026-12-17)
