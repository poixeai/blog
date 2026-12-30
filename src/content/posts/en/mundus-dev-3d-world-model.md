---
title: "Mundus Dev: an open-weights 3D world model that turns four phone photos into a walkable scene on a 24 GB GPU (December 2026)"
pubDatetime: 2026-12-30T12:25:00Z
modDatetime: 2026-12-30T12:25:00Z
description: "Speridlabs published Mundus Dev on 28 December 2026: a Gaussian-splat 3D world model that runs locally on an RTX 4090, takes text, 1–4 photos or a 360° panorama, and outputs a scene fast in about a minute (20 GB download) or dev in 11–15 minutes (64 GB). The catch is the licence: open weights, not open source, with a $5M revenue line and no API hosting."
tags: [ai-3d, open-weights, world-model, gaussian-splatting]
draft: false
ogImage: "../../../assets/images/blog/mundus-dev-3d-world-model-cover.png"
---

![Speridlabs' Mundus project page, December 30, 2026](../../../assets/images/blog/mundus-dev-3d-world-model-cover.png)

*Speridlabs' Mundus project page (captured 30 December 2026): the demo splits the same Kyoto street prompt between Mundus and "Other model", with links to GitHub and Hugging Face at the bottom.*

A 3D world model that runs on one consumer GPU went up on Hugging Face on 28 December 2026. **Mundus Dev**, published by Speridlabs (Sperid Labs Corp.), generates an explorable 3D scene from a text prompt, one to four phone photos, photos plus text, or a single equirectangular 360° panorama — locally, with no cloud call. The model card calls it "an open-source 3D world model"; the licence file that ships with it is a custom agreement, so read the second half of this post before you put it in a pipeline.

## Two variants, two time budgets

Mundus Dev ships as `fast` and `dev`. Both need 24 GB of GPU memory; the difference is whether the scene is finished behind you.

| | `fast` | `dev` |
|---|---|---|
| Generated area | What is visible from the starting point | The same, plus areas hidden from it (walkable) |
| GPU memory | 24 GB | 24 GB, no other process on the GPU |
| First-run download | 20 GB | 64 GB |
| RTX 4090 (24 GB) | about a minute | 11–15 minutes |
| RTX 5090 (32 GB) | under a minute | 6–14 minutes |
| H100 (80 GB) | 25–45 seconds | 4–7 minutes |

Times are prompt-to-finished-scene with weights already loaded, measured over 2–5 scenes each (per the model card). Requirements: Linux x86-64, NVIDIA driver 580 or newer, `uv` and `gcc`. For `dev`, 64 GB of system RAM is recommended; 32 GB works at roughly 1.5x slower.

![Four phone photos of a kitchen, reconstructed as a 3D scene — Mundus Dev model card](../../../assets/images/blog/mundus-dev-3d-world-model-2.webp)

*From the official model card: four phone photos of a kitchen, taken from different positions, reconstructed as a 3D scene.*

## How it runs

The pipeline is two models. `iris-360` builds the panorama (it has matching `fast` and `dev` variants), then the weights in the Mundus Dev repository turn that panorama into the world. The first run downloads both; if you pass your own panorama, `iris-360` is skipped.

```bash
git clone https://github.com/speridlabs/mundus-dev.git
cd mundus-dev
uv sync
uv run python -m mundus.sample --variant fast --out lake/ \
  --prompt "a quiet alpine lake at dawn, a wooden pier" --seed 7
```

For photos (up to four `--image` flags) or a panorama, swap the flag:

```bash
uv run python -m mundus.sample --variant fast --out street/ --image street.jpg
uv run python -m mundus.sample --variant fast --out home/ --panorama living-room.jpg
```

Output is `world.sog` (a compressed web format, 8–27 MB for the shown scenes) or `world.ply` (50–190 MB). SuperSplat and its viewer read both; Unreal Engine 5.9 needs its experimental Gaussian Splat plugin, Unity has UnityGaussianSplatting, Blender 5.3 imports PLY without an add-on, and three.js reads it with Spark. There is no collision geometry, so a character needs manual floor and wall shapes. The fast variant also runs in a Hugging Face Space if you want to try it before downloading 20 GB.

## What it does not do

The model card is unusually honest about limits:

- Most `dev` scenes hold up **within 0.5–1.5 m of the starting point**; beyond that you get gaps and stretched surfaces.
- Hidden areas are **generated, not measured** — do not use a scene to measure a real place.
- Scenes are static: water, smoke and people do not move.

There is also no paper, no benchmark table and no parameter count on the card, and Hugging Face lists the model as "not deployed" for inference. At the time of writing the repo showed 69 likes on Hugging Face, 106 stars and 11 forks on GitHub, and one Space.

## The licence is not open source

The **Mundus Dev Open Weights License Agreement** is where this gets practical for anyone commercial:

| Use | Allowed without a separate licence? |
|---|---|
| Install, run, modify, study, non-commercial sharing | Yes |
| Commercial use of **outputs** | Only if you and affiliates had **under $5M** combined annual revenue last fiscal year and run the model on systems you control |
| Reaching $5M during the current fiscal year | No — get a licence first |
| Hosting as a service or API, embedding it in a product you give others, commercial distribution of the model | **No, at any revenue level** |
| Using it to train or distil a competing model | No |

Sperid Labs claims no ownership of what you generate (images, meshes, Gaussian splats, scenes), but requires content filters and AI disclosure before commercial display, and the licence forbids military, surveillance and biometric-identification use. Commercial licensing goes through `contact@speridlabs.com`.

A more capable **Mundus Pro** exists with, in Sperid's words, "a completely different architecture"; it is only on the Speridlabs platform, which offers a free trial. So the open release is the smaller sibling, not the flagship.

## Is it worth the download

For a hobbyist or a researcher with a 24 GB card, this is the cheapest way to get a walkable Gaussian-splat scene out of your own photos without handing them to a cloud API: one minute per scene on `fast`, about a quarter of an hour for `dev`. For a studio, the $5M line and the API clause decide the question before quality does — an internal eval is explicitly carved out only for under-$5M companies.

If you were hoping to call it through an aggregator: Poixe AI's `/v1/models` returned 188 model IDs on 30 December 2026 and none of them are 3D or speech endpoints. Generation of this kind still runs on your own GPU or the publisher's platform.

## Sources

- Hugging Face, [speridlabs/mundus-dev model card](https://huggingface.co/speridlabs/mundus-dev) and [LICENSE.md](https://huggingface.co/speridlabs/mundus-dev/blob/main/LICENSE.md) (accessed 2026-12-30; repo created 2026-12-28)
- GitHub, [speridlabs/mundus-dev](https://github.com/speridlabs/mundus-dev) (106 stars, 11 forks on 2026-12-30)
- Speridlabs, [Mundus project page](https://speridlabs.com/research/mundus) (accessed 2026-12-30)
- Poixe AI, [`/v1/models`](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (pulled 2026-12-30; 188 IDs, 8.0 折, $5 minimum top-up)
