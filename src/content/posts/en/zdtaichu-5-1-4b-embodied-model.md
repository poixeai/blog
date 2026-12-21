---
title: "ZDTaichu5.1-4B: a 4B open-weight embodied model that switches strategy after a failed grasp (2026)"
pubDatetime: 2026-12-21T09:25:00Z
modDatetime: 2026-12-21T09:25:00Z
description: "ZDTaichu5.1-4B is a 4B multimodal embodied foundation model released on December 21, 2026 by ZDTaichu (CAS Institute of Automation + Wuhan AI Research Institute): Qwen3.5-4B decoder plus C-RADIOv4-H vision encoder, 71.06 mean over 14 benchmarks, 85.00% LIBERO-PRO, open weights on Hugging Face, and the vLLM command, license caveats and two numbers that are not from the open weights."
tags: [embodied-ai, robotics, open-weights, multimodal, vlm]
draft: false
ogImage: "../../../assets/images/blog/zdtaichu-5-1-4b-cover.jpg"
---

![A dual-arm robot on the ZDTaichu5.1-4B project page placing tubes and operating a pipette](../../../assets/images/blog/zdtaichu-5-1-4b-cover.jpg)

*A dual-arm robot doing tube placement and pipetting, from the ZDTaichu5.1-4B project page. The page says the same 4B weights drive dual-arm robots with parallel grippers or dexterous hands through the PyRUA harness.*

