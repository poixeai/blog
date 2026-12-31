---
title: "Page Assist custom OpenAI-compatible provider: base URL, model list and the “No model found” fix (Poixe AI setup, December 2026)"
pubDatetime: 2026-12-31T07:20:00Z
modDatetime: 2026-12-31T07:20:00Z
description: "Page Assist — 300K Chrome users, 8.4k GitHub stars, v1.5.98 — ships 37 preset providers and Poixe AI is not one of them. Pick Custom, set the base URL to https://api.poixe.com/v1, paste a token and tick model IDs. Here is the exact flow, why the /v1 suffix matters, what the “No model found” error really means, and the two Page Assist features Poixe cannot serve."
tags: [page-assist, openai-compatible, api-gateway, browser-extension]
draft: false
ogImage: "../../../assets/images/blog/page-assist-custom-openai-provider-cover.png"
---

![Page Assist repository on GitHub, December 31, 2026: 8.4k stars, MIT license, latest release v1.5.98](../../../assets/images/blog/page-assist-custom-openai-provider-cover.png)

*Page Assist's GitHub repository on December 31, 2026: 8,413 stars, MIT license, latest release v1.5.98 published December 27. Image: screenshot of github.com/n4ze3m/page-assist.*

Page Assist is a browser extension that puts an OpenAI-compatible chat model in a sidebar on any tab (Ctrl+Shift+Y) and in a full-page web UI (Ctrl+Shift+L). It started life as an Ollama front end — 300,000 users and a 4.4-star rating from 248 ratings on the Chrome Web Store, 8,413 GitHub stars, and a v1.5.98 release on December 27, 2026 — but the same screen accepts any hosted endpoint.

That is where Poixe AI users hit a small snag: the extension's docs list **37 preset providers**, from Ollama, LM Studio and llama.cpp to OpenAI, DeepSeek, OpenRouter, Moonshot, BigModel, MiniMax, TencentCloud, AlibabaCloud and Anthropic (Claude). Poixe isn't one of them, so the whole setup hangs on one dropdown choice: **Custom**.

![Page Assist docs listing its OpenAI-compatible providers: AIHubMix, LM Studio, Ollama, OpenAI, OpenRouter … Moonshot, Anthropic (Claude), BigModel](../../../assets/images/blog/page-assist-custom-openai-provider-2.png)

*The provider list in Page Assist's own docs, opened on December 31, 2026. It runs from AIHubMix to Protoface (37 presets) and does not include Poixe AI; the flow below uses the Custom entry at the bottom of that dropdown. Image: screenshot of the repository's docs/providers/openai.md.*

## The setup, field by field

| Step | Where | What to enter |
|---|---|---|
| 1 | Toolbar icon → Settings | — |
| 2 | **OpenAI Compatible API** tab | Click **Add Provider** |
| 3 | Provider dropdown | **Custom** |
| 4 | Provider Name | `Poixe AI` (any label) |
| 5 | Base URL | `https://api.poixe.com/v1` |
| 6 | API Key | a Poixe token |
| 7 | Save | the model list opens — tick the IDs you want |

The extension's own field help reads: *"The base URL of the OpenAI API provider. eg (http://localhost:1234/v1)"*. It appends `/chat/completions` itself, so the base must keep the `/v1` and must not include the rest of the path.

Those three spellings behave differently, and it takes one curl to see why:

| Base URL you type | What the extension requests | Result |
|---|---|---|
| `https://api.poixe.com/v1` | `/v1/chat/completions` | correct |
| `https://api.poixe.com` | `/chat/completions` | 404 |
| `https://api.poixe.com/v1/chat/completions` | `/v1/chat/completions/chat/completions` | 404 |

(`GET https://api.poixe.com/models` — no `/v1` — answered `404 page not found` on December 31, 2026.)

## Model IDs: 188 of them, fetched or typed

`GET https://api.poixe.com/v1/models` returned **188 model IDs on December 31, 2026**. Examples of the spellings you will see: `gpt-6.3-astra`, `claude-opus-5-6`, `claude-sonnet-5-6`, `gemini-4-carbon`, `gemini-helium`, `deepseek-v4-flash`, `qwen-plus`. Note that Claude and Gemini IDs use hyphens where the vendors use dots — `claude-sonnet-5-6`, not `claude-sonnet-5.6`.

After saving the provider, Page Assist opens its model picker and fills it from that endpoint. Tick two or three models rather than the whole list; the picker loads every ID, and a 188-row checkbox list is not a menu you want on every chat. If the fetch fails, **Add Custom Model** lets you type a Model ID and pick the provider by hand.

## What “No model found” actually means

The exact Page Assist string is:

> No model found. Make sure you have added correct provider with base URL and API key.

It blames the key, but on Poixe the key is almost never the problem. On December 31, 2026, `GET https://api.poixe.com/v1/models` returned **HTTP 200 with no key at all** — and also returned 200 with a deliberately invalid key. The model list is public, so Page Assist will happily populate it with a wrong or empty token. The error therefore points at the URL half of the sentence:

