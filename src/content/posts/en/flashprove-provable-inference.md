---
title: "FlashProve update: Anthropic's zero-knowledge proofs of AI inference are now 30x faster (December 2026)"
pubDatetime: 2026-12-19T00:30:00Z
modDatetime: 2026-12-19T00:30:00Z
description: "Anthropic updated FlashProve on December 17, 2026: proof throughput up to 30x higher at 3,680 tokens/sec per H100, architecture hiding, proofs that safeguards ran, bf16 weights, and a browser verifier. Here is what it proves about the model behind an API response — and what it still cannot."
tags: [anthropic, flashprove, zero-knowledge, provable-inference, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/flashprove-cover.jpg"
---

![FlashProve hero artwork from Anthropic's research post](../../../assets/images/blog/flashprove-cover.jpg)

*Hero artwork from Anthropic's December 17, 2026 research post.*

When an API returns a reply, you can read the text — you cannot read which model produced it. A router can swap a flagship model for a cheaper one, or a compromised server can tamper with the token stream, and the response often looks fine. On **December 17, 2026**, Anthropic published an update to [FlashProve](https://www.anthropic.com/research/progress-on-flashprove), its open-source research prototype for **provable inference**: a provider commits to a model in advance, then attaches a zero-knowledge proof with each reply showing the reply matches that committed model, without revealing the weights.

The prototype first shipped in November 2026. The update is about making the proofs cheap enough to matter and private enough for closed models.

## What changed in this release

| Item | November 2026 release | December 17, 2026 update |
|---|---|---|
| Proving speed (Llama 4 Maverick, 1k-token request, 1 GPU) | 110 tokens/sec, 4-bit weights | 3,680 tokens/sec, 10-bit (2,900 tokens/sec with architecture hiding) |
| Cost vs vLLM prefill | 94–170x slower | 3–5x slower (4–7x with architecture hiding) |
| Verifier | 21 s, 19 MB proof | 0.3–0.6 s on one CPU core, ~23 MB proof |
| Context length | ~1k tokens | 8k short mode; up to 256k long mode |
| Model architecture | Assumed public | Hidden (within a class defined in the FlashCard DSL) |
| Safeguards | Not proved | Provider can prove a safeguard ran on the request and reply |
| Weight format | 4-bit integers | 10/12-bit integers, plus a bf16 proof of concept |
| Verifier software | Lean verifier + C++ | Formally verified Lean verifier + Rust verifier (compiles to WebAssembly) |

Anthropic reports up to **30x higher proving throughput** than its own November release. The "faster" claim comes with its own caveat: real traffic is costlier. On synthetic workloads the fast variant took 6–16x vLLM's serving time for chats and **160–190x** for long agent sessions, because requests are padded and chat history is re-proved on every turn.

## How it works

![FlashProve flow diagram: inference server, recomputation in zero knowledge, client verifier](../../../assets/images/blog/flashprove-2.png)

*A recomputation server reruns the committed model over the prompt and reply, then proves a bound on how far the reply is from the recomputed result (Anthropic, 2026).*

1. **Commit.** The provider publishes a commitment that binds it to a specific set of weights (and, in the new release, to a safeguard specification).
2. **Serve.** The inference server answers as usual — no changes required, vLLM keeps producing tokens.
3. **Prove.** A separate recomputation server reruns the committed model over the prompt plus the whole reply in one prefill pass (much faster than decode) and outputs a zkSNARK.
4. **Verify.** The client checks the proof: 0.3–0.6 seconds on a CPU core for a 1k-token request, or in a browser via the WebAssembly build of the Rust verifier.

## What it proves — and what it does not

This is the part most news coverage skips. FlashProve proves that a reply is **close to** what the committed model would produce, measured by an upper bound on a divergence score called DiFR. It is not a token-for-token match: only a score of 0 is exact, and a proof does not name the model — a trusted party has to vouch for weight commitments.

In practice that means:

- **One proof is not enough.** Confidence comes from proofs over many tokens and varied prompts. Anthropic says a group of 30 or more replies gives *evidence*, not proof.
- **Quantized servers can slip through.** In tests, replies served from a 4-bit version of the model generally passed a check against the committed 10-bit version on English text. Replies from an entirely different model almost never did.
- **A miss is not cheating.** Honest servers can fail in languages the model knows thinly.
- **Scope limits.** It proves prefill computations, the GPU prover and hiding are tested but not formally proved, there has been no independent security audit, and the Rust/core verifier is proved to accept only what the Lean verifier accepts. Anthropic also states the protocol and implementation were "largely designed and written by Claude under human direction."

The new architecture-hiding feature uses a DSL called **FlashCard** to describe a class of architectures (a 2^108-member class containing Llama 4 Maverick and NVIDIA Nemotron 3 Super), commits to one model inside it, and hides which. It costs about 21% throughput. The safeguard proofs show a linear probe or LLM-based safeguard ran — not that it is effective.

## Why anyone cares: model substitution is a real complaint

Anthropic frames the use cases as detecting a compromised server, capping how much data can be exfiltrated in replies, and letting providers prove they serve a particular model. Its own post links a security advisory about model substitution and research on limiting data leaks through recomputation.

There is also a very local reason this landed well: in mid-December, Chinese and English developer communities spent days disputing whether Codex / OpenAI had been silently routing requests to smaller models — a pile of GitHub issues (for example `openai/codex` #69123, opened December 18, 2026) and forum threads. Those are unverified user reports; neither OpenAI nor Anthropic framed FlashProve as a response to them. But the demand is easy to understand: if you pay flagship prices, "which model actually answered" should not be a matter of trust.

## Can you use this today?

No — and Anthropic is explicit about it. FlashProve 2 (v0.20.0) is Apache 2.0 "with exceptions", the README says **not maintained and takes no contributions**, and deployment decisions (how commitments are published, which requests are proved, who runs the prover, when clients verify) are left open. The repository does include a toy verifier you can build and run locally in about a minute.

Until providers adopt something like this, the pragmatic checks for anyone buying through an API relay are the boring ones: read the model ID your provider returns, spot-check outputs against the vendor's reference app, keep your own evals on a fixed prompt set, and prefer providers that publish their model list. If you use a gateway such as [Poixe AI](https://poixe.com/pricing) (185 models on one OpenAI-compatible key at `https://api.poixe.com/v1`, list prices at 20% off, $5 minimum top-up), the same rule applies — FlashProve proofs are not offered there today, so you are still trusting the provider's word plus your own spot checks.

## Sources

- Anthropic, "Progress on FlashProve: New features and improved efficiency" (December 17, 2026): https://www.anthropic.com/research/progress-on-flashprove
- Anthropic, "Progress on provable inference for large language models" (November 2, 2026): https://www.anthropic.com/research/provable-inference
- GitHub, `anthropics/FlashProve` — FlashProve 2 / v0.20.0, Apache 2.0: https://github.com/anthropics/FlashProve
- OpenAI Codex issue #69123 (user report, December 18, 2026): https://github.com/openai/codex/issues/69123
- Poixe AI pricing and model list (checked 2026-12-19): https://poixe.com/pricing and https://api.poixe.com/v1/models
