---
title: "One red square, three sizes, 188 models: 55 of 60 say Red, and the same image costs 19 to 25,519 prompt tokens (December 2026)"
pubDatetime: 2026-12-27T00:16:00Z
modDatetime: 2026-12-27T00:16:00Z
description: "A solid-red PNG at 128, 512 and 1024 px, sent to every Poixe AI model that would answer: 55 of 60 got the color right, 5 did not, and the image counted as 19 prompt tokens on one model and 8,518 on gpt-4o-mini. Real usage numbers, the OpenAI tile/patch rules that explain them, and why detail:low changes nothing on GPT-5.6/6.x."
tags: [api-gateway, api-tips, api-pricing, openai]
draft: false
ogImage: "../../../assets/images/blog/image-input-token-cost-relay-test-cover.png"
---

![OpenAI docs: Tile-based image tokenization table](../../../assets/images/blog/image-input-token-cost-relay-test-cover.png)

*Screenshot: developers.openai.com "Images and vision", the tile-based token table — `gpt-4o-mini` is 2,833 base tokens plus 5,667 per tile.*

Every chat client has a toggle called "vision" or "image input", and every relay has a list of models that supposedly have it. I wanted the actual numbers, so on **December 27, 2026 (08:05–08:35 CST)** I sent one solid-red PNG at three sizes to every model ID in `/v1/models` that would answer, and read `usage.prompt_tokens` from the response.

## The test

- Endpoint: `POST https://api.poixe.com/v1/chat/completions`, OpenAI content array, image as a `data:image/png;base64,…` URL.
- Images: the same flat red square at **128×128, 512×512 and 1024×1024**, generated locally (no photos, no text in the image).
- Prompt: `"What color is this image? Answer with one word."` with `max_tokens` / `max_completion_tokens` at 80–200.
- Baseline: the same prompt with **no image** on seven models, to see what they say when there is nothing to look at.

![The exact 128×128 PNG used in the test](../../../assets/images/blog/image-input-token-cost-relay-test-2.png)

*The test image. Yes, it is just a red square — that is the point: nothing to OCR, nothing to describe.*

## Who actually saw the red square

Of the 188 IDs, **60 answered 200**, 106 returned `503 model_overloaded` (see caveats), and 22 were rejected with a 400. Of the 60 answers, **55 said Red** (in every casing: `Red`, `red`, `Red.`).

The five that did not:

| Model | Answer | Prompt tokens |
| :--- | :--- | ---: |
| `qwen-plus` | "I can't view or analyze images. Please describe the image…" | 19 |
| `qwen-plus-latest` | same text | 19 |
| `qwen-max` | "Unknown" | 19 |
| `qwen-plus-2025-04-28` | "Black" | 23 |
| `deepseek-v4-pro` | "Unknown" | 99 |

Two things stand out. The relay does not pre-check image support on the Chat Completions format: text-only Qwen models returned 200 and simply refused in prose, and the prompt-token count (19) is byte-for-byte what the same prompt costs with no image — the attachment was dropped, not rejected. And DeepSeek is not consistent with itself: `deepseek-v4-flash` said Red and billed 225 prompt tokens for the picture, while `deepseek-v4-pro` said "Unknown".

### "It said Red" is not proof

Without any image at all, the same prompt still gets confident color words: `gpt-5.2` answered "Green", `gemini-3.8-flash` answered "Blue", `gpt-5.6-sol`, `gpt-6.3-astra` and `deepseek-v4-flash` answered "Unknown", `gpt-4o-mini` said it can't view images, and `gemini-4-neon` returned an empty string after burning 100 completion tokens. If you are building a vision feature, test with an image the model cannot guess — a red square is not that test.

## What one image costs in prompt tokens

Same file, three sizes, prompt tokens as reported by the API (the ~17 text tokens are included):

| Model | 128×128 | 512×512 | 1024×1024 | Cost of the 1024px call at 8.0 折 |
| :--- | ---: | ---: | ---: | ---: |
| `gpt-4o-mini` | 8,518 | 8,518 | **25,519** | $0.0031 |
| `gpt-4o` | 273 | 273 | 783 | $0.0016 |
| `gpt-5.2` | 36 | 324 | 1,245 | $0.0017 |
| `gpt-6.3-astra` | 37 | 325 | 1,246 | $0.0080 |
| `gemini-3.8-flash` | 1,101 | 1,101 | 1,101 | $0.0007 |
| `gemini-4-neon` | 1,136 | 1,136 | 1,136 | $0.0027 |
| `deepseek-v4-flash` | 225 | 225 | 693 | $0.0002 |

