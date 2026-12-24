---
title: "Claude 5.6 structured outputs no longer guarantee a schema: schema_enforcement_failed, billing and the migration checklist (December 2026)"
pubDatetime: 2026-12-25T03:10:00Z
modDatetime: 2026-12-25T03:10:00Z
description: "Structured Outputs v2 on Claude Opus 5.6 and Sonnet 5.6 is a breaking change: HTTP 200 with stop_reason schema_enforcement_failed, failed responses billed, pre-JSON text billed and counted against max_tokens, and non-standard schema keywords that now return 400. How to detect it, recover, and test the handling on purpose."
tags: [claude, structured-outputs, api-errors, json-schema]
draft: false
ogImage: "../../../assets/images/blog/claude-structured-outputs-v2-cover.png"
---

![Claude changelog, Dec 21 2026: structured outputs change on Claude Opus 5.6 and Claude Sonnet 5.6](../../../assets/images/blog/claude-structured-outputs-v2-cover.png)

*Screenshot: claude.com/changelog/structured-outputs-v2, captured 2026-12-25.*

Anthropic's December 21 changelog entry is four sentences long and breaks a lot of code: on Claude Opus 5.6 and Claude Sonnet 5.6, structured outputs no longer guarantee that the response matches your schema. Both JSON outputs (`output_config.format`) and strict tool use are affected. Any pipeline that does `json.loads(response.content[0].text)` and never looks at `stop_reason` is one bad call away from a silent failure — and that call is still billed.

## What Structured Outputs v2 changes, and what it does not

- **The cutoff is the version number, not the release date.** Models later than Claude 5.5 (Opus 5.6 and Sonnet 5.6 today) behave differently. Claude 5.5 and earlier keep the old guarantee, and so do Claude Fable 5.2 and Mythos Preview, which are "earlier" models by version even though they shipped recently.
- **You have to name the model.** A request with a schema runs on a later model only if you put it in `model` or in a `fallbacks` entry. An alias, or `fallbacks: "default"`, will not move a schema request from an earlier model to a later one.
- **The request shape is unchanged.** Same `output_config.format` with `type: "json_schema"`, same `strict: true` on tools, same SDK helpers. Nothing in your request had to change, which is exactly why the failure is easy to miss.

## What a failure looks like

| Where you look | What you get |
|---|---|
| Claude API | HTTP 200, `stop_reason: "schema_enforcement_failed"`, `stop_details` is `null` |
| Response body | `content` can be empty, or JSON cut short. Plain text Claude wrote before the JSON is not returned |
| Strict tools | The call that missed is dropped together with every call after it; a streamed block can stay open |
| Streams | The `message_delta` event carries the stop reason |
| Amazon Bedrock | A 400 error instead ("the response could not be completed to match the schema"); on a stream, an `error` event that may not say why |
| OpenAI SDK compatibility | `finish_reason` comes back as `length` — identical to a token-limit cut |
| Batch | The result type is still `succeeded` |

That `finish_reason: length` line is the trap inside the trap. If you call Claude through an OpenAI-shaped SDK, the most likely error message tells you to raise `max_tokens`, and raising it changes nothing. Check the stop reason, not the status code or the SDK's summary.

## You are billed for the response that failed

Anthropic's docs are explicit on three cost points:

- A response that stops with `schema_enforcement_failed` is billed and reports `usage`, including inside a batch.
- Output you never receive is still billed. With JSON outputs, text Claude writes before the JSON or the tool call counts as output tokens, and output that is billed but not returned counts toward `max_tokens` — so `content` can come back short or empty while the request reports `max_tokens` *before* reaching the limit.
- JSON outputs add a system prompt that usually lists your schema's keys. Input tokens go up a little on every request.

The docs now advise budgeting roughly **twice** the output you expect, thinking included. And on models later than 5.5, a schema is compiled before Claude runs: many different schemas can exhaust your organization's compile share, returning 429 `rate_limit_error` with the code `schema_compilation_rate_limit_exceeded` — and once that limit is hit, even schemas that compiled before can be refused. 529 `overloaded_error` while the API is busy compiling is the other one. (Google Cloud and Bedrock report the rate-limit case as 529.) Retry later, send fewer distinct schemas.

