---
title: "Lablup mir: an 11.9B diffusion language model with Apache 2.0 weights that decodes three ways (December 2026)"
pubDatetime: 2026-12-30T13:14:00Z
modDatetime: 2026-12-30T13:14:00Z
description: "Korean infrastructure company Lablup released mir on 30 December 2026: two research previews of an 11.9B diffusion language model trained from scratch on 288B tokens with 64 B200 GPUs, Apache 2.0, gated on Hugging Face. One set of weights decodes autoregressively, by block diffusion, or by self-speculation — Lablup claims 3.4x on code, an independent Mac benchmark on the project's own inference tool measures about 2x, and block diffusion alone came out slower than plain autoregression."
tags: [open-weights, diffusion, lablup, mir, local-llm]
draft: false
ogImage: "../../../assets/images/blog/lablup-mir-11b-diffusion-language-model-cover.png"
---

![mir wordmark and Lablup logo](../../../assets/images/blog/lablup-mir-11b-diffusion-language-model-cover.png)

*Lablup's official key art for mir — the tagline "Mask, Imagine, Refine" is the acronym: mask tokens, imagine several at once, refine them. Image: Lablup press release, 30 December 2026.*

On **30 December 2026**, Lablup — a Korean AI-infrastructure company on KOSDAQ (0147B0), best known for the Backend.AI platform — released **mir**, a diffusion language model it says is the first trained from scratch by a Korean company. Two research previews are on Hugging Face with inference code, **Apache 2.0, gated**: `lablup/MIR-11B-base-preview` (pretrained only) and `lablup/MIR-11B-preview` (the instruction-tuned one). It is not a frontier model and Lablup does not sell it as one. What makes it interesting is one set of weights that can write one token at a time, a block at a time, or draft-and-verify.

## What mir is

| | |
|---|---|
| Parameters | ~11.9B (11.86B on the model card) |
| Pretraining | ~288B tokens (287.7B on the card), 64 NVIDIA B200 GPUs |
| Data mix | code-heavy first, then a mix that includes Korean |
| Architecture | DeepSeek-V4 style: 36 layers, hidden 4,096, alternating compressed attention (CSA ratio 4 / HCA ratio 128), sliding window 256, manifold-constrained hyper-connections |
| Tokenizer | Qwen3 vocabulary, 151,936 tokens, plus a `[MASK]` token at id 151669 |
| Context | trained up to 64K in SFT; Lablup recommends keeping prompt + output under 64K |
| Weights | Apache 2.0, gated on Hugging Face; ~24 GB BF16 master, ~12 GB serving form (NVFP4 FFN + FP8 attention) |
| Languages | English and Korean only |

The parameter count, token count and training hardware are from Lablup's press release. The layer count, compression ratios and quantization details come from a reader's write-up of the model card (the card itself is behind the gated terms), and the vocabulary, `[MASK]` id and `model_type: deepseek_v4` are confirmed in the inference code's documentation.

## One set of weights, three decoders

This is the actual idea. mir was pretrained with two objectives at once — next-token prediction on clean sequences and mask denoising on noisy copies — so at inference time you pick a decoder without downloading another model:

| Mode | What it does | Output |
|---|---|---|
| `ar` (default) | ordinary autoregressive decoding | left-to-right tokens |
| `diffusion` | block diffusion: fill a block of mask slots, refine, commit | its own answer |
| `linear_speculative` | self-speculation: diffusion drafts N tokens, one causal pass verifies them | identical to `ar` at temperature 0 |

Both non-autoregressive modes are greedy-only; an explicit non-zero temperature is an error. Block length is 8, 16 or 32 (default 16; 6 is accepted only by self-speculation). In self-speculation every emitted token is the causal argmax, so the text matches `ar` at temperature 0 except when the top two tokens are within floating-point rounding — that's the selling point: faster, same answer.

![lablup/mlxcel block-diffusion docs page](../../../assets/images/blog/lablup-mir-11b-diffusion-language-model-2.png)

