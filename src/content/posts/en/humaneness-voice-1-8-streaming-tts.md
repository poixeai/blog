---
title: "LAION's open TTS switches emotion mid-sentence: 4.13B weights, 97.8% prompted gasps and laughs, no hosted API (December 2026)"
pubDatetime: 2026-12-26T16:18:00Z
modDatetime: 2026-12-26T16:18:00Z
description: "Humaneness Voice 1.8 Streaming is a 4.13B text-to-speech model that takes text chunks in and streams 48 kHz audio out at the same time — and is trained to change mood inside a sentence, gasps and nervous laughs included. LAION posted the v3h checkpoint on December 25 under CC BY 4.0; here are its numbers, its failed runs and what it still cannot do."
tags: [text-to-speech, open-source, laion, local-llm]
draft: false
ogImage: "../../../assets/images/blog/humaneness-voice-1-8-streaming-tts-cover.png"
---

![Hugging Face Space demo page for Humaneness Voice 1.8 Streaming TTS](../../../assets/images/blog/humaneness-voice-1-8-streaming-tts-cover.png)

*The Hugging Face Space for `laion/humaneness-voice-1.8-streaming-demo`, screenshot 2026-12-27: the running demo, a 4.13B model, 48 kHz streaming, five languages.*

Most text-to-speech models read a sentence in one mood. **Humaneness Voice 1.8 Streaming**, from the open-research group LAION, is trained to change it partway through: feed it text chunks that turn from calm to panic, or a polite compliment that is meant as sarcasm, and the audio is supposed to shift with a gasp, a nervous laugh or a sharp breath — without breaking the stream.

On December 25, 2026, LAION published its latest checkpoint, `Humaneness-Voice-1.8-Streaming-GRPO-v3h-FullFT`: **4.13B parameters, CC BY 4.0, five languages** (English, German, French, Spanish, Dutch), 48 kHz audio. The model card lists a "GRPO playbook" of eight training recipes and declares v3h the all-time flagship. The family's Hugging Face search lists ten checkpoints, and at least five of them (v3, v3e, v3f, v3g, v3h) were posted on December 25 between 05:30 and 23:50 UTC. That pace is the first thing to know: this is a research thread, not a product release.

## What it is

- A **4.13B** model built on Qwen3 plus a 12-VQ MOSS-v2 local transformer at 12.5 Hz / 48 kHz. Text chunks stream in while audio frames stream out in the same KV cache. The demo Space claims **~102 ms time-to-first-audio-frame** (65 ms on an H100).
- **Zero-shot voice cloning** from a 4–8 second reference clip, with inline acting cues and vocal bursts.
- Weights are **about 8.3 GB** in BF16 (HF API storage: 8.28 GB; the sidebar says 4B params, BF16).
- The Space demo is live and the card links it. The model page itself says **"This model isn't deployed"** by any inference provider; 27 downloads and 0 likes when queried on 2026-12-27.

## Why "emotion switching" was the hard part

The earlier cards explain the problem in unusually plain terms. GRPO v2 cloned a voice well, but suffered from **emotional inertia**: when prompted to panic or laugh mid-stream it stayed flat, and sometimes dropped chunks silently. The fix was online GRPO over 10–12-chunk trajectories, rewarding the *contrast* between the previous chunk's emotion and the target emotion, plus vocal bursts scored by an EARS-Medium classifier (40 emotions, 53 burst classes), speaker similarity and WER ceilings.

The cards also print what failed, which is rarer than the wins:

- **GRPO v3** rewarded "any burst" with no penalty for none. The model hacked it: **80% unprompted bursts** and endless panting loops, WER **30.21%**. Rejected.
- **v3b** set the threshold too strict (0.22) and suppressed normal expressive speech — prompted bursts fell to **26.7%**.
- **v3c → v3d** found the middle: a class-gated "anti-groan" multiplier plus a 0.80-second minimum chunk length.
- **v3e–v3h** added speaker-consistency anchors and, in v3h, a pronunciation-clarity check that reads Whisper's per-token confidence from the ASR pass already running.

