---
title: "0.74 MB, 1,326x realtime: the distilled KokoroTTS that runs in a browser tab on one CPU core (December 2026)"
pubDatetime: 2026-12-22T07:45:00Z
modDatetime: 2026-12-22T07:45:00Z
description: "MesmerTools' mesm-tts, posted to Hacker News on 22 December 2026, squeezes a Kokoro-82M voice into a 0.74 MB browser app that synthesises speech 1,326x faster than real time on one CPU thread with no server and no onnxruntime. Ten English voices, 1.3 ms to first audio, Apache-2.0 weights — plus the quality numbers, the Python/JS snippets and the limits."
tags: [tts, kokoro, open-source, on-device, personal-project]
draft: false
ogImage: "../../../assets/images/blog/mesmer-tts-kokorotts-cover.png"
---

![MesmerTools TTS Generator page with 10 voices, 1,326x realtime and 0.74 MB stats](../../../assets/images/blog/mesmer-tts-kokorotts-cover.png)

*The MesmerTools TTS Generator page, captured 2026-12-22: 10 voices, 1,326x realtime on one desktop CPU core, 0.74 MB cold app.*

A Show HN thread posted on **December 22, 2026** — "600-1200x realtime TTS, 0.7 MB. Distilled KokoroTTS" — is the rare text-to-speech project whose numbers you can check in the browser tab you are already sitting in. Its maker, `mesmertech`, shipped **mesm-tts**: ten English voices, Apache-2.0 weights, and a custom 56.5 kB WebAssembly engine that needs no server, no GPU and no onnxruntime. At the time of writing the HN thread sat at **130 points and 26 comments**.

## What is actually in the 0.74 MB

The headline figure is the **Heart v4** variant: model (405 kB compressed), the `pdn v3` WebAssembly engine (56.5 kB) and a ~250 kB lossless US-English phonemizer, **0.74 MB total cold browser app**, 4.7 MB of WASM heap, **1.3 ms to first audio**, and **1,326x real time** on one thread of a desktop CPU (an i7-14700K P-core, single-threaded, median of three interleaved rounds).

| Variant | Model file (raw / brotli-11) | Cold browser app | Speed, 1 CPU thread | First audio |
|---|---|---:|---:|---:|
| Heart v2g+ (max quality) | 1.94 / 1.29 MB | 1.62 MB | 547x | 3.0 ms |
| Heart v3 (default) | 0.93 / 0.65 MB | 0.98 MB | 990x | 1.6 ms |
| Heart v4 (fastest) | 0.58 / 0.41 MB | 0.74 MB | **1,326x** (1,448x peak) | 1.3 ms |
| Nine Phonon voices (Wren, Edwin, ...) | 5.3–6.5 MB ONNX | — | 55x–80x | 55 ms |

The other nine voices come from Gradium's **Phonon-31m-en** and are roughly 4.8–5.9 MB each, running at ~80x realtime in the browser. For scale: on the same CPU, Kokoro-82M in PyTorch does 1.04x realtime and Phonon-31m-en 1.7–2.9x. An iPhone 13 Pro runs Heart v2 at about 50x realtime, the Phonon voices at about 33x.

## Does the quality survive the squeeze?

The author measured **UTMOS** (a MOS predictor, not a listening test) and **WER** with Whisper on 200 held-out WikiText sentences, three seeds, with statistical checks:

| Model | UTMOS | WER (Whisper-base) | WER (large-v3-turbo) |
|---|---:|---:|---:|
| Kokoro-82M (teacher) | 4.520 | 5.67% | 3.35% |
| Heart v3 (0.98 MB app) | 4.447 | 5.74% | 2.98% |
| Heart v4 (0.74 MB app) | 4.417 | 5.39% | 2.94% |

So it is about **0.07–0.10 UTMOS below Kokoro-82M**, while its transcription-based error rate is actually a touch *better* than the 82M teacher's on the same sentences. The Phonon-derived voices sit 0.03 to 0.17 UTMOS under their teachers, with no capped-WER difference that is statistically significant. Not perfect: an HN commenter noted the occasional mispronunciation ("mah-hines" for "machines").

## How you use it

Browser, no build step:

```html
<script type="module">
import { loadParadee } from "https://mesmer.tools/paradee/v3/paradee.mjs";
const tts = await loadParadee({ model: "v4" });   // "v3" (0.98 MB), "v4" (0.74 MB), or "v2g_v3"
const audio = await tts.synth("Your text never leaves this tab.");   // Float32Array, 24 kHz
for await (const chunk of tts.stream("Long text streams from the first milliseconds.")) { /* play */ }
</script>
```

Or on the command line, with no dependencies:

```bash
node web/say.mjs "Good evening. Shall we begin?" evening.wav edwin
python tts.py "Hello there. How are you?" --voice hadley --out hello.wav
```

Every file in `onnx/` keeps Paradee-8M v1.1's interface — `input_ids` int64 `[1, T]`, `speed`, output `waveform` mono 24 kHz — so it drops into onnxruntime runs you already have.

## How a 30M-parameter voice became a 0.58 MB file

The model is distilled from Kokoro-82M's `af_heart` through Sahil Mahendrakar's Paradee-8M v1.1, then pushed further. The README credits the work to **a team of AI coding agents run from T3 Code over about a week on one desktop GPU**, with a human setting goals and listening. One prompt — "Think beyond the runtime" — led an agent to write the `pdn` engine after noticing onnxruntime-web's 21.6 MB WASM outweighed the model by 7x. When the first batch of seven Kokoro voices was judged "not good enough" on listening, the project switched teachers to Phonon-31m-en.

Everything is **Apache-2.0**: models, engine and code. Credited upstream: Kokoro-82M (hexgrad), Paradee-8M v1.1, Phonon-31m-en / phonon-voices (Gradium), and the misaki phonemizer.

## The limits, read before you ship it

- **English only.** US-English misaki phonemes, even for the UK voices.
- **Rare words (~3.5% on the dev set) need eSpeak NG (GPL-3.0)**, which the v3 Heart app deliberately avoids; the older voices still load it for out-of-vocabulary words.
- **512 phoneme IDs per call** (about 25 seconds); longer text is split.
- **Not bit-reproducible** — the models draw their own noise.
- **No human MOS study**; quality numbers are UTMOS predictions on texts the model never saw.
- **Speed is one desktop core.** The phone numbers are throttled-CPU emulation plus one hand-measured iPhone.
- **Licence hygiene matters**: Phonon builds on Kyutai's Pocket TTS and the Mimi codec; this repo ships no Phonon weights, only outputs of the Apache-2.0 31m model.

## Where it fits next to an API

For a web reading feature, a game, an offline note-taking app or anything that must work with the network off, a sub-megabyte model that starts speaking in 1.3 ms and never sends your text anywhere is a different product from a cloud TTS endpoint billed per character. The trade-offs are the flip side of that: 10 English voices, adaptive only by re-synthesis, no voice cloning, nothing for any language other than English.

Worth noting for people building relay-based stacks: Poixe's `/v1/models` currently lists no dedicated TTS or speech model — its catalogue is chat, reasoning and image generation — so speech still means either a speech vendor, a local model like this one, or both.

If you want the files: [huggingface.co/mesmertech/mesm-tts](https://huggingface.co/mesmertech/mesm-tts) (133 downloads and 19 likes when checked on 2026-12-22) and the [live demo](https://mesmer.tools/free-tools/tts-generator).

![Hugging Face model card for mesmertech/mesm-tts with banner, Apache-2.0 licence and download count](../../../assets/images/blog/mesmer-tts-kokorotts-2.png)

*The Hugging Face model card for mesmertech/mesm-tts, captured 2026-12-22: Apache-2.0, downloads last month 133.*

## Sources

- [Show HN: 600-1200x realtime TTS, 0.7 MB. Distilled KokoroTTS (Hacker News, 2026-12-22)](https://news.ycombinator.com/item?id=51000025)
- [mesmertech/mesm-tts model card (specs, benchmarks, limitations, licences)](https://huggingface.co/mesmertech/mesm-tts)
- [MesmerTools TTS Generator live demo](https://mesmer.tools/free-tools/tts-generator)
- [Base model: sahilmahendrakar/Paradee-8M-v1.1](https://huggingface.co/sahilmahendrakar/Paradee-8M-v1.1) and [hexgrad/Kokoro-82M](https://huggingface.co/hexgrad/Kokoro-82M)
- [Poixe AI model list](https://api.poixe.com/v1/models) (queried 2026-12-22; 188 IDs, no TTS models)
