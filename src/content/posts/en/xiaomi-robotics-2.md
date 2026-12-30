---
title: "Xiaomi-Robotics-2: one set of weights, 200+ unseen tasks, 3,294 boxes in 20 hours — but the weights and API are not out yet (December 2026)"
pubDatetime: 2026-12-30T11:15:00Z
modDatetime: 2026-12-30T11:15:00Z
description: "Xiaomi Robotics published Xiaomi-Robotics-2 (XR-2) on December 30, 2026: 200+ open tasks with no fine-tuning, 78.1% average progress and 54.2% success on 48 tasks, two robots folding 3,294 boxes in 20 hours at the EV factory, and a 69.2% RoboCasa365 score. The GitHub repo has 18 stars and two files: README and LICENSE."
tags: [xiaomi, robotics, embodied-ai, open-weights]
draft: false
ogImage: "../../../assets/images/blog/xiaomi-robotics-2-cover.png"
---

![Xiaomi-Robotics-2 official page header, 研究 · 2026.12.30, with Report / Code / Hugging Face / ModelScope buttons](../../../assets/images/blog/xiaomi-robotics-2-cover.png)

*The Xiaomi-Robotics-2 page on robotics.xiaomi.com, published 2026-12-30.*

Xiaomi Robotics published **Xiaomi-Robotics-2** (XR-2) on December 30, 2026 — a generalist robot foundation model whose pitch is simple: one model, one set of weights, no fine-tuning, and it still gets through more than 200 tasks in rooms it has never seen. The company says the model will be open-sourced "in the near future" and offered as an API. As of today, neither the weights nor the API exists.

## The headline numbers

| Claim | Number |
|---|---|
| Open tasks completed with no fine-tuning | 200+ |
| 48-task open evaluation: average progress / success rate | 78.1% / 54.2% |
| Six complex manipulation tasks, <2 h of fine-tune data | >2× the success of XR-1 and π0.5 |
| Same six tasks with equal data to 5× baselines (<10 h) | matches XR-1 and π0.5 |
| Xiaomi EV Super Factory box-folding station | 2 robots, 20 hours, 3,294 boxes |
| Home laundry task (load, wash, fold, store) | >25 minutes, no human handover |

![Three stat cards on the official page: 200+ open tasks, >2× success rate, 20 hours of continuous factory work](../../../assets/images/blog/xiaomi-robotics-2-2.png)

*The official page's three headline numbers, 2026-12-30.*

## What "out of the box" is being tested

The 48-task evaluation spans six dimensions — relocation, alignment, reorientation, articulation, reshaping and tool use. Separately, the model ran seven tasks in unseen real-world spots (offices, homes, everyday settings) where the training data never contained a robot operating that object: retrieving a finished part from a 3D printer, pushing a cart, turning on a faucet, combing someone's hair, using an electric kettle, mopping the floor and picking up a parcel.

For the "cheap adaptation" claim, Xiaomi picked six manipulation tasks — box closing, unflipping clothes, packing a phone, scooping rice, waste cleanup, packing a toolbox — and fine-tuned both XR-2 and the baselines on all of the demo data (under 10 hours per task) and on 20% of it (under 2 hours per task). At 20% data, XR-2's average success rate is more than twice that of XR-1 and π0.5; at 100% data it ties them.

On third-party leaderboards Xiaomi reports three first places: 69.2% average task success on RoboCasa365 (the Non-agentic board), 11.8 points above XR-1 — the same page notes GPT-6.2-Astra at 59.0% and Claude Opus 5.5 at 28.0% in RoboCasa365's own evaluation. XR-2 also takes HumanoidDojo (30.8% across 40 tasks in apartments, offices, stores and factories) and Loco-Mani Arena (47.9% over 234 tasks).

## How the model is built

XR-2 uses a vision-language model as its backbone and a Diffusion Transformer as the action head, with flow matching over action chunks. Three design choices are worth noting:

- **Multi-frame context.** The model sees history, so it can tell two visually similar stages apart and correct itself — the page's example is a grasp that failed because the arm didn't reach far enough, retried with a longer reach.
- **Language action prediction.** Translations, rotations, grasping and releasing are written as structured text and supervised with next-token prediction on the VLM backbone, which is the trick that lets data from human first-person video, UMI rigs and 20+ robot hardware configurations share one representation.
- **Asynchronous prefill.** A >10B-parameter model with long history is too slow for a real control loop, so history is pre-encoded into a KV cache while the robot is still executing the previous action chunk.

## What is actually released

Here is where the announcement gets thin. The GitHub repository `XiaomiRobotics/Xiaomi-Robotics-2` is Apache-2.0 and contains exactly two files: `README.md` and `LICENSE`. Its badges read "Paper — Coming Soon", "Hugging Face — Coming Soon" and "ModelScope — Coming Soon", and the only entry in the update log is the December 30 technical blog post. The API link in the site's own navigation bar is a placeholder (`href="#"`, tooltip "Coming soon").

The page's closing section says Xiaomi will open-source the model in the near future and provide an API service, and invites collaboration by email at mi-robotics@xiaomi.com. When I checked at 19:06 CST on December 30, the repository had 18 stars and there was no weights download anywhere.

Also worth reading the 54.2% success rate plainly: that is a bit more than half of the 48 open tasks completed without a human nearby. The capability jump over XR-1 is real, but a robot that fails roughly one open task in two is not a home appliance, and the "20 hours" factory demo is a folding station — a narrow, repetitive job — not a general factory worker. The home demo needed an LLM doing the task planning on top.

## Does it matter for an API buyer?

Not yet. `GET https://api.poixe.com/v1/models` on December 30, 2026 returned 188 model IDs — Claude, GPT, Gemini, DeepSeek, Qwen, Kimi, Grok and image models — and no Xiaomi or robotics model of any kind, which matches the fact that Xiaomi has published no endpoint, no pricing and no model card. If you want to evaluate XR-2 today, the only path is waiting for the Hugging Face or ModelScope release the README promises. When an API does appear, the thing to compare will be cost per task and success rate, not cost per token: this class of model bills by inference time, and Xiaomi's own page measures value in folded boxes per hour.

## Sources

- Xiaomi Robotics technical blog (2026-12-30): https://robotics.xiaomi.com/zh/xiaomi-robotics-2.html
- GitHub repository (Apache-2.0, README + LICENSE only): https://github.com/XiaomiRobotics/Xiaomi-Robotics-2
- RoboCasa365 leaderboard: https://robocasa.ai/leaderboard.html
- HumanoidDojo leaderboard: https://humanoiddojo.github.io/leaderboard/
- Loco-Mani Arena leaderboard: https://locomanilab.github.io/leaderboard.html
- Poixe model list: https://api.poixe.com/v1/models; pricing: https://poixe.com/pricing
