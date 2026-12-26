---
title: "Google GNM Prediction: one photo in, a 3D GNM head mesh and 68 OpenXR blendshapes out (December 2026)"
pubDatetime: 2026-12-26T14:30:00Z
modDatetime: 2026-12-26T14:30:00Z
description: "google/GNM passed 10,051 GitHub stars by 26 December 2026 under Apache 2.0. Since 17 December the repo includes GNM Prediction: a 729-landmark regressor, a mesh regressor (253 identity + 383 expression parameters), a JAX fitter and a 2.7 MB mapper to 68 OpenXR blendshapes. The model-card numbers, install gotchas, and what Google says not to use it for."
tags: [open-weights, google, 3d, openxr, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/google-gnm-prediction-photo-to-3d-head-cover.jpg"
---

![GNM Prediction teaser: a portrait with the fitted GNM wireframe head mesh overlaid](../../../assets/images/blog/google-gnm-prediction-photo-to-3d-head-cover.jpg)

*Official GNM Prediction teaser frame, from google.github.io/GNM/prediction.*

Google's **GNM** repo — Generative aNthropometric Model, pronounced "genome" — sits at **10,051 GitHub stars and 925 forks** on 26 December 2026 (queried via the GitHub API), all under Apache 2.0. The part people are actually cloning lately is **GNM Prediction**, added to the repo on **17 December 2026**: a perception stack that fits a 3D head to one ordinary RGB photo or a monocular video, then converts the fitted expression into the **68 blendshape parameters** the OpenXR `XR_ANDROID_face_tracking` standard uses, so the result can drive an XR avatar instead of just sitting in a viewer.

## What actually shipped

Four composable pieces, all of them small except the two ViT presets:

| Component | Preset | Input | Size | Output |
|---|---|---|---|---|
| GNM Landmarks Regressor (GLR) | `vit_large` | 448 × 448 face crop | ~1.6 GB TFLite | 729 2D landmarks + per-point uncertainty |
| GNM Landmarks Regressor (GLR) | `edge_xxs` | 448 × 448 face crop | ~33 MB TFLite | same 729 landmarks + sigmas |
| GNM Mesh Regressor (GMR) | `vit_large` | 252 × 252 face crop | ~1.9 GB TFLite | identity (253), expression (383), rotations (4×3), translation (3) |
| Fitter | JAX | landmarks + GMR init | — | refined head parameters (priors, anatomical constraints, collision penalties, temporal smoothness) |
| OpenXR Mapper | TFLite | 383-D expression | ~2.7 MB | 68 OpenXR blendshapes in [0, 1] |

![GNM Prediction pipeline: input image or video → GLR landmarks → GMR initial parameters → Fitter → OpenXR Mapper](../../../assets/images/blog/google-gnm-prediction-photo-to-3d-head-2.png)

*Official pipeline diagram from the GNM Prediction README.*

The mapper is the piece that makes this useful outside a research notebook. It takes the 383 expression values the fitter produces and emits 68 named channels (`dimpler_l`, `lip_corner_puller_l`, `eyes_closed_l`, the tongue channels) that bind straight to an Android XR, Unity, Unreal or Blender rig. The repo also publishes an `openxr-avatars-v1` release with four pre-rigged `.glb` avatars, so you have something to drive on day one.

## The numbers Google put in the model cards

Both cards evaluate on a balanced multi-view studio set: **7,282 sequences, 149 subjects (75 female, 74 male), 52,283 frames**, with reconstructed 3D ground truth projected to 2D.

| Model | Metric | Result |
|---|---|---|
| GLR large (`vit_large`) | 2D landmark error (MPPE), female / male | 1.79 / 1.81 px |
| GLR small (`edge_xxs`) | 2D landmark error (MPPE), female / male | 2.36 / 2.40 px |
| GLR large | Means across Monk Skin Tone 1–10 | 1.74 – 2.19 px |
| GMR | Root-aligned mean per-vertex error, frame-level | 6.00 mm |
| GMR | Neutral-pose MPVE | 3.06 mm |
| GMR | 2D projection error, female / male | 6.72 / 6.81 px |

Read these as Google's own numbers on Google's own eval set. The technical report for GNM Prediction is still listed as "coming soon" — the published arXiv report (2607.23687) covers GNM Head, not the prediction stack — so there is no independent benchmark of the mapper or the fitter yet. The cards also use binary gender, eight ethnicity categories and MST 1–10 as their fairness slices, and say those categories "do not fully represent" the population.

## Why the head model itself is worth a look

GNM Head is a single **17,821-vertex** topology that includes skin, eyeballs, upper and lower teeth with gums, and an articulated tongue — controlled by **253 identity components, 383 expression components** and a 4-joint linear-blend-skinning rig (neck, head, left eye, right eye). Open head models like FLAME mostly describe a skin shell; teeth and a moving tongue are what you need for close-up speech animation. It ships NumPy, JAX, PyTorch and TensorFlow backends, plus semantic samplers (`ExpressionSampler` can generate "happy", "surprise" or blends).

## Install, and the three things that bite

Python 3.12+ is required (tested on 3.12 and 3.13):

```bash
git clone https://github.com/google/gnm.git
cd gnm
pip install -e ".[predict-all]"

# single image: landmarks → GMR → fitter, renders fit.png
python gnm/prediction/examples/fit_gnm_to_image.py --output=fit.png
```

1. **Rendering needs LLVM.** The examples draw meshes with Mitsuba on Dr.Jit's `llvm_ad_rgb` CPU backend. Linux usually picks up system LLVM; minimal containers need a packaged LLVM ≥ 15 (`libllvm18`). On macOS you must `brew install llvm` and export `DRJIT_LIBLLVM_PATH`; on Windows the PyPI drjit/mitsuba wheels ship no `LLVM-C.dll`, so the README tells you to install `libllvm-c19` from conda-forge.
2. **Video needs `ffmpeg` on PATH** (`mediapy` shells out to it).
3. **Checkpoints download on first use** into `~/.cache/gnm/prediction/`. The `vit_large` landmark and mesh regressors together are roughly 3.5 GB; if you only want the fast path, `LandmarkModelPreset.EDGE_XXS` is the 33 MB option.

If you would rather not install anything, there is a Colab notebook (`gnm_prediction_demo.ipynb`) and an XR Blocks browser demo that opens the head model with identity and expression sliders.

## It is not only for studio photos

![GNM Prediction out-of-domain fit: a 2D cartoon face with the fitted 3D head mesh overlaid](../../../assets/images/blog/google-gnm-prediction-photo-to-3d-head-3.jpg)

*Out-of-domain example from the project page: a 2D cartoon illustration, fitted.*

Google's project page shows the fitter running on inputs that clearly were not in the training distribution: 2D cartoon faces, 3D cartoon characters, and a sculpture bust. There are no per-image error numbers attached to those examples — they are demos, not measurements — but they do show the optimizer is not limited to faces photographed in a studio.

## What the model cards say not to do with it

- **Single face, single frame.** Neither model contains a multi-person detector or temporal smoothing; for video or group scenes the README expects you to bring your own detector and tracker.
- **No identification.** Facial recognition, biometric identity profiling and surveillance are "out of scope and unsupported".
- **Not medical.** Not intended or certified for clinical diagnosis.
- **Provenance.** Training data is consented multi-view studio captures plus photorealistic synthetic renders; both cards report membership-inference testing with "low training-data memorization risk". The predicted parameters are described as "not uniquely identifying".

## If you need a model API for the step before this

Nothing here runs behind an API — GNM is local weights, and it does not need a key. The place a gateway still helps is the step before fit: if you want a vision-language model to caption and shortlist candidate frames before you spend minutes on CPU fitting, `https://api.poixe.com/v1` speaks the OpenAI-compatible protocol and returned **188 model IDs** on 26 December 2026, billed at **0.8×** the official list price with top-ups from **$5**.

```bash
curl -sS https://api.poixe.com/v1/models -H "Authorization: Bearer $POIXE_API_KEY"
```

## Bottom line

GNM Prediction is the rare open-source release that gives you both halves: the head model (17,821 vertices, teeth and tongue included, Apache 2.0) and the converter to a format real XR runtimes already read (68 OpenXR blendshapes from a 2.7 MB network). The caveat follows the numbers around: Google's own card metrics look strong, but the prediction technical report is not out, so nobody outside Google has published a benchmark yet. Clone it if you want avatar animation from a phone video; wait for the report if you need published accuracy guarantees.

## Sources

- GitHub repository google/GNM — README, GNM Prediction README (model table, install, runtime prerequisites), GNM Head README (17,821 vertices, 253 identity, 383 expression, 4 joints): https://github.com/google/GNM
- GitHub API, repo metadata (10,051 stars, 925 forks, 76 open issues; queried 2026-12-26): https://api.github.com/repos/google/GNM
- GitHub API, releases (`openxr-avatars-v1` with avatar1–4.glb; queried 2026-12-26): https://api.github.com/repos/google/GNM/releases
- GNM Prediction model card, GLR (729 landmarks, MPPE by slice, MST 1–10, intended use, limitations): https://github.com/google/GNM/blob/main/gnm/prediction/models/cards/glr_head_v4_0.md
- GNM Prediction model card, GMR (253/383 parameters, 6.00 mm MPVE, 3.06 mm neutral-pose, limits): https://github.com/google/GNM/blob/main/gnm/prediction/models/cards/gmr_head_v4_0.md
- GNM project page, Prediction (pipeline, out-of-domain examples, demo videos): https://google.github.io/GNM/prediction/
- GNM Prediction Colab walkthrough notebook: https://colab.research.google.com/github/google/GNM/blob/main/gnm/prediction/demos/gnm_prediction_demo.ipynb
- GNM Head technical report, arXiv:2607.23687: https://arxiv.org/abs/2607.23687
- Android Developers, `XR_ANDROID_face_tracking` blendshape table: https://developer.android.com/develop/xr/jetpack-xr-sdk/arcore/face#blendshape-table
- Poixe AI live model list (188 ids, 2026-12-26): https://api.poixe.com/v1/models · pricing: https://poixe.com/pricing
