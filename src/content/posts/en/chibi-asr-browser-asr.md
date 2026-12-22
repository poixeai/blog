---
title: "chibi-asr: a 27.7M-parameter Japanese speech recognizer that runs in the browser from a 30 MB file (Apache-2.0, December 2026)"
pubDatetime: 2026-12-22T13:16:00Z
modDatetime: 2026-12-22T13:16:00Z
description: "chibi-asr is a 27.7M-parameter Japanese ASR model released on 21 December 2026 by Simulacra: 30 MB int8 WebAssembly file, 12.1% CER on asr-ja-bench v1.1, RTFx 29.7 in one Chrome thread on an Apple M5. It streams partial text every 0.64 s while you speak, keeps audio on-device, and ships Apache-2.0 weights, a Python package and the chibi-runtime npm package."
tags: [chibi-asr, speech-recognition, wasm, local-ai, open-source]
draft: false
ogImage: "../../../assets/images/blog/chibi-asr-browser-cover.jpg"
---

![chibi-asr launch post card from Sakasegawa-chan's blog: a small speech recognition model you can embed in web apps](../../../assets/images/blog/chibi-asr-browser-cover.jpg)

*The launch post card on nyosegawa.com (og:image), 21 December 2026.*

If you want voice input on a web page without shipping every microphone buffer to a server, the usual answer is a cloud ASR API or a Whisper build that weighs hundreds of megabytes. **chibi-asr** is the small option: a **27.7-million-parameter Japanese speech recognizer** published on **21 December 2026** by 逆瀬川 (gyakuse) at Simulacra, with **30 MB int8 weights for the browser**, Apache-2.0 licensing, and a streaming mode that writes text while you are still talking.

It is the second release in the studio's "chibi" series: chibi-tts and chibi-yomi came first (speech out), chibi-asr is speech in, and a small chibi-llm is promised next. Together they power the local mode of the animyu character demo.

## What it is, by the numbers

From the author's technical post (21 December 2026) and the Hugging Face model card:

| Item | Value |
|---|---|
| Parameters | 27.7M |
| Output | display text (kanji + kana) and reading in katakana |
| Input | 16 kHz audio |
| Browser weights | 30.0 MB (int8), 18.0 MB (int4) |
| WebAssembly module / memory | 302 KB / 61.3 MB |
| Accuracy | 12.1% CER on asr-ja-bench v1.1 |
| Browser speed | RTFx 29.7 (Apple M5, Chrome, 1 thread, relaxed SIMD); 20.6 without relaxed SIMD |
| License | Apache-2.0 (weights and code) |

![The chibi-asr spec table on the author's blog: 27.7M parameters, 30 MB browser file, 12.1% CER, RTFx 29.7](../../../assets/images/blog/chibi-asr-browser-2.png)

*The "What I built" section of the author's blog, captured 22 December 2026: the GitHub card and the spec table.*

RTFx 29.7 means speech is recognised about 30 times faster than real time, so a five-second utterance finishes in under 0.2 seconds. The int4 file is 40% smaller and, in the author's dev run on 500 JSUT sentences, cost only about 0.2 percentage points of CER — but its decoder is slower than int8, so int8 is the default.

## Accuracy: second in its weight class, five points behind Whisper

The benchmark is [asr-ja-bench v1.1](https://huggingface.co/datasets/third-intelligence/asr-ja-bench): 18,318 utterances, 23.4 hours, five sets (JSUT, JVNV, TEDxJP-10K, FLEURS, SpeechBSD), scored with jacer 1.2. Mean CER:

| Model | Params | Mean CER |
|---|---|---|
| whisper-large-v3 | 1.55B | 7.0% |
| reazonspeech-k2-v2 | 159M | 7.4% |
| moonshine-streaming-tiny-ja | 27.0M | 10.8% |
| **chibi-asr** | **27.7M** | **12.1%** |
| whisper-ja-22M | 21.8M | 15.5% |
| moonshine-tiny-ja | 27.1M | 15.5% |

Among the four models in the ~20M-parameter range, chibi-asr places second, behind moonshine-streaming-tiny-ja. It wins on JVNV (emotional speech, 9.5% vs 11.5%) and FLEURS (9.3% vs 10.5%), and loses on JSUT, SpeechBSD and — the big one — TEDxJP-10K, where free-form talks give it 16.8% against 12.7%. Compared with Whisper large-v3 the gap is about five points at 1/56th of the parameters. The author's own advice is blunt: for subtitles where accuracy matters, use the big model; for a conversation partner that only needs to get the intent, 30 MB is enough.

## How it works

The model is a Conformer with three outputs trained together: CTC for the reading, CTC for the display text, and a decoder that rescores at the end of an utterance. While you speak, `listen` streams partial text every 0.64 seconds; when you pause for 0.6 seconds it closes the utterance and re-reads the whole thing to commit a final string. Utterance boundaries are detected by volume — no separate VAD model. It was trained from scratch with no pretrained backbone, on ReazonSpeech v2 and the Japanese Common Voice 17 data, with text injection from Japanese Wikipedia and Haqumei readings; training code is in the same repository.

In the browser it runs as WebAssembly inside a Web Worker via the `chibi-runtime` npm package, which downloads the weights from Hugging Face once and then serves them from cache. Audio never leaves the device.

```js
import { load } from "chibi-runtime/asr";

const recognizer = await load("chibi-asr");            // int8; "chibi-asr:int4" is smaller
const result = JSON.parse(recognizer.recognize(samples)); // samples: Int16Array, 16 kHz
console.log(result.sel, result.kana);
```

A Python path exists too (`pip install git+https://github.com/simulacra-inc/chibi-asr`), CPU only, with the same weights in float32 (110.9 MB).

## What it cannot do

The limitations section is unusually honest and worth reading before you plan a product around it:

- **Free-form speech is the weak spot.** TEDxJP-10K is 16.8% CER; talks come with hesitations, varying pace and jargon.
- **English words come out in katakana.** In the author's tests "push" became プッシュ and "Zoom" became ズーム — fine for Japanese chat, wrong for code or product names.
- **Clipped audio can return nothing.** On TEDxJP-10K, 819 of 9,200 utterances produced empty output when the clip had no silence padding; and if the recording is cut before the speaker finishes, `recognize` may drop the last sentence (cutting the last 0.4 s of a 7.0 s two-sentence clip lost the second sentence entirely).
- **Keep utterances short.** Training audio was 20 seconds or less; `listen` splits at a 0.2-second pause after 10 seconds and forces a cut at 15 seconds.
- **Quiet audio hurts.** Below about −40 dBFS RMS errors climb — normalise loudness first.
- **It is Japanese-only**, and on phones the partial-text stream can lag behind the microphone (the animyu demo only uses the final transcript there).

## Where it fits

The obvious uses are browser voice input for Japanese apps, offline demos, kiosks, and voice-chat characters where a round trip per sentence is too expensive: chibi-asr, chibi-tts, chibi-yomi and the 67.7M-parameter chibi-llm run entirely in the tab and are wired together in the animyu demo (pick "この端末で" for the on-device mode). GitHub showed 15 stars for the repo on 22 December 2026, a day after launch — this is early code, not a finished SDK.

If your pipeline needs stronger reasoning than a 67.7M-parameter LLM can give, keep ASR on-device and send only the finished text to a cloud model. That part can go through any OpenAI-compatible endpoint — for example [Poixe AI](https://poixe.com/pricing), which bills listed models at 0.8× official price from a $5 top-up, so a chat step on `claude-sonnet-5-6` costs $1.60/$8.00 per million tokens. The audio still never leaves the browser.

## Sources

- [Author's launch post: Webアプリにすぐ組み込める小さな音声認識モデルを作りました！](https://nyosegawa.com/posts/chibi-asr/) (逆瀬川, 21 December 2026)
- [Hugging Face model card: simulacra-inc/chibi-asr](https://huggingface.co/simulacra-inc/chibi-asr) (specs, benchmark table, licensing, checked 22 December 2026)
- [GitHub: simulacra-inc/chibi-asr](https://github.com/simulacra-inc/chibi-asr) and [simulacra-inc/chibi-runtime](https://github.com/simulacra-inc/chibi-runtime)
- [npm: chibi-runtime](https://www.npmjs.com/package/chibi-runtime)
- [animyu demo](https://animyu.app/demo/) (on-device voice conversation)
- [Poixe AI pricing](https://poixe.com/pricing)
