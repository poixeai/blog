---
title: "Ant's LLaDA3.0-Live is an open full-duplex voice model that listens while it talks: 94.3/100 conversational dynamics, 600 ms to stop"
pubDatetime: 2026-12-29T10:35:00Z
modDatetime: 2026-12-29T10:35:00Z
description: "Inclusion AI (Ant Group) released LLaDA3.0-Live on December 28, 2026: a 7.9B MoE Thinker with 1.3B active parameters plus a 24 kHz Talker, 94.3/100 on Artificial Analysis' Conversational Dynamics index and 600 ms to stop when interrupted. Weights are on Hugging Face, inference code is Apache 2.0, and there is no hosted API or price list yet."
tags: [voice-ai, open-source, ant-group, full-duplex, ai-models]
draft: false
ogImage: "../../../assets/images/blog/llada-3-live-full-duplex-cover.webp"
---

![LLaDA3.0-Live task delegation demo card from Inclusion AI](../../../assets/images/blog/llada-3-live-full-duplex-cover.webp)

*Inclusion AI's demo card for LLaDA3.0-Live: the assistant keeps listening while it speaks, and a spoken interruption switches the background task.*

Ant Group's Inclusion AI published **LLaDA3.0-Live** on December 28, 2026 — a Chinese/English speech-to-speech model whose pitch is one sentence: it keeps listening while it talks. You can cut it off mid-sentence, say "actually, check Friday instead" while a task runs in the background, and it adjusts without waiting for its turn to finish. The technical report is [arXiv:2612.44721](https://arxiv.org/abs/2612.44721), the weights sit on [Hugging Face](https://huggingface.co/inclusionAI/LLaDA3.0-Live), and the inference code is on [GitHub](https://github.com/inclusionAI/LLaDA3.0-Live). There is no hosted API and no price list yet.

## The numbers, as published

| Item | Value |
| :- | :- |
| Architecture | Two models: a Thinker (7.9B-parameter MoE, 1.3B active per token) and a Talker |
| Audio in | 16 kHz mono, 400 ms chunks → 5 embeddings per chunk |
| Audio out | 24 kHz, 80 ms frames; first frame about 10 ms after synthesis starts |
| Context / languages | Chinese and English |
| Conversational Dynamics (Artificial Analysis index) | 94.3 / 100 |
| Full-Duplex-Bench v3 | 53.0% Pass@1, with each of three agent backends |
| Stop after interruption begins | 600 ms average |
| Reply after interruption ends | 990 ms average |
| Mean turn-taking time | 0.73 s |
| Self-speculative decoding | 2.63 tokens per forward pass |
| Hardware | One GPU for the demo, two GPUs for concurrent conversations |

The 94.3 figure comes from the model card's own chart, where the next bar is GPT-Realtime at 93.9. Same chart, same caveat: hosted-API latencies exclude network round-trip time, so those milliseconds are not your end-to-end number.

![LLaDA3.0-Live (dark blue) against seven baselines across audio, reasoning, recognition, conversation, delegation and synthesis benchmarks](../../../assets/images/blog/llada-3-live-full-duplex-2.png)

*Figure 1 from Inclusion AI's report: left panel is general capability, right panel is full-duplex interaction; dark blue bars are LLaDA3.0-Live.*

## What "listens while it talks" actually means

Most voice stacks today are three pieces bolted together: speech recognition turns your audio into text, an LLM writes a reply, text-to-speech reads it back. The model only hears you again after TTS finishes — which is why interrupting a voice assistant usually feels like talking over a phone recording.

LLaDA3.0-Live splits the job differently. Every 400 ms the encoder turns the newest audio into embeddings and hands them to the Thinker, which decides whether to stay quiet, keep talking, answer, or drop a short "mm-hmm". The Talker only converts approved reply text into 80 ms audio frames, and — this is the part people skip — when the Thinker yields the floor, the server stops synthesis and the client discards queued audio. Without that last step you would still hear the words the model had already decided to cut off.

Two more pieces worth knowing:

- **Delegation.** The Thinker can emit a task request instead of speech. The official demo lets the model hand a job to an agent while the conversation continues — Agent-Venus editing a spreadsheet on a Mac, with the user correcting a wrong field by voice ("no, set the height to 180"). The backend is a Responses-compatible endpoint; the paper tested Qwen3.5-9B, DeepSeek4.1-Flash and Ling3.2-Flash.
- **Self-speculative decoding.** The Thinker drafts tokens with block diffusion and verifies them autoregressively on the same backbone, averaging 2.63 tokens per forward pass. That is the speed trick behind the low interrupt latency.

## What it takes to run it yourself

The [model card](https://huggingface.co/inclusionAI/LLaDA3.0-Live) is unusually concrete about hardware:

- Generate speech text from a WAV file: one GPU for the Thinker.
- Full spoken reply: one GPU shared by Thinker and Talker.
- Concurrent conversations: two GPUs, one per model (the [SGLang cookbook](https://github.com/inclusionAI/LLaDA3.0-Live/blob/HEAD/sglang/docs/cookbook/llada_live.md) says its tested host was 2× NVIDIA H20-3e, Ubuntu 24.04, Python 3.12, CUDA 13, with at least 100 GiB of working space on top of the weights).
- Talker alone: CPU or one GPU, which is handy if you only want the voice.

The repo expects Python 3.12, Transformers 5.2 and a BF16 CUDA GPU. One warning straight from the docs: the checkpoint ships custom Python that runs on load, so read it before you set `trust_remote_code=True`.

## The catch list

- **No API, no pricing.** As of December 29, Inclusion AI lists weights, code and a 4:30 demo video — no endpoint, no per-token price, no hosted playground outside the repo's web demo. We also checked Poixe's `/v1/models` on the same day: 188 model IDs and none of them are speech or realtime models, so LLaDA3.0-Live you host yourself. Poixe can still cover the text side of a delegation backend (DeepSeek V4 Flash, Qwen3, etc. at the usual 8折 pricing), but the listening and speaking happen on your GPUs.
- **License is half-specified.** The inference source code is Apache 2.0; the Hugging Face model metadata carried no license field when we checked. The repo is not gated, but settle the weights license before a commercial deployment.
- **Self-reported numbers.** Everything in the table above comes from Inclusion AI's paper and model card; we found no independent reproduction as of December 29.
- **Known weaknesses the authors list themselves.** It mishears names and numbers, mispronounces words, and sometimes interrupts at the wrong moment. Dialect control scored 58.40% — the lowest of the six speech controls they tested. Agentic use needs explicit sandboxing, since the checkpoint only generates requests and your app supplies credentials and executors.

If you build voice agents, this is the first open-weight release that targets the interruption problem directly instead of wrapping three closed models around it. If you just want a Chinese voice assistant today, you are still waiting for someone to host it.

## Sources

- [arXiv:2612.44721 — LLaDA3.0-Live: Listening, Speaking, and Delegating in Real-Time Full Duplex](https://arxiv.org/abs/2612.44721)
- [Hugging Face model card — inclusionAI/LLaDA3.0-Live](https://huggingface.co/inclusionAI/LLaDA3.0-Live)
- [Inclusion AI blog — Introducing LLaDA3.0-Live](https://www.inclusion-ai.org/LLaDA-Research/blog/llada3-live/)
- [GitHub — inclusionAI/LLaDA3.0-Live](https://github.com/inclusionAI/LLaDA3.0-Live)
- [SGLang deployment cookbook](https://github.com/inclusionAI/LLaDA3.0-Live/blob/HEAD/sglang/docs/cookbook/llada_live.md)
- [Poixe API model list (checked 2026-12-29)](https://api.poixe.com/v1/models)
