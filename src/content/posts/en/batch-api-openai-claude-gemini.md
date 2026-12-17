---
title: "Batch API 2026: OpenAI, Claude and Gemini all charge half price for a 24-hour wait"
pubDatetime: 2026-12-17T23:20:00Z
modDatetime: 2026-12-17T23:20:00Z
description: "OpenAI Batch API, Claude Message Batches and Gemini Batch API all bill at 50% of list for asynchronous jobs. Limits, endpoints, what each rejects, and a 10M-input / 2M-output job priced three ways."
tags: [batch-api, api-gateway, openai, claude, gemini]
draft: false
ogImage: "../../../assets/images/blog/batch-api-cover.png"
---

![Claude Platform Docs, Batch processing](../../../assets/images/blog/batch-api-cover.png)

*Claude Platform Docs, Batch processing (captured 2026-12-18): the Message Batches API takes the same requests as Messages and bills them at half price.*

If a job can wait until tomorrow, all three big labs will run it for half price. OpenAI's Batch API, Anthropic's Message Batches API and Google's Gemini Batch API each charge 50% of the synchronous rate and quote a 24-hour window. The discount is the same; the contracts are not. Here is what each one accepts, what it refuses, and what a 10M-input / 2M-output job costs on each — plus where a relay that sells real-time calls at 8.0 折 (20% off list) fits in.

## Same discount, different rules

| | OpenAI Batch API | Claude Message Batches | Gemini Batch API |
|---|---|---|---|
| Price | 50% off synchronous rates | 50% off all usage (input, output, special tokens) | 50% of standard cost |
| Window | 24h (`completion_window: "24h"` only) | most finish under 1h; expires after 24h | target 24h; expires after 48h pending/running |
| Max batch | 50,000 requests / 200 MB file | 100,000 requests / 256 MB | inline under 20 MB, or JSONL file up to 2 GB |
| Endpoint | `POST /v1/batches` (after a `files` upload) | `POST /v1/messages/batches` | `POST /v1beta/models/{model}:batchGenerateContent` |
| Results kept | 30 days by default, tunable 1h–30d | 29 days from creation | job state `JOB_STATE_*`; expired jobs keep nothing |

All three take JSONL, all three want a unique per-request ID (`custom_id` on OpenAI and Claude, `key` on Gemini), and all three treat requests that never ran differently from the ones that produced output.

## What OpenAI accepts

A batch file is one request per line with a `method`, a `url` and a `body`. The batch can target `/v1/responses`, `/v1/chat/completions`, `/v1/embeddings`, `/v1/completions`, `/v1/moderations`, `/v1/images/generations` or `/v1/images/edits`, and one input file can only cover one model:

```jsonl
{"custom_id": "request-1", "method": "POST", "url": "/v1/responses", "body": {"model": "gpt-6-luna", "input": "Reply with the word blue.", "reasoning": {"effort": "none"}, "max_output_tokens": 64}}
{"custom_id": "request-2", "method": "POST", "url": "/v1/responses", "body": {"model": "gpt-6-luna", "input": "Reply with the word green.", "reasoning": {"effort": "none"}, "max_output_tokens": 64}}
```

Rate limits are separate from sync usage: a batch does not count against per-model request or token limits, but queued input tokens are counted at submission and share a Batch/Background pool with background-mode requests that use `2h` or `8h` windows. You can create 2,000 batches per hour, and there is no output-token cap. Batches that miss the 24-hour window move to `expired`: finished responses still land in the output file and are billed, unfinished ones are written to the error file with `batch_expired`. Output and error files expire 30 days after creation by default; `output_expires_after` sets anything from 1 hour to 30 days.

## What Claude accepts

Almost every Messages request can go into a batch: vision, tool use including server tools, system messages, multi-turn conversations, extended thinking and most beta features — and request types can be mixed in one batch. A short list is refused with a validation error: `stream: true`, Fast mode's `speed`, server-side `fallbacks`, `max_tokens: 0` (cache pre-warming), and the async-tools `wait_20261101` tool.

