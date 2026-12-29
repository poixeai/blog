---
title: "GPT-6.3 Astra wrote its own C++ path tracer: a walkable drained pool in the browser, and a 20-second film"
pubDatetime: 2026-12-29T00:45:00Z
modDatetime: 2026-12-29T00:45:00Z
description: "Hayden Bleasel asked GPT-6.3 Astra for a photorealistic place to walk around in a browser tab. It wrote a C++ path tracer, baked global illumination at 768 samples per lightmap pixel and had a playable build 28 minutes later. The same week it wrote a C++/Metal renderer for a 20-second film."
tags: [openai, gpt-6-3-astra, coding-agents, demos]
draft: false
ogImage: "../../../assets/images/blog/gpt-6-3-astra-afterlight-cover.png"
---

![Afterlight: afternoon sun through arched windows onto the steps of a drained pool](../../../assets/images/blog/gpt-6-3-astra-afterlight-cover.png)

*Afterlight, the game GPT-6.3 Astra built inside Codex. The sun stays put; the puddles' reflections update as you walk. Source: OpenAI Developers blog, "Building a photorealistic browser game with GPT-6.3 Astra".*

Most "model wrote a game" posts end at a single HTML file with a canvas. This one ended with a **C++ path tracer**, a baked global-illumination pipeline and a 4K resolution setting — built in Codex by GPT-6.3 Astra over an afternoon. Hayden Bleasel, who lists himself as API at OpenAI, wrote up the build on OpenAI's developer blog and posted the companion film on X on December 26, 2026.

Two deliverables came out of it: **Afterlight**, a first-person walk through an abandoned municipal swimming pool that runs at [afterlight-piscine-des-ormes.openai.chatgpt.site](https://afterlight-piscine-des-ormes.openai.chatgpt.site/), and **"2 AM"**, a 20-second short.

## The 20-second film

Per his post: "It wrote a C++/Metal renderer for this 20-second film, then simulated six seconds of rain before the first frame just to get the windshield wet. The neon sign is on the whole time. You get one wipe to read it."

![Frame from the 20-second film "2 AM": car interior, rain on the windshield, dashboard clock reading 2:00](../../../assets/images/blog/gpt-6-3-astra-afterlight-2.png)

*A frame from "2 AM" (t = 12s): the dashboard clock reads 2:00, the neon sign behind the rain is still unreadable. Source: [@haydenbleasel](https://x.com/haydenbleasel/status/2136885292489679076), 2026-12-26.*

The trick is that the six seconds of simulated rain exist only so the first frame has beads and streaks on the glass. Nothing in the clip is footage.

## How Afterlight was built

The opening prompt, as published (lightly edited for length):

```text
Build a photorealistic first-person scene in the browser with global illumination and high dynamic range (HDR). I'd like an abandoned building with graffiti and signs that people have been living there. It's golden hour outside. Sunlight comes through broken walls and windows and lights up parts of the interior.

It should feel like walking around with a body camera. Start in an empty project and leave the neighboring projects alone. Use reference images, inspect what you render, and split up the work among agents where it helps.
```

The timeline from the write-up:

| Milestone | Time from first prompt |
|---|---|
| Playable workshop link (Persistent mode) | 28 minutes |
| Asking for a drained pool, testing at 4K | before the first hour |
| A later lighting bake on his Mac | about 41 minutes of CPU time |

Astra chose the stack itself: **Three.js + WebGL 2** for meshes, cameras and drawing, **Vite** to build, **sharp** for textures, **Playwright** to inspect the running game, and **ChatGPT Images** to draw a concept frame of the pool before modelling it. Sound is synthesised in the browser with the Web Audio API; HDR output goes through WebGPU on displays that support it.

## The lighting is the interesting part

Astra split the problem instead of chasing real-time global illumination:

- **Baked diffuse light.** A CPU path tracer runs backwards from points on the walls and floor, traces rays out into the room and checks whether sunlight can reach the spots they hit. It bakes the result into lightmaps — an average of **768 samples per lightmap pixel, up to five bounces per path** in the first pool — plus a grid of light probes for objects without their own map.
- **Real-time reflection.** Puddles use a planar reflection rendered from a mirrored camera every frame; glazed wall tiles use reflection probes, so the window reflection slides across the glaze as you strafe.
- **A flashlight that bounces once.** A second view from the light samples surfaces in the beam; the GPU estimates one bounce and updates a small grid of samples near it.
- **2.4 million rubble fragments.** After "can we have 100 times as much clutter", Astra generated them procedurally and culls anything hidden in another room.

The game ships two lightmaps per surface — direct skylight and bounced light — so pressing `G` toggles the bounce and you can see what it adds. On a 4K display the author found the quality setting capped frames at 2.35 million pixels; Astra added a native-resolution option and printed real pixel dimensions in the menu (3840 × 2160 ≈ 8.3 million).

## The screenshot loop is the real story

The interesting engineering is the debugging. A screenshot of "strange squares in the light on a wet floor" turned out to be z-fighting: the concrete foundation sat at exactly the same height as the finished floor. "The light blinks in this corridor as I walk in and out" turned into a browser test that parks the camera ten micrometres apart on either side of the threshold, turns off motion and grain, and compares frames — which then caught the same flicker in rooms built later.

That loop — describe what looks wrong, let the model walk back into the room and check — is the one thing in the write-up that isn't a graphics trick.

## What it costs to try

The model is on Poixe AI as `gpt-6.3-astra`. Official list price is $8 in / $40 out per 1M tokens; at the platform's 8.0 折 it is **$6.40 / $32.00**, cached input $0.32, 12-hour cache writes $16.00 (snapshot 2026-12-29; 188 model IDs on the platform, $5 minimum top-up). Note where the clock goes: the author's longest waits were the CPU lighting bake and GPU frame renders, and those "don't use model tokens" at all.

There is a starter prompt in the post for anyone who wants to try — it asks for an abandoned pool, late sun through broken windows, and a camera you can walk around with, and tells the model to study real photos for scale and materials. The author's recommendation is blunt: ask for a playable version early, because walking around the first room produced more ideas than the prompt could.

## Sources

- OpenAI Developers blog, "Building a photorealistic browser game with GPT-6.3 Astra" (prompts, timeline, path tracer, lightmaps, screenshot debugging): https://developers.openai.com/blog/building-afterlight-with-astra
- X post by @haydenbleasel, 2026-12-26 ("2 AM", C++/Metal renderer, 20 seconds, six seconds of rain): https://x.com/haydenbleasel/status/2136885292489679076
- Afterlight, playable build: https://afterlight-piscine-des-ormes.openai.chatgpt.site/
- OpenAI Developers blog, "How to build games with GPT-6.3 Astra" (the earlier Void Explorer build): https://developers.openai.com/blog/how-to-build-games-with-astra
- Poixe AI pricing feed, gpt-6.3-astra rows (snapshot 2026-12-29): https://backend.poixe.com/api/tool/price_v2 and https://poixe.com/pricing
- Poixe AI model list (188 IDs, 2026-12-29): https://api.poixe.com/v1/models
