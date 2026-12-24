---
title: "OpenAI Animating worlds: GPT-Ada builds fully editable 3D animation from code"
pubDatetime: 2026-12-24T12:10:00Z
modDatetime: 2026-12-24T12:10:00Z
description: "OpenAI's December 23, 2026 post shows artists using Voyager's GPT-Ada to make editable 3D animations: every character, camera move and sound cue is code you can change, with 9 million fluid cells, 0.14 mm surface-tension detail and 12 million simulated light paths behind specific shots. What's actually shown, what's missing, and what you can run today."
tags: [openai, gpt-ada, voyager, animation, 3d]
draft: false
ogImage: "../../../assets/images/blog/openai-animating-worlds-gpt-ada-cover.jpg"
---

![OpenAI's Animating worlds in Voyager hero image](../../../assets/images/blog/openai-animating-worlds-gpt-ada-cover.jpg)

*OpenAI's hero image for "Animating worlds in Voyager" (openai.com, December 23, 2026). Left: the wireframe scene, right: the rendered frame.*

OpenAI published [Animating worlds](https://openai.com/index/animating-worlds/) on December 23, 2026. It is the animation counterpart to the December 21 [game development post](https://poixeai.github.io/blog/posts/en/gpt-ada-game-development/): same model, GPT-Ada, one of the first models in [OpenAI Voyager](https://openai.com/index/voyager/), a program that gives selected companies and research organizations early access.

The pitch in one line: artists do not get a video file, they get a 3D world built out of code, and every piece of it can be edited afterwards.

## What GPT-Ada actually does

The post says GPT-Ada "can write code and use professional 3D tools to create the characters, environments, and camera movements that make up an animated film." Because each element is addressed separately, an artist can change the lighting, re-time a character's smile, swap a texture, or move the camera, and keep everything else exactly as it was. OpenAI's own framing: revisit creative decisions throughout production, try a different direction, preserve the details you already like.

The page makes that concrete with an interactive gallery. You pick a film with the arrow keys and press Enter to flip between the **render** and the **mesh** of the same shot, so the geometry underneath the picture is visible. A mesh that is a real asset, not a latent, is the whole reason the workflow can be edited by hand.

## It is a simulation problem, not a painting problem

The most useful part of the post is the handful of numbers describing what the model had to simulate to get specific shots right. Each one sits at a different scale of physics:

| Shot | What had to be simulated | Figure in the post |
| --- | --- | --- |
| Underwater lift ride to a city beneath the ice | currents across the fluid grid, to place bubbles in the lift's wake; refraction at both faces of a glass window | 9 million grid cells |
| Raindrop letting go of a leaf | gravity and surface tension, including wind bending the leaf | 0.14 mm resolution |
| Two birds nesting inside a rusting machine | nesting material modeled as fibers, each with its own stiffness and air resistance | 4 fiber types |
| Space station falling through Jupiter's clouds | light paths for lightning illuminating the clouds, plus the sail's speed and spin as it breaks loose | more than 12 million light paths |
| A red scarf carried to a mountain goat's horns | cloth forces choreographed by the model, resolved by one continuous physics simulation, including the moment it catches on the horns | — |

None of this is a graphics benchmark. There is no fps, no resolution, no node count, no comparison against a commercial renderer. The numbers only tell you what kind of reasoning the model was doing: writing the simulation, not sampling the pixels.

## Changing a scene by talking to it

The "Making a scene your own" section shows the edit loop on a film called *The Carry*: Salt approaches Bell, changes into a Triceratops, grows a single curved horn, and ends up as a machine. The page lists the eleven directions that produced it:

1. Light the valley at sunset.
2. Fill the valley with trees.
3. Bring in a rainstorm.
4. Sweep red dust across the dunes.
5. Add snow and a feathered crest.
6. Add copper spines to the crest.
7. Give the dinosaur three horns.
8. Give it a curved horn and a frill.
9. Paint the markings blue.
10. Zoom in on the eye.
11. Make the dinosaur mechanical.

Each line is a one-sentence prompt, not a slider. OpenAI says artists can iterate this way and then take over and edit by hand whenever the conversation stops being the fastest route.

Sound gets the same treatment. Audio is matched to the action's timing and physics, and in *The Manta Express* the page ships an audio timeline where you can solo individual tracks. The stated workflow is the same: prompt for a few variations, then hand-tune.

![A giant manta ray above a small submarine in The Manta Express](../../../assets/images/blog/openai-animating-worlds-gpt-ada-2.jpg)

*A still from "The Manta Express", one of the animation studies in the post. Image: OpenAI.*

## What is not in the post

Worth reading the absences, because this is a preview, not a product launch:

- **No access path.** GPT-Ada is not on any API and not in ChatGPT. Voyager access is for selected companies and research organizations through [a contact form](https://openai.com/form/voyager/), and the post gives no price, no waitlist terms and no date.
- **No toolchain named.** "Professional 3D tools" is as specific as it gets. No renderer, no scene format, no export path, no word on whether the scripts it writes are readable by a human TD.
- **No time or cost per shot.** Nothing on how long a shot takes, how many iterations it needs, or what part a human artist still does by hand.
- **"Where they fall short" is asserted, not listed.** OpenAI writes that animators showed them where the models are useful and where they fall short, but leaves the failure cases unnamed. Treat the gallery as the best case.
- **Still a model statement.** OpenAI makes and sells these models; the samples were curated by OpenAI, and no independent artist outside the program has published a frame-by-frame review.

The realistic reading: this is evidence that code-generating models can drive a real 3D pipeline to a finished shot, and that the output is editable at the asset level. It is not evidence that a studio can hand over a film or that the model replaces a rigger.

## If you want to try the building blocks today

GPT-Ada is off-limits, but the capability underneath it — a strong coding model writing geometry, physics scripts and pipeline glue — is something you can call right now. On Poixe AI you can send a chat request to a flagship coding model such as `gpt-6.3-astra` or `gemini-3.1-pro-preview` through the standard OpenAI-compatible endpoint `https://api.poixe.com/v1/chat/completions`, and use it to write [Blender bpy](https://docs.blender.org/api/current/) scripts that build a mesh, animate a camera or run a physics bake. One key, model switched by a single field, which makes it easy to compare outputs on the same prompt. Current per-model rates are on [poixe.com/pricing](https://poixe.com/pricing).

## Sources

- Official: [Animating worlds — OpenAI](https://openai.com/index/animating-worlds/) (December 23, 2026)
- Official: [OpenAI Voyager](https://openai.com/index/voyager/)
- Official: [The future of game development — OpenAI](https://openai.com/index/next-generation-game-development/) (December 21, 2026)
- Official: [Poixe AI model list](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (checked December 24, 2026)
