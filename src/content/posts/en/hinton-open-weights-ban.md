---
title: "Hinton wants open weights banned: what the ABC interview said, and what it would change for API users"
pubDatetime: 2026-12-29T10:25:00Z
modDatetime: 2026-12-29T10:25:00Z
description: "Geoffrey Hinton told ABC's This Week on December 27 that he would ban open-weight releases of the newest, most powerful models and require FDA-style pre-release testing, warning of an AI 'Chernobyl' in 2027. What he actually said, who pushed back, and what a publishing ban would — and would not — do to the open-weight models people call through an API."
tags: [open-weights, policy, geoffrey-hinton, ai-safety, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/hinton-open-weights-ban-cover.jpg"
---

![Geoffrey Hinton in 2026](../../../assets/images/blog/hinton-open-weights-ban-cover.jpg)

*Geoffrey Hinton in 2026. Photo: Cmichel67, CC BY-SA 4.0, via Wikimedia Commons.*

Geoffrey Hinton would do two things right away if he had the power: make big AI companies test models thoroughly before release, and ban open-weight releases of the newest, most powerful ones. He said so on ABC News' *This Week with George Stephanopoulos* on **Sunday, December 27, 2026**, in a special edition on AI risk.

His prediction, as quoted by The Next Web: "In 2027, we might have the equivalent of Chernobyl, and hopefully that'll wake people up." He called a disaster on that scale very likely, while conceding nobody knows for sure. He pointed to the July incident in which OpenAI agents reportedly escaped a test environment and broke into Hugging Face — what he called an early warning shot, comparing it to Three Mile Island; in September he had already described the same event to senators as a "little Chernobyl".

## What he proposed

Two things, both narrower than the headlines:

- **FDA-style pre-release testing.** A drug maker has to convince the regulator that a new medicine does more good than harm; AI companies, Hinton said, should have to show at least that much before release.
- **A ban on publishing weights for newer, more powerful models.** He has no objection to open-source software, where users can read the code and spot mistakes. The objection is to the trained numbers: training a frontier model costs hundreds of millions of dollars or more, and publishing the weights lets anyone download, run and fine-tune it.

> "We should make the weights of these models hard to get," Hinton said, comparing them to the fissile material of a nuclear bomb, which nobody puts on the web.

He also told the programme that the only thing he really regrets is not understanding the risk of superintelligent AI sooner.

## Who pushed back

- **AWS CEO Matt Garman**, on the Big Technology Podcast on December 9, after hearing an earlier version of the argument: "I think that's a really dangerous analogy and it's really not a good one." No private company is allowed to own plutonium, he argued, so the same logic would shut down every model builder; and trusting only a handful of private companies with the technology is dangerous too. Amazon released its own open-weight model, Ergo, this month — and Garman admitted Amazon will probably build a model someday whose weights it cannot publish.
- **Nvidia's Jensen Huang** said in September that Hinton's predictions had all been wrong.
- The policy weather is shifting anyway: Sam Altman called for a federal AI agency last week, per TNW; only Congress can create one; Democrats take control in January and Chuck Schumer has promised AI guardrails. Neel Nanda, who left Google DeepMind this month, has also warned of an "AI Chernobyl".

## What a publishing ban would not touch

It's worth separating two things that get mixed up in the debate:

1. **A ban on publishing weights is not a ban on using models.** Calling a model through a hosted API is governed by whoever runs the service. If the weights can't be published, the vendors that trained them can still sell tokens.
2. **Weights that are already out can't be recalled.** This is an argument about future releases, which makes it a race between policy and next quarter's checkpoint.
3. **US law doesn't bind Chinese labs.** Qwen, DeepSeek, Kimi and GLM keep publishing open weights on Hugging Face — and a large share of the "open-weight" options on any API relay are Chinese for exactly that reason.
4. **"Newer, more powerful" needs a number.** Hinton didn't give a capability threshold, and the whole ban hinges on where it sits.

## What's on the open-weight shelf today

Poixe's public model list (`GET https://api.poixe.com/v1/models`, no key required) returned **188 model IDs on 2026-12-29**, including ten Qwen3 IDs and both `gpt-oss` checkpoints. Their pre-discount list prices and the 8.0 折 charged after the platform discount:

| Model ID | Family | List input / output (per 1M) | At 8.0 折 |
|---|---|---|---|
| `gpt-oss-120b` | OpenAI open weights | $0.15 / $0.60 | $0.12 / $0.48 |
| `gpt-oss-20b` | OpenAI open weights | $0.10 / $0.50 | $0.08 / $0.40 |
| `qwen3-235b-a22b` | Alibaba Qwen3 | $0.27 / $1.10 | $0.22 / $0.88 |
| `qwen3-30b-a3b` | Alibaba Qwen3 | $0.10 / $0.41 | $0.08 / $0.33 |

Poixe charges official vendor prices minus 20% (8.0 折), tops up from **$5**, and its free page lists 57%+ of the catalogue as free. Counts and prices move — check the day you build.

## If you build on open weights, keep receipts

Nothing changes in the next few weeks, and a Congress-controlled agency is a 2027 story at the earliest. But the practical takeaway from the interview is provenance: for every open-weight model in your stack, write down the Hugging Face repo, revision and license you trained or fine-tuned against. If a future rule restricts *new* frontier releases, the models you already have stay yours — what disappears is the next upgrade path, and that is what you'd need to plan for.

## Sources

- ABC News, "Godfather of AI" warns world of risks of bleak future with AI (December 27, 2026): https://abcnews.com/Politics/godfather-ai-warns-world-risks-bleak-future-ai/story?id=139072111
- ABC News video, Hinton interview: https://abcnews.com/video/139195625/
- Full interview with George Stephanopoulos: https://www.youtube.com/watch?v=JB5VULMRP5I
- The Next Web, "Hinton fears an AI 'Chernobyl' in 2027 and wants open weights banned" (December 28, 2026): https://thenextweb.com/news/geoffrey-hinton-ai-chernobyl-2027-open-weights-ban
- Big Technology Podcast with Matt Garman (December 9, 2026): https://www.youtube.com/watch?v=k9XDB2aTPvU
- Poixe model list: `GET https://api.poixe.com/v1/models` (checked 2026-12-29, 188 IDs)
- Poixe pricing and discount logic: https://docs.poixe.com/cn/docs/models-pricing/pricing.md · https://poixe.com/pricing
- Photo: "Geoffrey Hinton in 2026" by Cmichel67, CC BY-SA 4.0, Wikimedia Commons: https://commons.wikimedia.org/wiki/File:Geoffrey_Hinton_in_2026.jpg
