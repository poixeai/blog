---
title: "Telegram's TinyASR goes Apache 2.0: a 30 MB offline speech model in 75 languages (December 2026)"
pubDatetime: 2026-12-30T05:45:00Z
modDatetime: 2026-12-30T05:45:00Z
description: "The GPL-3.0 to Apache 2.0 switch landed December 29, 2026, so closed-source apps can now bundle the 38 INT4 language packs (30–38 MiB each, 75 languages and script variants). Speed on a phone and in a browser, the FLEURS word-error table against Apple Speech and Google MLKit, the pack-bundling catch, and the two download commands."
tags: [tinyasr, speech-to-text, open-weights, telegram, apache]
draft: false
ogImage: "../../../assets/images/blog/telegram-tinyasr-cover.png"
---

![The tinyasr repository on GitHub](../../../assets/images/blog/telegram-tinyasr-cover.png)

*github.com/dkaraush/tinyasr, captured 2026-12-30: 7,572 stars, 644 forks, the Apache-2.0 badge next to the README.*

TinyASR is Telegram's on-device speech recognition stack: a Rust library plus a set of tiny quantized models that transcribe 75 languages without sending audio anywhere. The model itself is not new — the first public release was December 17, 2026 — but the license changed on **December 29, 2026**: commit `ded454f`, "License update from GPL-v3 to Apache 2.0", rewrote the LICENSE file and deleted `LICENSE-EXCEPTION.md`. A day earlier the project had added an app-store exception so GPL apps could ship through stores whose terms conflict with the GPL. Apache 2.0 removes the question entirely.

That matters more than the weights. Under GPL-3.0, any app that bundled these packs had to publish its own source. Under Apache 2.0 a closed-source or paid app can ship them, keeping the license notice and marking changed files. Telegram founder Pavel Durov posted it a few hours after the commit as "the #1 model on Hugging Face across all categories" and "the best on-device speech-to-text model in 75 languages". The Hugging Face page showed 2.1k likes and 47 quantizations when we checked on December 30.

## What you actually download

- **38 language packs**, quantized INT4, **30–38 MiB gzipped each**, around 100 MiB of RAM. Packs bundle related languages: English comes in the 31.9 MiB `en-ru-uk` pack with Russian and Ukrainian.
- **Runtime:** a multi-threaded Rust library with a C API and a WebAssembly build, SIMD kernels for ARM (i8mm, dotprod, NEON), x86_64 (AVX-512 VNNI, AVX-VNNI, AVX2) and WASM SIMD128, no dependencies. Model architectures: Zipformer for the earlier packs, a variant called Zapformer for the newer ones.
- **Two-pass output:** live streaming for the sentence in progress, then a higher-accuracy full-context pass over the finished recording, with punctuation, capitalization and word timestamps.
- **Extras:** paragraph splitting for text over 300 characters via the 700 KB `tinypar` model, built-in Silero VAD (MIT), end-of-turn detection, and `tinylid` — a 78-language spoken language identifier (4-bit Whisper-tiny encoder, about 4 MiB).
- **Checkpoints:** 40 float32 models under `checkpoints/float32` (30 master plus 10 dequantized) if you want to fine-tune.

Speed on a CPU: about **39× realtime** on a Galaxy Z Fold7, about **120×** on Apple Silicon (M5 Pro, 4 threads), about **60×** in Chrome over WebAssembly in the full-context second pass (`beam=4`).

![Hugging Face model card for TelegramMessenger/TinyASR](../../../assets/images/blog/telegram-tinyasr-2.png)

*The Hugging Face model card, captured 2026-12-30: 2.1k likes, "74 languages" tag, and the scatter chart where higher and further left means fewer errors for the download size.*

## Accuracy: winning where Apple and Google are weakest

Word error rate on FLEURS, lower is better, from Telegram's own benchmark:

