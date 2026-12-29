---
title: "Nvidia C-RADIOv5: a 652M or 86M vision encoder distilled from SigLIP2, DINOv3, SAM and Depth Anything 3 (December 28, 2026)"
pubDatetime: 2026-12-29T15:25:00Z
modDatetime: 2026-12-29T15:25:00Z
description: "Nvidia released C-RADIOv5 on December 28, 2026: C-RADIOv5-H (ViT-H/16, 652M backbone) and C-RADIOv5-B (ViT-B/16, 86M), both distilled from four teachers with adaptor heads that match each one, plus a captioner, RADSeg segmentation and SAM masks under the NVIDIA Open Model License. The real catch is that the default torch.hub checkpoint is now the big one."
tags: [nvidia, vision-encoder, open-weights, image-embeddings, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/nvidia-c-radiov5-cover.png"
---

![The NVlabs/RADIO GitHub repository page on December 29, 2026, latest commit C-RADIOv5 release](../../../assets/images/blog/nvidia-c-radiov5-cover.png)

*The NVlabs/RADIO repo the morning after the release: latest commit "C-RADIOv5 release (#193)", about 2.0k stars. Screenshot by the author, 2026-12-29.*

Nvidia's RADIO team shipped **C-RADIOv5** on Hugging Face on **December 28, 2026**, and merged the supporting [PR #193](https://github.com/NVlabs/RADIO/pull/193) into the NVlabs/RADIO repository at 18:37 UTC the same day. There are two checkpoints, `nvidia/C-RADIOv5-H` and `nvidia/C-RADIOv5-B`, both under the NVIDIA Open Model License, which the model card says is fine for commercial and non-commercial use.

The idea is one visual encoder that replaces four specialists. Instead of running CLIP-style embeddings next to a segmentation model next to a depth model, you run one ViT and pick the adaptor head you need.

## What the two sizes are

| | C-RADIOv5-H | C-RADIOv5-B |
| :--- | ---: | ---: |
| Backbone | ViT-H/16, 1280 wide, 8 registers | ViT-B/16, 768 wide, NaViT (native resolution) |
| Backbone parameters | 651,644,160 | 85,651,968 |
| Total, torch.hub checkpoint | 958,322,480 | 265,010,480 |
| Caption decoder | 172,043,520 | 105,874,176 |
| SAM decoder (neck, prompt encoder, mask decoder) | 4,983,088 | 4,983,088 |
| Trained up to | ~2192 px per side | 16,384 patches / 2048 px per side |

Both cards list image sides in increments of 16 px and say the max resolution is not enforced. Two teacher models in the pair are the same: SigLIP2 so400m NaFlex, DINOv3-7B, SAM ViT-H and Depth Anything 3 Mono-Large, with one adaptor head per teacher. The B model was trained from the H model; its fourth and last training stage added 10% OCR data (scene text plus printed, handwritten, curved and WordArt word crops) for 100 epochs.

![The nvidia/C-RADIOv5-H model card: 652M backbone, four teachers, four adaptor heads, NVIDIA Open Model License](../../../assets/images/blog/nvidia-c-radiov5-2.png)

*The nvidia/C-RADIOv5-H card on Hugging Face, December 29, 2026: 652M backbone (651,644,160), the four teachers, the four adaptor heads and the license pill. Screenshot by the author.*

## What ships beyond embeddings

Through `torch.hub` you get three things the plain `AutoModel` does not:

- `radio_captioner` — image and region captioning, phrase grounding, detection, region descriptions, person keypoints (19 per person), and with `segmentation=True` a boolean mask per box.
- `radseg_model` — RADSeg open-vocabulary semantic segmentation, returning per-pixel class probabilities.
- Adaptor heads `siglip2` (1152-d), `dino_v3_7b` (4096-d), `sam` (1280-d patch features), `da3` (4096-d, four layers of Depth Anything 3 Mono-Large).

Backbone output is a 1280-d summary embedding plus 1280-d patch embeddings, both usable as drop-in features for a downstream classifier or as input to a VLM.

## Three things that bite

**1. The default checkpoint is now the H model.** PR #193 registers `c-radio_v5-h` as the new default torch.hub entry and `c-radio_v5-b` as the smaller one. Any code that calls `torch.hub.load('NVlabs/RADIO', 'radio_model')` without pinning a version will now pull a 958M-parameter checkpoint (`c-radio_v5-h_half.safetensors`, 2.53 GB) instead of the 86M-backbone one (`c-radio_v5-b_half.safetensors`, 0.89 GB). Pin the version explicitly when you care about size.

**2. The Hugging Face path cannot do text.** `AutoModel` gives you the backbone plus the four adaptor heads, but the HF `siglip2` adaptor has no SigLIP2 text tower — that 707,782,896-parameter tower is loaded separately from `google/siglip2-so400m-patch16-naflex`. Zero-shot classification, RADSeg and captioning all need `torch.hub`. Same for the depth output: the `da3` adaptor emits features, and the Depth Anything 3 depth head (Apache 2.0) is not redistributed.

**3. Old torch.hub checkouts do not know the model.** The card's own snippet warns that a cached checkout from before C-RADIOv5 has no `c-radio_v5-h` entry and no RADSeg or captioner. Pass `force_reload=True` once. You also need `safetensors` installed, and the captioner downloads the Mistral-7B-v0.1 tokenizer from Hugging Face on first run.

```python
import torch
# once: force_reload fetches the post-v5 code
model = torch.hub.load('NVlabs/RADIO', 'radio_model', version='c-radio_v5-h',
                       progress=True, skip_validation=True, force_reload=True)
model.cuda().eval()
# pin version='c-radio_v5-b' for the 86M backbone
```

License reading matters here too: this is the NVIDIA Open Model License, not Apache 2.0 or MIT. The card marks both checkpoints as ready for commercial use, while the SAM ViT-H mask decoder inside the torch.hub file is Apache 2.0 and the Mistral tokenizer is loaded separately.

## Running it through an API instead

As of December 29, 2026, Poixe AI lists **188 model IDs** and none of them is an embedding or vision-encoder model — its docs index has no embeddings endpoint at all. So RADIO is self-host only; there is no hosted endpoint to rent, and Hugging Face's own Inference Providers panel on the card reads "This model isn't deployed".

If what you actually need is captions or labels rather than 1280-d vectors, a vision chat model is the cheaper first move. Assume 1,000 images at roughly 1,000 input tokens and 100 output tokens each — 1.1M tokens total. On Poixe at 8.0折 that costs about **$0.90** with `gemini-3.7-flash` ($0.60/$3.00 per million) and about **$1.80** with `gemini-4-hydrogen` ($1.20/$6.00). Vector search, open-vocabulary masks or depth at any real volume are where owning the 86M backbone pays off — once a GPU is already paid for. Image-input billing was measured token by token in [image input token cost on a relay](/blog/posts/en/image-input-token-cost-relay-test/).

## Sources

- [nvidia/C-RADIOv5-H model card](https://huggingface.co/nvidia/C-RADIOv5-H) and [nvidia/C-RADIOv5-B](https://huggingface.co/nvidia/C-RADIOv5-B), read 2026-12-29 (release date 12/28/2026, parameter tables, license, usage snippets)
- [NVlabs/RADIO PR #193 "C-RADIOv5 release"](https://github.com/NVlabs/RADIO/pull/193), merged 2026-12-28 18:37 UTC
- GitHub API: `NVlabs/RADIO` 2,023 stars, 75 forks, 58 open issues, 2026-12-29
- [NVIDIA Open Model License Agreement](https://developer.download.nvidia.com/licenses/nvidia-open-model-license-agreement-june-2024.pdf)
- `https://api.poixe.com/v1/models` (188 IDs) and `https://docs.poixe.com/llms.txt`, 2026-12-29