`processing_status` moves from `in_progress` to `ended`; results stream from `results_url`, each result is `succeeded`, `errored`, `canceled` or `expired`, and a running batch can be canceled. Batches are scoped to a Console workspace and do not count against Messages rate limits — they have their own HTTP and queue limits. Prompt caching stacks on top of the 50% discount, but cache hits are best-effort under concurrent processing (Anthropic quotes a typical 30–98% hit rate). One batch-only extra: the `output-300k-2026-03-24` beta header raises `max_tokens` to 300,000, and it is not available on synchronous Messages.

## What Gemini accepts

Gemini's Batch API runs on the generateContent API only, not the Interactions API. Small jobs go inline (total request under 20 MB); larger ones upload a JSONL file through the Files API, capped at 2 GB. Batch embeddings and batch image generation are supported, and context caching works inside batches at standard cache rates. Status is a job state: `JOB_STATE_PENDING`, `RUNNING`, `SUCCEEDED`, `FAILED`, `CANCELLED` or `EXPIRED` (pending or running more than 48 hours). Check `batchStats.failedRequestCount` first, then parse each output line as either a response or an error object.

## What a 10M-in / 2M-out job costs

![OpenAI Developers, Batch API](../../../assets/images/blog/batch-api-2.png)

*OpenAI Developers, Batch API (captured 2026-12-18): 50% lower cost, a queued-token limit separate from per-minute limits, and a 24-hour completion window.*

| Model | List, per 1M in / out | Batch (50%) | Poixe real-time (8.0 折) |
|---|---|---|---|
| `gpt-6.3-astra` | $8 / $40 | $80 | $128 |
| `claude-opus-5-5` | $4 / $20 | $40 | $64 |
| `claude-sonnet-5-5` | $2 / $10 | $20 | $32 |
| `gemini-4-neon` | $3 / $15 | $30 | $48 |
| `gemini-3.7-flash` | $0.75 / $3.75 | $7.50 | $12 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $1 | $1.60 |

List prices were checked against the vendor pricing pages and Poixe's price feed on 2026-12-18; the batch column applies the advertised 50% discount to that usage. The last column is not a batch quote — it is what the same job bills synchronously on a relay at its standard 8.0 折. On this job, waiting a day saves about 37.5% against the relay price.

## Does a gateway do batch? Usually no

Poixe's documentation lists four text protocols (Chat Completions, Responses, Anthropic Messages, Gemini Content), extension endpoints for the model list and interrupted-response recovery, and system endpoints for tokens, channels and vendors. There is no batch endpoint in that index, and the docs are explicit that the gateway forwards natively and does not translate between protocols. Batch jobs therefore go to the vendor's own API with the vendor's own key.

A relay is for the opposite case: a request that has to answer now. Poixe bills every listed model at 8.0 折 (and the main endpoint carries a 120-second Cloudflare timeout), which is one more reason long asynchronous work belongs in a batch queue rather than a synchronous call. If you are not sure which side a workload belongs on, one question settles it: does a human or another service block on the answer? If yes, send it synchronously. If no, batch it.

## When not to use batch

- Streaming: results arrive as a file, not a stream. Claude rejects `stream: true` in a batch outright.
- Agent loops that need a tool result to pick the next step; 24 hours is not a turn.
- Deadlines shorter than the window: a batch that misses 24 hours expires and you keep only what finished.
- Inputs that blow the file caps (200 MB OpenAI, 256 MB Claude, 2 GB Gemini) — split them.

## Sources

- OpenAI — Batch API guide: https://developers.openai.com/api/docs/guides/batch
- OpenAI — API pricing: https://developers.openai.com/api/docs/pricing
- Anthropic — Batch processing: https://platform.claude.com/docs/en/build-with-claude/batch-processing
- Google — Gemini Batch API: https://ai.google.dev/gemini-api/docs/batch-api
- Poixe — Text protocol compatibility: https://docs.poixe.com/en/api-reference/introduction/protocols
- Poixe — Pricing docs: https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe — Model list and price snapshot: https://api.poixe.com/v1/models, https://poixe.com/pricing (both checked 2026-12-18 CST)