At 1024px the spread between the cheapest and the most token-hungry model is **23×** (1,101 vs 25,519 prompt tokens). The cheapest bill is not the cheapest model: `gemini-3.8-flash` costs $0.0007 for that call, less than `gpt-5.2` at $0.0017, because its flat image count is cheap per token. `deepseek-v4-flash` is cheapest of the seven at $0.0002.

## Why the numbers look like that

These are not relay quirks. They follow OpenAI's published rules exactly:

- **Tile-based models** (gpt-4o, gpt-4.1: base 85 + 170 per 512px tile; gpt-4o-mini: base 2,833 + 5,667 per tile; gpt-5/5.1: base 70 + 140). A 128px image fits in one tile, so `gpt-4o-mini` = 2,833 + 5,667 = 8,500 image tokens (+18 text = 8,518 ✓). At 1024px it needs four tiles: 2,833 + 4×5,667 = 25,501 (+18 = 25,519 ✓). `gpt-4o` follows the same arithmetic: 85 + 170 = 255 (273 with text) and 85 + 4×170 = 765 (783 ✓).
- **Patch-based models** (32×32 patches, ×1.2 for `gpt-6-astra`): 128px = 4×4 = 16 patches → ceil(19.2) = 20 tokens; 512px = 256 → 308; 1024px = 1,024 → 1,229. Measured: 36, 324, 1,245 total, i.e. 19 / 307 / 1,228 after text — inside the one-token rounding the docs warn about.
- **Gemini** is flat across all three sizes (1,101 and 1,136 for the two models tested), which makes it the predictable option when image size varies.
- **`detail: "low"` is not a universal discount.** It cut `gpt-4o` from 273 to 103 tokens and `gpt-4o-mini` from 8,518 to 2,851, but left `gpt-5.2` (36), `gpt-6.3-astra` (37) and `gemini-3.8-flash` (1,101) completely unchanged.

## The 400s worth knowing

| Error | Models | Meaning |
| :--- | :--- | :--- |
| `Model X is not allowed for provider default under relay format openai_completions` | 18 IDs: all Codex IDs, `gpt-5.5-pro`/`gpt-5.4-pro`, and every `nano-banana*` / `gemini-*-image*` ID | those models are not served on Chat Completions at all |
| `messages[0].content must be a string` | `gpt-oss-120b`, `gpt-oss-20b` | the whole message has to be a plain string |
| `Input error. Input should be a valid string: input.messages.0.content` | `qwen-long` | same, different wording |
| `Invalid content type. image_url is only supported by certain models.` | `o3-mini` | the only model that explicitly said "no vision" |

That last line is the exception. Everywhere else, an unsupported image is either silently ignored (Qwen) or accepted as if it worked.

## Caveats

- **106 of 188 IDs returned 503** during the test window (Grok, Kimi, Doubao, most Qwen3, o-series, older GPT-4, and all Claude IDs on `/v1/chat/completions`). A retry two minutes later still got 106 × 503, so this is a snapshot, not a permanent ranking.
- Claude models do accept images on the Anthropic protocol: `claude-sonnet-4-6` via `POST /v1/messages` with an Anthropic `image` block answered "Red" in the same session. On `/v1/chat/completions` they were 503 every time.
- Costs are prompt-only, computed at Poixe's 8.0 折 discounted input price for the default provider (price pulled 2026-12-27). Output tokens are extra and model-specific.

## TL;DR

Same red square, same prompt: 19 prompt tokens on Qwen (image dropped), 36 on `gpt-5.2`, 225 on `deepseek-v4-flash`, 1,101 on `gemini-3.8-flash`, 8,518 on `gpt-4o-mini` — and 25,519 once it is 1024px. If you feed screenshots to a model on a relay, the per-image bill depends on the model's tokenization rules, not on how small you made the file. Make the screenshot smaller and `gpt-4o-mini` still charges 8,518 tokens; `gpt-6.3-astra` charges 37.

## Sources

- OpenAI — Images and vision, tile-based and patch-based token rules: https://developers.openai.com/api/docs/guides/images-vision
- Poixe Docs — OpenAI Chat Completions protocol: https://docs.poixe.com/en/api-reference/text-api/openai-completions/overview
- Poixe Docs — Model pricing (official price → discount → balance): https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe Docs — Anthropic Messages protocol (image blocks): https://docs.poixe.com/en/api-reference/text-api/anthropic-messages/overview
- Poixe Docs — Model overloaded (503): https://docs.poixe.com/en/api-reference/introduction/errors/common/model-overloaded
- Gemini API — Image understanding: https://ai.google.dev/gemini-api/docs/image-understanding
- Poixe AI pricing (8.0 折, $5 minimum top-up): https://poixe.com/pricing
