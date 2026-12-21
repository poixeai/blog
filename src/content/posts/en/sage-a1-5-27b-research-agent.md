---
title: "Sage-A1.5-27B: Shanghai AI Lab's 27B dense research agent hits 93.2 on GAIA, above GPT-5.6-sol on its own card (December 2026)"
pubDatetime: 2026-12-21T12:30:00Z
modDatetime: 2026-12-21T12:30:00Z
description: "Sage-A1.5-27B is a dense 27B research agent released December 21, 2026 by Shanghai AI Laboratory (InternScience) under Apache-2.0: built on Qwen3.8-27B and Sage-A1.5, 256K native context, vendor-reported GAIA 93.2 vs GPT-5.6-sol 88.3, plus the rows where its own October MoE sibling still wins, the vLLM command, and three settings that are off by default."
tags: [open-weights, research-agents, benchmarks, qwen]
draft: false
ogImage: "../../../assets/images/blog/sage-a1-5-27b-cover.png"
---

![Sage-A1.5-27B benchmark overview from the official model card: 12 benchmarks comparing Sage-A1.5-27B, Sage-A1.5, Qwen3.8-27B with Kimi-K3, GLM-5.3 and GPT-5.6-sol](../../../assets/images/blog/sage-a1-5-27b-cover.png)

*The benchmark grid on the Sage-A1.5-27B model card. The striped blue bar is Sage-A1.5-27B; the solid blue bar next to it is the older MoE model Sage-A1.5. Every number here is reported by the lab that built the model.*

On December 21, 2026, Shanghai AI Laboratory published **Sage-A1.5-27B** on Hugging Face and ModelScope under its InternScience account. It is a dense 27-billion-parameter model for multi-step research, analysis and verification tasks, built on Qwen3.8-27B and on Sage-A1.5, the lab's October mixture-of-experts research agent. Weights are Apache-2.0.

The headline number on the card: **93.2 on GAIA**, ahead of GPT-5.6-sol (88.3) and level with the larger Kimi-K3 and GLM-5.3 (92.2 each). The same row also lists Sage-A1.5 at **95.2** — which is how you know this is a vendor card that didn't trim the table.

## What is actually in the release

| Item | Value |
|---|---|
| Architecture | Dense, 27B params (ModelScope metadata: 27.78B, BF16) |
| Base models | Qwen3.8-27B + Sage-A1.5 (35B MoE, Oct 2026) |
| License | Apache-2.0 (ModelScope metadata) |
| Weight files | 55.59 GB on ModelScope |
| Context | 262,144 tokens native, 524,288 with YaRN factor 2.0 |
| Serving | SGLang or vLLM, OpenAI-compatible at `localhost:8000/v1` |
| Extra modes | Agentic Orchestration and Verification Mode, both off by default |
| Technical report | arXiv 2610.28578 (Sage-A1.5, published Oct 20, 2026) |
| Eval code | `InternScience/Agents-A1`, `evaluation` directory |

Two linked blocks describe the product. **Agentic Orchestration** lets the model split a research question into independent sub-tasks and hand them to subagents in parallel, each in its own context window; your application has to implement the `spawn_subagent` call, and the reference setup allows five tasks per batch and 20 turns per subagent. **Verification Mode** makes the model review its own progress against the evidence it has gathered and change its plan when the two conflict; the self-review is written to `reasoning_content`, not to the final answer.

## The numbers, and who ran them

Everything below comes from the model card, all of it **self-reported**. For the other five columns the card says scores are taken from each model's own technical report where one exists, and otherwise run by the lab with the same protocol it used for Sage-A1.5-27B. Treat it as one table, not a cross-lab leaderboard.

| Benchmark | Sage-A1.5-27B | Sage-A1.5 (Oct, MoE) | Qwen3.8-27B | Kimi-K3 | GLM-5.3 | GPT-5.6-sol |
|---|---:|---:|---:|---:|---:|---:|
| GAIA | **93.2** | 95.2 | 87.4 | 92.2 | 92.2 | 88.3 |
| BrowseComp | 85.6 | 81.7 | 80.3 | 91.2 | 76.2 | 90.4 |
| DeepSWE | 61.1 | 14.2 | 42.2 | 67.5 | 66.9 | 72.7 |
| MatTools | **59.1** | 42.6 | 34.9 | 24.3 | 53.2 | 45.6 |
| MLE-Lite | **77.3** | 65.2 | 65.9 | 72.7 | 72.7 | 77.3 |
| FrontierScience-Research | 43.4 | 48.3 | 48.3 | 21.7 | 16.7 | 26.7 |
| ALE-CLI | 26.2 | 19.1 | 16.0 | 27.6 | 28.5 | 28.6 |