## Schema rules that now return 400

Non-standard keywords are the new source of hard errors. Most keywords outside JSON Schema return a 400 that names the keyword: OpenAPI's `nullable`, a custom `x-order`, Pydantic's `json_schema_extra`, Zod's `.meta()`, ArkType's `.configure()`, or an MCP server's schema sent as a strict tool. The Python and TypeScript helpers move those into `description` for JSON outputs; strict tools and raw schemas keep them, so remove them there.

- Replace `nullable: true` with a type list: `"type": ["string", "null"]`.
- With `enum`, `const`, or `allOf`, make the nullable branch one arm of an `anyOf` and `{"type": "null"}` the other.
- `example`, Pydantic's `ge/gt/le/lt` and `multiple_of/max_digits/decimal_places` return 400 on an object or next to `anyOf`/`$ref`; elsewhere they are accepted but not enforced.

Behaviour also shifts in quieter ways: Claude may invent a value if your input lacks one, may skip an optional property you did provide, and JSON arrays may stop after the first item when the last property is long free text. Fixes: keep critical properties required and allow `null`; put a short required property after the long free-text one. Read JSON from the **last** `text` block (SDK parse helpers read the first), read values by key rather than position, and expect streamed structured output in chunky bursts with `ping` events up to 30 seconds apart — raise idle timeouts accordingly. Combining structured outputs with web search still succeeds, but the JSON carries no citations.

## The guard, the recovery, and a way to test it

```python
response = client.messages.create(..., output_config={"format": {
    "type": "json_schema", "schema": schema}})

if response.stop_reason == "end_turn":
    data = json.loads([b.text for b in response.content if b.type == "text"][-1])
elif response.stop_reason == "schema_enforcement_failed":
    log_and_escalate(response)   # do not run tool calls, do not retry blindly
else:
    raise RuntimeError(response.stop_reason)
```

Recovery per Anthropic's docs: discard the response (do not run its tool calls, and leave it out of the conversation history); server tools may already have run, so resend from your own code; if it fails again, check that prompt and schema ask for the same keys and values; if they do, log the request or hand it to a person instead of retrying. SDK helpers do not retry a `schema_enforcement_failed` — `client.messages.parse()` raises a `pydantic.ValidationError` (TypeScript: `AnthropicError`) when JSON is cut short, and the error does not name the stop reason.

To test your handler deliberately, send a schema where each object must contain another object, so no JSON can match:

```json
{"type": "object", "properties": {"next": {"$ref": "#"}}, "required": ["next"], "additionalProperties": false}
```

Recursive schemas are not supported, but the API accepts this one for the test. Set `max_tokens` to at least 1024 or the request stops at the token limit first. You are billed like any other call.

## On Poixe

`claude-opus-5-6` and `claude-sonnet-5-6` are both live in Poixe's model list (188 IDs on 2026-12-25), at 20% off Anthropic's list price:

| Model ID | Input | Cache read | Output |
|---|---|---|---|
| claude-opus-5-6 | $3.20 / M | $0.16 / M | $16.00 / M |
| claude-sonnet-5-6 | $1.60 / M | $0.08 / M | $8.00 / M |

Through the Anthropic Messages endpoint the base URL is `https://api.poixe.com` (no `/v1`); the OpenAI-compatible one is `https://api.poixe.com/v1`. Top-up starts at $5. The billing rule above is the one to remember when you route through any relay: a 200 with an empty `content` is still charged, so treat `stop_reason` as the success signal. If you are mid-migration, Sonnet 5.5 and Opus 5.5 still hold the old guarantee and cost the same $3.20/$16.00 and $1.60/$8.00 per million.

## Sources

- claude.com/changelog/structured-outputs-v2 (Dec 21, 2026)
- platform.claude.com/docs/en/build-with-claude/structured-outputs/output-that-never-matches
- platform.claude.com/docs/en/build-with-claude/structured-outputs/later-models
- platform.claude.com/docs/en/build-with-claude/structured-outputs/troubleshooting
- api.poixe.com/v1/models and backend.poixe.com/api/tool/price_v2 (both read 2026-12-25)
- docs.poixe.com (Anthropic Messages endpoint, top-up)
