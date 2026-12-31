---
title: "Coding agents as compressors: Gemini 4 Neon beat 18 codecs on 42 of 49 files, and a 10 MB database shrank to 584 bytes"
pubDatetime: 2026-12-31T05:30:00Z
modDatetime: 2026-12-31T05:30:00Z
description: "Google Research let an offline coding agent write a custom decompressor for each file. It beat the best-of-18 compressor oracle on 42 of 49 real files, cut aggregate size 23.7%, decoded 5.1x faster, and turned a 10.09 MB database into a 584-byte Ruby program. What it costs to run on Gemini 4 Neon at Poixe's 8折, and where the method still loses."
tags: [ai-research, coding-agents, gemini]
draft: false
ogImage: "../../../assets/images/blog/coding-agent-compression-cover.png"
---

![First page of the arXiv paper Data Compression via Coding Agents by Yaniv Leviathan, Google Research](../../../assets/images/blog/coding-agent-compression-cover.png)

*Image: page 1 of [arXiv:2612.43157v1](https://arxiv.org/abs/2612.43157), "Data Compression via Coding Agents" (Yaniv Leviathan, Google Research, 27 December 2026).*

A paper posted to arXiv on December 27 has been circulating this week for one line: an AI agent shrank a 10 MB database file to **584 bytes**. That number is real, but it is the least interesting part of the paper. What [Yaniv Leviathan at Google Research](https://arxiv.org/abs/2612.43157) actually built is a compression method where the "codec" is a program a coding agent writes after studying the file — and it beats a per-file oracle over 18 leading compressors on **42 of 49 real files**.

Here is how it works, the numbers, what a run costs at Poixe's 8折 pricing, and where it loses.

## The idea in one paragraph

Normal compressors model local byte statistics. They are good at repetition and bad at "this 100,000-row table was produced by a Park–Miller random number generator with a 64-character alphabet". A coding agent can look at a file, find that structure, and write a **decompressor program** that regenerates the file byte for byte. The archive is then: a 50-byte header (including a 32-byte SHA-256 checksum), the program, and whatever leftover data the program can't regenerate. Decompression is just running the program — fast, deterministic, offline.

The agent (Gemini 4 Neon in the standard Antigravity harness, local shell and file tools, no internet) gets a wall-clock budget from 10 minutes to 4 hours per file, with a 32 GB RAM cap on both sides. The baseline is an **oracle** that picks the smallest output across 18 codec families for each file — paq8px at levels -7 to -12, cmix, precomp pipelines, nncp, lzma, zstd, 7z PPMd, bzip2, cjxl, JARVIS3, GeCo3, FLAC and others.

## The headline numbers (December 31, 2026)

| Metric | Result |
|---|---|
| Files where the agent beat the 18-codec oracle | 42 / 49 real files (85.7%), 42 / 45 for files ≥ 25 KB |
| Aggregate compressed size | 39.0 MB → 29.7 MB (-23.7%) |
| Mean per-file rate | 1.99 → 1.55 bits per byte (-22.0%) |
| Median per-file reduction | +4.1% |
| Decode time | 44.0 h → 8.7 h, 5.1× faster overall |
| Full Silesia corpus (212 MB) | 21.89 MB (0.826 bpb), 11 / 12 files won, vs 27.94 MB for the oracle |
| 14 unseen late-2026 files | 12 / 14 wins, -35.0% aggregate |
| Significance filter | 33 wins, 15 ties, 1 loss |

The model matters a lot. Under the same 4-hour budget, Gemini 3.5 Flash-Lite wins 1 / 49 files (+44.3% **worse** aggregate), Gemini 4 Hydrogen wins 36 / 49 (-12.8%), and Gemini 4 Neon wins 42 / 49 (-23.7%). More time also helps monotonically: the whole corpus sits at 1.69 bpb at 10 minutes and 0.83 bpb at 4 hours, and already beats the 4-hour oracle after one hour.

## The two case studies worth reading

**osdb, 10.09 MB → 584 bytes (17,270×).** The file is a 100,000-row shuffled database table. The agent figured out the 64-character encoding, identified the Park–Miller generator, ran it backwards to recover the column formulas, brute-forced 9 unknown shuffle seeds, and shipped a **1,072-byte Ruby program** that rebuilds the file exactly. The agent's work is real analysis, not a memorised answer — the paper notes a blind control where the same file has to be derived without hints.

**nci, 33.55 MB → 196 KB (170.8×).** The file stores 8,964 chemical compounds twice: as text formulas and as 2D drawings with atom coordinates. The agent stored only the compact molecular graph, regenerated formulas and most hydrogen atoms from chemistry rules, and reverse-engineered the layout rules for coordinates.

## What a 4-hour run costs on Poixe

The paper reports median token use per file, so the bill is easy to compute. Gemini 4 Neon on Poixe lists **$3 / $0.15 cached / $15 per 1M tokens** (so $2.40 / $0.12 / $12.00 after the 8.0 折 discount, checked December 31, 2026, 188 model IDs listed):

| Run | Turns | Input / cached | Output | List cost | At Poixe 8折 |
|---|---|---|---|---|---|
| Gemini 4 Neon, 10 min | 26 | 1.2M / 91% | 0.05M | $1.24 | $0.99 |
| Gemini 4 Neon, 4 h | 212 | 48.0M / 96% | 0.46M | $19.57 | $15.66 |
| Gemini 4 Hydrogen, 4 h | 191 | 37.9M / 97% | 0.36M | $7.16 | $5.73 |

So the 4-hour Neon run that produced the 42 / 49 result is roughly **$16 per file** at Poixe's discount, versus about **$1** for the 10-minute run. That is the honest trade: this method buys size with compute. For archival or long-term storage it is a real win; for anything you compress once a day, xz at 0.01 seconds is still the answer.

## Where it loses

Read the paper closely and the caveats are clear:

- **Small files and incompressible data lose.** On the four smallest Canterbury files the agent trails by 50–93 bytes because of header and decoder overhead. On a random 256 KB control file it ends up **+57 bytes** worse than `zstd -22`. The 50-byte header alone is larger than zstd's 10–13 bytes.
- **Compression time exploded.** Up to 4 hours per file, plus a 32 GB RAM ceiling. Decoding is fast (5.1× faster than the oracle, and 7.1× faster on the 37 single-threaded files) but encoding is the opposite of what you want in a backup job.
- **Results are self-reported in a preprint.** Author-transcribed transcripts, one model family and one harness; no third-party reproduction yet as of December 31.
- **All 42 wins are real code, not hidden codecs.** The paper says an audit confirmed no winner just wrapped a standard codec. That is a claim to re-check once someone else runs it.

## I rebuilt a file with a 150-byte script, and that is the point

To see the mechanism without an agent, I generated a 120,000-row CSV (`i, i², i³, √i`) — **5,305,967 bytes** — then ran the standard codecs on it:

| Method | Size | Ratio |
|---|---|---|
| gzip -9 | 2,204,887 B | 2.4× |
| bzip2 -9 | 2,020,417 B | 2.6× |
| zstd -19 | 1,380,383 B | 3.8× |
| xz -9 | 1,362,216 B | 3.9× |
| 150-byte Python program | verifies 0 B residual | 35,373× |

The 150-byte script regenerates the file and its SHA-256 matches the original (`cace2b07…`). That demo is trivial — I picked a formula file — and it is not what the paper does. The paper's contribution is that an agent finds this kind of rule inside files where nobody told it the rule existed, and decides which parts to store as residual. My toy just shows why the ceiling is so far above xz when the generator is findable.

## Sources

- [Data Compression via Coding Agents — arXiv:2612.43157v1](https://arxiv.org/abs/2612.43157) (27 December 2026)
- [Crypto Briefing: Google paper says a coding agent beat top file compressors on 42 of 49 files](https://cryptobriefing.com/google-coding-agent-beats-file-compressors) (30 December 2026)
- [Poixe AI pricing](https://poixe.com/pricing) and [price_v2 model list](https://backend.poixe.com/api/tool/price_v2) (checked 31 December 2026)
- [Poixe docs: how billing works](https://docs.poixe.com/en/docs/models-pricing/pricing)
- [Poixe model list — 188 IDs on 31 December 2026](https://api.poixe.com/v1/models)
