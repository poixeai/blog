---
title: "Codex CLI stream disconnected before completion: what the retry 1/5 loop means and 7 fixes (December 2026)"
pubDatetime: 2026-12-25T09:25:00Z
modDatetime: 2026-12-25T09:25:00Z
description: "Codex CLI and the Codex app print \"stream disconnected before completion\" with retrying 1/5 to 5/5 — Transport error, websocket closed by server, or Request blocked. What each variant means, the four config keys that control retries and idle timeouts, and seven fixes tested against the December 2026 issues and a OpenAI-compatible relay."
tags: [codex, openai, troubleshooting, api-gateway, cli]
draft: false
ogImage: "../../../assets/images/blog/codex-stream-disconnected-before-completion-cover.png"
---

![GitHub issue openai/codex#3835 titled Stream disconnected before completion: Transport error, showing the retrying 1/5 to 5/5 loop](../../../assets/images/blog/codex-stream-disconnected-before-completion-cover.png)

*openai/codex issue #3835, the original "stream disconnected before completion: Transport error" report (screenshot 25 December 2026).*

A Codex turn dies mid-answer with a wall of amber text:

```
⚠️ stream error: stream disconnected before completion: Transport error: error decoding response body; retrying 1/5 in 181ms…
⚠️ stream error: stream disconnected before completion: Transport error: error decoding response body; retrying 2/5 in 368ms…
```

and after five attempts the turn is gone. It is one of the most common Codex failures that is not auth: a GitHub issue search for the phrase returned **814 results** in `openai/codex` on 25 December 2026, and the issue that started it all, [#3835](https://github.com/openai/codex/issues/3835), drew 92 comments before OpenAI closed it in November 2025. Here is what the loop means, which of the three variants you have, and what actually changes it.

## What "stream disconnected before completion" means

Codex talks to the model over a streaming connection (SSE, or a WebSocket on the Responses transport shown in recent reports). It expects the stream to end with a `response.completed` event. When the socket closes, the body fails to decode, or the server cuts the stream first, Codex does not fail immediately — it retries the request up to five times with exponential backoff (181 ms, 368 ms, 737 ms, 1.63 s, 3.23 s in the original report) and only then shows the error.

Nothing is wrong with your prompt. The retry budget is a client default, not a server limit, and it is configurable (see below). That is also why the error looks identical for a dead Wi-Fi adapter, a killed VPN tunnel, an overloaded endpoint and a server-side block.

## Three variants, three different causes

| Message | What it means | Recent reports (Dec 2026) |
|---|---|---|
| `Transport error: error decoding response body` | Connection died mid-stream — proxy, VPN, NAT, mobile jitter, idle socket | #3835 (original, 92 comments); #68442 "reconnecting and model discovery timeouts across multiple devices" |
| `websocket closed by server before response.completed` | Server closed the WebSocket before finishing — user reports it "on all gpt-6.3-astra requests" | #69627, opened 20 Dec 2026 (Windows, Pro 100) |
| `Request blocked.` | Server answered with a block rather than a transport failure; shows up on reasoning-heavy runs | #69490 (after a few minutes of work, no VPN), #69099 (twice in one proof session), #67815 ("84% of turns fail" in persistent mode on gpt-6.3-astra) |

The third variant is not network troubleshooting material — it belongs with [the invalid_prompt / safety-block reports](/blog/posts/en/codex-invalid-prompt-error/) and with capacity issues like #64618, where users saw server-directed 329–359-second retry delays. Fixes 1–5 below target the first two; fix 6 is the honest answer for "Request blocked".

![GitHub issue search in openai/codex for "stream disconnected before completion": 814 results, sorted by newest](../../../assets/images/blog/codex-stream-disconnected-before-completion-2.png)

*GitHub's issue search for the phrase reports 814 results in openai/codex; the newest are from 20 December 2026 (screenshot 25 December 2026).*

## The four config keys that control the retry loop

The official [config reference](https://developers.openai.com/codex/config-reference) lists them under `model_providers.<id>`:

| Key | Default | What it does |
|---|---|---|
| `stream_max_retries` | 5 | Retry count for SSE streaming interruptions — this is the "of 5" in the message |
| `request_max_retries` | 4 | Retry count for HTTP requests to the provider |
| `stream_idle_timeout_ms` | 300000 | Idle timeout for SSE streams, in milliseconds |
| `supports_websockets` | — | Whether the provider supports the Responses API WebSocket transport |

OpenAI's own Azure example in the [advanced config docs](https://developers.openai.com/codex/config-advanced) sets `request_max_retries = 4`, `stream_max_retries = 10` and `stream_idle_timeout_ms = 300000` alongside `wire_api = "responses"`.

## Seven fixes

**1. Update Codex CLI first.** The latest release is **0.180.0**, published 23 December 2026. The original #3835 report was filed on 0.38.0, and OpenAI closed it after fixing a batch of transport bugs — so a 2026 error with the same text is a different bug, not an unfixed old one.

**2. If you use a relay, set the retry and idle keys for that provider.** Codex falls back to the 5-minute SSE idle timeout even when your gateway drops silent streams much earlier. Telling Codex to retry sooner converts a 300-second hang into a 2-second retry:

```toml
model_provider = "poixe"

[model_providers.poixe]
name = "Poixe AI"
base_url = "https://api.poixe.com/v1"
env_key = "POIXE_API_KEY"
wire_api = "responses"
request_max_retries = 4
stream_max_retries = 10
stream_idle_timeout_ms = 120000
```

**3. Match the idle timeout to your provider's hard limit.** Poixe's primary endpoint sits behind Cloudflare, which enforces a **120-second** request timeout and returns an HTML page rather than JSON when it fires; long thinking turns should either keep `stream_idle_timeout_ms` under 120000 so Codex retries before Cloudflare cuts it, or move to the bare-metal secondaries `api-eu-central-1-dc8.poixe.com` / `dc15` (no CDN, roughly 600 seconds). If a turn billed you and then timed out, the [Recoveries API](/blog/posts/en/recoveries-api-recover-timed-out-response/) can fetch the finished response. The full endpoint list is in [Poixe's base URL docs](https://docs.poixe.com/en/api-reference/introduction/base-url).

**4. Keep the turn small.** Two December issues trace back to oversized turns: #68271 (automatic mid-turn compaction that never finished) and #67815 (persistent reasoning effort on gpt-6.3-astra failing 84% of turns). Lower reasoning effort, let `/compact` finish, or start a fresh session before a big refactor.

**5. Fix the network path, not the retry count.** In #3835 one user reproduced the failure only on third-party providers and stopped it by emitting a 3-second keep-alive ping inside the stream; another on 4G/5G patched Codex with a 40-second TCP keepalive and could no longer reproduce it — an OpenAI engineer replied that only `tcp_keepalive_interval` mattered, since the client does not use HTTP/2. In practice: try without VPN/proxy, prefer wired over mobile, and keep the machine awake — #68938 reports macOS idle sleep during a running turn even with `prevent_idle_sleep` set.

**6. For "Request blocked.", stop retrying.** That variant is the server refusing, not the socket dropping. Check `codex --version` and the model (gpt-6.3-astra dominates #67815/#69627), try another model such as a GPT-5.6 one, and report it with `/feedback` and the feedback ID — OpenAI's engineers ask for VPN status, context fullness, image inputs and the delay before the error.

**7. If nothing works, watch your own logs.** A relay gives you `Poixe-Request-Id` and `Poixe-Error-Source` headers, and a timeout there shows up as `<!DOCTYPE html>` in the body — the tell described in [Poixe API errors decoded](/blog/posts/en/poixe-api-errors-timeout-troubleshooting/). If you see HTML, the fix is the endpoint or the turn size, not Codex.

## What we checked

A `GET https://api.poixe.com/v1/models` on 25 December 2026 returned **188 model IDs**, including the GPT-6 and GPT-5.6 families Codex users are routing to relays. The retry keys above are the documented defaults, and the Claude Code analogue — a 10-second stream idle timeout that retries once — was raised in the same #3835 thread as a comparison, so check the same knobs if you switch CLIs.

## Sources

- openai/codex issue #3835, "Stream disconnected before completion: Transport error" (opened 2025-09-18, closed 2025-11-18; error text, keepalive findings): https://github.com/openai/codex/issues/3835
- openai/codex issue #69627, "websocket closed by server before response.completed" (2026-12-20): https://github.com/openai/codex/issues/69627
- openai/codex issue #69490, "Error 'stream disconnected before completion: Request blocked.'" (2026-12-20): https://github.com/openai/codex/issues/69490
- openai/codex issues #67815 (persistent mode, 84% of turns), #68271 (compaction), #68442 (reconnecting / discovery timeouts), #64618 (capacity retry delays), #68938 (idle sleep): https://github.com/openai/codex/issues/67815
- OpenAI Codex docs — Configuration Reference (retry and idle timeout keys, defaults): https://developers.openai.com/codex/config-reference
- OpenAI Codex docs — Advanced configuration (Azure provider example with retry keys): https://developers.openai.com/codex/config-advanced
- openai/codex latest release 0.180.0, published 2026-12-23: https://github.com/openai/codex/releases/latest
- Poixe docs — Base URL (120-second Cloudflare cap on the primary endpoint, bare-metal secondaries, backup domains): https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe docs — System errors and `Poixe-Error-Source` headers: https://docs.poixe.com/en/api-reference/introduction/errors/system
- Poixe AI — model list `GET https://api.poixe.com/v1/models` (188 IDs, checked 2026-12-25): https://poixe.com/pricing
