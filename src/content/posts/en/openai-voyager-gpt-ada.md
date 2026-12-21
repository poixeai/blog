---
title: "OpenAI Voyager and GPT-Ada: the unreleased model that designed a RISC-V CPU core, and what you can use today"
pubDatetime: 2026-12-21T14:25:00Z
modDatetime: 2026-12-21T14:25:00Z
description: "OpenAI launched Voyager on December 21, 2026, with GPT-Ada as its first gated model: a 64-bit out-of-order RISC-V core averaging 5.0x a reference core, 375,000+ lines of Rust in two days, GPU bills cut from $100M to $28M. What is verified, what is not public, and the public model you can call today."
tags: [openai, gpt-ada, voyager, gpt-6-3-astra, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/openai-voyager-gpt-ada-cover.jpg"
---

![OpenAI Voyager launch graphic](../../../assets/images/blog/openai-voyager-gpt-ada-cover.jpg)

*OpenAI's Voyager launch graphic. Image: OpenAI.*

On **December 21, 2026**, OpenAI introduced **Voyager**, a gated program that gives a small group of companies and research organizations early access to models it has not released to the public. The first model on offer is **GPT-Ada**, named after Ada Lovelace. ChatGPT subscribers do not get it, there is no public price, and there are no API docs. What OpenAI did publish is a long list of engineering results — and they are worth reading closely, because the baselines are not all the same.

## What Voyager and GPT-Ada are

Voyager builds on what OpenAI calls iterative deployment: partners get emerging capabilities, OpenAI studies what they do with them, and some of it is later folded into broadly available models. OpenAI says approved customers can use GPT-Ada in Codex, through the OpenAI API, and via partner platforms. To show what the model can do, it published results from its own use and from five partners that have already tested it: AMD, Epic Games, Shopify, Higgsfield and Diode Computers.

## The numbers OpenAI published

| What was tested | GPT-Ada's result | Baseline and how it was measured |
|---|---|---|
| 64-bit out-of-order RISC-V CPU core, written from a spec (RV64GC) | At maximum reasoning effort, 90% of designs met all three criteria — beat the reference core on every held-out workload, stay inside the area limit, execute the ISA — and averaged an estimated **5.0x** the reference core's throughput | GPT-6.3 Astra averaged 2.1x and GPT-6.2 Astra 1.6x on the same OpenAI-internal evaluation |
| GDPx chip-design benchmark (SemiAnalysis) | **37.1** | Claude Fable 5.2 scored 15.6, but OpenAI says Claude ran in Max reasoning mode while GPT-Ada and GPT-6.3 Astra used Persistent mode |
| GPU kernels for Kimi K3.1-Pro on GB300 NVL72 and MI355X | Agents could cut a **$100M hardware bill to as little as $28M** for the same traffic | Validated by SemiAnalysis; the saving depends on the target generation speed |
| jillclimb: a JavaScript engine in 100% safe Rust | ~70 agents at a time, 3,000 cumulative agent-hours in two days, **375,000+** non-empty lines of code and tests, >98% conformance on the engineer's tests | The engineer's prompts: 2,130 words across 88 messages for the engine; the repo is public at github.com/openai/jillclimb |
| Two games in two weeks (CRITTERZ Island, Bite Size Town) | ~600 destructible objects modeled; one character asset that normally takes an artist a week took **4 hours** | Built with GPT-Ada in Codex; Unreal Engine 5.9; both games are research previews |

Two more results in the post are credited to "a candidate model for Voyager," not to GPT-Ada by name: a **9.3%** cut in simulated drag for the Mazda CX-5, and a **14.5%** lower forecast error than prediction-market consensus on 824 ForecastBench questions drawn from rounds after the models' knowledge cutoffs. Read those as Voyager-program numbers, not GPT-Ada numbers. The same post also notes that a team of GPT-Ada agents raised GPT-6.3 Astra's throughput in Codex by more than 30% at comparable latency.

![Six stages of a character asset, from concept art to a rigged 3D model](../../../assets/images/blog/openai-voyager-gpt-ada-2.jpg)

*OpenAI's game-development post walks one character from concept art to a rigged 3D model; GPT-Ada built roughly 600 destructible objects for Bite Size Town. Image: OpenAI.*

## Where the claims stop

Almost everything above is OpenAI evaluating its own model; the exceptions are the two SemiAnalysis-checked items and partner quotes from AMD, Epic Games, Shopify and Diode. There is no third-party replication of the RISC-V or jillclimb results yet, and no price, availability date or system card details for the model beyond the safety summary: GPT-Ada meets the **Critical** threshold for cybersecurity and the **High** thresholds for biological, chemical and AI self-improvement risks under OpenAI's Preparedness Framework — the same levels OpenAI lists for GPT-6.3 Astra.

The launch also landed next to a harder story. Axios reported the same day that OpenAI and Anthropic have floated paid access to unreleased frontier models, with some talks involving nine-figure deals and some businesses describing the pitches as coercive — the concern being that a competitor can buy an edge you declined to pay for. OpenAI told Axios that its "commitment to broadly accessible AI hasn't changed" and that it plans to bring some Voyager capabilities to public models later. For now, the most capable model you can actually buy is still GPT-6.3 Astra.

## What you can call today: GPT-6.3 Astra on Poixe AI

GPT-Ada is not on any public model list, including Poixe's. GPT-6.3 Astra is — and at the same list price OpenAI charges, minus the platform discount. Snapshot from `/v1/models` and `price_v2` on **2026-12-21** (186 model IDs live that day, top-ups from $5):

| Model ID on Poixe | List price, input / output per 1M | At 20% off | Cache read per 1M |
|---|---|---|---|
| `gpt-6.3-astra` | $8 / $40 | **$6.40 / $32.00** | $0.32 |
| `gpt-6.2-astra` | $8 / $40 | $6.40 / $32.00 | $0.32 |
| `gpt-6-astra` | $10 / $50 | $8.00 / $40.00 | $0.80 |

Requests above 272k context tokens double the list price, and Fast mode is 2x. One OpenAI-compatible endpoint covers it:

```bash
curl -s https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-6.3-astra","messages":[{"role":"user","content":"Explain what an out-of-order CPU core does in two sentences."}]}'
```

If GPT-Ada or a Voyager-derived capability ever ships to the public API, the model ID will appear in `/v1/models` before it appears in any announcement — that is the list to watch.

## Sources

- OpenAI — Introducing OpenAI Voyager (December 21, 2026): https://openai.com/index/voyager/
- OpenAI — The next generation of game development (December 21, 2026): https://openai.com/index/next-generation-game-development/
- OpenAI — jillclimb repository (Apache-2.0, Rust): https://github.com/openai/jillclimb
- Axios — OpenAI, Anthropic float multi-million dollar deals for unreleased frontier AI (December 21, 2026): https://www.axios.com/2026/12/21/scoop-openai-anthropic-deals-unreleased-models
- The Next Web — OpenAI opens its unreleased GPT-Ada model to select partners via Voyager: https://thenextweb.com/news/openai-voyager-gpt-ada-unreleased-model-partners-axios
- Poixe AI — model list and price snapshot, queried 2026-12-21: https://api.poixe.com/v1/models , https://backend.poixe.com/api/tool/price_v2 , https://poixe.com/pricing
- Poixe AI docs — API reference: https://docs.poixe.com/en/api-reference/introduction/model-naming
