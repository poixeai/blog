---
title: "Claude Code's creator says we're in the 'software singularity': the numbers behind the claim (December 2026)"
pubDatetime: 2026-12-22T16:15:00Z
modDatetime: 2026-12-22T16:15:00Z
description: "Boris Cherny, who started Claude Code, published 'We are entering the software singularity' on 21 December 2026. He says a model can now work alone for 30 to 40 hours, Claude writes nearly 100% of Anthropic's merged code, and one engineer ships what 10 to 100 used to. We checked each number against Anthropic, Google and METR — and where the top of the range is his own estimate."
tags: [claude-code, anthropic, software-engineering, ai-agents, metr]
draft: false
ogImage: "../../../assets/images/blog/software-singularity-boris-cherny-cover.jpg"
---

![Anthropic's cover art for its 21 December 2026 research post: hands guiding thread on a textile machine beside a punch-card loom diagram](../../../assets/images/blog/software-singularity-boris-cherny-cover.jpg)

*The cover art Anthropic used for "How AI is changing AI research" (21 December 2026): hand weaving on the left, a punched-card loom mechanism on the right (anthropic.com).*

On **21 December 2026**, Boris Cherny — the engineer who started the Claude Code team at Anthropic — published an essay called [*We are entering the software singularity*](https://borischerny.com/ai/2026/12/21/software-singularity.html). The same day he and Katelyn Lesse sat for a three-hour interview on the Lex Fridman podcast. By 22 December the essay was the most forwarded developer post of the week, largely because of three numbers in it.

His definition is narrower than the usual singularity talk, and worth quoting exactly: "the point at which software becomes faster to build than to plan." It does not require machines smarter than people. It only requires that turning an idea into working software happens faster than a team can decide what to build next.

## The claims, and what independent data says

| Cherny's claim | Source behind it | Does it hold? |
|---|---|---|
| In February 2025 Claude wrote a low single-digit share of the code merged at Anthropic; 15 months later more than 80%; "today it's nearly 100%" | His essay; Anthropic's [21 December research post](https://www.anthropic.com/research/ai-changing-ai-research) puts it at **96.4% of merged changes on 30 November**, authored by internal agents | Holds. Anthropic says "almost all merged changes" |
| A model can now work alone for **30 to 40 hours**, up from about 50 minutes in March 2025 | [METR's March 2025 paper](https://arxiv.org/abs/2503.14499) (50 minutes, 50% time horizon) and [METR's Q4 update](https://metr.org/blog/2026-11-20-q4-2026-capability-update/) (Opus 5.5 at 39 hours) | Direction holds; the 95% confidence interval runs from 12 to 1,253 hours, and METR says its task suite is saturated |
| "At Google, AI's share of new code tripled to three-quarters" | Sundar Pichai's Cloud Next 2026 post; Alphabet's Q3 2024 call said "more than a quarter" | Holds for Google. Microsoft is lower: 20–30% in April 2025 (Nadella), 27.4% on a self-reported DX survey this year |
| One product engineer now ships the output of **10 to 100** engineers from a couple of years ago | Anthropic Institute: about 16× merged changes per author, about 9× output per person in the median AI research workstream; 150× on lines of code, which Anthropic itself calls an overstatement | The low end holds. Nothing published shows 100× except the lines-of-code count |
| "Shipped defects have decreased substantially" | No figure given. The [April postmortem](https://www.anthropic.com/engineering/april-23-postmortem) describes a bug live from 26 March to 10 April that got past human review, automated review, unit tests and dogfooding; Opus 4.6 missed it on replay, Opus 4.7 caught it | Unquantified |

The pattern is consistent: the structural claim is backed by the companies' own numbers, and the biggest multiple is the author's own estimate. A [line-by-line fact check by Sulat](https://news.sulat.com/2026/12/22/cherny-software-singularity/) reached the same conclusion.

![Anthropic chart: daily share of merged changes authored by internal agents, 0% in February 2026 to 96.4% on 30 November 2026](../../../assets/images/blog/software-singularity-boris-cherny-2.png)

*Share of merged changes authored by Anthropic's internal agents, from Anthropic's 21 December 2026 research post. The line starts at 0% in February and ends at 96.4% on 30 November.*

## The genuinely new part: roadmaps stopped

The most concrete change in the essay is not a metric, it is a habit. Cherny says the Claude Code team's first six-month roadmap took four to six months to complete, the next took two to three, the one after that a month — and then they gave up on long-term roadmapping. The team sets a goal, agrees on an approach, and sub-teams decide how to get there.

His explanation for that is the part API users will recognise: "most of the work it takes to build software is no longer the coding; rather, it is *articulating* what should be built." That matches Anthropic's own engineering write-up of rewriting the Messages API in Rust, which ended on the line "verification is the new bottleneck".

## Where humans still hold the pen

Anthropic's research post on the same day is the best counterweight to the headline. Its R&D Automation Index scores 542 workstreams from AL0 (no AI) to AL5 (fully autonomous). By late November:

- About **51%** of AI R&D work sat at AL4 — the human manages, AI drives the task — up from under 1% in February.
- **75%** of analysis and building tasks were at AL4 or above in October, but only **14%** of deciding tasks.
- Across workstreams, agents had the remit for **96%** of work and access for 66%, but authority for only **19%**.
- **No workstream reached AL5.** Anthropic also says the median researcher's spend on agents grew roughly 100× during 2026 (60× to 350× depending on pricing assumptions for internal models).

So: the code is written by agents, and a human still chooses what ships. Cherny says the same thing in his own limits — large infrastructure migrations still take many months, coordination with non-engineering teams still stalls work, and steering the model correctly is something he "struggles with".

## The counter-evidence is also real

The weakest claim in the essay is the productivity multiplier, and the best evidence against it is METR's. In its 2025 randomised trial, experienced open-source developers were **19% slower** with AI assistance. Its February 2026 update found returning developers took about 18% less time, but the confidence interval runs from 38% less to 9% more, and new developers showed no gain. Anthropic's own measurements land at 8–16×, which supports the bottom of Cherny's 10–100 range and none of its top.

## What this changes if you pay for tokens

The practical consequence of 96.4% agent-written code is that review volume grows with it. Whether you review with a hosted tool or with your own API key is now a line item — we put the December prices and the per-review arithmetic in a separate post: [AI code review pricing in 2026](/blog/posts/en/ai-code-review-pricing-2026/).

If you want to run Claude Code and its `/security-review` command against your own key, [Poixe AI](https://poixe.com/pricing) serves the Anthropic Messages endpoint at `https://api.poixe.com` (no `/v1`) and the OpenAI-compatible one at `https://api.poixe.com/v1`. At the 22 December 2026 price list, Claude Sonnet 5.6 is $1.60 per million input and $8 output, Opus 5.6 is $3.20 / $16 — 20% below list, $5 minimum top-up.

## Sources

- Boris Cherny, "We are entering the software singularity" (21 Dec 2026): https://borischerny.com/ai/2026/12/21/software-singularity.html
- Lex Fridman Podcast #507, Boris Cherny and Katelyn Lesse (21 Dec 2026): https://www.youtube.com/watch?v=Ghu6Od2nCuA · transcript: https://lexfridman.com/boris-cherny-katelyn-lesse-transcript
- Anthropic, "How AI is changing AI research" (21 Dec 2026): https://www.anthropic.com/research/ai-changing-ai-research
- Anthropic Institute, "Recursive self-improvement" report: https://www.anthropic.com/institute/recursive-self-improvement
- Anthropic Engineering, "April 23 postmortem": https://www.anthropic.com/engineering/april-23-postmortem
- Anthropic Research, "Migrating the API to Rust": https://www.anthropic.com/research/migrating-api-to-rust
- METR, "Measuring AI Ability to Complete Long Tasks" (Mar 2025): https://arxiv.org/abs/2503.14499
- METR, "Q4 2026 capability update" (20 Nov 2026): https://metr.org/blog/2026-11-20-q4-2026-capability-update/
- METR, developer productivity update (24 Feb 2026): https://metr.org/blog/2026-02-24-uplift-update
- Google, Sundar Pichai Cloud Next 2026 post: https://blog.google/innovation-and-ai/infrastructure-and-cloud/google-cloud/cloud-next-2026-sundar-pichai/
- DX, "AI-generated merged code holds steady at 30%": https://getdx.com/blog/ai-generated-merged-code-holds-steady-at-30
- Sulat, "Boris Cherny on the software singularity, checked against the data" (22 Dec 2026): https://news.sulat.com/2026/12/22/cherny-software-singularity/
- Poixe AI pricing and docs (API price snapshot 22 Dec 2026): https://poixe.com/pricing · https://docs.poixe.com
