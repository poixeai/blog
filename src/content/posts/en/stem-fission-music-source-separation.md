---
title: "Meta open-sources Stem Fission under MIT: four stems from one song, 7 GB of VRAM, 14.97 dB cSDR on MUSDB18-HQ"
pubDatetime: 2026-12-29T12:30:00Z
modDatetime: 2026-12-29T12:30:00Z
description: "facebookresearch released Stem Fission on December 28: code and weights under MIT, three checkpoints from 444M to 1034M parameters, a 14.97 dB average cSDR on MUSDB18-HQ, and a blind listening test where vocal stems scored level with ground truth. Install commands, VRAM needs and the catches."
tags: [open-weights, audio, music, model-release, local-models]
draft: false
ogImage: "../../../assets/images/blog/stem-fission-music-source-separation-cover.png"
---

![GitHub repository facebookresearch/stem-fission: README table of v1-Large, v1-Small and dereverb-v1-Large checkpoints, 316 stars](../../../assets/images/blog/stem-fission-music-source-separation-cover.png)

*The Stem Fission repository on 2026-12-29: MIT license, one contributor, 316 stars, 20 forks.*

Meta's research team put Stem Fission on GitHub on December 28, and it hit Hacker News the same evening (124 points). It is a music source separation model: you give it a finished song, it gives you back four stems — vocals, drums, bass and everything else. Code and weights are MIT, which for audio tooling in 2026 is the part people actually care about.

The claim is narrow and testable: new state of the art on the standard MUSDB18-HQ four-stem benchmark, and a blind listening test where human listeners rated its vocal outputs as highly as the ground-truth stems.

## Three checkpoints, one command

| Model | Input | Stems | Parameters | Download | VRAM at bf16 |
| --- | --- | --- | --- | --- | --- |
| `v1-Large` (default) | Song | vocals, drums, bass, other | 1034M | 4.1 GB | 7 GB |
| `v1-Small` | Song | vocals, drums, bass, other | 444M | 1.8 GB | 4 GB |
| `dereverb-v1-Large` | Isolated vocals | vocals, reverb | 909M | 3.6 GB | 7 GB |

`v1-Small` is the consumer-hardware option and runs roughly **40× faster** than Large. `dereverb-v1-Large` is a different job: it takes vocals that are already isolated and splits them into clean vocals and reverb, which is what you'd use after separating a live recording.

![Hugging Face model card for facebook/stem-fission: the three-checkpoint comparison table and usage snippet](../../../assets/images/blog/stem-fission-music-source-separation-2.png)

*The Hugging Face model card (captured 2026-12-29): same three checkpoints, plus the two-line install. Inference shows "This model isn't deployed".*

Install is a single `uv` command, Python 3.11 or newer, GPU strongly recommended:

```bash
uv tool install --python 3.12 git+https://github.com/facebookresearch/stem-fission
stem-fission song.wav
```

That writes `separated/song/vocals.wav`, `drums.wav`, `bass.wav` and `other.wav` as 32-bit float files at the song's original length and sample rate. WAV works out of the box; FLAC and MP3 need the system libraries for TorchCodec. Weights download on first use. A Python path is also there — `StemSeparator.from_pretrained("v1-Large", stems=["vocals","other"])` — if you're wiring it into a pipeline.

## The numbers on MUSDB18-HQ

The paper (arXiv 2612.27694, submitted December 17) reports:

| Metric | Score |
| --- | --- |
| Average cSDR, four stems | **14.97 dB** |
| Vocals cSDR | 15.30 |
| Drums cSDR | 16.84 |
| Bass cSDR | 15.68 |
| Other cSDR | 12.05 |
| Average under strict joint museval | 14.48 dB |

Two things are worth separating here. `cSDR` and the stricter `museval` joint protocol are different measurements — 14.97 versus 14.48 — so if you're comparing against an older table, check which column it used before concluding the gap is 0.5 dB. And the "as good as ground truth" line comes from the team's own blind listening study with hundreds of listener ratings on vocal stems, not from an independent lab.

