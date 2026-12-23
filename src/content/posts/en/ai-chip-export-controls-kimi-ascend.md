---
title: "Export Controls Modernization Act passed 331-0: what the chip law means for AI API prices — and Kimi's Huawei Ascend claim"
pubDatetime: 2026-12-23T02:25:00Z
modDatetime: 2026-12-23T02:25:00Z
description: "On December 21, 2026 the House passed the Export Controls Modernization Act 331-0 after a unanimous Senate vote. A day later Kimi said K3.2 Flash is optimized for Huawei Ascend 950DT and T-Head Zhenwu M890. What the bill covers, what it does not, and what it means for token prices."
tags: [ai-chips, export-controls, api-pricing, kimi]
draft: false
ogImage: "../../../assets/images/blog/ai-chip-export-controls-cover.png"
---

![House Foreign Affairs press release: Chairman Mast applauds House passage of the Export Controls Modernization Act of 2026](../../../assets/images/blog/ai-chip-export-controls-cover.png)

*House Foreign Affairs press release, December 21, 2026: the package passed the House 331-0.*

The US Congress finished its chip work on December 20–21, 2026: the Senate passed the Export Controls Modernization Act of 2026 (S. 6088) without objection on Sunday, and the House approved it 331-0 on Monday under a suspension of the rules. The bill is on its way to President Trump's desk; no signing date has been reported. A day later, on December 22, China's Moonshot released Kimi K3.2 Flash and wrote in its launch blog that the model had been "adapted and optimized on a variety of chips (including Huawei Ascend 950DT and T-Head Zhenwu M890)".

Those two sentences are the same story from opposite ends. Here is what the law does, and what it does and does not mean for the money you spend on API tokens.

## What the bill covers

The House Foreign Affairs Committee's [press release](https://foreignaffairs.house.gov/news/press-releases/chairman-mast-applauds-house-passage-of-the-export-controls-modernization-act-of-2026) lists the provisions, which is the cleanest summary available:

- **AI OVERWATCH Act:** keeps the most advanced US AI chips, "like NVIDIA's Blackwell", out of China, and gives Congress oversight of advanced chip export licenses. It codifies strict security conditions and congressional review for NVIDIA H200-class chips going to arms-embargoed countries. Press reports describe the final language as a "presumption of denial" the Commerce Department can waive, not an outright ban, with at least 15 days' notice before a license is approved.
- **Remote Access Security Act:** codifies and strengthens the administration's restrictions on remote access to AI chips — the cloud route.
- **Chip Security Act:** requires security measures to stop advanced US AI chips from being smuggled to China, including location verification technology.
- **MATCH Act:** stops sales of chokepoint chipmaking equipment to China and pushes allies to match US controls; if allies do not align within 150 days, the administration is directed to impose aligned controls.
- **BLADE Act:** names foreign actors that steal American AI models and gives the president authority to sanction them.

![Provisions of the Export Controls Modernization Act of 2026](../../../assets/images/blog/ai-chip-export-controls-2.png)

*The provisions list from the same press release: OVERWATCH, Remote Access Security, Chip Security.*

The committee also notes that the package was stripped out of the defense authorization bill when NDAA talks broke down and passed as a standalone measure. If Trump signs it, large parts of the export control regime move from executive order into statute, which means Congress — not the White House — would have to change it later.

## Why a chip bill shows up in your API bill

Token prices are a software story only in the marketing. In practice the three inputs are accelerator supply, power, and utilization. The US rules aim at the first one: the top tier of NVIDIA hardware for China, and via MATCH the machines that print advanced dies. When access to the cheapest-per-token hardware tightens, three things typically happen downstream:

1. **Chinese labs train and serve on whatever they can get** — domestic accelerators, older export-legal GPUs, or chips routed through third countries at a premium. That raises the cost per token relative to a Blackwell cluster, or lowers the tokens per second, or both.
2. **Domestic accelerator software gets money and attention.** Every export round makes Ascend, Zhenwu and Cambricon worth optimizing for; Moonshot's blog line is a public statement that the optimization work is now part of the launch checklist.
3. **Cloud access becomes a licensing question.** The Remote Access Security Act matters for anyone renting compute from abroad, which is the part that touches the API-reseller economy directly.

It is also worth remembering that the current crop of very cheap Chinese models was launched *during* the export controls, not after them. Algorithmic efficiency did at least as much as hardware: Kimi K3.2 Flash costs $0.30 per million input tokens and $1.20 per million output tokens, and its sibling K3.1 Pro runs at $10 per million output — an eightfold gap in price for the same class of work.

## What Kimi actually claimed — and didn't

