---
title: "vLLM-Omni gets a Cloud TPU backend: FLUX, Qwen-Image, Wan and LTX-2 run on TPU v7x (December 2026)"
pubDatetime: 2026-12-30T04:20:00Z
modDatetime: 2026-12-30T04:20:00Z
description: "vllm-omni-torchtpu 0.34.0 (30 December 2026) puts vLLM-Omni's image and video generation stack on Google Cloud TPU v7x (Ironwood): FLUX.1, FLUX.2 klein, Qwen-Image, Qwen-Image-Edit, Wan 2.1/2.2 and LTX-2, up to 8 TPU devices per host, Pallas kernels and opt-in torch.compile. Install command, serve flags, the exact model matrix and what still doesn't work."
tags: [vllm, tpu, diffusion, video-generation, open-source]
draft: false
ogImage: "../../../assets/images/blog/vllm-omni-cloud-tpu-cover.png"
---

![vLLM-Omni on Cloud TPU banner](../../../assets/images/blog/vllm-omni-cloud-tpu-cover.png)

*vLLM's announcement banner: image and video generation on Cloud TPU. Image: vLLM blog, 30 December 2026.*

On **30 December 2026** the vLLM project published the first Cloud TPU backend for **vLLM-Omni**, the sibling of vLLM that serves image, video and audio models. It ships as the **`vllm-omni-torchtpu` 0.34.0** package, built on the `vllm-torchtpu` work from [October 2026](https://vllm.ai/blog/2026-10-20-vllm-torchtpu), and the post is authored by the Google and Inferact teams.

The practical headline: vLLM-Omni's diffusion pipelines and schedulers now run **unmodified** on TPU v7x (Ironwood), with four model families validated — **FLUX, Qwen-Image, Wan and LTX-2** — and serving scales to **8 TPU v7x devices on a single host**. No model code changes, no new API surface.

## What actually runs today

![Supported models table from the vLLM blog post](../../../assets/images/blog/vllm-omni-cloud-tpu-2.png)

*The supported model matrix from the announcement (captured 2026-12-30). Only three checkpoints are covered by per-PR CI; the rest are nightly only.*

| Task | Models | PR CI | Nightly |
|---|---|---|---|
| Text-to-image | FLUX.1 schnell | Yes | Yes |
| Text-to-image | FLUX.1 dev, FLUX.2 klein 4B, Qwen-Image | No | Yes |
| Image editing | Qwen-Image-Edit | Yes | Yes |
| Image editing | Qwen-Image-Edit-2511 | No | Yes |
| Text-to-video | Wan 2.1 T2V 1.3B | Yes | Yes |
| Text-to-video | Wan 2.1 T2V 14B, LTX-2 | No | Yes |
| Image-to-video and VACE | Wan 2.1 (I2V 480P/720P, VACE 1.3B), Wan 2.2 (I2V A14B, TI2V 5B) | No | Yes |

That CI column is the part to read twice. Only **FLUX.1 schnell**, **Qwen-Image-Edit** and **Wan 2.1 T2V 1.3B** pass on every pull request. FLUX.1 dev, FLUX.2 klein 4B, Qwen-Image, Wan 2.1 14B, LTX-2 and every image-to-video checkpoint are nightly-only — they are validated, but not gated on each commit.

## Install and serve

Python **3.12** on a TPU v7x host, and both packages at the same version (they patch vLLM at runtime, so they have to match the vLLM build):

```
pip install --extra-index-url https://download.pytorch.org/whl/cpu \
  "vllm-torchtpu==0.34.0" "vllm-omni-torchtpu==0.34.0"
```

The PyTorch CPU index is deliberate: it keeps CUDA wheels off the TPU host. A prebuilt image also exists: `docker pull vllm/vllm-omni-torchtpu:v0.34.0`.

Serving Wan 2.2 image-to-video on a `v7x-8` host looks like this:

```
vllm serve Wan-AI/Wan2.2-I2V-A14B-Diffusers --omni \
  --cfg-parallel-size 2 --ulysses-degree 4 \
  --stage-init-timeout 600 --init-timeout 1800 --port 8000
```

The API server is the usual **OpenAI-compatible** one. Video generation goes over a multipart `/v1/videos/sync` call:

```
curl -s http://localhost:8000/v1/videos/sync \
  -F "prompt=A serene cinematic drone shot gliding over snow-covered pagodas at sunrise" \
  -F "input_reference=@input.png" \
  -F "width=832" -F "height=480" -F "num_frames=81" -F "fps=16" \
  -F "num_inference_steps=40" -F "guidance_scale=5.0" -F "seed=42" \
  -o output.mp4
```

## How the backend works

The plugin is out-of-tree and sits on `vllm-torchtpu-core`; vLLM-Omni detects it automatically once installed. Diffusion engine, workers, model runner, schedulers and API server all run unmodified — the plugin supplies the TPU layer: TPU attention, Pallas kernels and distributed setup.

- **Pallas flash attention** is the default diffusion attention backend, with PyTorch SDPA as the fallback.
- A **fused QK-norm and RoPE kernel** for Wan.
- Models run **eager by default**. `export VLLM_OMNI_COMPILE=regional` (or `full`) compiles the FLUX, Qwen-Image and Wan transformers with `torch.compile`. LTX-2 compilation is on the roadmap.

Parallelism has four dimensions, all single-host for now: tensor parallelism (`--tensor-parallel-size`), CFG parallelism (`--cfg-parallel-size`) for the conditional/unconditional guidance passes, Ulysses sequence parallelism (`--ulysses-degree`) and ring attention (`--ring-degree`). Multi-host serving **isn't supported yet**.

## The catches

- **First request compiles the graph** for each new resolution, frame count or step count on TPU. Send one warm-up request before you time anything, or your latency benchmark will measure compilation.
- **Version lock.** `vllm-torchtpu` and `vllm-omni-torchtpu` must be installed at the same version, both built for the same vLLM release.
- **Python 3.12 only**, TPU v7x only. The repo is Apache-2.0 but brand new (created 18 November 2026), so expect fast churn.
- **8 devices max.** If you were hoping to shard a large video model across a TPU slice, that's the "What's next" list, not today.
- **No compile for LTX-2** yet, and no caching tricks: shape bucketing, TeaCache, Cache-DiT and FP8 are all listed as future work, as is speech-model support.

## What's next

The roadmap names **MiniMax-H3** and **HunyuanVideo 1.5** as the next models to port, plus multi-host serving beyond one v7x host, diffusion serving recipes for TPU v6e, `torch.compile` for LTX-2, shape bucketing, caching, FP8 and speech models. Testing is two-layer: PR CI on TPU v7x plus nightly single-chip and multichip jobs, with outputs compared against reference diffusers results.

## Does this affect API users?

Not directly. Poixe lists Claude, Gemini, GPT and DeepSeek-style chat models and a handful of Gemini image IDs on `/v1/models` (188 IDs on 2026-12-30) — **no FLUX, no Wan, no LTX**. If you need FLUX or Wan-quality video you self-host, and this release just added a second hardware option besides GPUs, at the cost of a single host and a smaller validated model list. If you just need an image model through an API, the hosted route stays cheaper than renting eight TPU v7x chips.

Repo and docs: [vllm-omni-torchtpu](https://github.com/vllm-project/vllm-omni-torchtpu/tree/releases/v0.34.0), [Supported Models & Features](https://github.com/vllm-project/vllm-omni-torchtpu/blob/main/docs/supported_models.md), [Docker Hub](https://hub.docker.com/r/vllm/vllm-omni-torchtpu/tags).

## Sources

- vLLM Blog, [Introducing the Cloud TPU Backend for vLLM-Omni: Image and Video Generation](https://vllm.ai/blog/2026-12-30-vllm-omni-torchtpu) (30 December 2026)
- vLLM project, [vllm-omni-torchtpu releases/v0.34.0](https://github.com/vllm-project/vllm-omni-torchtpu/tree/releases/v0.34.0) (Apache-2.0; repo metadata read 2026-12-30)
- vLLM Blog, [Introducing vLLM TorchTPU](https://vllm.ai/blog/2026-10-20-vllm-torchtpu) (20 October 2026)
- Poixe AI, `GET https://api.poixe.com/v1/models` (188 model IDs, read 2026-12-30) and [pricing](https://poixe.com/pricing)