Where the dense model wins, it wins clearly: it leads MatTools outright, ties GPT-5.6-sol for first on MLE-Lite, and tops the comparable-size group on BrowseComp, SWE-bench Pro (62.9), SWE-bench Multilingual (78.6), SciCode (44.8), AA-LCR (83.2), HLE with tools (60.5) and ALE-CLI (26.2). Against its own base, Qwen3.8-27B, the card claims +18.9 on DeepSWE, +24.2 on MatTools and +11.4 on MLE-Lite.

Where it loses to its own family, the card prints that too: the October MoE model still beats it on GAIA (95.2 vs 93.2), XBench-DS-2510 (92.0 vs 90.0), FrontierScience-Olympiad (81.0 vs 80.0), FrontierScience-Research (48.3 vs 43.4), HiPhO (45.3 vs 41.8) and CMT (80.0 vs 76.0). And the dense model gives up a lot on ChemCOTBench (68.5 to Kimi-K3's 82.5) and SciCode (44.8 to GLM-5.3's 59.0). If you want the lab's best research agent by GAIA, that is still the bigger, older model.

## Running it

The card ships vLLM and SGLang commands. The vLLM one, with multi-token prediction on:

```bash
vllm serve InternScience/Sage-A1.5-27B \
  --tensor-parallel-size 1 \
  --enable-auto-tool-choice \
  --tool-call-parser qwen3_coder \
  --reasoning-parser qwen3 \
  --speculative-config '{"method":"mtp","num_speculative_tokens":3}' \
  --mm-encoder-tp-mode data \
  --port 8000
```

For 512K context add `--max-model-len 524288`, set `VLLM_ALLOW_LONG_MAX_MODEL_LEN=1`, and pass the card's `--hf-overrides` block with YaRN factor 2.0. Recommended sampling is `temperature` 1.0, `top_p` 0.95, `top_k` 20, `presence_penalty` 1.5.

Verification Mode is one request flag:

```python
extra_body={"chat_template_kwargs": {"verification": True}}
```

## Four things that will bite you

1. **Verification Mode rejects requests without a system message.** The trigger is appended to the end of the system content, so `verification: true` on a request with no system message (or a whitespace-only one) returns HTTP 400. Pass a JSON boolean, not the string `"true"`.
2. **Both advanced modes are off by default.** Out of the box you are talking to a plain chat model; Orchestration only activates once you register and implement `spawn_subagent`, and subagents cannot see the main conversation, so every task has to carry its own context and expected output format.
3. **The SWE-bench numbers are not at full context.** The card notes SWE-bench Pro and SWE-bench Multilingual were run offline with mini-SWE-agent, temperature 1.0, top-p 0.95, a 200K-token window and automatic compaction — not the 256K native window.
4. **55.59 GB of BF16 weights is not a laptop model.** Despite the "27B" name, plan for the full file set plus KV cache and the vision encoder flag (`--mm-encoder-tp-mode data` is in the reference command for a reason).

There is no independent replication of these scores yet; the only table is the lab's own, and it mixes numbers quoted from other labs' reports with rows the lab re-ran.

## Do you need a gateway for this?

No — this is a self-host release, served from your own vLLM or SGLang endpoint, and the card links a free trial on Shanghai AI Lab's own token-plan platform. What a gateway buys you is the same client shape: the vLLM server is OpenAI-compatible and so is Poixe (`https://api.poixe.com/v1`), so moving a research pipeline between a local GPU box and a hosted key is a `base_url` and `model` swap. Poixe numbers checked on 2026-12-20: 186 model IDs in `/v1/models`, about 106 free, top-up from $5, and a 0.8 multiplier at the 2,000 tier.

## Sources

- [InternScience/Sage-A1.5-27B on Hugging Face](https://huggingface.co/InternScience/Sage-A1.5-27B) — model card, benchmark table, vLLM/SGLang commands, Agentic Orchestration and Verification Mode notes
- [InternScience/Sage-A1.5-27B on ModelScope](https://www.modelscope.cn/models/InternScience/Sage-A1.5-27B) — license apache-2.0, 27.78B params, BF16, 55.59 GB files, updated 2026-12-21
- [InternScience/Sage-A1.5 on Hugging Face](https://huggingface.co/InternScience/Sage-A1.5) — the October 35B MoE model the new release builds on
- [Sage-A1.5 technical report (arXiv 2610.28578)](https://arxiv.org/abs/2610.28578) — published Oct 20, 2026
- [InternScience/Agents-A1](https://github.com/InternScience/Agents-A1) — evaluation scripts and task definitions
- [HOL: Shanghai AI Laboratory releases Sage-A1.5-27B](https://hol.org/blog/sage-a1-5-27b), 2026-12-21 — third-party write-up noting the rows the older model still wins