![Hugging Face model card for Humaneness Voice 1.8 Streaming GRPO v3h](../../../assets/images/blog/humaneness-voice-1-8-streaming-tts-2.png)

*The `Humaneness-Voice-1.8-Streaming-GRPO-v3h-FullFT` model card, screenshot 2026-12-27: 4B params BF16, CC BY 4.0, 27 downloads last month, "This model isn't deployed" by any inference provider.*

## The numbers, and the catch

The card's `SWITCH-10` benchmark uses 60 unseen chunks across the five languages, with the speaker cloned from a neutral reference. Self-reported:

| Checkpoint | WER | Prompted bursts (false positives) | Speaker sim | EARS Gen |
|---|---|---|---|---|
| v3d (Anti-Groan) | 9.31% | 95.6% (6.7%) | 0.703 | 4.421 |
| v3g (Triple-Anchor) | **3.18%** | 97.8% (0.0%) | 0.727 | **4.481** |
| v3h (Ref-Dominant + Clarity) | 4.06% | **97.8%** (0.0%) | **0.753** | 4.443 |

The v2 baseline was 11.72% WER. On the 48-chunk cross-lingual set, v3h's card reports **1.35% mean WER** (French 0.00%, German 0.64%, Spanish 2.15%, Dutch 2.63%), 100% native-language ID, 36/36 prompted bursts with 0/12 false positives, and a better pronunciation-confidence score (0.775 vs 0.741).

The catch is that every one of those figures is on the project's own internal test set, scored by its own reward models, with a five-pair blind listening audit (7.74/10 for v3d). The card labels the checkpoint **Experimental** and notes each new "flagship" isn't a clean sweep: v3g still has the lower overall WER, and v3f has the best AudioBox quality (7.600 vs 7.518 for v3h). If your priority is stable intelligible speech, v3g is the better pick; if it is holding the same voice over six chunks with sudden emotions, v3h.

## Running it

There is no hosted API, so the two options are the Space demo (free, in the browser) and the weights. The card's recommended decoding: `cfg_scale=2.0`, `temperature=0.72`, `top_p=0.90`, `stop_thresh=0.42` (0.50 on the last chunk), `min_frames=10` (0.80 s). v3h's own run took 661 GRPO steps and 338,432 rollouts on 32 H100s, 104 minutes per the card.

Known limits, from the cards themselves: cross-lingual cloning keeps the reference speaker's accent unless you convert the reference first with `laion/Humaneness-Voice-Converter`; brief hesitation breaths can still slip into rapid German or French sarcasm; and it's English-first (five languages, no Chinese yet). Also, the family changed checkpoint four times in one day — pin a revision tag if you download.

## Where it fits an API stack

If you want TTS through an API, this isn't it yet. Poixe AI's 188-model list on 2026-12-27 is text and image models — no speech IDs — so voice is the one modality you still self-host or buy elsewhere. The place a voice like this plugs into an API is upstream: the dialogue it acts out still comes from a text model. Through Poixe, Claude Opus 5.6, GPT-6.3 Astra and Gemini Helium are there at list × 0.8 with base URL `https://api.poixe.com/v1`.

For now, the listening demo is the honest test. The card includes paired samples of the same script performed by v3g and v3h; five minutes with headphones tells you more than the WER column.

## Sources

- Hugging Face model card, v3h: https://huggingface.co/laion/Humaneness-Voice-1.8-Streaming-GRPO-v3h-FullFT
- Hugging Face Space demo: https://huggingface.co/spaces/laion/humaneness-voice-1.8-streaming-demo
- Hugging Face model card, v3d (baseline and failed runs): https://huggingface.co/laion/Humaneness-Voice-1.8-Streaming-GRPO-v3-FullFT
- Hugging Face API (createdAt, downloads, storage; queried 2026-12-27): https://huggingface.co/api/models/laion/Humaneness-Voice-1.8-Streaming-GRPO-v3h-FullFT
- Poixe model list and pricing: https://api.poixe.com/v1/models · https://poixe.com/pricing
