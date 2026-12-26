---
title: "OpenMOSS ETA-RL-27B: a 27B robot agent driven by Codex and OpenCode, 76% on unseen simulated tasks (December 2026)"
pubDatetime: 2026-12-26T17:25:00Z
modDatetime: 2026-12-26T17:25:00Z
description: "OpenMOSS published ETA-RL-27B on December 26 under Apache 2.0: a Qwen3.8-27B fine-tune trained with verifiable RL, controlled through MCP from pi, codex, kimi_code, opencode and deepseek_harness. 190/250 on 100% out-of-distribution VLABench tracks, against 23.89% for the base model. No hosted API, ~55 GB of BF16 weights."
tags: [open-weights, robotics, embodied-ai, mcp, huggingface]
draft: false
ogImage: "../../../assets/images/blog/eta-rl-27b-open-robot-agent-cover.png"
---

![Hugging Face model card: OpenMOSS-Team/ETA-RL-27B](../../../assets/images/blog/eta-rl-27b-open-robot-agent-cover.png)

*The ETA-RL-27B card on Hugging Face: 27B BF16, Apache 2.0, and a 438-task simulation suite. Screenshot 2026-12-27.*

Most robotics announcements in December came with a press release and a waitlist. OpenMOSS's drop on **December 26, 2026** came with eight Safetensors shards. **ETA-RL-27B** is a 27-billion-parameter multimodal embodied agent — a Qwen3.8-27B fine-tune trained with end-to-end verifiable reinforcement learning — published under Apache 2.0 at RL step 436, unquantized BF16.

The interesting part isn't the parameter count. It's the interface: the model is meant to be driven **through the same coding harnesses people already use for software work** — `pi`, `codex`, `kimi_code`, `opencode` and `deepseek_harness` — talking to a robot environment over a **Clean MCP** control interface, with an opt-in `robot_sdk/` for real hardware.

## What was actually released

| Item | Detail |
| :--- | :--- |
| Repo | `OpenMOSS-Team/ETA-RL-27B` on Hugging Face |
| Created (HF API) | 2026-12-26 05:41 UTC |
| Base model | Qwen3.8-27B |
| Parameters | 27,356,728,560 (BF16, 8 shards) |
| Weight footprint | ~54.7 GB in BF16 |
| License | Apache 2.0 |
| Context | 262,144 tokens |
| Backbone | `Qwen3_5ForConditionalGeneration`, 48 GDN linear-attention + 16 full-attention layers |
| Companion model | `ETA-RL-27B-DSpine` (draft model for speculative decoding) |
| Downloads / likes | 7 / 5 at 2026-12-27 01:10 CST |

Inputs are multi-view RGB and RGB-D observations plus raw robot proprioception; outputs are tool calls. The card says evaluations ran in pure BF16 with deterministic offline verifiers across five open-source coding harnesses, "with zero infrastructure exclusions in the main suite."

In plain terms: the agent loop is not proprietary. A Codex or OpenCode session is the policy runner, MCP is the wire, and the robot (or simulator) is the tool.

## The numbers, and which ones to quote

Full-Bench, 438 tasks across six benchmarks, 2,190 episodes:

| Benchmark | Regime | Episodes | Success |
| :--- | :--- | ---: | ---: |
| LIBERO-Std (130 tasks) | In-domain | 565 / 650 | 86.92% |
| LIBERO-Pro (160 tasks) | OOD, 4 perturbations | 650 / 800 | 81.25% |
| LIBERO-Pro2 (40 tasks) | OOD | 172 / 200 | 86.00% |
| RoboSuite (11 tasks) | Mixed (6 seen / 5 unseen) | 41 / 55 | 74.55% |
| RoboTwin 2.0 (50 dual-arm tasks) | Mixed (33 seen / 17 unseen) | 165 / 250 | 66.00% |
| RoboCasa (47 kitchen tasks) | Mixed (34 seen / 13 unseen) | 143 / 235 | 60.85% |
| **Overall** | — | **1,736 / 2,190** | **79.27%** |

The headline for anyone deciding whether RL buys generalization is the cross-benchmark table: VLABench's official five tracks, which the card describes as 100% out of distribution. Base model (step 0) 59 / 247 = **23.89%**. ETA-RL-27B (step 436) 190 / 250 = **76.00%**.

![OpenETA demo frame: insert the live sunflower into the narrow dark-blue vase](../../../assets/images/blog/eta-rl-27b-open-robot-agent-2.jpg)

*A demo frame from the OpenETA project page the model card links to: task text on top left, 4,166 tokens, dual view with a bounding box. Image: openmoss.ai/OpenETA.*

## The uncomfortable footnotes

- **Everything is simulation.** The card states these results "do not guarantee equivalent performance on physical robots or quantized exports," and says long-horizon, contact-rich and tight-tolerance manipulation remains challenging. No physical-robot numbers are published.
- **Prompt shape is worth 11 points.** Same-seed ablations across all 438 tasks: dropping the workspace verifier criteria gives 79.73% (+0.46 pp), but reverting to upstream benchmark prompts *without* criteria drops the suite to 68.24%. If a harness formats prompts differently, expect a different score.
- **Watch which checkpoint you're citing.** The OpenETA project page currently headlines a different model, **ETAO-27B**, with its own numbers (88.5% on LIBERO, 29/30 zero-shot Franka trials). Those are not the ETA-RL-27B card figures above.
- **No hosted API.** Hugging Face lists no inference provider — the model page simply says it isn't deployed. To run it you download ~55 GB and serve it yourself; an unquantized 27B vision-language model is a multi-GPU job, not a laptop one.

## How you'd actually try it

1. `hf download OpenMOSS-Team/ETA-RL-27B` and keep all eight shards plus `chat_template.jinja` and `processor_config.json` together — the card is explicit that prompts must be formatted with the bundled template.
2. Add the DSpine draft model if you want speculative decoding.
3. Point one of the five harnesses at it and connect the Clean MCP server; the repo's `robot_sdk/` is the real-hardware path, the simulator path is the one the benchmarks used.
4. Validate in simulation before anything physical, with independent hardware limits and human supervision — the card's own wording.

Worth noting for relay users: `api.poixe.com/v1/models` listed 188 IDs on 2026-12-27 01:00 CST and none of them is a robotics or embodied model. This class of checkpoint lives on your own GPU, not behind an API key — the gateway world is still text, vision and image generation. (If you do self-host behind an OpenAI-compatible server, everything you already wrote for base-URL switching keeps working.)

## Sources

- [Hugging Face — OpenMOSS-Team/ETA-RL-27B](https://huggingface.co/OpenMOSS-Team/ETA-RL-27B) (model card, read 2026-12-27)
- [Hugging Face API — model metadata](https://huggingface.co/api/models/OpenMOSS-Team/ETA-RL-27B) (createdAt, safetensors params, downloads)
- [Hugging Face — OpenMOSS-Team/ETA-RL-27B-DSpine](https://huggingface.co/OpenMOSS-Team/ETA-RL-27B-DSpine)
- [OpenETA project page](https://openmoss.ai/OpenETA/) — demos and technical report link
- [OpenETA technical report (PDF)](https://openmoss.ai/OpenETA/static/pdfs/openeta-technical-report.pdf)
- `https://api.poixe.com/v1/models` — 188 model IDs, 2026-12-27 01:00 CST
