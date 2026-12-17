---
title: "Streaming API 2026: SSE in OpenAI, Claude and Gemini — events, usage, and the 120s cut-off"
pubDatetime: 2026-12-17T22:10:00Z
modDatetime: 2026-12-17T22:10:00Z
description: "How streaming works on the OpenAI Responses and Chat Completions APIs, Claude Messages and Gemini: which SSE events to read, where token usage appears, how mid-stream errors look, and why long streams break at 120s on a relay."
tags: [streaming, sse, api-guide, claude, openai, gemini]
draft: false
ogImage: "../../../assets/images/blog/streaming-api-cover.png"
---

![Gemini streaming docs: an SSE stream of interaction.created, step.delta, step.stop and interaction.completed events](../../../assets/images/blog/streaming-api-cover.png)

*Google's Streaming interactions doc, checked December 18, 2026: every chunk is an `event:` line plus a JSON `data:` line, and the final `interaction.completed` carries `usage`.*

Streaming is free — you pay the same per token whether the answer arrives in one JSON blob or fifty chunks. What it is not, is uniform. OpenAI, Anthropic and Google disagree on what a chunk is called, where the token counts hide, and how a failure is signalled after the HTTP 200 has already gone out. Here is the side-by-side as their docs stand on December 18, 2026, plus what changes when the request goes through a relay.

## OpenAI: two APIs, two streaming models

**Chat Completions** still streams the old way: set `stream: true` and you get data-only SSE lines, each a `chat.completion.chunk` with `choices[].delta` (text in `delta.content`, tool arguments in `delta.tool_calls`), `finish_reason` on the last chunk, and a final `data: [DONE]`.

Usage is opt-in. Add `stream_options: {"include_usage": true}` and one extra chunk arrives *before* `[DONE]` with the totals and an empty `choices` array; every earlier chunk carries `usage: null`. OpenAI's own note: if the stream is interrupted, you may never receive that last usage chunk. Since default chunks also carry an `obfuscation` string that pads payload sizes, you can pass `stream_options: {"include_obfuscation": false}` to drop it when bandwidth matters.

**Responses** replaced raw chunks with semantic events. In Python you iterate `for event in stream` and switch on `event.type`:

| Event | What it means |
|---|---|
| `response.created` / `response.in_progress` | request accepted |
| `response.output_text.delta` | text arrives — read `event.delta` |
| `response.output_item.done`, `response.output_text.done` | one item/part is complete, not the whole response |
| `response.completed` | done; `response.usage` is final |
| `response.incomplete` / `response.failed` / `error` | handle separately |

The docs warn that `output_text.done` only finalizes one text part — keep printed text provisional until `response.completed`, and note that the iterator can end *without* throwing even when the response never completed, so check which terminal event you got. With `background: true` + `stream: true`, resume the same response's stream from the last saved event cursor instead of creating a second response.

## Claude: named events and cumulative usage

Set `stream: true` on `/v1/messages` and the SSE stream follows a fixed shape:

1. `message_start` — a Message object with empty `content`;
2. for each block: `content_block_start`, any number of `content_block_delta`, `content_block_stop` (each carries an `index`);
3. one or more `message_delta` — top-level changes such as `stop_reason`;
4. `message_stop`.

Deltas are typed: `text_delta` for prose, `input_json_delta` for partial JSON of a `tool_use` block (accumulate the string, then parse once the block stops — the final `input` is an object), and `thinking_delta` for extended thinking. The token counts inside `message_delta.usage` are **cumulative**, and keep-alive `ping` events can appear between any two events.

Failures after 200 look like `event: error` with `{"type":"error","error":{"type":"overloaded_error",...}}` — the streaming twin of an HTTP 529. SDKs convert that to an exception; raw SSE readers must handle it themselves. Unknown event types are expected to appear over time and should be ignored gracefully.

Two SDK notes: `.messages.stream()` exposes `text_stream`, and `get_final_message()` rebuilds the same Message `create()` would return — useful with large `max_tokens`, where the SDK streams internally to dodge HTTP timeouts. If a stream dies, 4.5-and-earlier models resume by putting the partial text in an assistant message, while 4.6+ models need a user message telling the model to continue; tool-use and thinking blocks cannot be partially recovered.

![Claude docs Event types section: the four-step event flow and the cumulative usage warning](../../../assets/images/blog/streaming-api-2.png)

*Claude's Streaming messages doc, checked December 18, 2026: the four-step event flow, the cumulative-usage warning and the `overloaded_error` example.*

## Gemini: steps instead of chunks

Google's current Streaming interactions doc streams the Interactions API. With `stream: true` you get `interaction.created`, then for every step a `step.start` → `step.delta`… → `step.stop` cycle, then `interaction.completed` with `usage`. Steps are typed — `model_output` (text), `thought` (thinking summary, only when thinking summaries are enabled), `function_call` (arguments come as `arguments_delta` strings you must concatenate). A stream can fail with an `error` event, for example `{"code":"gateway_timeout"}`.

If you call the Gemini **Content** protocol instead, streaming is a different URL — `POST .../models/{model}:streamGenerateContent?alt=sse` — and each chunk carries `usageMetadata` (`promptTokenCount`, `candidatesTokenCount`, `totalTokenCount`, `thoughtsTokenCount`). Poixe documents the Content protocol, not Interactions, so that is the one you use through the gateway.

## Streaming through Poixe AI

Poixe forwards four text protocols without converting between them: OpenAI Chat Completions (`https://api.poixe.com/v1`), OpenAI Responses (`/v1/responses`), Anthropic Messages (`/v1/messages`, SDK base URL `https://api.poixe.com`) and Google Gemini Content (`/v1beta/models/{model}:streamGenerateContent?alt=sse`, `x-goog-api-key`). Tokens are billed the same as non-streaming — official list price with the platform's 8折 discount — so streaming is a latency decision, not a cost one.

The catch is the main host: `api.poixe.com` sits behind Cloudflare with a **120-second hard timeout**, and that applies to an open stream too. A deep-thinking model or a long code answer can be cut mid-SSE at 120s. Poixe's docs point long streams to the bare-metal secondary hosts `api-eu-central-1-dc8.poixe.com` and `api-eu-central-1-dc15.poixe.com` (no 120s cap, roughly 600s, single points that need client-side failover), or to the no-120s backup domains `de-fsn-std.api-px.com` and `nl-ams-cn.api-px.com`. If a stream is cut anyway, Poixe's Recoveries API exists to fetch the staged partial response. For the base URL details see [Poixe base URLs](/blog/posts/en/poixe-base-url-guide/) and the full protocol table in [Anthropic-compatible API endpoint](/blog/posts/en/anthropic-compatible-api-endpoint/).

## Sources

- OpenAI, [Streaming API responses](https://developers.openai.com/api/docs/guides/streaming-responses) and [Chat Completions streaming events](https://developers.openai.com/api/reference/resources/chat/subresources/completions/streaming-events) (checked December 18, 2026)
- Anthropic, [Streaming messages](https://platform.claude.com/docs/en/build-with-claude/streaming) (checked December 18, 2026)
- Google, [Streaming interactions](https://ai.google.dev/gemini-api/docs/streaming) (checked December 18, 2026)
- Poixe, [Anthropic Messages](https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview), [Google Gemini Content](https://docs.poixe.com/cn/api-reference/text-api/google-gemini-content/overview), [Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url) and [pricing](https://poixe.com/pricing)