The [Kimi K3.2 Flash tech blog](https://www.kimi.ai/blog/kimi-k3-2-flash) says the model "has been adapted and optimized on a variety of chips (including Huawei Ascend 950DT and T-Head Zhenwu M890) to fully leverage their compute capacities to generate tokens". Press coverage went further: Euronews reported that the model can run on Chinese-made processors "with no drop in quality".

Read the two side by side and the gap is obvious. Moonshot's own wording is about adaptation and optimization; the "no quality drop" framing is a press paraphrase. Neither the blog nor the coverage publishes throughput, latency, or cost per token on Ascend versus NVIDIA. And there is a practical detail: as of December 23 there is still no `kimi-k3.2-flash` entry on the Kimi API platform — Moonshot said the API and open weights are coming "in the coming weeks". So the chip claim cannot be tested by outsiders yet.

One more thing that complicates the "cheap" story: per-task cost is not per-token price. Artificial Analysis measured K3.2 Flash at about 277,000 output tokens per task, roughly 3.4 times what K3.1 Pro consumes, which cuts the effective saving from about 8x to about 2.4x.

## The counterarguments worth keeping

- **A presumption of denial is not a ban.** The Commerce Department can waive it, and the H200 class is explicitly licensed rather than prohibited. Enforcement, not text, decides the outcome.
- **Domestic chips have their own bottleneck.** High-bandwidth memory supply, yield and toolchain maturity are the constraints Chinese accelerator makers talk about themselves; a model "optimized for Ascend" does not mean infinite Ascend capacity.
- **Allies matter more than the US vote count.** MATCH's 150-day clock points at the Netherlands and Japan. If ASML servicing rules tighten, the fabs making Chinese AI chips feel it before cloud customers do.
- **Prices can fall for other reasons.** Competition between DeepSeek, Kimi, Qwen, GLM and MiniMax has been the bigger driver of price cuts in 2026 than any single export decision.

## What you can buy today

Nothing in this bill changes the price of a token on an OpenAI-compatible endpoint this week. On Poixe AI (December 23, 2026, 188 model IDs, 8.0折 on list prices):

| Domestic model on Poixe | List input / output (per 1M) | After 8.0折 |
| --- | --- | --- |
| DeepSeek V4 Flash | $0.2985 / $1.1940 | $0.2388 / $0.9552 |
| DeepSeek V4 Pro | $1.3433 / $4.0299 | $1.0746 / $3.2239 |
| Kimi K2.7 Code | $0.96 / $3.97 | $0.768 / $3.176 |
| Kimi K3 | $2.94 / $14.71 | $2.352 / $11.768 |
| Qwen3 Coder 480B | $0.82 / $3.28 | $0.656 / $2.624 |
| Doubao Seed 1.6 | $0.11 / $1.10 | $0.088 / $0.880 |

Base URL is `https://api.poixe.com/v1` and the balance starts at $5. If you need Claude or Gemini, those are also served natively — Anthropic Messages at `https://api.poixe.com` without the `/v1`.

## What to watch

Three dates and one entry: whether Trump signs S. 6088 (no date announced as of December 22); the 150-day clock in the MATCH Act for allied equipment controls; and `kimi-k3.2-flash` appearing in the Kimi API and on gateway model lists. When it does, the interesting number won't be the headline $0.30/$1.20 — it will be tokens per task and whether the Ascend claim survives an independent benchmark.

## Sources

- [House Foreign Affairs Committee: Chairman Mast applauds House passage of the Export Controls Modernization Act of 2026 (Dec 21, 2026)](https://foreignaffairs.house.gov/news/press-releases/chairman-mast-applauds-house-passage-of-the-export-controls-modernization-act-of-2026)
- [House Foreign Affairs Committee: Senate passage release (Dec 20, 2026)](https://foreignaffairs.house.gov/news/press-releases/chairman-mast-applauds-senate-passage-of-landmark-chip-export-control-legislation)
- [CNBC: House passes AI export control bills, sending them to Trump (Dec 21, 2026)](https://www.cnbc.com/2026/12/21/house-ai-chip-export-control-nvidia.html)
- [Kimi: Kimi K3.2 Flash tech blog (Dec 22, 2026)](https://www.kimi.ai/blog/kimi-k3-2-flash)
- [Euronews via Yahoo: China's Moonshot unveils AI model built for homegrown chips (Dec 22, 2026)](https://news.yahoo.com/chinas-moonshot-unveils-ai-model-081556758.html)
- [Kimi K3.2 Flash cost per task](/blog/posts/en/kimi-k3-2-flash-cost-per-task/)
- [Poixe AI pricing](https://poixe.com/pricing)
