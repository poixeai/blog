---
title: "GPT-5.6 Sol and Terra retired in ChatGPT and Codex on December 23: what replaces them, and why the API is unaffected"
pubDatetime: 2026-12-22T19:25:00Z
modDatetime: 2026-12-22T19:25:00Z
description: "OpenAI's 23 November notice takes effect 23 December 2026: GPT-5.6 Sol leaves ChatGPT Chat, Sol and Terra leave ChatGPT Work and Codex. Codex swaps old threads to GPT-6.2 Sol and GPT-6.1 Terra, Sol stays for Daybreak Blue, Terra for UAE residency, and Luna stays. The OpenAI API catalog still lists gpt-5.6-sol and gpt-5.6-terra — here is the migration map and the per-token bill."
tags: [openai, gpt-5-6-sol, gpt-5-6-terra, codex, model-retirement]
draft: false
ogImage: "../../../assets/images/blog/gpt-5-6-sol-terra-retirement-cover.png"
---

![ChatGPT and Codex changelog, 2 December 2026: 'Retiring GPT-5.6 Sol and Terra in Codex' with the mappings GPT-5.6 Sol → GPT-6.2 Sol and GPT-5.6 Terra → GPT-6.1 Terra](../../../assets/images/blog/gpt-5-6-sol-terra-retirement-cover.png)

*Screenshot: learn.chatgpt.com/docs/changelog (2 December 2026 entry), captured 23 December 2026.*

OpenAI's retirement date for the GPT-5.6 Sol and Terra models is today, **23 December 2026**. The notice went up in the Model Release Notes on 23 November, and the Codex changelog has been counting down since 2 December, when both models were pulled from the model picker for most users. If you still have a Codex thread or a `config.toml` that names `gpt-5.6-sol` or `gpt-5.6-terra`, here is exactly what changes, what replaces it, and the one part that does not change at all.

## What retires, where, and what replaces it

| Model | ChatGPT Chat | ChatGPT Work and Codex | OpenAI API | Replacement in Codex |
|---|---|---|---|---|
| GPT-5.6 Sol | Retiring 23 Dec 2026 | Retiring 23 Dec 2026 | Still listed (not in deprecations) | `gpt-6.2-sol` |
| GPT-5.6 Terra | Not selectable in Chat | Retiring 23 Dec 2026 | Still listed (not in deprecations) | `gpt-6.1-terra` |
| GPT-5.6 Luna | Not selectable in Chat | Stays | Still listed | none needed |

Two exceptions are written into OpenAI's notice. **GPT-5.6 Sol stays available after 23 December through Daybreak Blue** (the programme that also hosts GPT-6.2 Cyber), and **workspaces with UAE inference residency keep GPT-5.6 Terra for now**. GPT-5.6 Luna is not being retired in Work or Codex.

## What Codex actually does on the day

The changelog entry is specific: existing threads keep working, and "starting December 23, Codex will automatically switch models the next time you send a message in an affected thread." The switch is one-way and happens at your next message — there is no confirmation prompt and no way to keep the old model in that thread.

To avoid the surprise, edit your own config before the next send:

```toml
# ~/.codex/config.toml — was:
# model = "gpt-5.6-sol"

model = "gpt-6.2-sol"
```

And in scripts or shells that pin the model on the command line:

```bash
codex --model gpt-6.2-sol          # interactive
codex exec -m gpt-6.2-sol "review the current diff"
```

GPT-6.1 Terra needs Codex CLI 0.159.0 or later. Saved workspace defaults, managed configurations, custom agents and scheduled tasks that still reference `gpt-5.6-sol` or `gpt-5.6-terra` are worth grepping; the same advice OpenAI gave for the GPT-5.5 retirement in October.

## Why the API is not affected

OpenAI keeps two separate clocks, and its API documentation says so on the Deprecations page: "These lifecycle states describe a model's availability through the OpenAI API. A retirement notice that covers only ChatGPT or Codex doesn't set an API shutdown date."

