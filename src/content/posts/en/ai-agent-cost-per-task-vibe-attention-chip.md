---
title: "AI agent cost per task: a 28nm attention chip taped out in three days for about $50 (December 2026)"
pubDatetime: 2026-12-31T13:20:00Z
modDatetime: 2026-12-31T13:20:00Z
description: "Two Tsinghua researchers let agents running GPT-5.5 and Claude Opus 4.7 write the reference model, RTL, testbench and layout for a 28nm attention chip — spec to tape-out in three days, at about $50 of prorated subscriptions. The paper publishes no token counts, so here is what the same $50 buys at December 2026 per-token API prices, and what the $50 leaves out."
tags: [ai-agents, llm-api, pricing, chip-design, cost-per-task]
draft: false
ogImage: "../../../assets/images/blog/ai-agent-cost-per-task-vibe-attention-chip-cover.png"
---

![Vibe-Attention paper, page 1: die micrograph and layout of the 28nm chip on the left, title and abstract on the right](../../../assets/images/blog/ai-agent-cost-per-task-vibe-attention-chip-cover.png)

*The first page of arXiv:2612.43926 (submitted 27 December 2026). Left: die micrograph of the fabricated chip, 0.91 mm on a side; right: the physical layout at the same scale. Source: Zhishuai Zhang and Zengchun Chen, arXiv.*

A paper posted to arXiv on **December 27, 2026** makes an unusually concrete claim for the "agents can do real work" debate: AI coding agents took a 28nm attention accelerator from specification to **tape-out in three days**, under two human supervisors, at a "prorated subscription cost of about $50."

