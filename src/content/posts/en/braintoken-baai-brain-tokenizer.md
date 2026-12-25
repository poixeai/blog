---
title: "BAAI open-sourced BrainToken: 8 brain-signal modalities in one vocabulary, plus an MCP server for Claude Code and Codex (December 2026)"
pubDatetime: 2026-12-25T12:45:00Z
modDatetime: 2026-12-25T12:45:00Z
description: "BAAI released BrainToken on 25 December 2026 under Apache-2.0: a cross-species neural tokenizer that maps EEG, MEG, fMRI, spikes, calcium imaging and behavior from humans, macaques and mice into one discrete vocabulary (8 codebooks x 4,096 entries). Four checkpoints, a 253-dataset catalog called BrainRosetta, and Brainμ-MCP that plugs into Claude Code or Codex."
tags: [baai, braintoken, open-weights, mcp, neuroscience]
draft: false
ogImage: "../../../assets/images/blog/braintoken-baai-brain-tokenizer-cover.png"
---

![BrainToken project page at brainmu.com (screenshot, 25 December 2026)](../../../assets/images/blog/braintoken-baai-brain-tokenizer-cover.png)

*The BrainToken project page at brainmu.com (screenshot, 25 December 2026): eight modalities, three species, one vocabulary.*

BAAI (Beijing Academy of Artificial Intelligence) released **BrainToken** on 25 December 2026 and put the code and weights on GitHub and Hugging Face under Apache-2.0. It is a tokenizer for brain recordings: EEG, intracranial EEG, MEG, fNIRS, fMRI, single-neuron spikes, calcium imaging and behavior — from humans, macaques and mice — all mapped into the same small discrete vocabulary.

That "same vocabulary" part is the whole pitch. Neuroscience datasets rarely share format, units or species, so a lab that wants one model across rigs usually trains one pipeline per rig. A shared tokenizer is the layer that tries to make those recordings interchangeable for a downstream model, the way a text tokenizer does for language models.

## What was actually released

Four separate checkpoints, not one model. Each covers a slice of the modality space and contributes its own eight codebooks:

| Checkpoint | Recordings | Encoder | Total params |
| --- | --- | ---: | ---: |
| `braintoken-1221-human` | EEG, iEEG, MEG, fNIRS, fMRI | 357M | 785M |
| `braintoken-1221-monkey` | EEG, iEEG, fMRI, spikes, calcium events | 355M | 783M |
| `braintoken-1221-mouse` | EEG, spikes, calcium imaging | 323M | 717M |
| `braintoken-1221-behavior` | Behavior and peripheral physiology, all three species | 310M | 650M |

The older `brainmu-tokenizer` checkpoint (mouse EEG, EMG, calcium imaging, Neuropixels spikes, released 14 August 2026) is marked legacy on the README. Each of the four new models supplies **eight codebooks of 4,096 entries**; one token is one index from each of the eight, so a token is a 8-tuple of codebook IDs rather than an integer.

![BrainToken architecture from the official README](../../../assets/images/blog/braintoken-baai-brain-tokenizer-2.png)

*The official architecture diagram: eight modalities into a 24-layer encoder, eight codebooks of 4,096 entries, one token per patch, a 24-layer decoder and per-modality output heads.*

## How one patch becomes one token

The README is specific about the mechanics, which is unusual and welcome:

- **Patchify.** Each modality is cut into patches of its own shape. For human EEG a patch spans eight electrodes and eight time samples; for fMRI it can cover an 8 x 8 x 8 voxel block across two frames.
- **Encode.** Modality-specific convolutions produce embeddings, then a 24-layer Transformer (width 1,024, 16 heads) uses spatial and temporal coordinates to contextualise each patch.
- **Quantize.** The encoder output is projected into eight groups; each group picks the nearest vector from its own 4,096-entry codebook. Eight indices make one token.
- **Decode.** A 24-layer Transformer reconstructs at the original positions, with a separate output head per modality.

## Run it in three commands

Python 3.10+ and PyTorch 2.4+, CPU or CUDA:

```bash
git clone https://github.com/BAAI-Brain-Inspired-Group/braintoken.git
cd braintoken
python -m pip install -e ".[examples]"
python examples/roundtrip.py human --output outputs/eeg.npz
```

The bundled script downloads the human checkpoint on first run, encodes a 64-channel EEG trial into **1,328 tokens**, then reloads the archive and reconstructs the waveform. In Python it is two lines:

```python
import braintoken as bt

tokenizer = bt.load("human", device="auto")
print(tokenizer.entries, tokenizer.sha256)
```

For offline machines, `hf download baai-brain/braintoken-1221-human --local-dir ./weights/human` then `sha256sum -c SHA256SUMS`, and load the directory by path. Each library version pins the expected input definitions and model digest, and a scan failure stops the load before the model is allocated on the GPU. Eight example notebooks walk through human EEG, macaque motor cortex spikes, mouse calcium imaging, behavior, fMRI BOLD, MEG/fNIRS with missing sensors, and a classification head trained on frozen BrainToken features with a bidirectional GRU.

## The numbers BAAI is quoting

The press release (25 December, carried by 36Kr, 证券时报 and NetEase) gives these figures, all BAAI's own:

| Claim | Figure |
| --- | --- |
| Training data | ~1,000 public and partner datasets, 86,000 subjects, 6.3M neurons, 899,000 hours of recordings, 300+ behavior and physiology channels |
| Compression | 2.16 GB of raw recordings in 201 test samples → 19.16 MB of discrete tokens (~115:1) |
| Reconstruction | Human scalp EEG rebuild vs. original, Pearson r = 0.9968 |
| Evaluation | 60 benchmarks across three species vs. 16 specialist reference models, leading on 42 |