![OpenAI API deprecations page, Overview: 'A retirement notice that covers only ChatGPT or Codex doesn't set an API shutdown date'](../../../assets/images/blog/gpt-5-6-sol-terra-retirement-2.png)

*Screenshot: developers.openai.com/api/docs/deprecations, captured 23 December 2026.*

Checked on 23 December, neither `gpt-5.6-sol` nor `gpt-5.6-terra` appears in the upcoming-deprecations table (which currently runs from `tts-1` in January 2027 through the GPT-4o/4.1 family, also January 2027). They appear in that table only as the *recommended replacement* for models retired back in April 2026. If you use an API key rather than a ChatGPT login, nothing about your requests changes today.

## What the replacements cost

Both replacements are cheaper per token than the models they replace, which is the good news inside the migration. Official list prices, and the same models on Poixe AI at 8.0 折 (snapshot 23 December 2026, `/v1/models` shows 188 IDs and still lists `gpt-5.6`, `gpt-5.6-sol`, `gpt-5.6-terra` and `gpt-5.6-luna`):

| Model | Official input / output per 1M | Poixe 8.0 折 input / output | 200K in + 10K out, official | 200K in + 10K out, Poixe |
|---|---|---|---|---|
| `gpt-5.6-sol` (retiring in ChatGPT/Codex) | $5 / $30 | $4.00 / $24.00 | $1.30 | $1.04 |
| `gpt-6.2-sol` (replacement) | $2 / $10 | $1.60 / $8.00 | $0.50 | $0.40 |
| `gpt-5.6-terra` (retiring in Work/Codex) | $2 / $12 | $1.60 / $9.60 | $0.52 | $0.42 |
| `gpt-6.1-terra` (replacement) | $1 / $5 | $0.80 / $4.00 | $0.25 | $0.20 |
| `gpt-5.6-luna` (stays) | $0.20 / $1.20 | $0.16 / $0.96 | $0.052 | $0.042 |
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 | $0.025 | $0.02 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 | $2.00 | $1.60 |

Per-token, Sol → GPT-6.2 Sol cuts the input price by 60% and output by 67%; Terra → GPT-6.1 Terra halves both. Cached input follows the same 0.8x on Poixe: $0.08 for GPT-6.2 Sol, $0.04 for GPT-6.1 Terra. On the 200K-in / 10K-out example above, the Codex default move from Sol to GPT-6.2 Sol takes a turn from $1.30 to $0.50 at list price.

## Where the migration bites

- **Old threads and pinned settings.** Anything that hard-codes `gpt-5.6-sol` or `gpt-5.6-terra` will either be silently switched (Codex) or start failing in clients that validate the model name against the picker. Grep `~/.codex/config.toml`, project `.codex/` folders, CI scripts and agents.
- **Effort settings do not carry over.** GPT-6.2 Sol and GPT-6.1 Terra have their own effort ranges; a prompt tuned for Sol at max effort is not automatically equivalent on the replacement. Re-run a couple of your real tasks before trusting the swap.
- **The API is a separate product.** A gateway or script on `gpt-5.6-sol` keeps working, and on Poixe it keeps costing $4.00/$24.00 per million — which is now 2.5x the price of the newer GPT-6.2 Sol. If you only kept Sol because your config said so, today is a cheap moment to compare.
- **Next dates on the API side:** the January 2027 retirements (GPT-4o and GPT-4.1 families on 14 Jan, TTS models on 6 Jan) are the next shutdowns actually printed in the deprecations table.

## Sources

- OpenAI Help Center, Model Release Notes (23 Nov 2026 retirement notice; 26 Oct 2026 GPT-6.1 Terra pricing; 9 Jul 2026 GPT-5.6 Sol launch): https://help.openai.com/en/articles/9624314-model-release-notes
- ChatGPT & Codex changelog, "Retiring GPT-5.6 Sol and Terra in Codex" (2 Dec 2026): https://learn.chatgpt.com/docs/changelog#codex-2026-12-02-gpt-56-retirement
- ChatGPT Learn, Models — GPT-5.6 Sol and Terra retirement; GPT-6.1 Terra requires Codex CLI 0.159.0: https://learn.chatgpt.com/docs/models
- OpenAI API docs, Deprecations (lifecycle note and upcoming list, read 23 Dec 2026): https://developers.openai.com/api/docs/deprecations
- Poixe AI model list and pricing feed (snapshot 23 Dec 2026): https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing
