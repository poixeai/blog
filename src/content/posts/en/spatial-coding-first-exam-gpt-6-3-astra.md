---
title: "Spatial Coding First Exam: GPT-6.3 Astra beat 5 depth models from one photo, and Max thinking cost 7x more (December 2026)"
pubDatetime: 2026-12-26T11:30:00Z
modDatetime: 2026-12-26T11:30:00Z
description: "A new benchmark (arXiv 2612.39846) asks VLMs to rebuild 120 real scenes as executable Blender programs from a single uncalibrated photo. GPT-6.3 Astra tops 12 configurations at 79.51 and beats Depth Anything 3, but pushing GPT-6 to Max reasoning raised cost from $0.81 to $5.82 per scene."
tags: [vision, benchmark, gpt-6-3-astra, spatial-reasoning]
draft: false
ogImage: "../../../assets/images/blog/spatial-coding-first-exam-gpt-6-3-astra-cover.png"
---

![Spatial Coding First Exam teaser figure](../../../assets/images/blog/spatial-coding-first-exam-gpt-6-3-astra-cover.png)

*Figure 1 from the paper: 120 scenes, the ranking of 12 VLM configurations, and the Sim2Sim2Sim / Real2Sim2Real pipelines. Source: arXiv 2612.39846.*

Most vision benchmarks still grade a model by asking it questions about a picture. **Spatial Coding First Exam**, posted to arXiv on December 23, 2026, asks for something harder: take one photo you did not take, write a Blender program that rebuilds the room, the street or the tabletop in it — at real metre scale — and estimate the camera intrinsics along the way. Render the program and the score comes from the depth, semantic and RGB comparison against ground truth.

The headline result: among 12 vision-language model configurations, **GPT-6.3 Astra at Max reasoning effort ranks first with an Overall score of 79.51**, and it is the only VLM in the set that beats the best dedicated depth model on both depth metrics.

## The setup in plain numbers

| Item | Value |
|---|---|
| Real scenes | 120 (600 RGB images) |
| Datasets | YCB-Video, GraspNet (tabletop); ScanNet, ScanNet++ (indoor); KITTI 2015, nuScenes (driving) |
| Per domain | 40 tabletop, 40 indoor, 40 driving |
| VLM configurations evaluated | 12 |
| Depth specialists compared | 5 (best: Depth Anything 3) |
| Input conditions | uncalibrated single view, calibrated single view, 3-view narrow and wide baseline |

The protocol is strict. No auxiliary depth model, no segmentation model, no 3D generator, and no retrieved assets; the VLM itself infers geometry, scale, layout, materials and lighting. Pasting or projecting the reference image into the scene is prohibited, so the model cannot cheat by texturing the walls with the pixels it was given. It may iterate — execute the script, look at the rendered preview, revise the code — and if it never produces a valid build, that counts as a generation failure.

## The numbers

Top of the table, from the paper's Figure 1 and Section 4.2:

| Metric | GPT-6.3 Astra (Max) | Runner-up / baseline |
|---|---|---|
| Overall (0–100) | **79.51** | GPT-6 Astra (Max) 68.14 |
| AbsRel (lower better) | **0.082** | Depth Anything 3: 0.161 |
| delta-1 depth accuracy | **93.0%** | Depth Anything 3: 74.1% |
| mIoU (semantics) | **68.3%** | next 52.5% |
| LPIPS (appearance, lower better) | **0.262** | next 0.440 |
| 3D point error | **1.155 m** average | lowest on all six datasets |

The 11.37-point gap over GPT-6 Astra is mostly geometry: 7.43 of those points come from the geometry metrics. Behind the top two, the ranking runs Claude Opus 5.5 (High), Kimi K3.1 Pro (Max), GPT-6 Astra (High), HY4 (High), Claude Opus 5 (High), Qwen3.8 Flash (XHigh), Qwen3.8 Max (High), DeepSeek v4.1 Flash (High), GLM-5.3 Flash (Max), GPT-5.6 Sol (High).

## The part that hits your invoice

The paper reports estimated API cost per scene alongside the scores. For GPT-6 Astra, moving from High to Max reasoning effort is the clearest cost table you will find this month:

| GPT-6 Astra | High | Max |
|---|---|---|
| Overall | 56.64 | 68.14 (+11.50) |
| delta-1 depth | 53.4% | 73.6% |
| mIoU | 51.2% | 62.3% |
| Mean API cost per scene | $0.81 | **$5.82** |

Same checkpoint, one parameter, **7.2× the cost for 11.5 points**. Run all 120 scenes at the Max setting and the bill is roughly $700 for a single benchmark pass. If your own pipeline loops the model dozens of times per image — the paper's harness does, because each revision re-executes the script and re-renders — that multiplier lands on every round.

![Qualitative comparison on KITTI 2015, ScanNet++ and YCB-Video](../../../assets/images/blog/spatial-coding-first-exam-gpt-6-3-astra-2.png)

*Rendered reconstructions from one input image: Kimi K3.1 Pro, GPT-6.3 Astra and Claude Opus 5.5 with LPIPS per scene. Source: arXiv 2612.39846.*

## Does any of it transfer to a robot

That is the point of the last two experiments. In Sim2Sim2Sim (driving, indoor navigation, tabletop manipulation) building the scene from depth-assisted reconstruction reduced mean geometric error and raised aggregate task success. In Real2Sim2Real the team rebuilt a real wet-lab tabletop, planned a liquid-pouring motion inside the reconstructed scene, and replayed it on a physical robot arm. In other words: the executable scene is useful, not just a pretty render — and the paper reports that the geometry quality is what carries the downstream task, with RGB-only reconstruction scoring worse.

## The awkward parts

**Five of the twelve models are not on one bill.** Of the twelve configurations, the ones callable on Poixe as of December 26 are gpt-6.3-astra, gpt-6-astra, gpt-5.6-sol, claude-opus-5 and claude-opus-5-5. GLM-5.3 Flash, DeepSeek-V4.1 Flash, Kimi K3.1 Pro, Qwen3.8 and HY4 are not in Poixe's 188 model IDs — Kimi is only up to kimi-k3 there. So you cannot reproduce the whole leaderboard through one endpoint today.

**"Max" is not a model name.** The brackets in the paper mean reasoning effort, not a separate checkpoint. On Poixe the ID is plain `gpt-6.3-astra`, which takes a `reasoning_effort` value — a same-day check showed low and high settings change the reasoning token count. That is good news for cost control and bad news for anyone who copies a model name out of a paper into a config file.

**A high Overall score still means an 8 cm-scale error.** Best-case AbsRel is 0.082 and the reported 3D point error averages 1.155 m. Nothing here is metric-survey quality, and the output is a Blender script, not a mesh: you need Blender in the loop to get anything renderable.

**The scores are self-reported on a brand-new benchmark.** One paper, one harness, one run per configuration, and 12 of the 12 configurations include several models from the same vendor. Wait for independent re-runs before treating 79.51 as a settled number.

## If you want to try it yourself

On Poixe, `gpt-6.3-astra` is listed at $8/M input and $40/M output, which becomes $6.40 and $32 at the 0.8× tier discount — the same order of magnitude as the paper's $5.82-per-scene figure once you account for its iterative loop. The API is the standard Chat Completions shape at `https://api.poixe.com/v1`, so an image goes in as an `image_url` content part and the Blender code comes back as text. Start with one scene from the paper's public dataset list rather than a whole domain, and log token counts per revision round: that is where this kind of workload surprises people.

## Sources

- Paper: Spatial Coding First Exam: Evaluating Native Spatial Coding of VLMs in Metric Space, arXiv 2612.39846 (submitted 2026-12-23): https://arxiv.org/abs/2612.39846
- Paper HTML (Figure 1, Section 4.1–4.2): https://arxiv.org/html/2612.39846v1
- Poixe model list (188 IDs) and prices checked 2026-12-26: https://api.poixe.com/v1/models , https://poixe.com/pricing
