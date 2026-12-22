---
title: "OpenAI GPT-Ada for game development: two playable prototypes in two weeks, and a 600-object destructible town"
pubDatetime: 2026-12-22T13:00:00Z
modDatetime: 2026-12-22T13:00:00Z
description: "OpenAI's December 21, 2026 post shows what GPT-Ada (its first Voyager model) can do for game studios: a playable CRITTERZ film tie-in and an Unreal Engine 5.9 original built by a small team in about two weeks, ~600 fracture-ready objects, a wooden duck asset in 4 hours that usually takes artists days, and prompt workflows you can copy."
tags: [openai, gpt-ada, voyager, game-development, unreal-engine]
draft: false
ogImage: "../../../assets/images/blog/gpt-ada-game-development-2.png"
---

![OpenAI's game development hero image](../../../assets/images/blog/gpt-ada-game-development-2.png)

*OpenAI's "The future of game development" hero image (openai.com, December 21, 2026).*

On **December 21, 2026**, OpenAI published a post titled *Next-generation game development* about what its newest models can do for studios. The hook is simple: two playable game prototypes made in about **two weeks**, both built with **GPT-Ada** — the first model available through OpenAI's gated **Voyager** program — together with Codex.

## What GPT-Ada does in the post

OpenAI describes GPT-Ada as creating editable 3D worlds: character and terrain geometry, textures, materials, animation, shaders and physics, with artists retaining fine control. Two projects are shown:

**1. CRITTERZ (film tie-in).** OpenAI worked with producers from Native Foreign and Amersia to turn their upcoming animated film *CRITTERZ* into a playable island. GPT-Ada recreated the film's protagonist **Skye** and the island from footage and 2D concept art, then generated animation for situations the film never animated (for example, Skye shaking off water after climbing out of a pond). A custom tool called **Character Studio**, built with Codex, lets artists adjust eyebrows, eyelids and mouth separately. Mission layouts were planned in 3D with Codex: OpenAI says the team was playtesting a quest about **an hour** after handing the model the map and details. The game is a research preview download for Mac/Windows, about 1.8 GB.

![Skye, the protagonist of CRITTERZ, rendered from film footage and concept art](../../../assets/images/blog/gpt-ada-game-development-cover.webp)

*Skye, the CRITTERZ protagonist rebuilt in 3D by GPT-Ada (openai.com, December 21, 2026).*

**2. Bite Size Town (original).** A small internal team built the game from scratch in **Unreal Engine 5.9**, after consulting Epic Games experts on art, design, gameplay, lighting, physics and rendering. Brainstorming started with ChatGPT Image 2.6; with GPT-Ada the team could play early versions of multiple ideas in an afternoon and tested dozens of prototypes before picking the one where you start as a tiny stapler eating a wooden apple and grow until you can bite the house. The hard part is scale: about **600 objects** each designed to fracture believably at different sizes.

Their example: a wooden duck asset. GPT-Ada produced the 3D model, **16 larger chunks and 37 smaller fragments**, their meshes, textures, aligned wood grain, colour-differentiated surfaces and simple collision shapes, then set up nested geometry collections for Unreal's Chaos physics and the biting animation — in **4 hours**, where OpenAI says an artist often needs several days or up to a week.

## The demo workflow: concept art → 3D → animation → VFX

The post also walks through single-asset tasks with prompts, showing that higher reasoning intensity and longer "sustained mode" runs (2h / 4h / 8h / 12h) improve quality. Examples include turning a 2D ferret-astronaut concept into a rigged, textured 3D model; animating idle, walk, jump and landing in microgravity; and adding a magnetic-boot VFX with generated sound. Prompts ask for a GLB, a 10-second orbit video, an editable rig, a self-contained playable demo and a preview MP4 — examples were built with Unity CLI, Unreal Engine and Blender.

Unity's SVP and Chief AI Officer **Felix Thé** is quoted saying the models made a big leap in spatial reasoning, and that representing 3D scenes as intermediate code lets creators iterate on scenes from an empty Unity scene up to city scale.

## What to keep in mind

- This is **OpenAI's own launch post**; the timings (4 hours vs. a week, one afternoon vs. weeks) are the company's comparisons, not independent benchmarks.
- Both games are **prototypes / research previews** (CRITTERZ is ~1.8 GB, "may not run on all devices").
- GPT-Ada is gated: it is available to some enterprises and research organisations through **Voyager**; OpenAI links an interest form for studios (no public pricing).

## Sources

- OpenAI, "Next-generation game development" (December 21, 2026): https://openai.com/zh-Hans-CN/index/next-generation-game-development/
- OpenAI Voyager (access program): https://openai.com/index/voyager/