## How it works, in one paragraph

Most separation models are trained purely supervised on mixtures paired with isolated stems, and isolated stems are expensive. Stem Fission instead conditions its separator on features from **PupuM2D**, a self-supervised music foundation model pre-trained on millions of songs without any isolated stems. The paper walks through single-variable ablations across conditioning backbone, encoder scale, spectral front ends, band counts, transformer geometry and temporal context — the interesting part if you're building your own audio model, and the reason it generalises beyond the training set.

## Speed dials you'll actually touch

Songs are processed in overlapping **8-second chunks**, and `v1-Large` can make several refinement passes:

| `--quality` | Passes (Large) | Chunks per sample | Large time | Small time |
| --- | --- | --- | --- | --- |
| `medium` | 1 | 2 | 1× | 1× |
| `high` | 3 | 2 | 3× | 1× |
| `highest` | 3 | 4 | 6× | 2× |

`v1-Small` defaults to `medium`; the others default to `highest`. `v1-Large` runs one network per stem, so asking for only `--stems vocals` takes a third of the time — `v1-Small` separates everything jointly and doesn't get that shortcut.

## The catches

**1. MIT covers the model, not the music.** A permissive license on weights and code says nothing about the recording you feed it. Splitting a track you don't own leaves the composition and master rights exactly where they were. The audio encoders are derived from PupuM2D and are MIT too, so the stack itself is clean.

**2. Two of the stems are residuals.** The `other` stem of `v1-Large` and the `reverb` stem of `dereverb-v1-Large` are computed by subtracting the other stems, not predicted by their own network. If `other` sounds like a phasey leftover of the mix, that's why.

**3. The reference implementation is not the fast path.** The README says so directly: tuned kernels can speed it up significantly. At `highest`, Large runs 3 passes over 4 chunk sets — 6× the work of `medium` — for one song.

**4. There is no hosted API.** Hugging Face's inference panel says "This model isn't deployed", and the linked Space is a community one. On the relay side, Poixe's `GET /v1/models` returned 188 IDs on 2026-12-29 with no audio model in the list at all — its media IDs are image generation (Nano Banana, Gemini image) and there is nothing that takes an audio file. So this is a self-host job: 4–7 GB of VRAM is a 3060-class card, or an M-series Mac.

**5. It's a preprint and a fresh repo.** Three commits, one contributor, created December 23. The repo has tests, a changelog and a code of conduct, which is more than most releases get on day five, but budget for moving APIs.

## Where this fits

If your pipeline is "download audio, post-process before publishing", Stem Fission replaces a paid separation API with a local step that costs nothing per minute. If you're building features on top — titles, show notes, summaries, metadata — that's a separate text-model call; Poixe's 188 models are billed at list price × 0.8 with a $5 minimum top-up and roughly 106 models free to try, but none of them will separate audio for you.

| Your job | Tool |
| --- | --- |
| Split a song into 4 stems | Stem Fission locally (7 GB VRAM at `v1-Large`) |
| Split hundreds of tracks on a tight budget | `v1-Small` at `medium`, 4 GB VRAM |
| Clean reverb off isolated vocals | `dereverb-v1-Large` |
| Lyrics-style text, tags, metadata around the audio | Any cheap text model on a relay |

## Sources

- GitHub: `facebookresearch/stem-fission` (316 stars, 20 forks, MIT, checked 2026-12-29 20:23 CST); README: models, quality settings, install, weights
- Hugging Face: `facebook/stem-fission` model card (three checkpoints, VRAM table, MIT + PupuM2D note, "This model isn't deployed")
- Paper: arXiv 2612.27694, "Stem Fission: Source Separation Using Pre-learned Embeddings" (submitted 2026-12-17) — abstract, benchmark figures
- Hacker News: "Show HN: Stem Fission, a new music source separation model", 124 points, 2026-12-28
- Poixe AI: `GET https://api.poixe.com/v1/models` (188 IDs, 2026-12-29), `price_v2` level 0.8
