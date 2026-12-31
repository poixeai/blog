---
title: "Latent Space Programming: GPT-6.3 Astra writes code that edits a video model's latents, lifting MiniMax-H3 from 39.8% to 64.9% on Physics-IQ (December 2026)"
pubDatetime: 2026-12-31T07:25:00Z
modDatetime: 2026-12-31T07:25:00Z
description: "Carnegie Mellon published Latent Space Programming on December 29, 2026: a frontier LLM writes programs that read and modify a frozen generative model's internal states while it samples, with no retraining. Astra 6.3 raised MiniMax-H3's Physics-IQ Verified image-to-video score from 39.8% to 64.9%, generated a walkable CMU scene from 16 phone photos, and steered a protein model between open and closed folds."
tags: [research, video-generation, latent-space, carnegie-mellon, gpt-6-3-astra]
draft: false
ogImage: "../../../assets/images/blog/latent-space-programming-cmu-cover.png"
---

![Latent Space Programming project page, Carnegie Mellon University, published December 29, 2026](../../../assets/images/blog/latent-space-programming-cmu-cover.png)

*The Latent Space Programming project page on December 31, 2026: authors Shantanu Jaiswal, Anurag Bagchi, Martial Hebert and Deepak Pathak, Carnegie Mellon University, published December 29. The full paper is listed as "to be released soon". Image: screenshot of latent-space-programming.github.io.*

A frozen video model that has never seen a physics lesson can be made to obey one — if a language model is allowed to reach into its internals while it generates. That is the claim of **Latent Space Programming** (LSP), a Carnegie Mellon project by Shantanu Jaiswal, Anurag Bagchi, Martial Hebert and Deepak Pathak, published on December 29, 2026 with the paper still to come.

The setup is deliberately narrow. Take an open-weight generative model, freeze its weights, and let a frontier LLM write a program that inspects and modifies the model's *latent states* — encoder features, the noisy latents being denoised, attention patterns — during sampling. Run it, look at the output, revise the code, repeat. Astra 6.3 (and Sol 6.2, for comparison) worked at high reasoning effort with up to five iterations.

## The numbers

The headline is on Physics-IQ Verified, a benchmark that asks whether a generated video follows real physics. MiniMax-H3, the open-weight video model used as the substrate, scores 39.8% on image-to-video. Programs written by Astra 6.3 push it to **64.9%**:

| Benchmark | MiniMax-H3 | Previous best | LSP (MiniMax × Sol 6.2) | LSP (MiniMax × Astra 6.3) |
|---|---|---|---|---|
| Physics-IQ Verified, image to video | 39.8% | 55.1% (Cosmos3-Super) | 61.1% | **64.9%** |
| Physics-IQ Verified, video to video | 47.9% | 66.1% (Odyssey-3 Pro) | 68.4% | **72.2%** |
| World Models' Last Exam, physics | 54.9% | 62.17% (Odyssey-3) | 70.2% | **70.5%** |

![Latent Space Programming benchmark table: Physics-IQ Verified 39.8% to 64.9% with Astra 6.3](../../../assets/images/blog/latent-space-programming-cmu-2.png)

*The Physics section of the project page as captured on December 31, 2026. The page notes that several Physics-IQ baselines report the best of eight samples; the LSP columns are the authors' own runs. Image: screenshot of latent-space-programming.github.io.*

Two footnotes belong next to that table. The previous-best rows come from other systems reporting the best of eight samples (Cosmos3-Super and Odyssey-3 Pro), while the LSP columns are single runs by the authors. And every number on the page is self-reported from a project published three days ago.

Elsewhere the gains are smaller but broader: on IVEBench instruction-guided video editing, MiniMax-H3 moves from 0.698 to 0.733 (short) and 0.703 to 0.756 (long) — above the best entry on the official leaderboard. On AudioTime, a text-to-audio timing benchmark with the AudioX-MAF model, count error drops 38% (0.735 to 0.453) and duration error 34% (1.181 s to 0.784 s). The same method was applied to protein folding: with ESMFold2 fixed at seed 0, Astra 6.3 wrote programs that moved CD73's predicted structure from 0.620 to 0.882 TM-score against the open reference, or from 0.921 to 0.911 against the closed one, depending on which state it was told to target.

## What a "latent program" is

Three examples from the page make the idea concrete:

- **Camera moves without re-shooting.** For a clip of Tony Hawk's 900, Astra shifted background features in the VAE encoder to produce a 32° orbit and a 1.5× zoom while leaving the skater's pose alone, and steered attention inside the diffusion transformer to synchronise the backlight with the spin.
- **Scene memory.** To keep chess games and a ball-under-cup sequence consistent past a minute, the LLM kept an explicit record of the board or the cup, carried clean latents from earlier frames forward, and regenerated only the corrupted region when it made a mistake.
- **A walkable room from photos.** Using 16 phone photos of the entrance to CMU's School of Computer Science building, Astra programmed MiniMax-H3's latent states to produce a navigable walkthrough — no simulator, no 3D reconstruction model.

The model's weights never change. What changes is what the model computes at each sampling step.

## Where it does not hold up yet

The project page is honest about the shape of the evidence, and three limits stand out:

- **No paper yet.** The page says the full paper is "to be released soon". There is no method section to audit, no code release in the page, and no per-task cost figures — and LSP is expensive by construction, since each task is multiple code-writing and generation rounds.
- **It needs open weights.** A latent program touches internal tensors: encoder features, attention maps, the noisy latents in the sampler. You cannot do that over a chat API; you need to run the generative model yourself and hook its sampling loop.
- **The authors' own caveat.** They acknowledge that the language model can miss mistakes a human would spot immediately. Several benchmark rows are single runs, not averages.

## If you want to reproduce the LLM half

The program-writing model is the only hosted API call in the loop. On Poixe AI's `/v1/models` (188 IDs on December 31, 2026) both models used in the paper are listed at 0.8× list: `gpt-6.3-astra` at $6.40 input / $32 output per million tokens (list $8/$40, cache read $0.32), and `gpt-6.2-sol` at $1.60 / $8 (list $2/$10). Top-ups start at $5.

The video model is the part you cannot buy from the gateway: Poixe's December 31 list contained no MiniMax IDs, so MiniMax-H3 has to run from its open weights on your own GPU. Expect the LLM side to be the cheap half of the bill.

## Sources

- Carnegie Mellon University, [Latent Space Programming](https://latent-space-programming.github.io/) (published 2026-12-29; accessed 2026-12-31 — Physics-IQ Verified, World Models' Last Exam, IVEBench, AudioTime and ESMFold2 numbers, 16-photo scene, authors' caveats)
- Deepak Pathak, [post announcing the project](https://x.com/deepakpathak/status/2138320054005686614) (2026-12-29)
- [MiniMax-H3 model blog](https://www.minimax.io/blog/minimax-h3) (open-weight video model used as the frozen substrate)
- Poixe AI, [`GET /v1/models`](https://api.poixe.com/v1/models) (188 IDs, 2026-12-31) and [pricing](https://poixe.com/pricing) (0.8× list, $5 minimum top-up)