On December 21, 2026, the ZDTaichu team (紫东太初, developed by the Chinese Academy of Sciences' Institute of Automation and the Wuhan AI Research Institute; the release was announced by 中科紫东太初（北京）科技有限公司) published **ZDTaichu5.1-4B**, an open 4B multimodal model for "physical world understanding and long-horizon embodied action". It replaces the 9B ZDTaichu5.0 with less than half the parameters, and the team reports a **71.06 mean across 14 vision and spatial benchmarks**, up from 69.36 for the 9B version. Weights went up on Hugging Face and ModelScope; the GitHub repo was created on December 18 and the model card was last updated on December 21.

## What it is

| Item | Value |
|---|---|
| Language backbone | Qwen3.5-4B decoder |
| Vision backbone | C-RADIOv4-H (dynamic resolution) + Pixel Shuffle + MLP projector |
| Inputs | Text, single/multi-view images, two-frame video |
| Outputs | Natural-language reasoning, structured plans, executable Python robot-control code |
| Context length | Up to 256K tokens |
| Weights on disk | 4 shards + a separate `model-video.safetensors`, ~11.3 GB total; safetensors index reports 5,652,353,536 parameters (BF16) |
| Execution harness | PyRUA — calls VLA skill tools or drives the end effector directly |
| Benchmarks used | LIBERO-PRO, RoboTwin 2.0, RoboCasa365, RoboDojo (simulation only) |
| Code license | Apache-2.0 (GitHub); weights inherit upstream terms — see pitfalls |
| Repository checks (2026-12-21) | GitHub: 12 stars, 0 forks, created 2026-12-18 · Hugging Face: 1 like, 0 downloads |

The pitch is not raw model size. A 4B decoder plus a RADIO-style vision encoder is small enough to run on one server GPU, and the project claims one weight set covers single-arm manipulation, bimanual coordination, long-horizon household tasks and memory tasks, plus real dual-arm robots from AUBO, AgileX and RealMan (遨博、松灵、睿尔曼). Compute support listed by Chinese press: NVIDIA plus Sugon, Biren and Ascend.

## The numbers, and who measured them

Everything below is **self-reported by the ZDTaichu team** on its model card and project page. The columns for other models are the team's reproduction of those models' published scores in its own table — not numbers from the other labs' cards. Read it as one table, not a cross-lab leaderboard.

| Setting | Model | LIBERO-PRO | RoboTwin 2.0 | RoboCasa365 |
|---|---|---:|---:|---:|
| With VLA tools | GPT-6 Astra | 88.00 | 66.80 | 56.40 |
| With VLA tools | **ZDTaichu5.1-4B (4B)** | **85.00** | **64.00** | 46.80 |
| With VLA tools | Qwen3.8-Flash-Next | 75.00 | 62.00 | 37.20 |
| With VLA tools | DeepSeek-V4.1-Flash-1017 | 70.50 | 57.60 | **47.10** |
| With VLA tools | Qwen3.5-27B | 38.10 | 20.80 | 32.00 |
| With VLA tools | Qwen3.5-4B | 13.50 | 14.00 | 26.80 |
| Direct EEF control | GPT-6 Astra | 82.00 | 66.40 | 36.40 |
| Direct EEF control | **ZDTaichu5.1-4B (4B)** | **83.10** | 41.60 | 14.80 |
| Direct EEF control | Fast RUA-27B* | 83.00 | 41.20 | 11.47 |
| Direct EEF control | TinyAstral-4B | 78.30 | **62.80** | — |

The 14-benchmark average is the headline: 71.06 for the 4B model, against 62.13 for Qwen3.5-4B, 66.13 for Gemma-4-31B, 69.27 for GPT-6-Luna, 69.36 for the older 9B ZDTaichu5.0 and 70.02 for Gemini-4-Hydrogen. On the 7 spatial and embodied benchmarks the team reports an average lead of +15.63 over Qwen3.5-4B. On a 5-benchmark embodied-spatial set (RoboSpatial-Home, VSI-Bench, ViewSpatial, ERQA, CV-Bench) the mean is 64.57, ahead of Cosmos3 Nano at 61.52 in the same table.

One number to keep separate: the project page's "RoboDojo specialist" score of 38.77 completion / 34.17% success is **not** the open weights. Those weights are not released. The released general checkpoint scores 25.28 / 17.62% under the same setting, versus 22.03 / 17.33% for Fast RUA-27B*.

## What "switches strategy after a failure" means

Two mechanisms are described. The first is code-as-policy: subgoals and branches are written as Python that the harness executes, so a slip can trigger a re-grasp inside the same call instead of a new model turn:

```python
if not object_moves_with_gripper(obs):
    replan_grasp(estimate_pose(obs))      # slip -> re-grasp
elif insertion_blocked(state):
    retract_and_realign_eef(delta_pose)   # jam -> realign
```

The second is training on failure trajectories. The team labels recovery demonstrations and subgoal demonstrations from simulator feedback. Per 第一财经 and 上证报, adding those two kinds of failure-experience data lifted RoboDojo task completion by 3.26 points and success rate by 2.51%; in a separate long-horizon experiment, resuming from the failure point cut model calls by about 37% compared with restarting the task. 上证报 also describes a bimanual test where the robot failed to grasp a toy car four times, switched control mode and gripper angle, and then succeeded — a demo, not a benchmark.

![ZDTaichu5.1-4B architecture: C-RADIOv4-H vision encoder, Pixel Shuffle plus MLP projector, and the 4B decision decoder](../../../assets/images/blog/zdtaichu-5-1-4b-arch.png)

*Architecture as drawn on the project page: image and video tokens from C-RADIOv4-H get merged and projected into the language space, and the 4B decoder answers, reasons about space, plans actions or calls tools.*

## Running it

Standalone inference pins a transformer range:

```bash
pip install "transformers>=5.17,<5.20" torch torchvision accelerate timm decord pillow
```

and loads with `trust_remote_code=True`. For an OpenAI-compatible server the card ships a ready-made image (x86 NVIDIA shown here; `-arm64` and a Hygon DCU `-hcu` tag also exist):

```bash
docker run -d --name taichu51 --gpus all --network host --ipc host \
  -v /path/to/ZDTaichu5.1-4B-Model:/models/ZDTaichu5.1-4B:ro \
  --entrypoint /bin/bash \
  registry-dx.wair.ac.cn/taichu-public/vllm-openai:v0.26.0.zdtaichu_5_1-x86 -c \
  'vllm serve /models/ZDTaichu5.1-4B \
    --served-model-name taichu --port 8000 \
    --trust-remote-code \
    --reasoning-parser qwen3 \
    --enable-auto-tool-choice --tool-call-parser qwen3_coder'
```

The endpoint comes up at `http://127.0.0.1:8000/v1` with model name `taichu`.

## Four things that will bite you

1. **"4B" is the decoder.** The safetensors index totals 5.65B parameters and storage is ~11.3 GB (`totalFileSize` 11,304,890,108 bytes); there are four weight shards plus a separate `model-video.safetensors`. Plan VRAM for the whole package, not for 4B.
2. **The best RoboDojo number is closed.** 38.77 / 34.17% belongs to a specialist whose weights are not open-sourced. Real-robot deployment scripts are also "coming soon" in the repo — today you get SFT/RL pipelines and the four simulation harnesses.
3. **The license is split.** The GitHub repo is Apache-2.0, but the model card says weight use is subject to the upstream terms: Qwen3.5 (Apache-2.0) and the C-RADIOv4-H encoder (NVIDIA Open Model License Agreement). Check both before shipping a commercial robot stack.
4. **The server needs three model-specific flags.** Without `--reasoning-parser qwen3` the thinking block leaks into the answer; the tool parser is `qwen3_coder`, the same one used for Qwen coder models; and `--trust-remote-code` is mandatory because the architecture is a custom `zdtaichu5_1` class.

## Do you need a hosted endpoint for this?

No — ZDTaichu5.1-4B is a self-host model. On 2026-12-21 Poixe's `/v1/models` listed 186 model ids and none was a ZDTaichu checkpoint (Poixe's docs also say the platform is currently mostly text chat models), so you cannot call this model through a gateway yet. What a gateway does buy you is the same client shape: the vLLM server above is OpenAI-compatible, and so is Poixe (`https://api.poixe.com/v1`) — swap `base_url` and `model`, keep the rest of the code, and your perception or planning calls can move between a local GPU box and a hosted key without a rewrite.

