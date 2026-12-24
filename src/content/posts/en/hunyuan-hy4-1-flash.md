---
title: "Tencent open-sourced Hy4.1 flash: 220B MoE, 1M context, same $0.07/$0.281 price — and the API ID is still hy4-flash (December 2026)"
pubDatetime: 2026-12-24T16:12:00Z
modDatetime: 2026-12-24T16:12:00Z
description: "Tencent released Hy4.1 flash on 23–24 December 2026 with open weights, 220B total parameters (12B active), 1M context, vision input and the same price as Hy4 flash: $0.07/$0.281/$0.003 on TokenHub, $0.035/$0.1405 on OpenRouter. The TokenHub API parameter is still hy4-flash."
tags: [hunyuan, tencent, hy4, api-pricing, open-weights]
draft: false
ogImage: "../../../assets/images/blog/hunyuan-hy4-1-flash-cover.png"
---

![tencent/Hy4.1-flash model card on Hugging Face, 24 December 2026](../../../assets/images/blog/hunyuan-hy4-1-flash-cover.png)

*The tencent/Hy4.1-flash model card on Hugging Face (screenshot 24 December 2026): 220B parameters, tencent-hy-license, 1M context.*

Three days ago Hy4.1 flash was a whitelist beta inside WorkBuddy with no published price. Tencent has now [shipped it for real](https://github.com/Tencent-Hunyuan/Hy4.1-flash): open weights on Hugging Face, ModelScope and AtomGit, a full spec sheet, and — the part that matters for budgets — **the same price as Hy4 flash**.

Here is what changed, what it costs, and the one detail that will trip up anyone copying model IDs from the Hugging Face repo name.

## What Tencent released

The weights went up on 23–24 December 2026: the Hugging Face repo `tencent/Hy4.1-flash` opened with 132 safetensors files totalling **440.5 GB** (BF16), and `tencent/Hy4.1-flash-INT4` ships the quantised version at **215.4 GB**. Both are public and ungated, under the custom **Tencent Hy License** — not Apache or MIT.

| Spec | Hy4.1 flash |
|---|---|
| Total parameters | 220B (155.5B backbone + 63.5B Engram + 0.43B ViT + 0.85B DFly2.1 drafter) |
| Active per token | 11.3B text + 0.43B vision (12B total) |
| Context length | 1,048,576 tokens (1M) |
| Modality | Text + image in, text out |
| Backbone | 42 layers, 41 MoE layers, IndexPool sparse attention + sliding-window attention at 1:3 |
| MoE routing | LatentMoE, 16 of 512 routed experts + 1 shared expert per token |
| Extras | N-gram "Engram" embeddings, DFly2.1 speculative decoding drafter |
| License | Tencent Hy License |
| Weights | Hugging Face, ModelScope, AtomGit (BF16 + INT4) |

Compared with Hy4 flash, the three architectural changes Tencent calls out are hybrid attention, LatentMoE routing in a lower-dimensional latent space, and Engram n-gram embeddings retrieved with multi-head hash lookups. The vision encoder is adapted from SigLIP2-So400m-Patch16-Res512.

![Tencent-Hunyuan/Hy4.1-flash repository on GitHub, 24 December 2026](../../../assets/images/blog/hunyuan-hy4-1-flash-2.png)

*The Tencent-Hunyuan/Hy4.1-flash repository on GitHub (screenshot 24 December 2026, 43 stars, 2 commits) with the README table of contents.*

## What it costs

Tencent Cloud's TokenHub pricing page was updated on 24 December 2026 and now lists this row in the Singapore table:

| Per 1M tokens (Tencent Cloud TokenHub) | Input | Output | Cached input |
|---|---|---|---|
| Hy4.1 flash (`hy4-flash`) | $0.07 | $0.281 | $0.003 |
| Hy4 (`hy4`, 50% off until 31 Dec) | $0.834 | $2.501 | $0.042 |
| Hy3 (`hy3`) | $0.132 | $0.528 | $0.033 |

In yuan, IT之家 reports the launch pricing as ¥0.5 per million input, ¥2 per million output, ¥0.02 cached — the same numbers.

Two things in that table are worth pausing on:

- **The old Hy4 flash row is gone.** The 24 December page lists "Hy4.1 flash" against the API parameter `hy4-flash`. If your code already calls `hy4-flash`, you are now getting Hy4.1 flash at the same rate — no migration needed, and no way to pin the old weights through that ID.
- **OpenRouter lists it at exactly half.** On 24 December 2026, `tencent/hy4.1-flash` on OpenRouter priced at **$0.035 input / $0.1405 output / $0.0015 cached**, with a 1,048,576 context, while OpenRouter's own docs say it charges "no markup on the provider's price". That is precisely 50% of TokenHub's international list. Whether it is a regional rate or a launch discount, the two public pages disagree by 2×; check the invoice before you model a workflow around the cheaper number.

Worked out per request:

| Request | TokenHub list | OpenRouter (24 Dec) |
|---|---|---|
| 100K input + 20K output | $0.0126 | $0.0063 |
| 1M input + 1M output | $0.351 | $0.1755 |

For scale: the same 1M in + 1M out on DeepSeek V4.1 Flash at off-peak is $0.15 + $0.60 = $0.75, more than twice Hy4.1 flash's $0.351 at TokenHub list. The cheap tier keeps getting cheaper.

## What Tencent claims it does better

All vendor numbers, from the model card and the launch post:

- **Speed and token efficiency:** on voluntary-feedback cases, 25% faster than Hy4 flash with more than 30% fewer total tokens consumed.
- **Computer use:** 74.9% task success on OSWorld 2.1, up 6.8 points from Hy4 flash. Available inside WorkBuddy, which is free to use until 31 January 2027.
- **Office work:** markedly better at slide editing, Word documents and spreadsheets.
- **Front end:** better single-prompt front-end output than Hy4 flash, and ahead of Hy4 on SVG, 2D animation, Code2Img and visual design.
- **Honest limitation in Tencent's own words:** cross-application coordination and specialised professional workflows still need work.

The flagship Hy4 also got a weight update in the same release that reduces overthinking and improves token efficiency; Hy4's price is unchanged, and its 50%-off discount still ends at 23:59:59 Beijing time on 31 December 2026.

## Where you can call it

IT之家 lists Hy4.1 flash as live in WorkBuddy (free until 31 January 2027), 元宝, ima, 企业微信, QQ, Marvis and Tencent News, with API access on Tencent Cloud TokenHub, OpenRouter, OpenCode and Hermes Agent. Official links: [hunyuan.tencent.com](https://hunyuan.tencent.com/model/hy-model/update-log), [GitHub](https://github.com/Tencent-Hunyuan/Hy4.1-flash), [Hugging Face](https://huggingface.co/tencent/Hy4.1-flash).

On **Poixe AI** it is not listed yet: `/v1/models` returned 188 IDs on 24 December 2026 with no Hunyuan entries, same as when we checked on 22 December. The OpenAI-compatible base is `https://api.poixe.com/v1`, Anthropic-compatible is `https://api.poixe.com` without `/v1`, top-ups start at $5, and usage is billed at 80% of list for whatever is onboarded.

## Traps before you switch

- **The API ID is `hy4-flash`, not `hy4.1-flash`.** On Tencent Cloud the parameter column reads `hy4-flash`; on OpenRouter it is `tencent/hy4.1-flash`; on Hugging Face the repo is `tencent/Hy4.1-flash`. Three names, one model.
- **Self-hosting is a two-GPU-class job.** BF16 is 440.5 GB of weights — that is 8×H100 territory before KV cache — and the INT4 release is 215.4 GB.
- **Custom license.** "Tencent Hy License" is not an OSI-approved permissive license; read `LICENSE` before shipping the weights inside a product.
- **Benchmarks are self-reported and the efficiency numbers come from voluntary feedback**, not a controlled study. Treat "25% faster, 30% fewer tokens" as a direction, not a guarantee.
- **The cheap number may not be the stable one.** Two official channels differ by 2× today. Budget at the higher one.

## FAQ

**How much does Hy4.1 flash cost per million tokens?** On Tencent Cloud TokenHub: $0.07 input, $0.281 output, $0.003 cached input (¥0.5 / ¥2 / ¥0.02). On OpenRouter on 24 December 2026: $0.035 / $0.1405 / $0.0015.

**Is Hy4.1 flash open weights?** Yes — BF16 and INT4 checkpoints on Hugging Face, ModelScope and AtomGit under the Tencent Hy License.

**What model ID do I send?** `hy4-flash` on Tencent Cloud TokenHub, `tencent/hy4.1-flash` on OpenRouter.

**Can I use it on Poixe AI?** Not as of 24 December 2026 — Poixe's `/v1/models` lists 188 models and none of them are Hunyuan.

## Sources

- [Hugging Face — tencent/Hy4.1-flash](https://huggingface.co/tencent/Hy4.1-flash) (model card: 220B parameters, 1M context, OSWorld 2.1 74.9%, Tencent Hy License) and [tencent/Hy4.1-flash-INT4](https://huggingface.co/tencent/Hy4.1-flash-INT4), read 24 December 2026
- [GitHub — Tencent-Hunyuan/Hy4.1-flash](https://github.com/Tencent-Hunyuan/Hy4.1-flash) (README, 43 stars, created 22 December 2026)
- [Tencent Cloud — LLM Service TokenHub: Model pricing](https://www.tencentcloud.com/document/product/1300/78937) (page last updated 24 December 2026; Hy4.1 flash row, API parameter `hy4-flash`)
- [OpenRouter — tencent/hy4.1-flash](https://openrouter.ai/tencent/hy4.1-flash) and [OpenRouter models API](https://openrouter.ai/api/v1/models), read 24 December 2026
- [IT之家 — 腾讯混元发布 Hy4.1 flash 模型 (24 December 2026)](https://www.ithome.com/1/046/799.htm) (¥0.5/¥2/¥0.02 pricing, product availability)
- [Hunyuan update log](https://hunyuan.tencent.com/model/hy-model/update-log)
- Poixe AI [`/v1/models`](https://api.poixe.com/v1/models) (188 IDs) and [pricing](https://poixe.com/pricing), 24 December 2026
- Related on this blog: [Hunyuan Hy4 API pricing](/blog/posts/en/hunyuan-hy4-api-pricing/), [DeepSeek V4 Pro API pricing](/blog/posts/en/deepseek-v4-pro-api-pricing/)
