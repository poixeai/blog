---
title: "DeepSeek API safety_check: input and output moderation on by default, the 400 Content Exists Risk error and refusal signals (December 2026)"
pubDatetime: 2026-12-30T09:15:00Z
modDatetime: 2026-12-30T09:15:00Z
description: "DeepSeek's Model Content Safety guide documents safety_check.level — low is the default and the same as omitting it, high is stricter for public-facing products. Blocked input returns 400 Content Exists Risk, a finished answer can still end in a refusal, and safety_tokens are billed at the output rate."
tags: [deepseek, api, content-moderation, api-gateway, troubleshooting]
draft: false
ogImage: "../../../assets/images/blog/deepseek-api-safety-check-cover.png"
---

![DeepSeek API Docs, Model Content Safety guide showing the low and high moderation levels](../../../assets/images/blog/deepseek-api-safety-check-cover.png)

*DeepSeek API Docs' Model Content Safety page, marked NEW in the sidebar (captured 2026-12-30).*

DeepSeek's API documentation has a new page under API Guides: **Model Content Safety**, flagged NEW in the sidebar. The Change Log's latest entry is still 2026-12-25 (image search), so nothing announces the page there — you only find it if you open it.

The sentence that matters is the first one: "The API includes built-in content moderation for model input and output, and you can adjust the moderation level with `safety_check`." So a client that never sends `safety_check` is already running moderation on the way in and on the way out.

## safety_check: two levels, `low` is the default

| `level` | What DeepSeek's docs say |
|---|---|
| `low` | "The default content moderation of the API for input and output" |
| `high` | "Stricter content moderation for input and output, for scenarios where you offer a product or service to the public" |

Omitting the object is the same as `low`. There is no "off" value and no separate input-only or output-only switch.

```bash
curl https://api.deepseek.com/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer ${DEEPSEEK_API_KEY}" \
  -d '{
    "model": "deepseek-flash",
    "safety_check": {"level": "high"},
    "messages": [{"role": "user", "content": "Hello"}]
  }'
```

The same parameter is documented for all three surfaces DeepSeek exposes: `/chat/completions`, `/responses`, and `/anthropic/v1/messages`. The model name in every example is `deepseek-flash`.

## Two failure modes: 400, or a refusal after the answer

**Blocked before generation.** "The request is blocked and returns `400 Content Exists Risk`." That message is not in the Error Codes table (checked 2026-12-30: 400 is listed only as "Invalid Format"), so code that maps documented status codes to fixes will not recognise it. Log the raw body.

**Answered, then reviewed.** The request returns normally, the model finishes, and DeepSeek may still review the complete output while the connection stays open. If it fails, the response ends with a refusal. The docs are blunt about what that means for streaming: "Thinking, text or tool calls that have already been streamed cannot be withdrawn, so when a response ends with a refusal, remove the displayed answer and show your refusal message."

![DeepSeek API Docs, Handle Refusals section with the 400 Content Exists Risk line and the Messages protocol example](../../../assets/images/blog/deepseek-api-safety-check-2.png)

*The Handle Refusals section of the same page: one blocked path, one post-generation refusal path (captured 2026-12-30).*

A refused response looks different on each protocol:

| Protocol | What you get |
|---|---|
| Chat Completions | `finish_reason` is `content_filter`, `message.content` is an empty string |
| Responses | `status` is `incomplete`, `incomplete_details.reason` is `content_filter`, `output` is empty |
| Anthropic Messages | `stop_reason` is `refusal`, `stop_details.type` is `refusal`; non-streaming `content` is one empty text block, streaming the same fields arrive in the `delta` of `message_delta` |

Clients that check `stop_reason == "end_turn"` will hit an enum they never handled; clients that treat an empty string as a valid answer will write it to disk.

## Billing: safety_tokens are output tokens

The safety review's own tokens are billed at the output rate, counted inside output tokens and reported separately: `usage.completion_tokens_details.safety_tokens` on Chat Completions, `usage.output_tokens_details.safety_tokens` on Messages and Responses. Tokens spent before a refusal are billed as usual. Do not add `safety_tokens` on top of output tokens — it is a subset.

## If you call DeepSeek through a relay

Poixe AI's `/v1/models` lists `deepseek-flash`, `deepseek-v4-flash` and `deepseek-v4-pro` among 188 IDs (checked 2026-12-30). Its docs index (`docs.poixe.com/llms.txt`) has no `safety_check` reference, so treat the parameter as DeepSeek-native until you test it through the relay — undocumented fields are sometimes dropped without an error. The refusal signals are worth handling either way, because a relay plus upstream moderation can hand your client a 200 with an empty answer.

On price, Poixe sells `deepseek-v4-flash` at $0.2388 in / $0.9552 out per million tokens (list $0.2985 / $1.194 with the 0.8 multiplier), flat across the day, while DeepSeek direct is $0.30 / $1.20 at peak and half that off-peak.

## One line worth reading twice

The compliance paragraph says the built-in moderation "does not relieve you of your obligations as a service provider, including content safety review, large model registration and AI labeling" under the DeepSeek Open Platform Terms of Service. If you wrap the model in a public product, `high` exists for exactly that case — and DeepSeek is saying the responsibility stays with you.

## Sources

- DeepSeek — Model Content Safety: https://api-docs.deepseek.com/guides/safety/
- DeepSeek — Models & Pricing: https://api-docs.deepseek.com/quick_start/pricing/
- DeepSeek — Error Codes: https://api-docs.deepseek.com/quick_start/error_codes/
- DeepSeek — Change Log: https://api-docs.deepseek.com/updates/
- Poixe AI — docs index: https://docs.poixe.com/llms.txt · prices: https://poixe.com/pricing
- Model list: https://api.poixe.com/v1/models (188 IDs, 2026-12-30)
