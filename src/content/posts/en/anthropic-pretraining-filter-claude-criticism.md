---
title: "Anthropic filtered 'content that could turn Claude against Anthropic' out of Opus 5.6's pretraining data — what system card section 6.5.6 says, and the researcher's reply (December 2026)"
pubDatetime: 2026-12-22T23:05:00Z
modDatetime: 2026-12-22T23:05:00Z
description: "Page 149 of the 276-page Claude Opus 5.6 / Sonnet 5.6 system card lists 'Content that could turn Claude against Anthropic' as one of eight categories filtered from pretraining data, including some criticism of Anthropic's model-welfare positions. An Anthropic researcher replied on 22 December that the target was AI-generated text meant to sway future models, that the filters are imprecise, and that no experiment tests for a pro-Anthropic bias."
tags: [anthropic, claude, ai-safety, system-card]
draft: false
ogImage: "../../../assets/images/blog/anthropic-pretraining-filter-claude-criticism-cover.png"
---

![System card section 6.5.6, Pretraining data filtering, page 149](../../../assets/images/blog/anthropic-pretraining-filter-claude-criticism-cover.png)

*Claude Opus 5.6 and Sonnet 5.6 system card, section 6.5.6 "Pretraining data filtering", page 149 of 276, published 21 December 2026. Screenshot rendered from the official PDF.*

A single bullet on page 149 of Anthropic's new system card did the rounds on X this week. The Claude Opus 5.6 and Sonnet 5.6 system card, published on 21 December, lists the kinds of text Anthropic tried to remove from the models' pretraining data. The second item on the list is **"Content that could turn Claude against Anthropic."** The card defines it as content that frames "Anthropic's actions or Claude's relationship to Anthropic in negative, resentful, or adversarial terms," and adds that the filter "also removed some criticisms of Anthropic's positions and actions on model welfare."

Read literally, a filter like that could cover a lot of ordinary reporting about a company that argues in public about how it treats its models. Anthropic's account of what it was actually doing is narrower — and it came a day later, from a researcher on X rather than from the card.

## The eight categories, in Anthropic's own words

Section 6.5.6 ("Pretraining data filtering") says the filter was "an added layer of defense against misalignment" for Opus 5.6 and Sonnet 5.6. The main categories it tried to remove:

1. **AI transcripts** — AI transcripts that were in the pretraining data.
2. **Content that could turn Claude against Anthropic** — content about Anthropic or Claude that frames the company's actions, or Claude's relationship to it, in negative, resentful or adversarial terms; also some criticism of Anthropic's model-welfare positions and actions.
3. **Canary strings** — documents carrying a marker that says they must not be used for training.
4. **AI safety evaluations** — prompts, code and transcripts from AI safety and control evaluations.
5. **Backdoors and poison** — data designed to plant a behaviour or a false belief, including model-organism training data and synthetic documents about misaligned AIs.
6. **AI control and takeover threat models** — documents with substantial information about AI control and specific AI takeover scenarios.
7. **First-person AI text** — forums where AI agents talk to each other, and other first-person text written by AIs.
8. **Prompt injections and jailbreaks** — text that tries to steer a model away from what its user or developer intends.

![System card page 150: the rest of the list and the admission that the filters are imperfect](../../../assets/images/blog/anthropic-pretraining-filter-claude-criticism-2.png)

*Page 150: the last three categories, and the paragraph Anthropic uses to qualify all of them. Screenshot from the official PDF.*

## What the card itself concedes

The next paragraph is the part that rarely gets screenshotted: "Our filters are imperfect, so we expect that, in each category, they removed some documents we meant to keep and missed some we meant to remove. We have since revised our filtering policies, narrowing some categories and broadening or adding others." It does not say which categories were narrowed and which were widened.

The card's following section, 6.5.7, is a useful reminder that filtering is leaky in both directions. Anthropic says about **30%** of Opus 5.6's and Sonnet 5.6's answers on a set of constitution questions still relied on content that appears only in the January 2026 version of Claude's constitution, even after passages conflicting with the updated version were removed or masked (the figure was over 80% for earlier models). On section 6.6.1, the goal-guarding evaluation, Opus 5.6 "never considered" protecting its goals from modification during training, down from 3.7% of samples for an internal Model 4 — and the card says the data filtering may be part of the reason.

## The researcher's reply

