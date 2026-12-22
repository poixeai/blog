---
title: "OpenRouter Verified ZDR: 127 models on day one, quarterly audits, and :tee endpoints (December 2026)"
pubDatetime: 2026-12-22T10:20:00Z
modDatetime: 2026-12-22T10:20:00Z
description: "On 21 December 2026 OpenRouter launched Verified ZDR — zero data retention plus a quarterly independent audit, live on 127 models on day one with Modal first — alongside canary probes on 1,436 endpoints and :tee encrypted inference on 16 models. What the four tiers mean, where TEE stops, and what a relay like Poixe AI can (and cannot) promise."
tags: [openrouter, zero-data-retention, privacy, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/openrouter-verified-zdr-cover.png"
---

![OpenRouter's illustration for its December 21, 2026 provider security announcements](../../../assets/images/blog/openrouter-verified-zdr-cover.png)

*OpenRouter's header art for the December 21, 2026 inference-supply-chain announcements: shields, a gate and a vault. Image: OpenRouter.*

OpenRouter spent December 21 publishing four posts about the same thing: whether the providers behind its endpoints actually do what their data policies say. The headline is **Verified ZDR**, a new zero data retention tier that adds a quarterly independent audit on top of the contractual promise — live on **127 models on day one**. Alongside it: canary probes on **1,436 endpoints**, `:tee` encrypted inference on **16 models**, and a per-provider security table.

If you only read one sentence: ZDR used to be a promise on paper; OpenRouter is now paying auditors to check the systems behind it — and it is free on every plan.

## The four announcements in one table

| Piece | What it is | Scale on day one |
|---|---|---|
| Verified ZDR | Standard ZDR plus a quarterly independent audit against OpenRouter's ZDR definition | 127 models |
| Canary and fingerprint testing | Bait probes and synthetic fingerprinting on every endpoint, ZDR or not | 1,436 endpoints across 88 providers, including all 1,165 on the public ZDR list |
| `:tee` encrypted inference | Add `:tee` to a model slug and the request only goes to a provider running the model inside a hardware enclave | 16 models across NEAR AI, Chutes, Cohere and Tinfoil |
| Provider security transparency | Subprocessor regions, data center regions, last pen test date and audits in one table | providers page |

OpenRouter says the new tiers take effect on **December 24**.

## The ZDR tiers, from weakest to strongest

| Level | What it means |
|---|---|
| Provisional | New or unverified provider. Never ZDR, off unless you opt in |
| Safety Retention | Provider may keep prompts and responses, but only to detect and prevent abuse. Never used for training; you choose whether ZDR requests can use it |
| Standard ZDR | Self-attested: the provider promises not to retain or train on prompts and outputs, tested continuously with canaries and fingerprinting |
| Verified ZDR | Standard ZDR plus a quarterly independent audit |

Verified ZDR has two doors. An **independent audit** — an approved security firm reviews the provider's full request path, mainly through source code, plus logs, caches, storage, telemetry and cloud configuration, and sends the full report to OpenRouter at the same time as the provider. Auditors must disclose any other paid relationship with the provider in the previous 24 months, providers pay the auditor directly, and there is no listing fee. **Modal** is the first provider audited this way. The second door is a **third-party risk management review**, for platforms that run their own infrastructure: **Google Vertex, Amazon Bedrock and OpenAI** qualify that way.

![OpenRouter's announcement post for Verified ZDR, 21 December 2026](../../../assets/images/blog/openrouter-verified-zdr-2.png)

*The Verified ZDR announcement on openrouter.ai, dated 21 December 2026 (screenshot 22 December 2026): "127 models on day one".*

## Why agreements were not enough

OpenRouter's own explanation is the useful part: a provider can sign a ZDR contract in good faith and still retain data by accident — access logs left on, debug modes, crash dumps, non-expiring caches, mirroring features. A canary probe catches a provider that reads a prompt later; only an auditor inside the system can check that the prompt was actually deleted.

That is not hypothetical. On November 22, after researchers ran canary studies on inference providers, OpenRouter announced that it had removed three providers and withdrawn ZDR eligibility from 125 endpoints. The December 21 package is the follow-up: test every endpoint, audit the ones that claim the strongest tier, and show the security posture per provider.

## What `:tee` does — and what it does not

Add the suffix to a model slug (`z-ai/glm-5.3-flash:tee`) or set `"provider": { "tee": true }`. Each TEE provider publishes a hardware attestation; OpenRouter verifies it on a schedule, seals the request to the enclave key, and **never falls back** — if no attested TEE endpoint is up, the request fails instead of silently going elsewhere.

Today that is 16 models, mostly open-weight: DeepSeek V4.1 Flash 1214 (Chutes, Tinfoil), DeepSeek V4.1 Flash 1017 (NEAR AI), GLM 5.3 (Tinfoil), GLM 5.3 Flash (NEAR AI), Kimi K3.1 Pro (Tinfoil), Kimi K3 (Chutes), Qwen4 35B A3B, Gemma 4 31B and a few more. OpenRouter says the first endpoint went live on December 2 and that `:tee` has since served more than **1.1 million requests and roughly 76 billion tokens**. There is no OpenRouter surcharge, but expect higher time-to-first-token and thinner capacity.

The limits are spelled out in the post: OpenRouter itself still sees your request in plaintext before sealing it — this is encryption to the provider's enclave, not end-to-end from your laptop. An attestation proves what code is running, not that it is bug-free. And **most frontier closed models do not run in TEEs yet**, so for Claude, GPT or Gemini the control is still ZDR, not `:tee`.

## If you call models through a relay

Everything above describes the path between OpenRouter and its upstream providers. Most developers reading this reach models through a domestic relay or aggregator instead, where the chain is you → relay → upstream, and the retention terms are the relay's policy plus whatever it negotiated upstream.

Poixe AI, for example, publishes a detailed **API key security** page (RSA-encrypted vendor keys, an isolated decryption host), but as of **22 December 2026** its docs do not publish a ZDR or data-retention clause. That is fine for ordinary coding sessions, cheap long-context experiments, or the 106 free models on the list; it is not the paper a customer's legal team will accept if your contract requires audited zero retention. For that, the routes are the direct platform contract (Anthropic EFS ZDR, OpenAI, Bedrock) or OpenRouter's Verified ZDR tier — and at the time of writing OpenRouter still carries that 5.5% card top-up fee from the December 16 snapshot, while Poixe bills listed models at 8.0 折 (20% off official list) with a $5 minimum top-up and 188 model IDs in `/v1/models`.

## Traps to note

- **"Verified" is per endpoint.** 127 models on day one is a subset; check the endpoint badge before assuming your model is covered.
- **TEE ≠ ZDR.** They are independent settings. You can have a ZDR endpoint outside TEE and a `:tee` endpoint with its own retention policy.
- **Tiers take effect December 24.** Dashboards may still show old labels for a couple of days.
- **Canary testing is not an audit.** It catches leaks and model swaps after the fact; it does not prove deletion.
- **TEE costs latency.** Expect slower first tokens and fewer providers per model; keep regular routing for everything that is not sensitive.
- **Poixe has no published ZDR clause.** If you need the paperwork, do not assume a relay gives it to you.

## FAQ

**What is Verified ZDR?** A zero data retention tier on OpenRouter for providers that pass a quarterly independent audit against OpenRouter's ZDR definition, or a strict third-party risk review. It launched on 21 December 2026 across 127 models.

**Is Verified ZDR free?** Yes — OpenRouter says it is free on every plan, and you turn it on in privacy settings. Enterprise admins can require it for the whole organization.

**Does OpenRouter support encrypted inference?** Yes, via `:tee` on 16 open-weight models from NEAR AI, Chutes, Cohere and Tinfoil. Closed frontier models are not in TEEs yet.

**Does Poixe AI offer ZDR?** Its documentation, checked on 22 December 2026, has a key-security page but no published data-retention or ZDR clause. For non-compliance workloads its draw is 8.0 折 pricing, 188 models and a $5 top-up.

## Sources

- [OpenRouter: How OpenRouter tests and audits inference providers (21 December 2026)](https://openrouter.ai/blog/announcements/securing-the-inference-supply-chain/)
- [OpenRouter: Introducing Verified ZDR (21 December 2026)](https://openrouter.ai/blog/announcements/verified-zdr/)
- [OpenRouter: Provider canary testing (21 December 2026)](https://openrouter.ai/blog/announcements/provider-canary-testing/)
- [OpenRouter: Encrypted inference with :tee (21 December 2026)](https://openrouter.ai/blog/announcements/tee-encrypted-inference/)
- [OpenRouter: Provider security transparency (21 December 2026)](https://openrouter.ai/blog/announcements/provider-security-transparency/)
- [OpenRouter: Data processing incidents on inference providers (22 November 2026)](https://openrouter.ai/blog/announcements/data-processing-incidents-on-inference-providers/)
- [OpenRouter docs: Zero Data Retention](https://openrouter.ai/docs/guides/features/zdr)
- [Poixe AI docs: API key security](https://docs.poixe.com/cn/docs/vendor/key-security.md), [model list](https://api.poixe.com/v1/models) (188 IDs) and [pricing](https://poixe.com/pricing), checked 22 December 2026
- Related on this blog: [Zero data retention on the Claude Platform](/blog/posts/en/claude-api-zero-data-retention-efs/), [AI gateway vs API relay](/blog/posts/en/ai-api-gateway-vs-relay/), [OpenRouter alternatives 2026](/blog/posts/en/openrouter-alternatives-2026/)
