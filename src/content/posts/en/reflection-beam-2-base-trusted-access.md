---
title: "Reflection opened Beam 2.0 Base to vetted enterprises only: 839B parameters, 39B active, and a proprietary license (December 2026)"
pubDatetime: 2026-12-22T08:30:00Z
modDatetime: 2026-12-22T08:30:00Z
description: "Reflection AI finished pretraining Beam 2.0 — 839B total and 39B active parameters, 30.7T tokens — and opened applications for the base weights on 21 December 2026. Approved companies get Beam 2.0 Base under a proprietary license through the Trusted Access Program and must post-train it themselves; the aligned end-to-end model is still promised for early next year under Apache 2.0. Training numbers, the cyber harness shipped next to it, and why 'open-weight' now comes with a gate."
tags: [reflection-ai, beam-2, open-weight, moe, model-launch]
draft: false
ogImage: "../../../assets/images/blog/reflection-beam-2-base-cover.png"
---

![Reflection's announcement card: Trusted Access to Beam 2.0 Base](../../../assets/images/blog/reflection-beam-2-base-cover.png)

*Reflection's announcement card for Beam 2.0 Base, published 21 December 2026.*

Reflection AI — the New York lab that released the 501B-parameter Beam 1.0 under Apache 2.0 in October — has finished pretraining its second model. **Beam 2.0 is an 839-billion-parameter sparse mixture-of-experts model with 39 billion active parameters per token**, trained on 30.7 trillion tokens. On **21 December 2026** the company opened applications to work with **Beam 2.0 Base**, the raw, unaligned pretrained weights. Approved teams get licensed copies through Reflection's Trusted Access Program — under a **proprietary license**, not Apache 2.0.

The aligned, instruction-following Beam 2.0 is still promised for "early next year" under a permissive license such as Apache 2.0. For now, the gap between those two releases is the whole story.

![Reflection blog announcement page, captured 2026-12-22: title, 21 December 2026 date, and the 839B total / 39B active figures](../../../assets/images/blog/reflection-beam-2-base-2.png)

*The announcement page on reflection.ai, captured 2026-12-22: 839B total parameters, 39B active.*

## Beam 1.0 vs Beam 2.0 Base

| | Beam 1.0 | Beam 2.0 Base |
|---|---|---|
| Released | October 2026 | Pretraining done; weights "early next year" |
| Total parameters | 501B | **839B** |
| Active per token | 23B | **39B** |
| Training tokens | 23.8T | **30.7T** |
| Pretraining context | — | 32K |
| Architecture | MoE | 60 layers, 8 of 256 experts per MoE layer |
| Weight licence | Apache 2.0 | Proprietary, via Trusted Access Program |

Pretraining is complete and the model is now in midtraining and post-training, Reflection says.

## What the Trusted Access Program actually hands over

- Companies apply with a proposed use case and must show **an in-house AI research team** that can post-train and safely align the model. Reflection reviews every applicant and runs a safety review under its Open Safety Framework.
- Approved partners receive licensed copies of the **pretrained base weights** to train in their own environments — "early next year", once the end-to-end Beam 2.0 launches.
- Midtraining on proprietary corpora is the pitch: a bank or pharma company can inject data that never appears in a public web crawl, which is hard to do on a model that has already been post-trained for instruction following. Multilingual products can do the same with regional terminology.
- Customer ownership is explicit. Reflection's CPO Vijay Patnaik told VentureBeat the post-trained weights belong to the customer: "We retain our IP, which is the base model."

## The numbers Reflection is proud of

From the 8 December pretraining report and the 21 December announcement:

- **2.03x compute efficiency** over Beam 1.0 Base, measured as validation loss in bits per byte on three held-out sets (private code, post-cutoff papers, recent web): **0.3823 bpb vs 0.3990**.
- **30–50% faster RL and inference rollouts** thanks to a multi-token-prediction head (GLAD-MTP).
- The MuonH optimizer let Reflection raise global batch size from 50M to **134M tokens** and cut gradient spikes; the four-stream residual design added 20–25% compute efficiency for under 0.1% extra parameters.
- **92.4% goodput** on its Nvidia GB300 cluster, up from 76.9% on Beam 1.0, with zero rewinds. An autonomous monitoring agent built on Reflection's Mirror harness diagnosed **160 of 195 job stops**, mostly hardware faults.

Shipped alongside: **Laser Investigate**, an on-premises multi-agent cybersecurity investigation harness running on Beam 1.0. VentureBeat reports it beat a GLM 5.3 agent by 21 percentage points on hard forensic cases, with blinded cross-checking cutting wrong answers by 35%; the hardware floor is about 353GB of GPU memory at NVFP4 — four Nvidia B200/B300 cards or eight H100s. Reflection also says it has closed hundreds of millions of dollars in bookings, with Accenture Federal Services and the UK NHS added to its customer list, and expects to double contracts by the end of Q1 2027.

## The catch: "open-weight" now comes with a gate

1. **The base checkpoint is not open.** Beam 1.0 was Apache 2.0; Beam 2.0 Base is a custom proprietary licence awarded through an application process. Reflection says an unaligned 839B checkpoint carries different risks — reasonable, but it means the "open model" company is now distributing its most important weights behind a gate, and the licence terms are not published yet.
2. **A base model is not a product.** It predicts text continuations; it does not follow instructions or use tools. You need a post-training team and serious multi-node compute for an 839B MoE even at 39B active parameters. Reflection's own CPO told VentureBeat most teams should wait for the end-to-end release.
3. **No independent benchmarks exist yet.** The 2.03x claim is Reflection's own held-out perplexity, and the same report documents how validation-set formatting and contamination can reorder model rankings.
4. **32K pretraining context** is small next to the 1M-token windows on Claude, GPT and Gemini models. Fine-tuning context length is possible, but it is your bill.
5. **Not on any API.** Poixe's `/v1/models` returned 188 model IDs on 2026-12-22 and none of them is Beam. If you need a model today, you are picking from a hosted catalogue, not a 2027 base checkpoint.

## Sources

- [Reflection: Announcing trusted customer access to the Beam 2.0 Base model (21 December 2026)](https://reflection.ai/blog/beam2-base-access)
- [Reflection: Pretraining Beam 2.0 (8 December 2026)](https://reflection.ai/blog/pretraining-beam2)
- [Reflection Trusted Access Program application](https://reflection.ai/trusted-access-program-application)
- [VentureBeat: Reflection AI opens access to Beam 2.0 Base](https://venturebeat.com/technology/reflection-ai-opens-access-to-beam-2-0-base-allowing-approved-enterprises-to-build-and-own-custom-post-trained-models)
- [Poixe AI model list](https://api.poixe.com/v1/models) (queried 2026-12-22)