## Sources

- [ZDTaichu5.1-4B project page](https://taichu-ai.github.io/ZDTaichu5.1-4B) — architecture, benchmark tables, real-world deployment notes, open-source inventory
- [TaichuAI/ZDTaichu5.1-4B on Hugging Face](https://huggingface.co/TaichuAI/ZDTaichu5.1-4B) — model card, quick start, vLLM command, license and acknowledgements
- [Taichu-AI/ZDTaichu5.1-4B on GitHub](https://github.com/Taichu-AI/ZDTaichu5.1-4B) — Apache-2.0 code, SFT/RL pipelines, 4-suite evaluation harnesses
- [TaichuAI/ZDTaichu5.1-4B on ModelScope](https://www.modelscope.cn/models/TaichuAI/ZDTaichu5.1-4B)
- [第一财经：紫东太初发布并开源 ZDTaichu5.1-4B](https://www.yicai.com/news/103499149.html), 2026-12-21 — the +3.26 / +2.51% and −37% model-call figures
- [上海证券报：紫东太初开源新一代具身大模型 参数规模缩小逾一半](https://www.cnstock.com/commonDetail/845349), 2026-12-21 — bimanual toy-car retry demo, domestic compute and robot brands
- [证券时报：紫东太初发布 ZDTaichu5.1-4B](https://www.stcn.com/article/detail/4389487.html), 2026-12-21 — publisher name
- Live checks on 2026-12-21: Hugging Face API `createdAt 2026-12-18T15:55:29Z`, `lastModified 2026-12-21T02:00:41Z`, safetensors total 5,652,353,536, 1 like / 0 downloads; GitHub API 12 stars, 0 forks, Apache-2.0; Poixe `GET https://api.poixe.com/v1/models` → 186 ids, no `zdtaichu` match
