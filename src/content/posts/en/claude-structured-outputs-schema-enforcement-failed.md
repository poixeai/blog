---
title: "Claude 5.6 structured outputs no longer guarantee JSON: what schema_enforcement_failed means and how to handle it (December 2026)"
pubDatetime: 2026-12-24T06:38:00Z
modDatetime: 2026-12-24T06:38:00Z
description: "Claude Opus 5.6 and Sonnet 5.6 shipped with Structured Outputs v2, a breaking change: the API no longer guarantees a response matches your JSON schema. Failures come back as HTTP 200 with stop_reason schema_enforcement_failed and are still billed. Here is what changed, how Bedrock, batches and the OpenAI-compatible shim differ, the four recovery steps, and the 10-line check to add before you switch models."
tags: [claude, structured-outputs, json-schema, anthropic, api-tips]
draft: false
ogImage: "../../../assets/images/blog/claude-structured-outputs-schema-enforcement-failed-cover.png"
---

![Anthropic changelog card for Structured Outputs v2 showing a Python check for the new schema_enforcement_failed stop reason](../../../assets/images/blog/claude-structured-outputs-schema-enforcement-failed-cover.png)

*Anthropic's own changelog illustration for the Structured Outputs v2 breaking change, 21 December 2026.*

Claude Opus 5.6 and Claude Sonnet 5.6 were released on 21 December 2026, and their changelog entry is not about benchmarks. Both models ship **Structured Outputs v2**, which Anthropic calls a breaking change: the API **no longer guarantees that a response matches your schema**. It applies to JSON outputs (`output_config.format`) and to strict tool use (`strict: true` on tools) alike. If your app has `json.loads()` sitting next to `messages.create()` without a stop-reason check, that is the code to fix before moving to 5.6.

## What changed between Claude 5.5 and 5.6

Anthropic now splits the docs into two behaviours. "Structured outputs on Claude 5.5 and earlier" describes the old model: those models **don't return `schema_enforcement_failed`** at all. The current docs say the new stop reason exists for models later than Claude 5.5. In practice:

| | Claude 5.5 and earlier | Claude Opus 5.6 / Sonnet 5.6 |
|---|---|---|
| Schema match | Guaranteed in normal use | No longer guaranteed ("in rare cases") |
| Failure signal | None specific | `stop_reason: "schema_enforcement_failed"` |
| HTTP status | 200 | 200 (not an error on the direct API) |
| Billed for the failed call? | — | Yes |

The changelog is explicit that on **Amazon Bedrock** you get a 400 error instead of the stop reason "for now", so a client that targets both endpoints has to handle both shapes.

## What a failed schema response looks like

From the [structured outputs troubleshooting page](https://platform.claude.com/docs/en/build-with-claude/structured-outputs/troubleshooting):

- HTTP 200, `stop_reason: "schema_enforcement_failed"`, `stop_details` is null. On a stream, the `message_delta` event carries the stop reason.
- `content` can be empty, and the JSON can be cut short or missing entirely.
- **You're billed for the response.**
- A strict tool call that does not match is left out together with every call queued after it; earlier calls may stay. On a stream, its block can stay open.
- The official SDK does **not** retry. In Python and TypeScript, `client.messages.parse()` raises a validation error when the JSON is cut short, and that error does not name the stop reason. Check the stop reason yourself, or keep calling `messages.create()`.

![Claude platform docs screenshot: the stop reason is schema_enforcement_failed, with four numbered recovery steps](../../../assets/images/blog/claude-structured-outputs-schema-enforcement-failed-2.png)

*The troubleshooting page lists four steps for `schema_enforcement_failed`; screenshot of platform.claude.com, 24 December 2026.*

The same page also lists where the failure behaves differently:

| Platform / feature | What you receive |
|---|---|
| Amazon Bedrock | 400 error, or a stream that ends with an error; JSON outputs say "the response could not be completed to match the schema" |
| Message threads | The bad response can stay in the thread — start a new thread without it; a stream mid-tool-call ends with an `error` event |
| Batch results | Result type is still `succeeded` |
| OpenAI SDK compatibility | `finish_reason` is `length`, exactly as at the token limit |

## The four recovery steps

1. **Discard the response.** Don't run its tool calls, and leave it out of your conversation history.
2. **Retry from your own code.** Server tools may already have run, and they can run again. Your request is valid, so a fresh create request can succeed. On a thread, start a new one without the failed response.
3. **If it fails again, compare prompt and schema.** Make sure both ask for the same keys and values.
4. **If they match, log it or escalate** instead of dropping it. Repeating a request won't help when the input lacks a value your schema requires, or the case can't be expressed in your schema.

Anthropic's recommended gate is one line: parse JSON output only when `stop_reason` is `end_turn`, and run strict tool calls only when it is `tool_use`.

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

## Other traps worth checking while you are in there

- **Testing the failure path:** the docs suggest a recursive self-referencing schema (`{"next": {"$ref": "#"}}`), which the API accepts even though recursive schemas aren't supported in production. With `max_tokens` of at least 1,024, every call ends in `schema_enforcement_failed`.
- **`max_tokens` headroom:** retry with roughly twice your expected output; thinking tokens and unreturned output count toward the limit.
- **429 / 529 before Claude runs:** schema compilation can get rate-limited. Retry later.
- **Refusals override schemas:** a refusal returns 200 with `stop_reason: "refusal"`, is billed, and may not match your schema.
- **Old field removed:** `output_format` is deprecated; use `output_config.format`. Without the old beta header the deprecated field returns 400, and a schema dict passed as `output_format` raises `TypeError` in the Python SDK v1.
- **Citations conflict:** enabling citations with `output_config.format` returns 400.
- **Enum capitalization:** never guaranteed, even on older models.

## Costing the switch on Poixe

Both models are available through Poixe at official list price × 0.8 (snapshot 24 December 2026; `GET https://api.poixe.com/v1/models` returned 188 models):

| Model | List input / cache / output | Poixe 8 折 |
|---|---|---|
| `claude-opus-5-6` | $4 / $0.20 / $20 | $3.20 / $0.16 / $16 |
| `claude-sonnet-5-6` | $2 / $0.10 / $10 | $1.60 / $0.08 / $8 |

The Anthropic-native endpoint is `https://api.poixe.com` (Messages API, no `/v1`), and top-ups start at $5. The billing change means cost is no longer purely proportional to *valid* outputs: a failed schema response is charged like any other, so the `stop_reason` gate above is also a spending control. If you have not yet moved to 5.6, nothing forces you to — 5.5-family models keep the old behaviour — but any new code that parses JSON should assume the v2 contract.

## Sources

- Anthropic, [Structured outputs change on Claude Opus 5.6 and Claude Sonnet 5.6](https://claude.com/changelog/structured-outputs-v2) (changelog, 2026-12-21)
- Claude Platform Docs, [Structured outputs](https://platform.claude.com/docs/en/build-with-claude/structured-outputs) and [Troubleshooting structured outputs](https://platform.claude.com/docs/en/build-with-claude/structured-outputs/troubleshooting) (read 2026-12-24)
- Claude Platform Docs, [Structured outputs on Claude 5.5 and earlier](https://platform.claude.com/docs/en/build-with-claude/structured-outputs/earlier-models) (read 2026-12-24)
- Poixe AI, `GET https://api.poixe.com/v1/models`, `POST https://backend.poixe.com/api/tool/price_v2` and [Pricing](https://poixe.com/pricing) (checked 2026-12-24)
- Related on this blog: [Structured outputs across OpenAI, Claude and Gemini](/blog/posts/en/structured-outputs-api-openai-claude-gemini/)
