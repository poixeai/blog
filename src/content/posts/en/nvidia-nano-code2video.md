---
title: "Nvidia open-sourced nano-code2video: code builds editable Blender 3D films, with a $4,518.60 rally demo (515 agents, 33 hours)"
pubDatetime: 2026-12-25T22:20:00Z
modDatetime: 2026-12-25T22:20:00Z
description: "NVlabs/nanolize now ships nano-code2video: a skill and a multi-agent harness that write Blender code instead of pixels. The 40-second rally demo: 515 agents, 6.28B tokens, $4,518.60 in model fees, 731 GPU hours — plus what it takes to run."
tags: [nvidia, blender, open-source, coding-agents, cost-per-task]
draft: false
ogImage: "../../../assets/images/blog/nvidia-nano-code2video-cover.jpg"
---

![GPT-6.3 Astra + nano-code2video compared with GPT-Ada on a rally car scene: mesh on the left, final render on the right](../../../assets/images/blog/nvidia-nano-code2video-cover.jpg)

*The rally comparison page: GPT-6.3 Astra with nano-code2video (top) vs GPT-Ada (bottom), mesh on the left, final render on the right. Image: nanolize.github.io/nanolize-rally.*

On December 24, 2026, Nvidia's NVlabs merged `nano-code2video` into its [nanolize repository](https://github.com/NVlabs/nanolize) under Apache 2.0. The idea is the reverse of a video model: instead of sampling pixels, AI coding agents write Blender Python that builds the scene geometry, animates cameras, syncs sound, and renders the film. What you keep is a `.blend` scene and the code, not a clip you can only prompt again.

The showcase is a 40-second first-person rally drive called *Rally in the Rain*: a car modeled down to the chassis, tire physics, muddy water wiped off the windshield. According to the team's figures, it took **515 agent sessions, 33 hours, 6.28 billion tokens and $4,518.60 in model fees**, plus **731.30 GPU hours** of rendering on a Slurm cluster.

## What is actually in the repo

Two pieces, with different hardware needs:

- **Nano Code2Video skill** — a single agent writes code for 3D scenes, camera motion and synced audio. Copy it into your agent's skills folder, no daemon: `mkdir -p ~/.claude/skills/nano-code2video && cp -R nano-code2video/skill/. ~/.claude/skills/nano-code2video/`. The README lists the same pattern for Codex (`~/.codex/skills/`), Gemini/Antigravity and Cursor.
- **nano-code2video harness** — a research preview that coordinates multiple agents to build scenes, compare shots, review and render on a Linux Slurm cluster. The full example needs one node with four CUDA GPUs, Blender 4.5 LTS, FFmpeg and bubblewrap, plus Codex CLI and Claude Code logins. A CPU smoke test with stand-in agents runs first without model charges; the "Marble" sample outputs a 960×540 four-second clip.

![GitHub social preview card for NVlabs/nanolize: Start nano. Stay nano., 15 contributors, 3k stars, 219 forks](../../../assets/images/blog/nvidia-nano-code2video-2.png)

*The NVlabs/nanolize card (captured 2026-12-26; the repo had 3,008 stars and 219 forks when queried through the GitHub API that day). Image: GitHub.*

## The bill, film by film

The README publishes production numbers for seven films. "Agents" counts sessions with recorded usage, "model cost" uses historical rates and excludes GPU charges, and "GPU hours" is allocated capacity including time between renders.

| Film | Length | Agents | Tokens (M) | Model cost | GPU hours |
|---|---|---|---|---|---|
| Apollo 11 | 232s | 14,271 | 23,381 | $14,660.39 | 500.43 |
| Rally in the Rain | 40s | 515 | 6,281 | $4,518.60 | 731.30 |
| Space Elevator | 28s | 1,103 | 1,833 | $1,211.43 | 39.44 |
| Nano Interstellar | 30s | 761 | 1,039 | $703.72 | 25.40 |
| The Last Bowl | 30s | 364 | 1,088 | $691.30 | 41.18 |
| Relay Station | 15s | 172 | 598 | $376.60 | 22.81 |
| The Watchmaker | 15s | 181 | 548 | $358.44 | 25.08 |

Divide the two columns: the blended cost lands at **$0.63–$0.72 per million tokens** across these productions, i.e. the bill is all tokens, not Blender. Per finished second that is $23–$25 for the cheap 15–30 second shorts and **$113 per second** for the rally film, which burned more GPU hours (731.30) than Apollo 11 (500.43) despite being roughly one-sixth as long.

## How the rally demo was made

The team paired the harness with a publicly available model, GPT-6.3 Astra, rather than a frontier system they could not access. The team claims the output matches the rally scene OpenAI showed with GPT-Ada, the research model OpenAI has restricted to Voyager partners and not released. Claimed details on the demo include 480 Hz tire physics sampling and a switch from rain to sun — those are the developers' own numbers, not an independent benchmark.

The other half of the repo is the "nano" coding discipline: a `nano-coding` skill tries to make agents write lean code on the first pass instead of trimming afterwards. Across 23 side-by-side procedural video comparisons (without vs. with nano-code2video), the README reports average **51.4% smaller code, 68.7% fewer session tokens and 53.2% lower cost**. That is the team's own comparison set, so treat the percentage as a vendor claim.

## Why code instead of pixels

A video model gives you a finished clip; changing the weather means regenerating. Here the agent writes a scene file, renders it, looks at frames, reviews and re-renders. You can open the result in Blender, move a camera, change a shader, and render again — and the physics is whatever code and Blender's simulation can do. That is also why the cost can be measured in agent sessions rather than GPU seconds alone: the iteration loop is code review, not sampling.

## What it costs to try, and where a gateway fits

If you only want the skill, the cost is your coding agent's tokens on one scene. If you want the multi-agent harness, add a Slurm cluster with a four-GPU node and expect the numbers above — the README warns that the printed `supply` command requests the GPU node and starts paid model sessions.

Because the bill is token-driven, the model you plug in matters. On [Poixe AI](https://poixe.com/pricing) the same token-heavy loops run at official list prices with the platform's 8.0 折 discount (for example `deepseek-v4-flash` lists at about $0.30/$1.19 per million input/output tokens, roughly $0.24/$0.96 after the discount). That changes the arithmetic, not the benchmark: the $4,518.60 figure came from GPT-6.3 Astra, and a cheaper model will produce different scenes.

## Sources

- [NVlabs/nanolize on GitHub — README, production table, cost notes, Quick Start](https://github.com/NVlabs/nanolize)
- [Rally in the Rain comparison page](https://nanolize.github.io/nanolize-rally/)
- [The Decoder: Nvidia's open-source nano-code2video agent turns code into editable 3D scenes](https://the-decoder.com/nvidias-open-source-nano-code2video-agent-turns-code-into-editable-3d-scenes/)
- [Poixe AI pricing (official list prices at 8.0 折)](https://poixe.com/pricing)