The paper is [Vibe-Attention: A Silicon-Validated 28 nm Attention Chip Designed and Taped Out with AI Agents in Three Days](https://arxiv.org/abs/2612.43926) by Zhishuai Zhang (Tsinghua University, now with ETH Zürich) and Zengchun Chen (Tsinghua). It went around AI briefings and X on December 30–31. If you are trying to put a number on **AI agent cost per task**, this is the most specific public data point so far — and also one of the easiest to misread.

## What the paper actually claims

The chip computes **one INT8 attention head** (64 tokens, 128 features) — a building block, not a full LLM processor. Two humans set targets, chose the architecture and reviewed each stage; the agents wrote the fixed-point Python reference model, the SystemVerilog RTL, the testbench and test vectors, then ran synthesis, placement and routing.

| Metric | 2605 (fabricated) | 2612 (redesign, simulation only) |
|---|---|---|
| Process / core area | 28nm CMOS, 0.31 mm² (540 × 576 µm) | same arithmetic, SRAM and mapped logic area (−0.16%) |
| Clock | 390 MHz at 0.95 V (fails at 395) | 390 MHz design target |
| Cells | 21,602 leaf cells, 6,355 sequential | — |
| Core cycles per head | 924,928 | 66,511 (13.91× fewer) |
| Cycles per head incl. transfers | 7,351,820 | 83,935 (87.6× fewer) |
| MAC utilization | 28.34% | 98.53% |
| SystemVerilog lines | 2,414 | 932 |
| Power | 5.81 mW core at 0.90 V / 100 MHz; 58.4 µJ per head, all rails | — |

Silicon validation: one packaged chip at room temperature matched the reference model bit for bit on all 458,752 values from 14 input sets, and on all 1,638,400 values of an MNIST run. The integer model classifies 44 of the first 50 test images correctly, against 86% for the floating-point model.

## The $50 line, and what it excludes

The relevant sentence is short:

> "With four to eight concurrent sessions of GPT-5.5 and Claude Opus 4.7, this work took three days, at a prorated subscription cost of about $50."

Read the boundaries before quoting it:

- **Three days is design only.** Testing took another three days, "from soldering to the last measurement."
- **It is a prorated subscription figure, not an API bill.** No token counts, no per-model split, no session logs are published, so the $50 cannot be recomputed from the outside.
- **Tape-out, packaging and testing were paid separately.** The acknowledgments thank two Tsinghua professors for funding the tape-out, packaging and testing, and for the MPW slot. Mask and shuttle costs dominate any real chip budget; they are not in that $50.
- **The redesign was a newer model.** The 2612 version was designed by "GPT-6.3 Astra in Codex" starting from the 2605 RTL, in "several rounds of under an hour each."

## What $50 buys in API tokens

If you tried to run the same three-day workload on a per-token API instead of subscriptions, price per million tokens is what you control. Here are the December 2026 list prices and the 8折 (20%-off) tier that Poixe AI charges for the two models the paper used, plus today's equivalents, checked against `api.poixe.com/v1/models` (188 IDs) and the price table behind poixe.com/pricing on 2026-12-31.

| Model (Poixe ID) | List in / cache / out per 1M | 8折 in / cache / out | $50 buys, input only | $50 buys, output only |
|---|---|---:|---:|---:|
| `gpt-5.5` | $5 / $0.5 / $30 | $4.00 / $0.40 / $24.00 | 12.5M tokens | 2.08M tokens |
| `claude-opus-4-7` | $5 / $0.5 / $25 | $4.00 / $0.40 / $20.00 | 12.5M tokens | 2.50M tokens |
| `claude-opus-5-6` | $4 / $0.2 / $20 | $3.20 / $0.16 / $16.00 | 15.6M tokens | 3.13M tokens |
| `gpt-6.3-astra` | $8 / $0.4 / $40 | $6.40 / $0.32 / $32.00 | 7.8M tokens | 1.56M tokens |
| `deepseek-flash` (off-peak) | $0.149 / $0.003 / $0.597 | $0.119 / $0.0024 / $0.478 | 418.8M tokens | 104.7M tokens |

Two things fall out of the table. First, $50 is between **1.56M and 3.13M output tokens** on the frontier models the paper used — a plausible envelope for three days of four-to-eight parallel coding sessions, which is why the prorated figure is not absurd, but it is a coincidence, not a verification: nobody published the token counts.

Second, **the models they used are now the expensive choice**. At 8折, Claude Opus 5.6 is $3.20 / $16.00 against $4.00 / $20.00 for Opus 4.7 — 20% cheaper on both sides. The same $50 buys 3.13M output tokens on today's Opus instead of 2.50M. A 2027 rerun of the same three days should come in below $50, not above it.

## What the $50 does not prove

- **One attention head, one die.** Core area is 0.31 mm² and the chip does one 64-token head. This is a demo block, not a competitor to a shipping accelerator.
- **13.91× is simulation.** The 2612 redesign was verified in simulation against recorded silicon outputs; it was never fabricated. Its 390 MHz is a target, and its 87.6× transfer figure comes from a parallel bus that exists only on paper.
- **No clock gating.** The fabricated chip draws 4.36 mW idle against 0.64 mW with the clock off, because none of its registers are clock gated — a reminder that the agents optimized RTL, not low-power methodology.
- **The models are two generations old.** GPT-5.5 and Opus 4.7 did the original design. That makes the result a floor for what 2027 agents can do, not a ceiling — and it makes "AI designed a chip" claims hard to compare across papers.
- **The reviewers are the bottleneck, not the agents.** Table 1 of the paper lists the human column as: design targets, architecture, trade-offs, review, reference scripts, floorplan review, top-level power and clock wiring.

## Running the same thing through an API

The chip's RTL, reference model and recorded outputs are public at [github.com/cascode-ai/vibe-attention-rtl](https://github.com/cascode-ai/vibe-attention-rtl) (MIT license, 9 stars when checked on 2026-12-31).

![GitHub repo cascode-ai/vibe-attention-rtl on December 31 2026: 2605 and 2612 folders, README stating only 2605 has been fabricated](../../../assets/images/blog/ai-agent-cost-per-task-vibe-attention-chip-2.png)

*The repository on 2026-12-31. The README is blunt about the limits: "Only 2605 has been fabricated... The 2612 design still needs physical implementation and hardware validation." 9 stars, MIT license, SystemVerilog 54.4% / Python 41.4%. Screenshot: github.com.*

The three model IDs from the paper all answer on the same OpenAI-compatible key:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-opus-4-7","messages":[{"role":"user","content":"Write a fixed-point INT8 attention head reference model in Python."}]}'
```

Swap `model` for `gpt-5.5`, `gpt-6.3-astra` or `claude-opus-5-6` (Anthropic's Messages API uses `https://api.poixe.com` without `/v1`). A $5 top-up covers a single session; whether it covers three days of eight parallel agents depends entirely on how many tokens your harness burns — which is the number the paper declined to publish.

## Sources

- Zhishuai Zhang and Zengchun Chen, [Vibe-Attention: A Silicon-Validated 28 nm Attention Chip Designed and Taped Out with AI Agents in Three Days](https://arxiv.org/abs/2612.43926) (arXiv:2612.43926v1, submitted 2026-12-27; PDF text checked 2026-12-31)
- [github.com/cascode-ai/vibe-attention-rtl](https://github.com/cascode-ai/vibe-attention-rtl) — RTL, reference model, recorded chip outputs, MIT license; repo metadata via the GitHub REST API on 2026-12-31
- Crypto Briefing, [Tsinghua researchers say AI agents designed a working AI chip in three days](https://cryptobriefing.com/tsinghua-ai-agents-design-chip-three-days) (December 2026)
- Dosa AI Tools, [Today in AI, December 31 2026](https://ai.dosa.dev/blog/today-in-ai-2026-12-31) (coverage summary)
- Poixe AI, [`/v1/models`](https://api.poixe.com/v1/models) and the price table behind [poixe.com/pricing](https://poixe.com/pricing) (188 IDs, list prices and 8折 level checked 2026-12-31)
