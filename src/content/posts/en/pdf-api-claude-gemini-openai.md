---
title: "PDF API in 2026: how to send a PDF to Claude, Gemini and GPT through one API key (three formats, tested)"
pubDatetime: 2026-12-26T12:30:00Z
modDatetime: 2026-12-26T12:30:00Z
description: "One 23 KB test PDF, nine models, three request formats, one endpoint. Claude read it through the Anthropic document block, Gemini only through its native v1beta endpoint, GPT through the file content part, and DeepSeek said it cannot read PDFs. Measured tokens per page, cost per 100 pages, and the page limits each vendor publishes."
tags: [pdf, api-relay, claude, gemini, openai, multimodal]
draft: false
ogImage: "../../../assets/images/blog/pdf-api-claude-gemini-openai-cover.png"
---

![Claude Platform Docs, PDF support: request size 128 MB, 600 pages per request](../../../assets/images/blog/pdf-api-claude-gemini-openai-cover.png)

*Claude Platform Docs, "Check PDF requirements", checked December 26, 2026: 128 MB request, 600 pages (100 when the context window is under 1M), standard unencrypted PDF.*

Sending an image to an LLM API is a solved problem. Sending a **PDF** is not: every vendor invented a different content block for it, and through an aggregator the block either survives or dies with a 400. So I built a one-page PDF (23 KB, generated with headless Chromium's print-to-pdf), hid two facts inside it — a project codename and a budget number — and asked nine models the same question through `api.poixe.com`.

Only one vendor's documented format works everywhere it is supposed to. Here is what came back, what each vendor actually limits, and what a page of PDF costs you.

## The one-page test, in one table

The PDF said: *Project codename BLUE-HERON-7741, approved budget 4,820,000 yuan, delivery 2027-03-15, owner Meiping Zhou, seven warehouses added.* Question: "What is the project codename and the approved budget in this PDF?"

| Model | Route | HTTP | Answer | Prompt tokens |
|---|---|---|---|---|
| gpt-6.3-astra | chat, `file` part | 200 | correct | 31 |
| gpt-6.3-astra | responses, `input_file` | 200 | correct | 31 |
| gpt-6.2-sol | chat, `file` part | 200 | correct | 114 |
| gpt-5.4-mini | chat, `file` part | 200 | correct | 308 |
| claude-opus-5-6 | messages, `document` block | 200 | correct | 2,129 |
| claude-sonnet-5-6 | messages, `document` block | 200 | correct | 2,129 |
| claude-haiku-5-5 | messages, `document` block | 200 | correct | 1,725 |
| gemini-4-neon | `v1beta` `inline_data` | 200 | correct | 694 |
| gemini-3.8-flash | `v1beta` `inline_data` | 200 | correct | 541 |
| gemini-2.5-flash | `v1beta` `inline_data` | 200 | correct | 541 |
| gemini-4-neon | chat, `file` part | **400** | `Invalid content part type: file` | — |
| gemini-3.8-flash | chat, `file` part | **400** | same error | — |
| deepseek-v4-pro | chat, `file` part | 200 | "I can't read the PDF/image provided." | 109 |
| deepseek-v4-flash | chat, `file` part | **400** | `file must have a file_id or file_data` | — |
| qwen3-32b, kimi-k2.6 | chat, `file` part | **503** | heavy load, whole window | — |

Claude through the OpenAI-compatible endpoint also returned **503 model_overloaded** on every attempt at 20:05–20:35 CST, so the `document` block is the only Claude route I could verify today.

## Three formats, three snippets

**Claude — Anthropic Messages.** Base is `https://api.poixe.com` (no `/v1`) with `x-api-key` and `anthropic-version`. The PDF goes in a `document` content block:

```bash
curl -s https://api.poixe.com/v1/messages \
  -H "x-api-key: $POIXE_KEY" -H "anthropic-version: 2023-06-01" \
  -H "content-type: application/json" \
  -d '{"model":"claude-sonnet-5-6","max_tokens":300,"messages":[{"role":"user","content":[
        {"type":"document","source":{"type":"base64","media_type":"application/pdf","data":"'$B64'"},"title":"q4.pdf"},
        {"type":"text","text":"What is the project codename and the approved budget?"}]}]}'
```

**Gemini — native endpoint.** Base `https://api.poixe.com/v1beta/models/<id>:generateContent`, header `x-goog-api-key`, and the PDF as `inline_data`:

```bash
curl -s "https://api.poixe.com/v1beta/models/gemini-4-neon:generateContent" \
  -H "x-goog-api-key: $POIXE_KEY" -H "content-type: application/json" \
  -d '{"contents":[{"parts":[
        {"inline_data":{"mime_type":"application/pdf","data":"'$B64'"}},
        {"text":"What is the project codename and the approved budget?"}]}]}'
```

Sending `{"type":"file","file":{...}}` to Gemini on the OpenAI-compatible endpoint is rejected by Google's own API with `400 Invalid content part type: file`. It is not the relay dropping it.

**GPT — OpenAI file inputs.** Chat Completions takes a `file` content part, base64 only, **PDF only**. The Responses API takes `input_file` and also accepts text, Office and spreadsheet files:

```json
{"model":"gpt-6.3-astra","messages":[{"role":"user","content":[
  {"type":"file","file":{"filename":"q4.pdf","file_data":"data:application/pdf;base64,<...>"}},
  {"type":"text","text":"What is the project codename and the approved budget?"}]}]}
```

![OpenAI API docs, File inputs: Chat Completions accepts only PDF files as file content parts](../../../assets/images/blog/pdf-api-claude-gemini-openai-2.png)

*OpenAI's File inputs guide, checked December 26, 2026: `file_data` and `file_id` are PDF-only on Chat Completions, and `file_url` is not supported there at all.*

## The limits each vendor publishes

| | Request / file size | Pages per request | Notes |
|---|---|---|---|
| Claude (document block) | 128 MB request payload on the first-party API | 600, or 100 when the context window is under 1M tokens | Standard PDF, no passwords or encryption; pages are processed as images; Files API `file_id` for big or repeated PDFs |
| Gemini (inline / Files API) | 50 MB per file | 1,000 PDF pages; 2,000 for Office and OpenDocument | Files API: 2 GB per file, 20 GB per project, stored 48 h, free; pages render to 2-megapixel images (288 DPI) |
| GPT (Chat Completions `file`, Responses `input_file`) | Each file under 50 MB; 50 MB combined per request | No page count published | Chat Completions is PDF only; Responses adds `.docx`, `.xlsx`, `.txt`, code and more; `detail` auto/low/high on Responses only — `auto` is `high` for GPT-5.6 and later, `low` before that |

## What a page costs

Price per page, using the prompt tokens each model actually reported for this one-page PDF and Poixe's December 26 prices after the 0.8× level discount:

| Model | Tokens reported for 1 page | Input $/1M (20% off) | 1 page | 100 pages |
|---|---|---|---|---|
| claude-opus-5-6 | 2,129 | $3.20 | $0.0072 | $0.72 |
| claude-sonnet-5-6 | 2,129 | $1.60 | $0.0040 | $0.40 |
| claude-haiku-5-5 | 1,725 | $0.08 | $0.00015 | $0.015 |
| gemini-4-neon | 694 | $2.40 | $0.0019 | $0.19 |
| gemini-3.8-flash | 541 | $0.60 | $0.00041 | $0.041 |
| gemini-2.5-flash | 541 | $0.24 | $0.00017 | $0.017 |
| gpt-5.4-mini | 308 | $0.60 | $0.00025 | $0.025 |
| gpt-6.2-sol | 114 | $1.60 | $0.00033 | $0.033 |
| gpt-6.3-astra | 31 | $6.40 | $0.00049 | $0.049 |

Output tokens were 9 to 71 per answer and barely move the total. The Claude numbers track Anthropic's own example — its docs show a single-page PDF request landing at `input_tokens: 4500` with a longer prompt, and every page is an image, so ~2,000 tokens per page is the right mental model. Google's docs say a Gemini 3 or 4 page costs about 280 tokens at `low` resolution, 560 at `medium` (the default) and 1,120 at `high`, and a flat 258 for Gemini 2.5; my gemini-2.5-flash run reported 541 tokens for one page, roughly double the documented 258, so the relay or the renderer is probably feeding pages at a higher resolution.

## The trap: GPT's token meter does not include the PDF

The three GPT rows report 31, 114 and 308 input tokens for a request that unambiguously carried a PDF — and all three answered correctly. The Responses call even returned a cost breakdown: `input_tokens: 31`, `upstream_inference_cost: $0.000608`, which at $8 per million input and $40 per million output is exactly what 31 text tokens plus 9 output tokens cost. In other words, the meter reads as if the page were free.

Do not budget from that number. Either OpenAI is not charging these file tokens upstream yet, or the relay is not surfacing them — both can change without notice. If you are pushing thousands of PDFs a day, reconcile against your Poixe usage log (the dashboard keeps three days of request logs) instead of trusting `usage` in the response.

## What this means in practice

- **One key, three syntaxes.** A PDF pipeline on a relay needs three code paths, not one. Wrap them: Claude → `/v1/messages` `document`; Gemini → `/v1beta/...:generateContent` `inline_data`; GPT → `/v1/chat/completions` `file` (or `/v1/responses` `input_file`).
- **DeepSeek cannot do PDFs.** deepseek-v4-pro accepted the block and said "I can't read the PDF/image provided." deepseek-v4-flash returned a 400. Route documents away from DeepSeek.
- **Page count beats file size** for cost planning: 100 pages costs $0.40 on Sonnet 5.6, $0.19 on Gemini 4 Neon, $0.015 on Haiku 5.5 — cheap enough that "attach the whole report" is often the right call.
- **Watch the 503s.** Claude was unreachable through the OpenAI-style endpoint for half an hour; if your code has one PDF path for Claude, it has zero paths today. Keep a fallback model per family.

Poixe AI served **188 model IDs** on December 26, 2026, with an 8/10 level discount on most channels and top-ups from $5; the three protocols above are the ones documented at docs.poixe.com. Prices come from the public `price_v2` endpoint on the same day.

## Sources

- Claude Platform Docs, PDF support (checked 2026-12-26): https://platform.claude.com/docs/en/build-with-claude/pdf-support
- Gemini API docs, Document understanding — limits, page tokens, Files API (checked 2026-12-26): https://ai.google.dev/gemini-api/docs/document-processing
- Gemini API docs, Files API (20 GB per project, 2 GB per file, 48 h): https://ai.google.dev/gemini-api/docs/files
- OpenAI API docs, File inputs (Chat Completions PDF-only table, 50 MB limit, detail levels): https://developers.openai.com/api/docs/guides/file-inputs
- OpenAI Chat Completions reference, `file` content part: https://developers.openai.com/api/reference/resources/chat/subresources/completions/methods/create/
- DeepSeek API reference, Chat Completions: https://api-docs.deepseek.com/api/create-chat-completion
- Poixe AI pricing and docs (188 models, 8 折, $5 起充): https://poixe.com/pricing · https://docs.poixe.com/en