*[`lablup/mlxcel` docs](https://github.com/lablup/mlxcel/blob/main/docs/block-diffusion.md), captured 30 December 2026: the comparison table that shows MIR decoding three ways from the same checkpoint, and how streaming differs per mode.*

## 3.4x is Lablup's number; a Mac measured about 2x

Lablup's own measurement: on **half a single B200 GPU, serving one request at a time**, the diffusion method was **3.4x faster for code completion and 1.8x faster for conversation** than one-token-at-a-time on the same model. That is a speed comparison against itself on identical hardware, not against other models.

The project's own inference tool, `mlxcel`, publishes a different, reproducible table — an Apple **M3 Ultra with the BF16 checkpoint**, greedy, 128 tokens, tokens per second:

| Prompt | `ar` | self-speculation (block 8) | block diffusion (block 8) |
|---|---|---|---|
| Code | 23.9 | **47.1** | 19.7 |
| English | 24.6 | 33.6 | 19.1 |
| Korean | 24.5 | 29.5 | 19.2 |

Every self-speculation cell returned the exact token IDs of `ar`. Block diffusion, at its default confidence threshold, settled about one token per denoising pass — so on a Mac it was slower than plain autoregression. Scale block length up and self-speculation gets worse, not better (39.6 at block 16, 38.9 at block 32 on code). Over a second set of 24 prompts the average was 34.6 tokens/s for `ar` and 37.3–41.0 for the quantized 4-bit checkpoint in self-speculation.

In other words: **the "3.4x" headline comes from the diffusion path on a data-center GPU; the mode most users can actually run on a laptop is a ~2x self-speculation speedup.** That is still a real win for code, but plan for 2x.

## Rough edges the docs admit

- **Repetition loops in diffusion mode.** The model card reports loops, and a 30 December issue on `mlxcel` documents them: a 4-bit conversion at block length 16 filled about 190 of 256 tokens with one whitespace token, and the BF16 checkpoint at block 32 ended a 160-token answer with roughly 65 repetitions of "the". In the affected modes the tool's loop-detection settings were ignored.
- **Weak Korean knowledge.** The card itself reports near-chance results on Korean knowledge questions, and says this is a research checkpoint rather than a competitor to production autoregressive models.
- **No Chinese.** Tags are `en` and `ko`; Lablup says Japanese and Chinese are planned, along with a bigger model.
- **Gated download.** You accept conditions on Hugging Face first.
- Mac caveat: on Apple GPUs the first pass over more than 16 tokens makes an f32 copy of the vocabulary matrix and keeps it — 2.3 GB extra with this checkpoint.

## Trying it, and where the API route fits

The repos ship `inference/generate.py`, a serving extension and a benchmark script (`scripts/bench_mir_modes.py`) that prints tokens per pass, whether the token IDs match `ar`, and how much the answer repeats. mlxcel runs on Apple Silicon (M3 Ultra / M5 Max) and CUDA; a GB10 comparison is in the repo. Practical floor: ~12 GB for the quantized serving checkpoint, ~24 GB BF16, plus 2.3 GB context on Apple.

If you don't want to run 11.9B weights locally, there is no hosted mir yet, and [Poixe AI](https://poixe.com/pricing)'s `/v1/models` returned **188 model IDs on 30 December 2026** with no Lablup entry. What Poixe does have is a large bundle of open-weight models behind one OpenAI-compatible / Anthropic-compatible key at 8 折 with $5 minimum top-up — including about 106 models on its free list if you just want to compare outputs. A diffusion model's most distinctive habit (drafting in blocks, when it loops) won't show up there yet; for now this is a local experiment.

## Sources

- Lablup, [press release: "mir", Korea's first diffusion language model trained from scratch](https://lablup.com/press/2026-12-lablup-mir-diffusion-language-model) (2026-12-30)
- Hugging Face, [`lablup/MIR-11B-preview`](https://huggingface.co/lablup/MIR-11B-preview) and [`lablup/MIR-11B-base-preview`](https://huggingface.co/lablup/MIR-11B-base-preview) (model metadata, tags, Apache 2.0 licence; gated)
- lablup/mlxcel, [docs/block-diffusion.md](https://github.com/lablup/mlxcel/blob/main/docs/block-diffusion.md) (modes, block lengths, MIR mode speed tables on M3 Ultra/M5 Max, 2.3 GB vocabulary copy note)
- lablup/mlxcel, [issue #4639](https://github.com/lablup/mlxcel/issues/4639) (loop detection in MIR block diffusion and self-speculation, opened 2026-12-30)
- Third-party model-card reading: [note.com/xenoah_memo](https://note.com/xenoah_memo/n/n514985f194d2) (layer count, attention ratios, quantization, context recommendation, near-chance Korean knowledge note)
- Poixe AI, [`/v1/models`](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (pulled 2026-12-30; 188 IDs, 8.0 折, $5 minimum top-up)
