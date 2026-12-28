---
title: "Dexmal open-sources DM1-Flash: a 5B robot model at 62.92% on 178 real tasks, 11× GPT-6.3 Astra's hourly throughput (December 2026)"
pubDatetime: 2026-12-28T08:40:00Z
modDatetime: 2026-12-28T08:40:00Z
description: "Dexmal released DM1-Flash on December 28 under Apache 2.0: a 5-billion-parameter robot foundation model that succeeded in 336 of 534 real-world trials (62.92%), 64.25 s per success and 24.86 successes per hour. GPT-6.3 Astra scores higher (74.16%) but takes 1,028 s per success. On RoboChallenge Zero it gets 35.00%."
tags: [open-weights, robotics, embodied-ai, huggingface, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/dexmal-dm1-flash-5b-robot-model-cover.jpg"
---

![Dexmal's DM1-Flash banner: DM1-Flash — Towards Dexterous Intelligence](../../../assets/images/blog/dexmal-dm1-flash-5b-robot-model-cover.jpg)

*The DM1-Flash banner from Dexmal's OpenDM repository (README original, downloaded 2026-12-28).*

On December 28, embodied-AI company Dexmal released **DM1-Flash**: a 5-billion-parameter robot foundation model, with weights and inference code on GitHub (`dexmal/opendm`), Hugging Face and ModelScope, under Apache 2.0. Chinese press coverage led with one number — 336 successes in 534 zero-shot real-robot trials across 178 tasks, a **62.92%** success rate.

The more interesting part is who it is compared against. In the same table, GPT-6.3 Astra reaches 74.16%, but averages 1,028.37 seconds per successful task and only 2.26 successes per hour. DM1-Flash: 64.25 seconds, 24.86 per hour.

## What was actually released

| Item | Detail |
| :--- | :--- |
| Model | DM1-Flash (also written DM1.0-Flash in Chinese coverage), 5B parameters (HF safetensors counts 5,399,509,568 F32 parameters) |
| Base | Model card lists `base_model: Qwen/Qwen3.5-4B` |
| License | Apache 2.0 |
| Repos | GitHub `dexmal/opendm` (2,602 stars, 162 forks, GitHub API on 2026-12-28 16:25 CST); HF `Dexmal/DM1-Flash`; ModelScope |
| Runtime | Companion open-source framework Dexinf (Rust + CUDA), Docker image `dexmal/dexinf:runtime-0.1.0` |
| GPUs | Both modes tested on a single RTX 4090 (24GB); RTX PRO 6000 Blackwell and H100 80GB HBM3 also supported (GPU detection verified only) |
| Footprint | ~21 GiB free host RAM at startup, 20.2 GiB disk for the model |
| API | HTTP `POST /v1/infer`, 50 action steps at 30 Hz; `mode=no_cot` emits actions directly, `mode=cot` returns thinking text first |
| Robots | 9 `robot_type` profiles (piperx, aloha, arx5, yam, dosw1, franka, so101, so101_nexarm, nexarm) |

![GitHub page for dexmal/opendm: Apache-2.0, 2.6k stars, README topped by the DM1-Flash banner](../../../assets/images/blog/dexmal-dm1-flash-5b-robot-model-2.png)

*The `dexmal/opendm` repository on GitHub: Apache-2.0, 2.6k stars, 162 forks. Screenshot 2026-12-28.*

## Where 62.92% comes from, and who else is in the table

This is a **self-built** Dexmal evaluation: 178 tasks, three initial layouts each, 534 trials total, 336 successes in Thinking mode. The model card's comparison:

| Model | Success rate | Time per success | Successes per hour |
| :--- | ---: | ---: | ---: |
| DM1-Flash (Thinking) | **62.92%** | 64.25 s | **24.86** |
| DM1-Flash (Non-Thinking) | 54.87% | — | — |
| DM0.5 (previous generation) | 24.16% | 63.29 s | — |
| Skydive | 34.27% | 264.71 s | 3.94 |
| GPT-6.3 Astra | **74.16%** | 1,028.37 s | 2.26 |

Two different claims live in that table. On ceiling accuracy the 5B model trails Astra by 11.24 points. On work completed per hour it is roughly 11× Astra and 6.3× Skydive (the hourly rate counts failed trials' time too). Turning Thinking off drops it to 54.87% — so those 8.05 points are what the extra reasoning buys.

## The public benchmarks are less flattering

Beyond its own suite, the card lists four public benchmarks, all with the same checkpoint and no task-specific fine-tuning:

| Benchmark | Setting | DM1-Flash | Others |
| :--- | :--- | ---: | :--- |
| RoboChallenge Zero | Real-world zero-shot, 8 tasks / 40 trials | 35.00% (166.13 s per trial, fastest of 12 models) | GPT-6.3 Astra 70.00%, Gemini 4 Neon 62.50%, Claude Opus 5.6 55.00% |
| LIBERO-PRO | Simulation, 10,000 trials | 75.14% | π0.5 (fine-tuned) 53.20% |
| RoboLab | Simulation, 120 tasks | 61.25% | TG-WGI-RSI 61.00% |
| RoboDojo-Sim | Simulation, 42 tasks | 35.03% (score 44.41) | DM0.5 19.34% |
| LocoManiLab | Humanoid SFT, simulation, 234 tasks | 50.26% (80.57% under domain randomization) | DM0.5 42.70%, π0.5 36.50% |

The real-world zero-shot row is the honest positioning: 35.00% on RoboChallenge Zero against 70.00% for Astra and 62.50% for Neon — half the accuracy. Its selling point is speed and cost (5B, one card), not the accuracy ceiling.

## Cross-embodiment and vision

- One checkpoint, eight robot configurations, 78 tasks, zero-shot: W1 88.46%, Franka 69.23%, YAM 60.26%, ALOHA 48.72%, dual ARX5 47.44%, single-arm SO-101 38.46%, dual PiperX 33.33%; the unseen SO-101 + NexArm setup scores 23.08%. It transfers, but it isn't uniform.
- On 13 embodied vision-language benchmarks the zero-shot average is 76.39: above PhysBrain 1.5 (8B) at 74.35, about 10 points below GPT-6.3 Astra (86.06) and Gemini 4 Neon (86.66).
- DM0.5, the previous model, is officially supported in Hugging Face LeRobot; DM1-Flash currently ships only through the OpenDM repo and the Dexinf runtime.

## Running it

```bash
docker pull dexmal/dexinf:runtime-0.1.0
hf download Dexmal/DM1-Flash --local-dir ./dm1-flash
docker run --rm -d --name dexinf-dm1 --gpus 'device=0' -p 127.0.0.1:8000:8000 \
  --mount type=bind,src="$(realpath ./dm1-flash)",dst=/models/dm1-flash,readonly \
  dexmal/dexinf:runtime-0.1.0 serve-checkpoint --model /models/dm1-flash --candidate
```

Wait on `GET /ready`, then send multi-view images, joint state and a task string to `POST /v1/infer` to get 50 action steps back. The repo bundles a synthetic PiperX sample (`examples/piperx`) plus `infer.py`; add `--mode cot` for Thinking.

## Caveats worth keeping

- **62.92% is vendor-run**, not a third-party replication. And "24.86 successes per hour" versus "64.25 s per success" are different denominators — the hourly figure includes failed trials.
- The opponent numbers in the 178-task suite (Skydive 34.27%, Astra 74.16%) are not the same tasks as RoboChallenge Zero (Astra 70.00%). Don't stitch them into one curve.
- Hardware is not "any GPU": RTX 4090 D, H100 PCIe and H200 are explicitly unsupported, and startup wants ~21 GiB of host RAM.
- Weights and inference code are open; training is not. The README's training section says SFT code and the fine-tuning guide will be published later.

## For API-gateway users

One reality check, verified 2026-12-28 16:30 CST: `https://api.poixe.com/v1/models` lists 188 model IDs, and one of them is **`gpt-6.3-astra`** — the model on the other side of that table. Poixe's price list puts it at $8 input / $0.4 cached / $40 output per million tokens, which at the 8-fold discount comes to $6.40 / $0.32 / $32, with top-ups from $5. The OpenAI-compatible endpoint is `https://api.poixe.com/v1`.

DM1-Flash's 20.2 GiB VLA checkpoint is not behind any gateway, though: it emits 50 steps of joint or TCP actions at 30 Hz and has no model ID — you download the weights and run them on your own card. Embodied models and API gateways are still two separate worlds.

## Sources

- [GitHub — dexmal/opendm](https://github.com/dexmal/opendm) (Chinese and English README: runtime requirements, API fields, license; read 2026-12-28)
- [Hugging Face — Dexmal/DM1-Flash](https://huggingface.co/Dexmal/DM1-Flash) (model card: 178-task real-world table, cross-embodiment table, 13 vision-language benchmarks)
- [Hugging Face API — Dexmal/DM1-Flash metadata](https://huggingface.co/api/models/Dexmal/DM1-Flash) (5,399,509,568 F32 parameters; `base_model: Qwen/Qwen3.5-4B`)
- [GitHub API — dexmal/opendm](https://api.github.com/repos/dexmal/opendm) (2,602 stars, 162 forks, Apache-2.0; 2026-12-28 16:25 CST)
- [DM1-Flash technical report (PDF)](https://dexmal.github.io/opendm/paper/DM1-Flash-Towards-Dexterous-Intelligence.pdf) and [tech blog](https://www.dexmal.com/blog/dm1-flash)
- Economic Observer and Beijing News, 2026-12-28 (178-task evaluation; stacking 15.8%→64.9%, bimanual handover 9.5%→57.1% — Dexmal's own figures)
- `https://api.poixe.com/v1/models` (188 model IDs, 2026-12-28 16:30 CST); `https://backend.poixe.com/api/tool/price_v2` (`gpt-6.3-astra`, `level_config` 0.8)
