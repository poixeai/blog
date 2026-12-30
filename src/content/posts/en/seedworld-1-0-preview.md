---
title: "ByteDance SeedWorld 1.0 Preview: a programmable world model you steer with WASD, a mouse and a sentence (December 2026)"
pubDatetime: 2026-12-30T02:00:00Z
modDatetime: 2026-12-30T02:00:00Z
description: "Seed released SeedWorld 1.0 Preview on December 29: a world model where you set the rules, drag an object's path, move the camera through a frozen moment and get native audio. Invited enterprise partners only — no public API, no price, no open weights."
tags: [seedworld, world-model, bytedance, ai-video]
draft: false
ogImage: "../../../assets/images/blog/seedworld-1-0-preview-cover.png"
---

![ByteDance SeedWorld concept art — a landscape stepping out of a flat image into a 3D world](../../../assets/images/blog/seedworld-1-0-preview-cover.png)

*SeedWorld's official launch art: a flat image extended into a scene with spatial depth. Source: ByteDance Seed blog, 2026-12-29.*

ByteDance's Seed team launched SeedWorld 1.0 Preview on the evening of December 29, 2026. The pitch is not "better text-to-video". It is a world model you can program: you define the rules of a scene, then control the layout, the motion, the camera and the event logic separately.

Seed calls it a **Programmable World Model** paradigm, and says the same control surface can be exposed as an interface for the next generation of world models. That is the part worth watching.

## What it actually does

The launch post lists three headline capabilities, with demos to match:

- **State-of-the-art world simulation.** Realistic scenes rendered consistently from different viewpoints, from physical prediction to long-horizon simulation.
- **Precise control and interaction.** Define the rules of a scene; drive a character with keyboard, mouse or natural language; drag an object on screen to draw the path it should follow.
- **Robot task capability validated on physical robots.** A robotics-adapted SeedWorld works as an interactive simulator; VLA policies trained inside it with reinforcement learning succeeded more often on real robots.

## Four demos that explain the idea

| Demo | What you see |
|---|---|
| 4D worlds from 3D layouts | Built from images, videos, sketches or 3D shapes. A 3D layout plus motion trajectories links several still scenes into a 4D world — the published example walks a boy through one painting after another, treating canvases as spaces you can enter |
| Novel viewpoints and bullet time | Given a video and a camera path, the model renders views that were never in the input; a second mode freezes the moment while the camera keeps moving |
| Keyboard plus one sentence | In a single continuous interaction, WASD moves a character across a tabletop, then a text instruction makes it grab a tea-bag string and climb the rim of a cup |
| Physics, memory, audio | Gravity, inertia and collisions are simulated (a trampoline mat deforms and rebounds the ball); objects that leave the frame are remembered when the camera returns; ambient sound, dialogue, lip movement and music are generated together |

Down the page there is a dinner-table scene that switches between speakers, and a three-door world that hops between a golden forest, a snow village and a red-maple courtyard while keeping each room consistent with the first visit.

## The benchmark table

SeedWorld 1.0 Preview claims first place on five public benchmarks. The numbers below are the vendor's own, "data as of December 15, 2026", in each benchmark's original units — all five are self-reported, none has an independent leaderboard score yet.

| Benchmark | What it measures | SeedWorld 1.0 Preview | Previous best |
|---|---|---|---|
| WBench | Interactive navigation | 87.64 | 85.68 (MiracleVision-World) |
| Camera Movement | Camera control | 1612 | 1434 (Atlas) |
| Physics-IQ Verified | Physical prediction | 61.00 | 55.10 (Cosmos3-Super) |
| AV-Phys Bench | Audio-visual physics | 82.46% | 63.43% (Seedance 2.5) |
| SANA-WM-Bench | Long-horizon simulation | 83.01 | 81.86 (LingBot-World) |

![SeedWorld 1.0 Preview benchmark chart](../../../assets/images/blog/seedworld-1-0-preview-2.png)

*The official benchmark chart from the SeedWorld launch post. All scores are vendor-reported, data as of 2026-12-15.*

On the robotics side, Seed used SeedWorld to roll out multi-step interaction trajectories for a VLA policy: after each action it predicted how the environment would change, and the policy used that prediction to pick its next move. Physical robot success rates rose as RL compute scaled from 1× to 64×, according to the launch chart.

## What is missing: no API, no price, no weights

This is the catch, and the launch post does not hide it: **SeedWorld 1.0 Preview is available to invited enterprise partners only**, with a waitlist on the model page at seed.bytedance.com/seedworld. The post lists no API, no price and no open weights.

Third-party model directories add specifics that the official blog does not contain — a Volcengine Ark model ID `doubao-seed-world-1-0-preview-261215`, 720p 16:9 output at 24 fps, sessions capped at 60 seconds, SDK packages named `arkruntime` and `@volcengine/seed-world`, and an enterprise whitelist. Treat those as unconfirmed until Seed or Volcengine publishes them.

For API users today, that means there is nothing to call. Poixe's `/v1/models` list, checked on 2026-12-30, carries no SeedWorld or Seedance video model IDs — the ByteDance entries there are the `doubao-seed-1-6` chat models, plus image models such as `nano-banana` and `nano-banana-pro`. Video world models from Seed are, for now, a demo-video story rather than an API story.

## Why it matters

Most generative video hands you a finished clip. SeedWorld is built to be entered and changed while it runs, and its control — spatial layout, object motion, camera, event logic — is factored into pieces a developer could invoke. The robotics experiment is the more interesting half: a world model used as a training simulator for real hardware, not a way to make prettier footage.

If the invited-preview becomes a paid API, it lands in the same bracket as video-generation models sold per second; until then the honest answer to "how much does SeedWorld cost" is that nobody outside the preview knows.

## Sources

- ByteDance Seed — [World Model SeedWorld Launch](https://seed.bytedance.com/en/blog/world-model-seedworld-launch) (Dec 29, 2026; official images and benchmark chart taken from this post)
- ByteDance Seed — [SeedWorld model page and waitlist](https://seed.bytedance.com/seedworld)
- Poixe — [Models list](https://api.poixe.com/v1/models) (checked 2026-12-30) and [pricing](https://poixe.com/pricing)
