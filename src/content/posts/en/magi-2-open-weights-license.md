---
title: "Sand AI released MAGI-2's weights: a 482B audio-video model that needs 8×240GB GPUs, under a no-commercial-use license"
pubDatetime: 2026-12-29T01:10:00Z
modDatetime: 2026-12-29T01:10:00Z
description: "Sand AI put the MAGI-2 weights on Hugging Face on December 28, 2026: 482B parameters, 27B active, video and sound in one pass. The catch is on the infrastructure side — 8 GPUs with 240GB each, ~1TB of downloads, and a community license that forbids any commercial use, internal evaluation included, without a written agreement."
tags: [open-weights, video-models, sand-ai, licensing]
draft: false
ogImage: "../../../assets/images/blog/magi-2-open-weights-license-cover.png"
---

![Sand AI's MAGI-2 repository on GitHub, first day: 205 stars, 12 forks, one commit](../../../assets/images/blog/magi-2-open-weights-license-cover.png)

*The SandAI-org/MAGI-2 repository on December 29, 2026, the morning after the weights went up. Image: GitHub.*

On **December 28, 2026** Sand AI published the weights of **MAGI-2** on Hugging Face (`sand-ai/MAGI-2`) and the inference code on GitHub (`SandAI-org/MAGI-2`): a 482-billion-parameter mixture-of-experts model that generates a video clip and its soundtrack in a single pass. It is the largest open audio-video model published so far, and it comes with two conditions that decide whether you can actually use it.

## What was released

| | MAGI-2 |
| --- | --- |
| Parameters | 482B total, ~27B active per token |
| Architecture | 40 layers, hidden 6144; layers 2–37 are MoE (256 experts, 8 active); video, audio and text tokens share one sequence on a common time axis |
| Output | 540p or 720p, 25 or 12.5 fps, stereo 44.1 kHz audio, generated directly at that size |
| Sampling | 16 denoising steps, no classifier-free guidance |
| Precision | bf16, 41 safetensors shards, ~965 GB for the transformer |
| Modes | text-to-video, image-to-video, reference-to-video (up to 50 images, 10 videos, 10 standalone audio clips per request) |

The model card is blunt about the design choice: sound is not dubbed on afterwards, it is generated in the same forward pass, so prompts can describe the soundscape as part of the shot. The inference repo uses plain PyTorch with FlashAttention, and Sand AI publishes a prebuilt image on Docker Hub as `sandai/magi-2`.

## The hardware bill comes before the first clip

Here is where "open weights" turns into a procurement problem:

- **8 GPUs with about 240 GB of memory each.** Every GPU holds roughly 146 GB of bf16 weights; peak memory is about 195 GB on GPU 0 while the text encoder runs, and long 720p clips go to about 233 GB. The README states plainly that 80 GB and 141 GB cards cannot hold the weights.
- **About 1 TB of downloads** once you add the components that live in other repositories: the 965 GB transformer, a 56 GB Qwen3.5-27B text encoder, the 0.4 GB TurboVAED video decoder, the 2.8 GB Wan2.2 video VAE and the 0.6 GB audio VAE.
- **A recent stack:** PyTorch 2.9 with CUDA 13.0, flash-attn 2.7.4 or later, cuDNN 9.15 or later.

For an individual developer, that means renting an eight-GPU node rather than running it on a workstation. For a team, it means deciding whether a demo is worth a node-day before anything is in production.

## The license is not an open-source license

Sand AI calls the release "open source", but the weights ship under the **MAGI Model Community License Agreement v1.0**, and the document (dated December 29, 2026, a day after the weights were pushed) is explicit about scope:

| Use | Allowed? |
| --- | --- |
| Personal learning, personal non-commercial creative work, non-profit teaching, academic research, non-profit open-source projects | Free |
| Any use by a for-profit organisation, **including internal evaluation and technology selection** | Requires a separate written commercial licence |
| Offering MAGI-2 to others as a hosted service | Requires a written licence |
| Fine-tunes, LoRAs, quantisations of MAGI-2 itself | Allowed for non-commercial purposes only |
| Using MAGI-2 or its outputs to train, fine-tune or distil **other** models | Not allowed without written permission |

The commercial clause has no revenue threshold, no user threshold and no call-volume threshold — Section III says the restriction "applies without any threshold based on revenue, number of users, number of calls or scale of use", and adds that an application, negotiations or silence from Sand AI is not authorisation. Licensing requests go to opensource@sand.ai.

The previous MAGI release made the contrast sharper: the August 2026 MAGI-2 Preview ran under Apache 2.0 and the community quantised it down to run on smaller cards. The full model does not come with those rights.

![An official image-to-video sample frame from the MAGI-2 repository: a lone traveller walking a wet forest stream in mist](../../../assets/images/blog/magi-2-open-weights-license-2.jpg)

*A sample first frame shipped in the MAGI-2 repository (`assets/sample_000.jpeg`), used as the image input for the image-to-video example. Image: Sand AI.*

## Community quants arrived the same day — with the same licence attached

Within hours of the release, quantised derivatives appeared on Hugging Face: `mesmertech/MAGI-2-INT4-ConvRot`, `MAGI-2-INT8-ConvRot`, `MAGI-2-W4A8-ConvRot` and `MAGI-2-NVFP4`, plus ComfyUI repackagings such as `Alissonerdx/MAGI-2-ComfyUI`. Quantisation lowers the VRAM bar, not the legal one: the licence allows quantised derivatives for non-commercial purposes, and requires that a derivative be named as a modification based on the MAGI model. A 4-bit checkpoint does not turn a commercial project into a non-commercial one.

## Hosted API versus self-hosting

Before the weights opened, the practical way to use MAGI-2 was Sand AI's hosted API; third-party coverage (neuralbrew, December 28) puts that launch price at **$0.08 per second**, or $2.40 for a 30-second clip, with 1080p output that the released weights do not offer (the open weights stop at 720p, no upscaler stage). If your goal is a finished clip for a product, paying per second is still the cheaper path than an eight-card node plus a licence negotiation.

## What this means if you are here for API costs

We checked Poixe AI's public model list on December 29, 2026: it carries text and image models, no video generation model, so there is nothing to switch on or off because of this release. The takeaway for API buyers is narrower and more useful: a headline "open weights" video model is not a self-hosting alternative for a small team this quarter. If you want cost control, keep video generation as a metered API line item and move the cheap parts of the pipeline — prompt expansion, shot lists, captioning, per-clip scoring — onto text models. On Poixe, `gemini-helium` is $1.20 per million input tokens and $6.00 per million output after the 8.0 折 rate (official $1.50 / $7.50), and Nano Banana image generation is available on the same key for storyboards.

## Sources

- [Hugging Face model card — sand-ai/MAGI-2](https://huggingface.co/sand-ai/MAGI-2) (read 2026-12-29)
- [MAGI Model Community License Agreement v1.0 (LICENSE)](https://huggingface.co/sand-ai/MAGI-2/blob/main/LICENSE) (Sections III–V; release date December 29, 2026)
- [GitHub — SandAI-org/MAGI-2 README](https://github.com/SandAI-org/MAGI-2) (hardware, Docker image, reference limits)
- [GitHub API metadata for SandAI-org/MAGI-2](https://api.github.com/repos/SandAI-org/MAGI-2) (205 stars, 12 forks, created 2026-12-28T14:07:39Z, queried 2026-12-29)
- [Hugging Face API — quantised MAGI-2 models](https://huggingface.co/api/models?search=MAGI-2) (queried 2026-12-29)
- [neuralbrew — Sand AI releases the weights of MAGI-2](https://neuralbrew.ai/en/articles/2026/12/sand-ai-magi-2-open-weights-non-commercial-license) (hosted API price of $0.08/s, third-party report)
- Poixe AI price table: `https://backend.poixe.com/api/tool/price_v2` (queried 2026-12-29; 8.0 折 level multiplier)
- [Poixe AI pricing](https://poixe.com/pricing)