The README is more cautious than the press release: "Systematic evaluation is underway. Full results will accompany the BrainMU 1.0 Technical Report." The GitHub page describes the 42-of-60 comparison as a **preliminary evaluation**. So treat those numbers as vendor-reported and not yet reproduced, and note that the compression ratio depends entirely on what counts as a test sample.

Two companion releases went out with the tokenizer:

- **BrainRosetta** ([brainrosetta.baai.ac.cn](https://brainrosetta.baai.ac.cn/dataset)) — a searchable catalog of already-tokenized recordings, 253 standardized datasets live (167 human, 56 macaque, 30 mouse), filterable by species, modality and task.
- **Brainμ-MCP** ([BAAI-Brain-Inspired-Group/brainmu-mcp](https://github.com/BAAI-Brain-Inspired-Group/brainmu-mcp)) — a Model Context Protocol server that exposes the tokenizer to coding agents. It ships **17 default stdio tools** (download weights, validate prepared input, encode, search/download/inspect BrainRosetta datasets, align events, select tokens, decode with QC, fMRI reconstruct, compare representations) plus seven optional analysis workflows behind `--all-tools`, and a `--read-only` switch.

Registering it with an agent is one line:

```bash
claude mcp add --scope user brainmu -- /path/to/brainmu-mcp/scripts/run_stdio.sh
```

`./scripts/setup_env.sh` auto-registers detected Claude Code or Codex installs, and `codex mcp add brainmu -- ...` does the same for Codex. Long calls need the timeouts raised in `~/.codex/config.toml` (the guide suggests `tool_timeout_sec = 3900`).

## If a coding agent drives it, the model call is the only API bill

BrainToken runs locally and the MCP server is stdio-only — nothing here is a hosted API you pay per token. The only metered part is the LLM choosing which MCP tool to call and reading the results, which is a normal Claude Code or Codex session. If you already point those tools at a gateway, this works the same way: Claude Code takes `ANTHROPIC_BASE_URL` plus `ANTHROPIC_API_KEY`, and on Poixe AI that is `https://api.poixe.com` (no `/v1` for the Anthropic protocol) with `https://api.poixe.com/v1` for OpenAI-compatible clients. Poixe's `/v1/models` returned 188 IDs on 25 December 2026, billing is 80% of list price, and top-ups start at $5. Nothing in the BrainToken workflow needs a specific model; the MCP tools return file paths and numeric summaries, so a cheap model that can call tools is enough.

## What to be skeptical about

- **The evaluation is explicitly unfinished.** BAAI says results will land with the BrainMU 1.0 technical report; until then "42 of 60" is a vendor claim.
- **Four checkpoints, four vocabularies.** A human EEG token and a mouse spike token are not comparable tokens — the shared vocabulary is shared within a model's eight codebooks, not across species.
- **It is a tokenizer, not a decoder for labels.** The released models reconstruct signals; the classification head is a small trained readout on frozen features, and BAAI describes it as "competitive on most" tasks in its own preliminary test.
- **Example recordings carry separate licenses.** Code and weights are Apache-2.0; the sample datasets bundled in `examples/data/` have their own attribution requirements.
- **It is for a narrow audience.** If you do not have neural recordings, there is nothing to run here beyond the bundled examples. The interesting part is the design pattern: one shared discrete vocabulary, an explicit quantization step, and an MCP wrapper so an agent can drive the analysis.

## Sources

- [BrainToken project page (brainmu.com/braintoken)](https://brainmu.com/braintoken) and [brainmu.com](https://brainmu.com/), read 25 December 2026
- [GitHub — BAAI-Brain-Inspired-Group/braintoken](https://github.com/BAAI-Brain-Inspired-Group/braintoken): README (model table, architecture, quickstart, 1,328-token EEG example, "systematic evaluation is underway"), `docs/usage.md`
- [Hugging Face collection — baai-brain/braintoken-1221](https://huggingface.co/collections/baai-brain/braintoken-1221)
- [GitHub — BAAI-Brain-Inspired-Group/brainmu-mcp](https://github.com/BAAI-Brain-Inspired-Group/brainmu-mcp) and [docs/guide.md](https://github.com/BAAI-Brain-Inspired-Group/brainmu-mcp/blob/main/docs/guide.md) (17 default stdio tools, 7 optional workflows, client registration)
- [BrainRosetta dataset catalog](https://brainrosetta.baai.ac.cn/dataset)
- [证券时报 — 智源发布并开源跨物种、多模态神经科学数据统一编码器 BrainToken (25 December 2026)](https://stcn.com/article/detail/4395642.html); [36Kr](https://36kr.com/newsflashes/4127120731560451); [NetEase — 中国队重磅开源，DeepSeek和Claude全支持！「读脑」神器BrainToken来了](https://c.m.163.com/news/a/LF0DBADD0511ABV6.html) (press-release figures: 1,000 datasets, 86,000 subjects, 6.3M neurons, 899,000 hours, 115:1, r = 0.9968, 42/60, 253 datasets)
- [Poixe AI Claude Code docs](https://docs.poixe.com/en/use-cases/code/claude-code.md) (`ANTHROPIC_BASE_URL`, `ANTHROPIC_API_KEY`) and [`/v1/models`](https://api.poixe.com/v1/models) (188 IDs), 25 December 2026
