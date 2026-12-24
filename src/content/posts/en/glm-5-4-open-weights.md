---
title: "GLM-5.4 open weights on Hugging Face: 780 GB MXFP8, a $1B licence threshold, and the hardware it actually needs"
pubDatetime: 2026-12-24T10:40:00Z
modDatetime: 2026-12-24T10:40:00Z
description: "Z.ai published GLM-5.4 weights on December 23: three official Hugging Face repos (MXFP8 780 GB, FP8 757 GB, BF16 1.5 TB), a custom licence whose Model-as-a-Service revenue threshold dropped from $10B to $1B, and vLLM/SGLang recipes that assume Blackwell or MI350X/MI355X hardware."
tags: [glm-5-4, z-ai, open-weights, self-hosting, license]
draft: false
ogImage: "../../../assets/images/blog/glm-5-4-open-weights-cover.png"
---

![zai-org/GLM-5.4 model card on Hugging Face](../../../assets/images/blog/glm-5-4-open-weights-cover.png)

*Screenshot of the `zai-org/GLM-5.4` model card on Hugging Face, taken December 24, 2026 (754B params, `License: other`, 684 likes and 328 downloads at the time).*

On **December 23 at 15:49 UTC**, Z.ai posted a two-line announcement on X: "GLM-5.4 is now open-weight." Three weeks earlier the same model shipped through Z.ai's Coding Plan and API — with Z.ai saying it would release weights "responsibly" after safety hardening, and Amazon Bedrock's model card noting that GLM-5.3's licence still applied until 5.4's landed on Hugging Face.

That wait is over. Here is what actually showed up on Hugging Face, what the licence says, and what it takes to run it — based on the repos and the official vLLM recipe as of December 24, 2026.

## What is on Hugging Face

Three official repos, all published under `zai-org`:

| Repo | Weight format | Size on disk | Notes |
|---|---|---|---|
| `zai-org/GLM-5.4` | MXFP8 (`F8_E4M3`) default | 780.3 GB (780,272,037,940 bytes, 282 safetensors files) | The one Z.ai points to in the announcement |
| `zai-org/GLM-5.4-FP8` | FP8 | 757.0 GB | Slightly smaller variant |
| `zai-org/GLM-5.4-BF16` | BF16 | 1.51 TB | Full-precision, roughly double the size |

The model card shows **754B parameters** (including the vision encoder and the MTP layer). `config.json` describes a `glm_loop` architecture: **78 decoder layers, split as 26 prelude layers + 28 looped twice + 24 coda layers** (`loop_cycles: 2`), 256 routed experts with top-8 routing, 1,048,576-token context, and an MLA/DSA sparse attention stack (top-k 2048 on the looped layers). Z.ai frames it as reaching "2T-3T parameter model" intelligence while running 106 effective layer passes instead of adding new parameters.

Early adoption is visible in the numbers: 684 likes and 328 downloads on the main repo when we checked on December 24, and 9,974 likes on the announcement tweet. Z.ai also published an FP8 and a BF16 repo besides the default MXFP8 checkpoint — worth knowing before you start a 1.5 TB download you did not need.

![GLM-5.4 Loop Transformer architecture diagram from Z.ai](../../../assets/images/blog/glm-5-4-open-weights-2.jpg)

*Z.ai's official architecture diagram released with the open-weight announcement: Prelude (L1–26), Loop Pass 1 and 2 over shared L27–54, Coda (L55–78), with Damp Gates and the per-layer KV cache reused on the second pass.*

## The licence: same shape as GLM-5.3, lower revenue threshold

GLM-5.4 ships under its own **"GLM-5.4 License"** (`license: other` on Hugging Face) — not MIT, not Apache. It grants broad rights (use, copy, modify, fine-tune, distribute, sell), with one condition that matters to anyone running it commercially:

- If you or your affiliates **operate a "Model as a Service" business** and have **aggregate revenue above $1 billion** over any consecutive 12 months, you must pass **Z.AI's security review** before using the weights or derivatives commercially.
- On **GLM-5.3**, that same threshold was **$10 billion** — GLM-5.4 cuts it by 10×.
- The licence defines "Model as a Service" as giving third parties inference or fine-tuning access with meaningful control over inputs, parameters or training data, and explicitly **excludes** end-user products where model capability is embedded in a feature, and **mere relaying of requests to models hosted by others**.

The practical read: a small team building a product on GLM-5.4 is unaffected; a large API reseller is now inside the review net at a tenth of the previous revenue bar. If you plan to host GLM-5.4 for other people's workloads, read clause 2 before you provision GPUs.

## Serving it locally: what the official vLLM recipe assumes

Z.ai says the weights support **SGLang, vLLM, TokenSpeed and Transformers**. The vLLM recipe page is the most explicit about requirements:

- **No vLLM release supports GLM-5.4 yet.** You need a nightly build of vLLM ≥ 0.37.0 or the published Docker image `vllm/vllm-openai:glm54` (ROCm: `vllm/vllm-openai-rocm:glm54`).
- **GPU:** Blackwell or AMD Instinct MI350X / MI355X. The 780 GB of MXFP8 weights fit one **4-GPU GB300 tray (288 GB each, TP4)**, one **8-GPU B300 node (TP8)**, or an **8-GPU MI350X / MI355X node** (DP8 + EP8).
- **KV cache:** NVFP4 on Blackwell (`--kv-cache-dtype nvfp4_ds_mla`), FP8 on AMD with AITER sparse MLA kernels.
- **Thinking is always on.** `reasoning_effort` accepts `low`, `high` or `max` (default `max`) via `chat_template_kwargs`.

The minimum serve command from the recipe:

```bash
vllm serve zai-org/GLM-5.4 \
  --tensor-parallel-size 4 \
  --attention-backend FLASHINFER_MLA_SPARSE \
  --kv-cache-dtype nvfp4_ds_mla \
  --kernel-config '{"sparse_indexer_topk_backend":"flashinfer_gvr2"}' \
  --tool-call-parser glm47 --enable-auto-tool-choice --reasoning-parser glm47
```

## Self-host vs API: the arithmetic everyone skips

Hosted GLM-5.4 is unchanged at **$1.40 / million input, $4.40 / million output, $0.26 cached input** on Z.ai's API (and the same list price on Amazon Bedrock's global tier and Mistral Cloud, per our earlier pricing breakdown). That is roughly **$0.0014 for a 1K-token prompt**.

There is no public price for an 8-GPU B300 node in this article because it is not a list-price purchase — it is a cluster allocation. The honest comparison is not "$1.40 vs zero"; it is "$1.40 vs owning or renting Blackwell-class capacity and accepting a nightly vLLM build, a 780 GB download, and a 1M-token KV budget". Unless your workload is steady enough to saturate the hardware, the API is the cheaper path on day one.

## Things that will bite you

- **"Open-weight" is the accurate label.** Z.ai's own wording is open-weight; the licence is custom with a revenue gate, not OSI-approved open source.
- **Downloads are still early.** 328 downloads in the first hours says more about the 780 GB size than about interest — the 684 likes and 9,974 tweet likes tell a different story.
- **Community quants appeared within hours.** Hugging Face already lists GGUF, NVFP4, INT8 and "abliterated/uncensored" derivatives of GLM-5.4 created within one to three hours of the release. They are not Z.ai's; benchmark and licence checks are on you.
- **Poixe does not serve GLM-5.4.** Checking `GET https://api.poixe.com/v1/models` on December 24 returned 188 model IDs and none of them GLM. If you want one key and one invoice for Claude, GPT, Gemini, DeepSeek, Qwen or Kimi at 8折 (20% off list), Poixe covers those; for GLM-5.4 you go to Z.ai, Bedrock, Mistral Cloud — or your own GB300 tray.

## Sources

- Z.ai on X — "GLM-5.4 is now open-weight" (2026-12-23 15:49 UTC): https://x.com/Zai_org/status/2135764857261838341
- Hugging Face — `zai-org/GLM-5.4` model card, files and stats (accessed 2026-12-24): https://huggingface.co/zai-org/GLM-5.4
- Hugging Face — `zai-org/GLM-5.4` `config.json` (loop architecture, 1M context, MoE layout): https://huggingface.co/zai-org/GLM-5.4/blob/main/config.json
- Hugging Face — `GLM-5.4 License` (Model as a Service clause, $1B threshold): https://huggingface.co/zai-org/GLM-5.4/blob/main/LICENSE
- Hugging Face — `zai-org/GLM-5.3` licence (previous $10B threshold, for comparison): https://huggingface.co/zai-org/GLM-5.3/blob/main/LICENSE
- Hugging Face — `zai-org/GLM-5.4-FP8` and `zai-org/GLM-5.4-BF16` repo metadata: https://huggingface.co/zai-org/GLM-5.4-FP8 · https://huggingface.co/zai-org/GLM-5.4-BF16
- vLLM recipes — `zai-org/GLM-5.4` serving recipe (nightly requirement, hardware, flags): https://recipes.vllm.ai/zai-org/GLM-5.4
- Z.ai docs — GLM-5.4 API guide (pricing $1.40/$4.40): https://docs.z.ai/guides/llm/GLM-5.4
- Poixe AI Blog — GLM 5.4 API pricing comparison (2026-12-21): https://poixeai.github.io/blog/posts/en/glm-5-4-api-pricing/
- Poixe AI — model list, 188 IDs checked 2026-12-24: https://api.poixe.com/v1/models
