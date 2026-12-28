---
title: "EleutherAI expects to swap Claude for Gemini after Anthropic's pretraining blocks"
pubDatetime: 2026-12-29T00:30:00Z
modDatetime: 2026-12-29T00:30:00Z
description: "The Information reports EleutherAI will pilot a Gemini subscription in January and expects to replace the Claude plan it bought two months ago. What Claude Opus 5.6 no longer does, who else is leaving, and what this means if you call these models through an API."
tags: [anthropic, claude, google, gemini, ai-safety, news]
draft: false
ogImage: "../../../assets/images/blog/eleutherai-claude-to-gemini-cover.jpg"
---

![TNW illustration: a Claude chat window showing a safeguards notice after a model switch](../../../assets/images/blog/eleutherai-claude-to-gemini-cover.jpg)

*TNW's illustration for the report (credit: Brett Wharton on Unsplash).*

On December 28, 2026, The Information's Rocket Drew reported that **EleutherAI expects to replace Claude with Google's Gemini** and will pilot a Gemini subscription next month. The AI safety group trains its own models and maintains open-source training software. It bought Claude for the whole organisation only **two months ago**.

Executive director Stella Biderman called Anthropic's new limits on AI research "**the last nail in the coffin**". She told The Information she already had doubts about how well Claude helped with the group's work: "If there's unknown subtle errors in them, or they're kind of suboptimally designed, that could invalidate the scientific merit of the work that we're doing without our knowledge."

The switch has not happened yet — January is a trial, not a cutover — but it is the first organisation-level move reported since the policy landed.

## What Claude Opus 5.6 no longer does

Anthropic announced the change on **December 18** and executed it when **Claude Opus 5.6 shipped on December 21**. Per TNW's reading of the policy, the block covers research on **pretraining** — the first stage of building a language model — including training data, model design and scaling, for models of any size.

| Detail | Behaviour |
|---|---|
| What is blocked | LLM pretraining research: data, tokenizers, architectures, optimizers, scaling |
| Who is blocked | All users by default, not just researchers |
| What the user sees | A notice; in Anthropic's apps an older Claude model takes over the task |
| API callers | Must opt in to that fallback |
| Second change | Anthropic trains public models so they improve more slowly at this research — no notice, no prompt trigger |
| Anthropic's own models | Exempt |

Anthropic co-founder Sam McCandlish wrote in the December 18 post that "some legitimate research will be blocked, and sometimes some unrelated work, as well… we're working on making the blocks more accurate." Anthropic says the training changes limit what Claude **knows**, not how it behaves, and that an internal test of Fable 5.2 found the modified version at least as honest as the baseline. Critics read the exemption for Anthropic's own models as a way to hold back rivals.

## Others are not waiting for a trial

EleutherAI is the loudest case, not the only one:

- **Chenyan Xiong**, an associate professor at Carnegie Mellon University, "cancelled his group's Claude subscriptions on the day of the announcement", per TNW, and wrote on X: "Academia should not give up our traces to ANT anyway."
- **Martin Steinegger**, a professor at Seoul National University, told The Indian Express that Claude had become unreliable for his team's daily research. His group applied to Anthropic's biology-relaxation programme in September and is still waiting: "while Anthropic can freely use our tools to study viral proteins, we frequently cannot use theirs to do the same." His group is moving to open-weight models it can run itself.

TNW's caveat is worth keeping in mind: these cases do not establish how many researchers have left. There is no public tally. Anthropic has said it would rather start too strict and loosen later — and has not given a date for that.

## Moving to Gemini does not mean moving away from filters

Google has its own restrictions. On Sunday, December 27, it began stopping its latest Gemini models from helping people break widely used encryption — cryptanalysis safeguards on Gemini 4 Carbon and Neon, which we covered separately. TNW reports it found **no sign** that Google places limits on pretraining research the way Anthropic does. That, not a difference in filtering, is the reason an LLM-training group has a viable alternative.

## What this means if you call these models through an API

Two practical points, separate from the politics:

**1. A model string is now a procurement decision.** Both model families are on Poixe AI's catalog (models list read 2026-12-29), so switching providers is a config change, not a migration project:

| Model on Poixe AI | Official list price (in / out per 1M) | Poixe 8.0 折 |
|---|---|---|
| `claude-opus-5-6` | $4 / $20 | $3.20 / $16 |
| `gemini-4-carbon` | $4 / $20 | $3.20 / $16 |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12 |
| `gemini-4-hydrogen` | $1.50 / $7.50 | $1.20 / $6 |

Gemini 4 Carbon and Claude Opus 5.6 have the same list price; Neon is half the list price. Temperature, tool-calling and `max_tokens` behaviour differ, so the switch is not free in engineering time — the Gemini 4 empty-response issue is one example you have to test for.

**2. Know where the block surfaces.** If your app calls Claude for LLM-training research, the refusal arrives as a visible notice and a different model's answer. If you rely on automatic fallback, remember API callers have to opt in to it; if you prefer to decide yourself, picking a different model ID is the opt-in.

EleutherAI's trial next month is a single data point. What makes it stickier than one researcher's subscription is that it is a safety lab arguing the restriction makes its work less verifiable — and that it now has a financially comparable option one line of configuration away.

## Sources

- The Information, *Anthropic Alienates Safety Researchers with Latest Blocks* (Dec 28, 2026, Rocket Drew): https://www.theinformation.com/newsletters/ai-agenda/anthropic-alienates-safety-researchers-latest-blocks
- The Next Web, *EleutherAI expects to swap Claude for Gemini, The Information reports* (Dec 28, 2026): https://thenextweb.com/news/eleutherai-claude-gemini-anthropic-research-limits
- Anthropic, *Expanding our safeguards on AI research* (Dec 18, 2026): https://www.anthropic.com/news/expanding-safeguards-ai-research
- Poixe AI model list (2026-12-29): https://api.poixe.com/v1/models ; pricing: https://poixe.com/pricing
