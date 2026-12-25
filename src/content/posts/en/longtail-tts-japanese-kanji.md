---
title: "Sakana AI's LongTail-TTS reads rare kanji from plain text: a 2B Japanese TTS trained on 139,000 hours of synthetic speech (2026)"
pubDatetime: 2026-12-25T18:20:00Z
modDatetime: 2026-12-25T18:20:00Z
description: "LongTail-TTS is a 2B Japanese text-to-speech model fine-tuned from Qwen3-TTS 1.7B that pronounces words like 時鳥 and 山茶花 without ruby hints — 92% on words its training transcripts never contained, against 77.3% for Gemini 3.8 Flash TTS on Sakana's own benchmark. Weights are non-commercial and need a local GPU; an independent test shows where it still slips."
tags: [sakana-ai, tts, japanese, open-weights, benchmark, speech]
draft: false
ogImage: "../../../assets/images/blog/longtail-tts-japanese-kanji-cover.png"
---

![SakanaAI/longtail-tts model card on Hugging Face](../../../assets/images/blog/longtail-tts-japanese-kanji-cover.png)

*The [SakanaAI/longtail-tts](https://huggingface.co/SakanaAI/longtail-tts) model card on December 26, 2026: 2B params, BF16, license `longtail-tts-nc`, 221 downloads last month and no inference provider deployed.*

Japanese TTS has an awkward failure mode: models learn pronunciation from what people say, but they are asked to read what people write. Words that appear constantly in novels and newspapers — 時鳥 (hototogisu), 山茶花 (sazanka), 四月一日 (tsuitachi) — rarely show up in conversation, so a model that has never heard them guesses the reading from the characters and gets it wrong. Sakana AI published weights for **LongTail-TTS** on December 23, 2026, a 2B model that attacks exactly that gap, together with the benchmark it was measured on.

## What was released

| Item | Detail |
|---|---|
| Model | `SakanaAI/longtail-tts`, fine-tuned from `Qwen/Qwen3-TTS-12Hz-1.7B-Base` |
| Size | 2B params, BF16, single `model.safetensors` (~3.8 GB) |
| Output | 24 kHz mono WAV, one built-in voice (`ref_audio`, an x-vector from the JVS corpus) |
| Input | Plain Japanese text — no ruby, no reading hints |
| Weights licence | Sakana AI LongTail-TTS Non-Commercial License 1.0 (code is MIT; the licence covers weights, the speaker asset, derivative models and generated audio) |
| Benchmark | `SakanaAI/speechfreq-yomi-bench`, evaluation-only, 15,150 sentences |
| Paper | arXiv 2611.37197 |
| Hugging Face, 2026-12-26 | 23 likes, 221 downloads last month, "This model isn't deployed" |

Sakana's method is the interesting part. It first trained a teacher that could read ruby annotations (the small hiragana printed above kanji), used that teacher to synthesise hard sentences, filtered the output by a pronunciation check, and ended up with the **HardToRead (HTR) Dataset**: about 139,000 hours of synthetic speech covering roughly 126,000 word–reading pairs. The student model — LongTail-TTS — was then trained on real speech plus that synthetic set with the ruby removed, so at inference it only ever sees plain text.

![Pronunciation accuracy by podcast word frequency](../../../assets/images/blog/longtail-tts-japanese-kanji-2.png)

*Sakana's headline figure: sentence accuracy per podcast-frequency group, with the "absent" group on the left. LongTail-TTS (dark blue) sits at 92% on absent words, above the 77% for Gemini 3.8 Flash TTS and well above the 42% base model.*

## The numbers, and who measured them

SpeechFreq-Yomi bins kanji words by how often they appear in transcripts of real Japanese speech: 100 frequency bins plus an "absent" group of words that never appeared. Each bin contributes 50 word–reading pairs, three sentences each. Scoring is done by transcribing generated audio in kana (Kana-Whisper) and checking whether the target word's reading came out right — so a wrong kanji transcription does not count against the model, only a wrong pronunciation.

| Model | Overall | Absent words | Targeted | Joyo kanji | JSUT (K-CER, lower better) |
|---|---|---|---|---|---|
| LongTail-TTS (real + HTR) | **96.6** | **92.0** | **91.6** | **95.6** | **1.50** |
| Gemini 3.8 Flash TTS | 94.2 | 77.3 | 82.5 | 94.0 | 1.60 |
| Fish Audio Drama 3 | 93.0 | 69.3 | 77.8 | 93.0 | 1.85 |
| Gemini 3.8 Flash Lite TTS | 91.9 | 72.0 | 72.5 | 90.0 | 2.17 |
| ElevenLabs Eleven v4 Turbo | 88.9 | 58.7 | 68.6 | 91.3 | 4.04 |
| Sarashina2.2-TTS | 87.7 | 60.0 | 73.4 | 90.4 | 3.71 |
| Qwen3-TTS-1.7B-Base (Japanese) | 86.0 | 46.0 | 42.5 | 78.3 | 3.72 |

The ablation is what makes the claim believable rather than a vendor brag: the base model scores 42.0% on absent words, fine-tuning on real speech alone moves it to 50.0%, and real speech plus HTR reaches 92.0% — without ruby at inference. On common words every top system converges (the chart's right-hand side is flat near 95–99%); the gap only opens on the rare left tail.

Caveats, from Sakana itself: naturalness was not evaluated in detail, and the synthetic training speech skewed toward a narrower range of speaking speeds (fewer very slow or very fast samples). Generalisation of individual word readings to unseen words is unproven, and the frequency counts reflect whatever spellings the ASR chose.

## Where it still fails

There is no independent replication of the 96.6% figure yet, but a Zenn author ran 128 sentences from SpeechFreq-Yomi on Databricks through the model and the official scorer: **122/128 (95.3%)** overall, 29/32 (90.6%) on absent words, 17/20 (85.0%) on targeted words — consistent with the vendor's numbers within the noise of a small sample. It read 手向け, 朝餉, 聳え, 夥しい and 蕗の薹 correctly from plain text. It still misread 生憎, and — more telling — failed all four of his context-disambiguation sentences: 人気 came out にんき both times and 色紙 came out いろがみ both times, regardless of the context. Long-tail vocabulary is solved-ish; homograph reading selection is not.

## Running it

Local only — requires Linux, Python 3.12, `uv`, and an NVIDIA GPU (Sakana tested on an H200 with CUDA 12.9):

```bash
git clone https://github.com/SakanaAI/longtail-tts.git
cd longtail-tts
uv sync --frozen --extra local
source .venv/bin/activate
python -m longtail_tts.inference --text '大人気ない二人が、大人気の菓子を奪い合う。' --output sample.wav
```

Defaults are `task_type="CustomVoice"`, `speaker="ref_audio"`, `language="Auto"`, `max_new_tokens=2048`. One voice, no cloning. And the non-commercial licence applies to the generated audio too, so this is a research and hobby model, not something to ship in a product.

If you need TTS through an API this week, Poixe AI's [model list](https://api.poixe.com/v1/models) had 188 IDs on December 26, 2026 and none of them are speech models — only image models alongside the text ones — so the hosted options here are still Google's Gemini TTS, ElevenLabs and Fish Audio, the names in the table above. For LLM calls around a pipeline like this (translation, passphrase generation, subtitle cleanup) the relay route is `https://api.poixe.com/v1` at 8 折 (20% off) list with a $5 minimum top-up.

## Sources

- Sakana AI, LongTail-TTS model card — https://huggingface.co/SakanaAI/longtail-tts
- Sakana AI, "TTS Learns from Speech, So It Misreads Writing" — https://pub.sakana.ai/j-tts/
- Sakana AI, longtail-tts inference/benchmark repo — https://github.com/SakanaAI/longtail-tts
- Asano, Kubo, Kuroki, arXiv:2611.37197 — https://arxiv.org/abs/2611.37197
- SpeechFreq-Yomi benchmark dataset — https://huggingface.co/datasets/SakanaAI/speechfreq-yomi-bench
- Zenn independent test (hiouchiy, Databricks, 128 sentences) — https://zenn.dev/hiouchiy/articles/af1c5b7c3bc54c
- Hugging Face model API (likes, downloads, createdAt), queried 2026-12-26 — https://huggingface.co/api/models/SakanaAI/longtail-tts
- Poixe AI model list — https://api.poixe.com/v1/models
- Poixe AI pricing — https://poixe.com/pricing
