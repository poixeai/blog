---
title: "Kimi K3 was retired on December 18: what still works, and how to switch to Kimi K3.1 Pro"
pubDatetime: 2026-12-18T20:15:00Z
modDatetime: 2026-12-18T20:15:00Z
description: "Kimi retired K3 and K3-256K from the Kimi app and Kimi Code Plan at 20:00 Beijing time on December 18, 2026 — and GitHub Copilot dropped Kimi K3 the same day. Where kimi-k3 still answers, the K3.1 Pro model IDs and prices, and the exact switch steps."
tags: [kimi, kimi-k3, model-deprecation, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/kimi-k3-retired-december-18-cover.png"
---

![Hugging Face page for moonshotai/Kimi-K3.1-Pro, the open-weight successor to Kimi K3](../../../assets/images/blog/kimi-k3-retired-december-18-cover.png)

*The successor: `moonshotai/Kimi-K3.1-Pro` on Hugging Face, 2.8T params on the safetensors card, 1M-token context (screenshot, 2026-12-19).*

Kimi K3 — the 2.8-trillion-parameter, 1M-context flagship Moonshot launched at WAIC on July 16, 2026 — stopped serving on **December 18, 2026 at 20:00 Beijing time (12:00 UTC)**. That is five months after launch. Both model IDs, `k3` and `k3-256k`, were pulled from the Kimi app and from the Kimi Code Plan. Kimi Code's documentation had been carrying a yellow banner ("K3 与 K3 256K 即将下线") for about a week before the cutoff.

If you only read headlines, "Kimi K3 is gone" sounds like the API is gone too. It isn't — not everywhere. Here is what actually changed on December 18, where `kimi-k3` still answers, and the fastest path to K3.1 Pro.

![Kimi Code docs model page with the yellow notice that K3 and K3-256K are being retired](../../../assets/images/blog/kimi-k3-retired-december-18-2.png)

*Kimi Code docs, "模型配置", captured 2026-12-19: `k3` and `k3-256k` are being retired from the Kimi Code Plan in favour of `k3.1-pro`.*

## Which K3 is gone, and which still answers

| Surface | Kimi K3 status (checked 2026-12-19) | What to use instead |
|---|---|---|
| Kimi app | Removed December 18, 20:00 Beijing time | K3.1 Pro |
| Kimi Code Plan (Desktop, CLI, VS Code) | `k3` and `k3-256k` retired at the same time | `k3.1-pro`, `k3.1-pro-highspeed` |
| Kimi API platform (pay-as-you-go) | Still listed: `kimi-k3` at $3 / $15 per 1M tokens | `kimi-k3.1-pro` at $2 / $10 |
| GitHub Copilot | Deprecated December 18 across all Copilot experiences | Kimi K3.1 Pro (admins may need to enable it in model policies) |
| Poixe AI | `kimi-k3` still returned by `/v1/models` (185 models) | K3.1 Pro not listed yet |

Two things explain the confusion. First, the Kimi API platform is a separate pay-as-you-go product — Moonshot's pricing page explicitly separates it from Kimi membership and Kimi Code — and Chinese tech press reported that the developer platform had no K3 shutdown notice when the app and Kimi Code notices went out. Second, GitHub Copilot's deprecation landed the same day: its changelog lists Kimi K3 as deprecated on 2026-12-18 with Kimi K3.1 Pro as the suggested alternative (MAI-Code-1.1-Flash was dropped alongside it).

So if you call `kimi-k3` through a relay such as Poixe AI, nothing broke overnight. You may still want to move: K3.1 Pro is both newer and cheaper.

## Switching from `k3` to `k3.1-pro` in Kimi Code

The official clients each have their own switch, according to the Kimi Code docs:

- **Desktop:** pick the model in the model selector inside the input box. If K3.1 Pro isn't listed, restart the app or sign in again.
- **CLI:** type `/model` — no config edit needed. If the newest model is missing from the list, `/logout` and then `/login`.
- **VS Code extension:** choose it in the dropdown in the input bar; restart VS Code or reinstall the extension if it doesn't show up.

The model IDs in the Kimi Code Plan as of December 2026:

| Model ID | What it is | Notes |
|---|---|---|
| `k3.1-pro` | K3.1 Pro, 3T-class, 1M-token context, thinking only | 262,144 tokens on Plus/Moderato, 1,048,576 on Pro and above |
| `k3.1-pro-highspeed` | Same model, faster output | About 2–3× speed, about 2× consumption |
| `kimi-for-coding` | K2.8 Preview | Close to K3 with better thinking efficiency; where non-thinking requests get routed |
| `kimi-for-coding-highspeed` | K2.7 Code Highspeed | About 5–6× output speed, 3× consumption |
| `k3`, `k3-256k` | Retired December 18, 2026 | — |

Two gotchas from the same page. K3.1 Pro only runs in thinking mode (`reasoning_effort: low / high / max`, default `high`); requests that turn thinking off are rejected. And a mistyped model ID does not throw an error — it silently falls back to the non-thinking K2.8 Preview. If answers suddenly feel dumber after a config edit, check the model string first.

**Third-party tools:** the Kimi Code API speaks OpenAI (Responses and Chat Completions) and Anthropic Messages. Create the key in the Kimi Code console, then set the base URL:

| Protocol | China | Overseas |
|---|---|---|
| OpenAI (Responses / Chat Completions) | `https://api.kimi.com/coding/v1` | `https://api.kimi.ai/coding/v1` |
| Anthropic-compatible | `https://api.kimi.com/coding/` | `https://api.kimi.ai/coding/` |

Tools that support the Responses API should use the native Responses format, per the docs.

## What Kimi K3.1 Pro costs

![Kimi API Platform pricing page: K3 series table with kimi-k3.1-pro, highspeed and kimi-k3](../../../assets/images/blog/kimi-k3-retired-december-18-3.png)

*Kimi API Platform pricing, captured 2026-12-19: `kimi-k3.1-pro` at $2 / $10 per 1M tokens, `kimi-k3` at $3 / $15.*

| Kimi API, per 1M tokens | Input | Cached input | Output |
|---|---|---|---|
| `kimi-k3.1-pro` | $2.00 | $0.20 | $10.00 |
| `kimi-k3.1-pro-highspeed` | $4.00 | $0.20 | $20.00 |
| `kimi-k3` | $3.00 | $0.30 | $15.00 |

K3.1 Pro is roughly a third cheaper than K3 on input and output, and it is the 3T-class model Moonshot says was post-trained from K3 with large-scale reinforcement learning. All K3-series models keep the 1,048,576-token context window, prompt caching is automatic with a 5-minute default TTL, and batch inference for `kimi-k3.1-pro` and `kimi-k3` bills at 60% of standard.

Through Poixe AI, `kimi-k3` is still listed in `/v1/models` and billed at 80% of its $2.94 input / $0.29 cached / $14.71 output list — about **$2.35 in, $0.23 cached, $11.77 out** per million tokens, with a $5 minimum top-up. K3.1 Pro was not in Poixe's model list yet on December 19.

## The K2 clock is still running

One more deadline is already on Kimi's pricing page: the whole K2 series is scheduled to retire by the end of December 2026, and since October 31, 2026 K2 models are no longer available to newly registered API users. Existing users keep access until the cutover. If you have `kimi-k2.6` or `kimi-k2.7-code` in a config, the migration target is the same `k3.1-pro`.

## Why Kimi retired its flagship after five months

Moonshot is not the only lab replacing models on a weeks-long cadence, but K3's case is blunt: the 2.8T flagship is out, and the replacement costs less to run. K3.1 Pro swaps part of K3's full-attention layers for gated sparse attention to cut compute, and Chinese tech press reported that Kimi's first "Flash" model is on the way — a report, not an official announcement. Read it as a strategy shift from chasing the capability ceiling toward inference efficiency, which is the same direction DeepSeek's Flash line has pushed the market.

For API users the practical lesson is simple: stop hard-coding model IDs in prompts, docs and saved configs. They now have a shelf life measured in months.

## What to change today

- **Kimi Code Plan users:** switch to `k3.1-pro` via `/model` (CLI) or the selector, and update any pinned config that still says `k3`.
- **Kimi API users:** `kimi-k3` still answers, but `kimi-k3.1-pro` is cheaper per token and newer. Change the model string and re-test.
- **GitHub Copilot users:** if K3.1 Pro doesn't appear, an admin needs to enable it in Copilot model policies.
- **Relay users:** check `/v1/models` before pinning a model; on Poixe AI, `kimi-k3` is still served.

## Sources

- [Kimi Code docs — 模型配置](https://kimi.com/code/docs/kimi-code/models.html) (model IDs, K3/K3-256K retirement notice, `/model` switch, base URLs; checked 2026-12-19)
- [Kimi Code docs — 在 Codex 中使用](https://kimi.com/code/docs/third-party-tools/codex) (context limits by plan tier)
- [Kimi API Platform — Model Inference Pricing](https://platform.kimi.ai/docs/pricing) (K3 series prices, K2 retirement note, batch pricing; checked 2026-12-19)
- [Kimi API Platform — Kimi K3.1 Pro quickstart](https://platform.kimi.ai/docs/guide/kimi-k3-1-pro-quickstart)
- [GitHub Changelog — GitHub Copilot models deprecated on December 18, 2026](https://blog.github.com/changelog/2026-12-18-github-copilot-models-deprecated-on-december-18-2026)
- [Hugging Face — moonshotai/Kimi-K3.1-Pro](https://huggingface.co/moonshotai/Kimi-K3.1-Pro)
- [Tech星球 via 中国网财经 — Kimi K3退场、Flash接棒](https://finance.china.com/TMT/13004688/20261218/50059995.html); [新浪 — Kimi将于12月18日下架K3模型](https://finance.sina.com.cn/stock/estate/integration/2026-12-17/doc-inkekxiu6571687.shtml)
- [Poixe AI models](https://api.poixe.com/v1/models), [Poixe pricing](https://poixe.com/pricing) (checked 2026-12-18)
- Related on this blog: [Kimi K3 API pricing](/blog/posts/en/kimi-k3-api-pricing/), [API relay pricing ratios](/blog/posts/en/api-relay-pricing-ratios-2026/), [Poixe Base URL guide](/blog/posts/en/poixe-base-url-guide/)