| Symptom | Real cause | Fix |
|---|---|---|
| “No model found…” and an empty picker | Base URL missing `/v1`, or a full `/chat/completions` path pasted in | Set `https://api.poixe.com/v1` |
| Picker fills up, first message returns `400 Incorrect API key provided.` | Token has a stray space, is deleted, or is not a Poixe token | Re-copy the token from the dashboard |
| Everything 401s with a token that used to work | Poixe's `403 Token locked due to a potential leak` flow | Create a new token |

To settle it outside the browser, run the same request the extension runs:

```bash
curl -sS https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_KEY" -H "Content-Type: application/json" \
  -d '{"model":"gpt-6.3-astra","messages":[{"role":"user","content":"hi"}],"max_tokens":5}'
```

`Incorrect API key provided.` with HTTP 400 means the endpoint is right and the token is wrong; a 404 means the path is wrong.

## CORS: the extension talks to Poixe directly

A browser extension sends its requests straight to the endpoint, not through a server, so CORS decides whether it works. Checked on December 31, 2026: a request to `https://api.poixe.com/v1/models` carrying `Origin: chrome-extension://jfgfiigpkhlkbnfnbobbkinehhfdhndo` (Page Assist's Chrome extension ID) came back with `access-control-allow-origin: chrome-extension://jfgfiigpkhlkbnfnbobbkinehhfdhndo` and `access-control-allow-methods: POST, OPTIONS, GET, PUT, DELETE`. The origin is echoed back, so the extension's requests are allowed — no local proxy or LiteLLM layer in between.

## Two features Poixe cannot serve

Page Assist has two side features that need model types Poixe does not list among its 188 IDs:

- **Knowledge Base (RAG).** Page Assist's docs are explicit: you must set an embedding model in **RAG Settings**, and they recommend `nomic-embed-text` — "Do not use text to text model for this." There is no embedding model in Poixe's December 31 list, so point the embeddings at a local Ollama instance and keep the chat model on Poixe.
- **Text-to-Speech.** Page Assist's TTS section is a separate OpenAI TTS provider with its own key, base URL and model name. Poixe's list contained no TTS or speech IDs on December 31 (it is a text and image gateway), so TTS needs another source.

## What a message costs

Poixe bills at 0.8× the vendors' list prices, with a $5 minimum top-up. For a Page Assist turn that sends 40,000 tokens of page text and gets 500 tokens back:

| Model | List price per 1M in/out | Poixe 0.8× | Cost of 40k in + 500 out |
|---|---|---|---|
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32 | $0.27 |
| `claude-sonnet-5-6` | $2 / $10 | $1.60 / $8 | $0.07 |

Page text is the expensive part of "chat with this page": a long documentation page is 20k–40k tokens on every message unless the conversation already cached it. Check Poixe's pricing page for the model you pick.

## Things that bite

- **Firefox private windows cannot save the provider** — the extension raises *"Page Assist can't save data … Firefox Private Mode does not support saving data to IndexedDB."* Add it from a normal window.
- The picker listing 188 models does not mean your key works, for the reason above.
- Everything you send — page text, questions — goes to whichever model you selected; Page Assist stores chats and settings in browser storage, not on a server.
- If you need to pin a version, use the dated IDs in the list (`qwen-plus-2025-04-28`, `gpt-5.4-pro-2026-03-05`) rather than the floating alias.

## Sources

- Page Assist, [repository](https://github.com/n4ze3m/page-assist) and [docs/providers/openai.md](https://github.com/n4ze3m/page-assist/blob/main/docs/providers/openai.md) (accessed 2026-12-31; 37 presets, Add Provider flow, Ollama/LM Studio note)
- Page Assist, [docs/features/knowledge-base.md](https://github.com/n4ze3m/page-assist/blob/main/docs/features/knowledge-base.md) (embedding model requirement, nomic-embed-text)
- Page Assist, [English locale strings](https://github.com/n4ze3m/page-assist/blob/main/src/assets/locale/en/openai.json) (base URL help text, "No model found" string)
- [Page Assist on the Chrome Web Store](https://chromewebstore.google.com/detail/page-assist/jfgfiigpkhlkbnfnbobbkinehhfdhndo) (300K users, 4.4 stars, 248 ratings, accessed 2026-12-31)
- GitHub API, [`repos/n4ze3m/page-assist`](https://api.github.com/repos/n4ze3m/page-assist) and [latest release](https://api.github.com/repos/n4ze3m/page-assist/releases/latest) (8,413 stars, MIT, v1.5.98 on 2026-12-27)
- Poixe AI, [`GET /v1/models`](https://api.poixe.com/v1/models) (188 IDs, 2026-12-31), [pricing](https://poixe.com/pricing), and the CORS/`Incorrect API key provided.` responses reproduced on 2026-12-31
