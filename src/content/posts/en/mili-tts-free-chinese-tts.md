---
title: "mili-tts: a free 5.1 MB Mandarin TTS that runs offline in your browser (December 2026)"
pubDatetime: 2026-12-30T11:15:00Z
modDatetime: 2026-12-30T11:15:00Z
description: "mili-tts is a 4.5M-parameter Mandarin speech synthesizer: one voice is 5.1 MB in Q8_0, output is 24 kHz, and the browser demo synthesizes about 31 times faster than real time on one CPU thread. Code, weights and voices are Apache-2.0, commercial use included — what it scores, how to run it, and where it breaks."
tags: [tts, chinese-tts, open-source, local-ai]
draft: false
ogImage: "../../../assets/images/blog/mili-tts-free-chinese-tts-cover.png"
---

![The mili-tts GitHub repository on December 30, 2026: Apache-2.0, 4.5M parameters, 5.1 MB per voice, 445 stars](../../../assets/images/blog/mili-tts-free-chinese-tts-cover.png)

*The mili-tts repository on 2026-12-30 (star count changes daily; 445 at the time of this screenshot).*

If you go looking for **free Chinese text-to-speech**, the search usually ends in one of two places: a cloud API that bills per character, or an open model that wants a GPU. `mili-tts`, published by developer kevinzhow on December 29, 2026, is neither. Text goes in, 24 kHz speech comes out, and it runs on a single CPU core or inside a browser tab — with no API key, no account and no per-character meter.

## What mili-tts is

The repository (`kevinzhow/mili-tts`) describes it as "a small Mandarin Chinese speech synthesizer: text in, 24 kHz speech out, on the device or in the browser." Under the hood it is three pieces:

- **`zh_frontend`** — a pure-Rust Mandarin text frontend (NFKC normalization, Traditional-to-Simplified, number/time/currency expansion, jieba segmentation, tone sandhi, erhua).
- **`mili-yomi-zh`** — an optional 2.69M-parameter Transformer that picks the reading for polyphonic characters and predicts prosodic pauses.
- **The acoustic model + vocoder** — a 4.5M-parameter network with a duration predictor, prosody and acoustic Transformers, and a source-filter vocoder. Weights ship as GGUF.

Everything is Apache-2.0: code, models and the three bundled voices, commercial use included.

## Sizes and voices

| File | Voices / role | Parameters | Q8_0 | Q4_1 | F16 |
|---|---|---:|---:|---:|---:|
| `mili-tts-zh-suqing` | female | 4.5M | 4.82 MiB (5.1 MB) | 2.96 MiB | 8.81 MiB |
| `mili-tts-zh-linxi` | female | 4.5M | 4.82 MiB | 2.96 MiB | 8.81 MiB |
| `mili-tts-zh-luchuan` | male | 4.5M | 4.82 MiB | 2.96 MiB | 8.81 MiB |
| `mili-yomi-zh` | polyphone + pauses | 2.69M | 2.86 MiB | 1.88 MiB | — |

The Hugging Face repository (`kevinzhow/mili-tts`) also carries a 165-speaker AISHELL-3 base checkpoint and 1,155 replay clips for training your own voice. When I checked on December 30, the GitHub repo had 445 stars and the Hugging Face repo 298 downloads and 31 likes, so treat it as a project that is still gathering readers.

## What the numbers say

The README reports two benchmarks you can actually act on. On the 10,254-sentence CPP polyphone test set, misread characters drop from 19.8% (always taking the most common reading) to 6.3% with the rule-based frontend, and to 1.5% with `mili-yomi-zh`. On Seed-TTS-eval's Mandarin set, character error rate as transcribed by FunASR is 1.53% (suqing), 1.49% (linxi) and 1.70% (luchuan) for everyday sentences, rising to roughly 6.2–6.6% on the "hardcase" repeats-and-tongue-twisters subset.

Speed, measured on one thread of a Ryzen 7 8845HS: 31.5× real time in a browser with relaxed SIMD, 29.6× with plain SIMD, 26.5× natively on x86-64.

![The mili-tts browser demo: Mandarin input box, speed and pitch sliders, example sentences, and the 5.1 MB / 98.5% / 1.7% stats](../../../assets/images/blog/mili-tts-free-chinese-tts-2.png)

*The browser demo on 2026-12-30. The text leaves the device — the first visit downloads about 10 MB of WASM and weights.*

## How to run it

**In the browser.** The demo at `kevinzhow.github.io/mili-tts/` runs the frontend, the polyphone model and the voice as one WebAssembly module in a worker. The README says one voice, `mili-yomi-zh` and the frontend take 72 MiB of WASM memory, and a first visit downloads roughly 10 MB (voices in Q8_0, yomi in Q4_1) before anything is cached. Nothing is uploaded.

**Command line.** Build the Rust frontend, then install the Python package for training and export:

```sh
git clone https://github.com/kevinzhow/mili-tts.git
cd mili-tts && cd zh_frontend && cargo build --release && cd ..
pip install -e .
```

To synthesize from a checkpoint directory:

```sh
mili-tts-zh speak --model runs/m2_duo/model --voice suqing \
  --text "你好，欢迎使用中文语音合成。" --output hello.wav
```

Add `--features neural-yomi` to the cargo build if you want the neural polyphone model instead of the rule lexicon. Training, alignment and GGUF export need Python 3.11+ and PyTorch 2.4+; inference on CPU does not.

## Where it breaks

- **Mixed Chinese-English is still a weak spot.** An issue opened on December 30 (#15) reports that English support is much worse — `codex` gets read out as "c-o-d-e-x". The frontend's text normalization handles English technical acronyms, but not English words in the middle of a Chinese sentence, and no timeline has been published.
- **Tongue twisters are still hard.** 6.2–6.6% CER on the hardcase set is roughly four times the everyday-sentence error rate — don't point it at rap lyrics.
- **It is a synthesis library, not a service.** No HTTP endpoint, no streaming protocol, 24 kHz mono, three fixed voices out of the box. Adding a voice means running the `add-voice` training and GGUF export pipeline.
- **Numbers are "one file, not one model".** You need the voice, `mili-yomi-zh` and the frontend together; quoting "5.1 MB" alone undersells the footprint a little (the demo downloads about 10 MB on first visit).

## Do you still need a TTS API?

If you are wiring voice into an app and you want Chinese narration, mili-tts is the free tier: zero per-character cost, works offline, commercially usable. What it doesn't give you is a hosted endpoint with SLAs, streaming or voice cloning in the cloud.

On the text side of the same stack, `GET https://api.poixe.com/v1/models` returned 188 model IDs on December 30, 2026 (19:00 CST) — Claude, GPT, Gemini, DeepSeek, Qwen, Kimi, Grok and the nano-banana image models. None of them is a TTS model, so Chinese speech still has to come from a local engine like mili-tts or a separate speech vendor. Chat and vision models on Poixe bill at official list price × 0.8 with a $5 minimum top-up, and the base URL is `https://api.poixe.com/v1` (Anthropic Messages on `https://api.poixe.com` without `/v1`).

## Sources

- GitHub: https://github.com/kevinzhow/mili-tts (README, benchmarks, install; stars 445 on 2026-12-30)
- Hugging Face: https://huggingface.co/kevinzhow/mili-tts (298 downloads, 31 likes on 2026-12-30)
- Demo: https://kevinzhow.github.io/mili-tts/
- Issue #15: https://github.com/kevinzhow/mili-tts/issues/15
- Poixe model list and pricing: https://api.poixe.com/v1/models, https://poixe.com/pricing