On 22 December, Anthropic alignment researcher Samuel Marks answered the criticism on X. His account: the filter was aimed at **LLM-generated text written to influence how future models think**, not at human criticism. "Our intent is not to filter out human-written criticism of Anthropic," he wrote, adding that before filtering Anthropic found "some data that seems to have been generated by LLMs steered by humans to influence the views of future AIs trained on the data."

He also conceded errors:

- The filters "are not perfectly calibrated" and sometimes remove data Anthropic would ideally have kept, "in this 'AI propaganda' category as well as the other categories we list."
- Among the casualties: the main body of Anthropic's own 2024 **Alignment Faking** paper, excluded because it contained AI transcripts. Excerpts and discussion of the paper stayed in training, he said, and recent models still know its contents.
- On bias: he "wouldn't personally guess" that the filtering is likely to cause a pro-Anthropic bias by accident, "though we don't have experiments on hand right now that test this."

That last sentence is the thinnest part of the position. Anthropic published a research note earlier in December describing pretraining experiments with and without filters, so the setup for a bias test exists; nobody has published the result.

## Why this matters beyond a screenshot fight

Two things are true at once. Anthropic publishes far more detail about pretraining filters than most labs — eight named categories is unusual — and the category list is written broadly enough that its plain reading is that criticism of the company was filtered. Both the card and the researcher's reply leave the same questions open: how much text was removed in each category, how much of it was written by people, and whether models trained this way answer questions about Anthropic differently. No independent test has been published.

For people who use Claude through an API rather than reading system cards, the practical takeaway is modest but real:

- **The filter is a training-data policy, not an API change.** Model IDs, token prices and endpoints are unaffected. On Poixe AI, Claude models are billed at 8.0 折 (80% of Anthropic's USD list) with the same three protocol entry points — `https://api.poixe.com/v1` for OpenAI-compatible calls and `https://api.poixe.com` for Anthropic Messages.
- **Don't rely on a model's memory about its own maker.** If you need Claude to reason about Anthropic's positions, its constitution or a specific incident, paste the primary document into the prompt instead of asking what it "knows". Section 6.5.7's 30% number shows how much of the model's picture of Anthropic's own constitution is still the old version.
- **Safety and eval work gets caught in the same net.** AI safety evaluations, AI transcripts and first-person AI text are also on the list, which matters if your prompts or training pipelines touch that material.

## TL;DR

- The Opus 5.6 / Sonnet 5.6 system card (21 December 2026, 276 pages) lists eight categories filtered from pretraining data, including "Content that could turn Claude against Anthropic" and "some criticisms of Anthropic's positions and actions on model welfare" (§6.5.6, pp. 149–150).
- The card says the filters are imperfect and that the policies have since been revised, narrowing some categories and broadening others.
- Anthropic researcher Samuel Marks (22 December): the target was LLM-generated text meant to influence future models, not human criticism; the filters accidentally removed the body of the Alignment Faking paper; no experiment tests whether the filtering causes a pro-Anthropic bias.
- API behaviour and pricing are unchanged; the open question is whether models trained on filtered data answer questions about Anthropic differently.

## Sources

- [Claude Opus 5.6 and Sonnet 5.6 system card (PDF, 276 pages)](https://www.anthropic.com/document/claude-opus-5-6-sonnet-5-6-system-card) — §6.5.6 pp. 149–150, §6.5.7 p. 150, §6.6.1 p. 151 (published 21 December 2026; PDF downloaded and rendered 23 December 2026)
- [Samuel Marks (Anthropic) on X, 22 December 2026](https://x.com/saprmarks/status/2135199471374061858) — full reply on the filtering intent, the Alignment Faking paper and the missing bias experiment
- [The Decoder: Anthropic filters out select training data that could turn Claude against the company](https://the-decoder.com/anthropic-filters-out-select-training-data-that-could-turn-claude-against-the-company/) (22 December 2026)
- [Post-Cutoff: Reactions to Anthropic's pretraining filter](https://postcutoff.com/e/2026-12-22-anthropic-pretraining-filter-criticism-reactions-marks-response) (22 December 2026; tracks the screenshot's spread on X)
- [Anthropic: How AI is changing AI research](https://www.anthropic.com/research/ai-changing-ai-research) (21 December 2026, context on Anthropic's R&D automation and pacing)
- [Poixe AI model list](https://api.poixe.com/v1/models) (188 IDs, checked 23 December 2026) and [pricing](https://poixe.com/pricing)
