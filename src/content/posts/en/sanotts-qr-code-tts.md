---
title: "A TTS model squeezed into one QR code: sanoTTS packs 8,979 weights into 2,795 bytes (December 2026)"
pubDatetime: 2026-12-27T14:40:00Z
modDatetime: 2026-12-27T14:40:00Z
description: "Ampixa Labs put an entire neural text-to-speech voice inside a single Version 40-L QR code: 8,979 parameters + 80 synth phases in 2,795 bytes, decoded from the URL fragment and synthesized in the browser at 11.04% WER. How the trick works, the honest quality gap, and the rest of a 1.2k-star repo."
tags: [tts, open-source, quantization, edge-ai]
draft: false
ogImage: "../../../assets/images/blog/sanotts-qr-code-tts-cover.png"
---

![sanoTTS QR poster: scan this QR, hear it speak, 8,979 weights and 80 synth phases in 2,795 bytes](../../../assets/images/blog/sanotts-qr-code-tts-cover.png)

*The project's poster for the QR build. Point a phone camera at it and the page speaks: every weight lives in the URL fragment (Ampixa/sanoTTS, 2026-12-20).*

Scan a QR code with your phone camera, land on a web page, type a sentence, hear it spoken — with **no model download**. Ampixa Labs, a small team in Nepal, fitted a full neural text-to-speech voice into one QR code on **December 20, 2026**: **8,979 parameters plus 80 DSP synthesizer phases in 2,795 bytes**, a **Version 40-L QR code** (177×177 modules, 4,214 characters) averaging **2.49 bits per parameter**.

It is a gimmick. The developer says so himself. It also happens to be the smallest working neural TTS you can hand someone as a square of pixels.

## What is actually inside the QR code

The QR encodes a URL: `https://ampixa.com/Q#<weights>`. Everything after `#` is the fragment — browsers never send it to the server, so the model arrives at the page and is decoded locally. A script (`snq1.js`) rebuilds the original **18,342-byte `SNT1` blob** (8,979 float16 weights + 80 float32 phases) in RAM and drives the same tiny runtime and harmonic-plus-noise synthesizer as the project's other voices.

| Item | Value |
|---|---|
| Parameters | 8,979 weights + 80 synth phases |
| QR payload | 2,795 bytes (2.49 bits/param) |
| QR format | Version 40-L, 177×177 modules, 4,214 URL chars |
| 16-bit baseline | 18.3 KB (f16) |
| Reconstruction | 18,342-byte `SNT1` blob, SHA-256 `cb102ca8…4419c` |
| WER / UTMOS | 11.04% / 2.46 (200 unseen English sentences) |
| Baseline 16-bit | 6.09% WER / 2.92 UTMOS |

The format was verified bit-exact with OpenCV, Node's `jsQR` and the project's own decoder, and the repo publishes SHA-256 digests for both the payload and the reconstructed blob so you can check the scan yourself. There is an offline CLI too: `python3 qr/qr_to_tts.py qr.png`.

## The honest boundary

The QR holds **100% of the learned neural weights and the 80 synthesizer phases** — phoneme encoder, duration predictor, frame-level pitch/voicing/spectral-envelope predictor. It does *not* hold the code: the parameter-free DSP runtime (`tiny_voice.js`, `nano_tiny.py`, `snt_tiny.c`) lives in the repository, and turning arbitrary English text into phonemes still needs `espeak-ng` outside the QR (or you pass phoneme IDs directly with `--ids` for a zero-network path).

Quality is where the trick bites. **11.04% WER means roughly one word in nine is misheard**, and UTMOS 2.46 is nowhere near production TTS. Compared inside the project's own catalog:

| Voice | Params | Size | WER | UTMOS |
|---|---|---|---|---|
| **9.0k in 1 QR** | 8,979 | 2,795 B | **11.04%** | 2.46 |
| 9.0k, 16-bit baseline | 8,979 | 18.3 KB | 6.09% | 2.92 |
| `en-hfc-26k` | 26,435 | 53.3 KB | 4.23% | 3.69 |
| 110k voice (`q8/f16`) | 110,143 | 203 KB | 3.89% | 4.19 |
| `heart` (0.8.0) | 888k | 3.44 MB | 2.83% | 4.05 |

Going from 16 bits to 2.49 bits per parameter nearly doubles the word error rate. That is the price of fitting a model into the largest standard QR symbol.

## The rest of the project is the real story

The QR is a demo for a family of voices from **8,979 up to 2.3 million parameters** that run with no cloud and no NPU:

- **On a $3 microcontroller.** The README reports **RTF 0.383 on an ESP32-S3** — 2.6x faster than real time — with the Xtensa SIMD kernels the Arduino library assembles by default; plain scalar C on the same board is 1.58, i.e. slower than real time.
- **In the browser, no build step.** The live demo at `ampixa.github.io/sanoTTS` synthesizes client-side through an espeak-ng-in-WASM phonemizer.
- **Installers.** `pip install sanotts`, `npm install sanotts-web`, an Arduino/PlatformIO library, and packages on Hugging Face.
- **Moving fast.** The repository (GPL-3.0 licence, MIT core Python runtime, commercial licensing on request) was created **July 11, 2026** and had **1,225 stars and 120 forks** when checked on **December 27, 2026**. The most recent commit that day bumped it to `sanotts 0.11.0` / `sanotts-web 0.8.0` with 74 new languages — 124 total, per the commit message.

![The Ampixa/sanoTTS GitHub repository page, showing 1.2k stars and the folder layout](../../../assets/images/blog/sanotts-qr-code-tts-2.png)

*The GitHub repo on 2026-12-27: 1.2k stars, 120 forks, 122 commits, GPL-3.0.*

## Should you actually use it?

For an embedded device that needs a voice and has no network — the QR, the ESP32 build and the Arduino library are a legitimate answer, not a joke. For anything a customer hears, 11% WER is a support ticket generator; run a hosted TTS or a larger local model instead.

One more thing worth noticing: text models and speech models live on different rails. Poixe AI's key covers **188 model IDs** of text and image models (checked 2026-12-27) with one base URL, `https://api.poixe.com/v1`, at 8.0 折 and a $5 minimum top-up — there is no TTS in that list. If you are building a voice agent around something like sanoTTS, the speech half runs on-device (or on a specialist TTS API) and the thinking half is an ordinary chat-completions call.

**Sources**

- sanoTTS repository and README: https://github.com/Ampixa/sanoTTS
- QR build notes, byte layout and SHA-256 digests: https://github.com/Ampixa/sanoTTS/blob/master/qr/README.md
- Live QR scanner and runner: https://ampixa.com/Q
- Browser demo: https://ampixa.github.io/sanoTTS/
- Tom's Hardware, "AI lab crams an entire text-to-speech AI into a 2,795-byte QR code" (December 2026): https://www.tomshardware.com/tech-industry/artificial-intelligence/nepal-based-ai-lab-squeezes-a-text-to-speech-model-into-a-single-qr-code-all-2-795-bytes-load-from-the-square-itself-with-no-model-download
- GitHub API repository stats (1,225 stars, 120 forks, 2026-12-27): https://api.github.com/repos/Ampixa/sanoTTS
- Poixe AI model list: https://api.poixe.com/v1/models