| Language | tinyasr | Apple Speech | Google MLKit |
|---|---|---|---|
| English | 7.8 | 7.4 | 11.6 |
| Spanish | 5.7 | 4.9 | 7.4 |
| Chinese (Simplified) | 10.0 | 9.2 | 20.2 |
| Japanese | 7.7 | 6.2 | 11.9 |
| Korean | 5.5 | 5.3 | 8.2 |
| Hindi | 10.4 | 26.1 | 26.5 |
| Urdu | 13.1 | 92.1 | — |
| Indonesian | 5.9 | — | 10.2 |

The pattern is consistent on Common Voice 17 too (English: tinyasr 13.5, Apple 11.7): Apple Speech still beats it by a point or two on the big Western languages, and TinyASR is roughly twice as accurate as phone defaults on languages those defaults handle badly. If your users speak Hindi, Urdu, Telugu, Bengali or Indonesian, the gap is the point.

## Three catches

- **It's the project's own benchmark.** Telegram's pages disagree on details in places — the Hugging Face tag reads "74 languages" while the card says 75 "languages and script variants". The card's own scatter chart also puts large open models (GigaAM v2, Cohere 2) higher on accuracy, at 20–100× the download.
- **Pack bundling inflates the download.** English alone means pulling `en-ru-uk`; 38 packs cover 75 languages, not one pack per language. Plan storage per pack, not per app.
- **Coverage gaps.** Filipino and Cebuano aren't in the list (GitHub issue #75 asks for them), nor are Swahili, Hausa, Yoruba, Igbo or Māori.

## Two commands to try it

```bash
git clone https://github.com/dkaraush/tinyasr.git
cd tinyasr
cargo build --release --features c-api
# → target/release/libtinyasr.a, headers in include/tinyasr.h

# or grab a single pack without cloning the models
hf download TelegramMessenger/TinyASR models/en-ru-uk.tzf.gz --local-dir .
```

There is a [live browser demo](https://dkaraush.github.io/tinyasr/web/) and a [full benchmark page](https://dkaraush.github.io/tinyasr/benchmark.html). Training data is mostly YODAS v3 (Creative Commons YouTube audio, CC BY 3.0); the Uzbek model was built with kotib.ai.

## Local model or cloud API?

Cloud speech-to-text is priced per audio hour, and TinyASR's marginal cost is zero — but you own the mic pipeline, the 30 MB download and the integration. For reference, when we checked the vendor pricing pages on 2026-12-26, Groq's `whisper-large-v3-turbo` was listed at $0.04 per hour and OpenAI's `gpt-4o-mini-transcribe` at $0.003 per minute ($0.18 per hour). A common split is a local model for the first pass and an LLM API for the cleanup and summaries; Poixe AI bills official list × 0.8 with a $5 minimum and speaks OpenAI-compatible Chat Completions at `https://api.poixe.com/v1`, so the second step is a few lines of code either way.

## Sources

- [TelegramMessenger/TinyASR on Hugging Face](https://huggingface.co/TelegramMessenger/TinyASR) — model card, FLEURS / Common Voice tables, features (read 2026-12-30)
- [dkaraush/tinyasr on GitHub](https://github.com/dkaraush/tinyasr) — README, build steps; repo API: 7,572 stars, license Apache-2.0, last push 2026-12-29
- Commit [`ded454f`](https://github.com/dkaraush/tinyasr/commit/ded454fb883c967cbb970a866170ada4b7f85fc9), "License update from GPL-v3 to Apache 2.0", 2026-12-29 12:33 UTC
- [Benchmark page](https://dkaraush.github.io/tinyasr/benchmark.html) and [web demo](https://dkaraush.github.io/tinyasr/web/)
- [MarkTechPost](https://www.marktechpost.com/2026/12/29/telegram-tinyasr-apache-2-on-device-speech-recognition/) and Unite.AI on the license change; Pavel Durov's post on X (2026-12-29)
- Speech-to-text per-hour prices from each vendor's pricing page, checked 2026-12-26; Poixe AI [pricing](https://poixe.com/pricing)
