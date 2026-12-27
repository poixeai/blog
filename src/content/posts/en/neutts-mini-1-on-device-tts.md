---
title: "NeuTTS Mini 1: an 80 MB on-device TTS model that tops the open leaderboard — and the three limits you hit first (December 2026)"
pubDatetime: 2026-12-27T09:12:00Z
modDatetime: 2026-12-27T09:12:00Z
description: "Neuphonic's NeuTTS Mini 1 (tagged v2.0.0 on 22 December) is an 80 MB, nine-language text-to-speech model that runs on a phone CPU with no GPU and no PyTorch: 47 ms to first sound, 2.36% word error rate with built-in voices, 1.94% with cloning, #1 on the Open TTS Leaderboard. Here is what the numbers actually cover, the licence and gating caveats, the 30-second call cap, and why no API relay sells it."
tags: [tts, open-weights, on-device, neuphonic]
draft: false
ogImage: "../../../assets/images/blog/neutts_cover.jpg"
---

![NeuTTS Mini 1 model card on Hugging Face: 386 likes, 7,353 downloads last month, #1 on the Open TTS Leaderboard](../../../assets/images/blog/neutts_cover.jpg)

*The NeuTTS Mini 1 model card on Hugging Face, captured 27 December 2026. The card is gated: you log in and accept the licence before the GGUF files download.*

On 22 December Neuphonic tagged **NeuTTS 2.0.0** and shipped **NeuTTS Mini 1**: a text-to-speech model that lives in an 80 MB download, speaks nine languages, clones a voice from five to eight seconds of audio, and streams sound out while the rest of the sentence is still being generated. No GPU, no PyTorch — `pip install neutts` and it runs on a phone processor.

It is also the model that currently sits at **#1 on the Open TTS Leaderboard** (22 December 2026) across its nine languages, per the model card, with a 2.36% average word error rate on built-in voices, 1.94% with voice cloning, and 1.07% in English. Those are Neuphonic's own figures posted on a leaderboard its own model sits on top of, so read them as a strong claim rather than an audit.

Two weeks on, the repo at `github.com/neuphonic/neutts` has **6,690 stars** and 692 forks (GitHub API, queried 27 December 2026), the latest tag is 2.0.1, and the model has 7,353 downloads in the last month. In other words: this is the speech release of the month, and it is worth knowing what it does and does not do before you build on it.

![GitHub repo neuphonic/neutts: 6.7k stars, latest commit "NeuTTS 2.0.1", 80.6% C++](../../../assets/images/blog/neutts_2.jpg)

*The repo three days after the release: 6.7k stars, 122 commits, most of the runtime in C++ (github.com/neuphonic/neutts, captured 2026-12-27).*

## What shipped

| | NeuTTS Mini 1 |
| :--- | :--- |
| Download | 80 MB (GGUF: 54.1 MB backbone, 24.5 MB decoder, 49.2 MB voice encoder) |
| Parameters | ~37M speech model; the card says ~10.7M decoder, the site says 16.8M |
| Languages | Nine: English, French, German, Spanish, Portuguese, Italian, Korean, Chinese, Japanese |
| Voices | 22 built in, or cloned on-device from a 5–8 s clip |
| Extras | Streaming output, word-level timings, plain-text number/date/price reading |
| Runtime | CPU (AVX2 on x86, Armv8.2+ on Linux ARM); Apple Neural Engine on iPhone/Mac |
| Licence | NeuTTS Open License 1.1; voice encoder Apache 2.0 (from Qwen3-TTS) |
| Per call | 30 seconds of speech maximum |

## The published benchmarks

Medians over 43 Android phones in December 2026, five short English sentences each, as printed on the model card:

| | NeuTTS Mini 1 | Phonon 40M | Kokoro-82M |
| :--- | ---: | ---: | ---: |
| Time to first speech | 47 ms | 209 ms | 2,752 ms |
| Real-time factor | 0.095 | 0.193 | 1.081 |
| Peak memory | 206 MB | 262 MB | 673 MB |

A real-time factor of 0.095 means one minute of audio takes roughly **5.7 seconds** of processor time on the median phone in that sample. Neuphonic's own model page quotes a sharper number on Apple hardware: 19 ms median first speech on iPhone (Neural Engine), 48 ms on Android, across 65 phones. The card also admits the table was measured with an **earlier 16M audio decoder** than the 10M one that shipped, which is the source of the 10.7M-vs-16.8M parameter confusion above.

## "Open source" with an asterisk

Three things to check before you ship it:

1. **The licence is not an OSI one.** NeuTTS Mini 1 is under the NeuTTS Open License 1.1. The voice encoder is Apache 2.0 (it is Qwen3-TTS's encoder), the Japanese dictionary is BSD 3-Clause, and the 22 built-in voices come from FLEURS (CC BY 4.0) and Mozilla Common Voice (CC0). Read the terms before commercial use; "open source" in the video thumbnail is looser than the licence text.
2. **The weights are gated.** The Hugging Face repo asks you to log in and accept the terms; `hf auth login` or an `HF_TOKEN` is needed before `get_models.sh` will pull anything.
3. **The leaderboard placement is self-reported.** Neuphonic's numbers come from a leaderboard open to submissions and published by the same lab. Nothing here has been independently re-run, and the model is not deployed by any inference provider on Hugging Face yet ("This model isn't deployed").

Telemetry can be switched off with `NEUTTS_TELEMETRY=0`; the card says the anonymous usage counts exist.

## Where it stops

- **30 seconds per call.** Longer text is refused outright, and audio that reaches the cap stops there with a warning. For podcasts or audiobooks you are chunking and stitching yourself.
- **Nine languages, not forty-four.** NeuTTS-Max, the hosted model, covers 44; Mini 1 covers nine. Japanese additionally wants a 107 MB dictionary folder.
- **Cloning is strict about input.** 5–8 seconds of clean speech with few pauses, plus a transcript of every word, and only with the speaker's permission.
- **CPU requirement.** AVX2 on Intel/AMD (2013 and 2015 onward) or Armv8.2 with dot-product and half-precision on ARM Linux, such as a Raspberry Pi 5.

## Local, or an API?

Worth being blunt: **there is no TTS model on Poixe**. The `/v1/models` list on 27 December 2026 returned 188 IDs and all of them are text or image chat models — speech generation is not something an API relay currently covers, so for voice the choice is local weights or a vendor's own TTS API.

That makes NeuTTS Mini 1 a clean case: the marginal cost of a sentence is zero once the 80 MB is on disk, and nothing leaves the device — useful when the audio is a customer recording or a document you would not upload. What you pay instead is engineering: chunking, streaming plumbing, and a CPU that is busy 5.7 seconds per minute of speech. For high-volume server-side generation, per-character pricing from a hosted API is still simpler; for on-device apps, offline dictation and anything with a privacy constraint, 80 MB that runs without a GPU is hard to argue with.

```python
pip install neutts
```

```python
from neutts import NeuTTSMini
import soundfile as sf

tts = NeuTTSMini()
sf.write("hello.wav", tts.infer("Hello from my own computer."), tts.sample_rate)
```

Related: the [0.74 MB KokoroTTS distilled to 1,326x realtime](/blog/posts/en/mesmer-tts-kokorotts/), [LAION's open TTS that switches emotion mid-sentence](/blog/posts/en/humaneness-voice-1-8-streaming-tts/) and [Sakana's LongTail-TTS for rare kanji](/blog/posts/en/longtail-tts-japanese-kanji/) if you are mapping the open-weights speech landscape.

## Sources

- Hugging Face model card, [neuphonic/neutts-mini-1](https://huggingface.co/neuphonic/neutts-mini-1) (benchmarks, licence, feature list, leaderboard claims, accessed 2026-12-27).
- GitHub, [neuphonic/neutts](https://github.com/neuphonic/neutts) and release [v2.0.0: NeuTTS Mini 1](https://github.com/neuphonic/neutts/releases/tag/v2.0.0) (published 2026-12-22); star/fork counts from the GitHub REST API, queried 2026-12-27.
- Neuphonic, [NeuTTS text-to-speech models](https://www.neuphonic.com/models/tts) (iPhone/Android first-speech medians, Mini 1 vs 2E vs Max comparison).
- Poixe AI, `GET https://api.poixe.com/v1/models`, 188 model IDs on 2026-12-27 — no text-to-speech endpoints.
