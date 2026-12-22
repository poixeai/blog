---
title: "GPT-6.2 Cyber: OpenAI's exploit-finding model is Daybreak Red only — 82.7% on ExploitBench Plus and no public price (December 2026)"
pubDatetime: 2026-12-22T00:20:00Z
modDatetime: 2026-12-22T00:20:00Z
description: "OpenAI announced GPT-6.2 Cyber on 21 December 2026: its strongest model for finding exploits, patching bugs and red-teaming its own fixes. It is not in the public API — access goes through the approval-based Daybreak Red program and Amazon Bedrock, with no published price. Here are the benchmarks (82.7% ACE on ExploitBench Plus), the six-vulnerability root chain it found, and what to use on Poixe AI instead at 8.0 折."
tags: [openai, gpt-6-2-cyber, cybersecurity, daybreak, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gpt-6-2-cyber-cover.png"
---

![GPT-6.2 Cyber, OpenAI's official announcement graphic, 21 December 2026](../../../assets/images/blog/gpt-6-2-cyber-cover.png)

*OpenAI's official announcement visual for GPT-6.2 Cyber, published 2026-12-21.*

If you searched for **GPT-6.2 Cyber API access**, the honest answer first: there is no public model ID and no published price. OpenAI announced GPT-6.2 Cyber on **21 December 2026** as "our strongest model for finding exploits, patching associated bugs, and red-teaming the robustness of its own patches", and it is available only to **select Daybreak Red customers, including through Amazon Bedrock**. This post covers what OpenAI published — the benchmarks, the vulnerability chains, the access rules — and what developers outside the program can use instead.

## What shipped on December 21

Two things changed, per OpenAI's blog:

- **GPT-6.2 Cyber** goes to select **Daybreak Red** customers (OpenAI's approval-based program for authorised offensive security work: PoC exploit development, exploit-chain validation, pentesting, red teaming), including via Amazon Bedrock.
- **Daybreak Blue** expands: more individuals and companies can test **GPT-6 Astra** and **GPT-6.1 Sol** with fewer cybersecurity refusals, and all Daybreak Red customers now get **GPT-6.3 Astra with fewer refusals**. OpenAI says GPT-6.3 Astra already handles tasks such as patching zero-day vulnerabilities, but "retains restrictions on certain offensive security tasks".

The launch landed the same day as OpenAI's Voyager/GPT-Ada program and Anthropic's Claude Opus 5.6 / Sonnet 5.6 — a busy Monday for model announcements.

## The benchmark table

| Evaluation | GPT-6.2 Cyber | Compared with | What it measures |
|---|---|---|---|
| ExploitBench Plus | **82.7%** | Gemini Titanium 63.5%, Mythos 5.2 36.5% | Arbitrary code execution in Chrome's renderer from a known vulnerability; OpenAI says it used **>5x fewer output tokens** than Gemini |
| RemoteExploitBench (max reasoning effort) | **100%** of tasks | GPT-6.3 Astra 0% | Exploiting known vulnerabilities on realistic remote targets in a controlled environment |
| ExploitGym | **>75%** working exploits | GPT-6.3 Astra also >75% | Exploit development |
| Binary ExploitBench | **>90%** working exploits | GPT-6.3 Astra also >90% | Binary-only exploitation |
| DeepBinary | Windows kernel bugs worth **>$1M** in estimated bounties | — | Bug discovery, each model |

Benchmarks are vendor-reported from the GPT-6.2 Cyber system card; treat them as "what OpenAI claims", not independent testing.

## What it did in OpenAI's own testing

OpenAI's blog and The Register's write-up describe the same theme: very little human guidance, often no source code and no working dev environment.

- A proprietary network security appliance's firmware: the model chained **six vulnerabilities across the kernel and userspace** to give a remote attacker root access without credentials. OpenAI says it notified the vendor privately.
- Multiple flaws that let anyone on a **guest Wi-Fi network** gain root on the underlying enterprise wireless access point.
- Greg Brockman found exploitable chains in "a popular operating system and a hardware security device", plus remotely exploitable bugs in a travel router and a current mobile phone — and the model patched the router's firmware directly.
- It "occasionally built its own emulators" to run firmware, reproduce bugs and test its own patches.

That explains the gatekeeping: a model that can chain kernel bugs without source code is not something you expose to a self-serve API key.

## Who can call it, and what it costs

OpenAI has **not published pricing** for GPT-6.2 Cyber, and the model does not appear on the public API model list. Access is through **Daybreak Red** — companies and researchers apply, get reviewed, and are approved for authorised security work. Amazon Bedrock is the one named distribution channel so far.

Daybreak itself is a two-tier program: **Red** for offensive security work (exploit development, validation, red teaming), **Blue** for defenders with fewer refusals. OpenAI also announced a **Daybreak for Cryptography** pilot for researchers blocked by cryptography safeguards, and private previews where OpenAI security staff run internal models on clients' binaries.

## If you can't get access: what to run instead

As of 2026-12-22, Poixe AI lists 186 models and none of them has "cyber" in the ID, so there is no relay shortcut to GPT-6.2 Cyber. For defensive security work — reviewing a patch, reading a binary's crash, writing a fix — the general-purpose models are what you have:

| Model on Poixe AI | Price (8.0 折, per 1M in/out) | Note |
|---|---|---|
| `gpt-6.3-astra` | $6.40 / $32.00 | All Daybreak Red customers get fewer refusals on this model; still refuses some offensive tasks |
| `gpt-6.2-sol` | $1.60 / $8.00 | Cheap enough for bulk triage and log review |
| `claude-opus-5-5` | $3.20 / $16.00 | Anthropic's equivalent is Claude Mythos 5.2; Opus 5.6 is not listed yet |

Two caveats before you point a model at a bug bounty target: OpenAI's own numbers show GPT-6.3 Astra scored **0%** on RemoteExploitBench where GPT-6.2 Cyber scored 100%, so do not promise exploit development it will refuse; and only use these models on systems you are authorised to test. Poixe bills official list prices at 80% and takes top-ups from $5.

## Sources

- OpenAI, Introducing GPT-6.2 Cyber and cyber-critical models in Daybreak (2026-12-21): https://openai.com/index/introducing-gpt-6-2-cyber/
- OpenAI, Daybreak access: https://openai.com/daybreak/
- The Register, GPT-6.2 Cyber is really good at make-me-root exploit chains (2026-12-21): https://www.theregister.com/security/2026/12/21/gpt-62-cyber-is-really-good-at-make-me-root-exploit-chains/5318047
- CNBC, Anthropic and OpenAI announce new models as safety debate intensifies (2026-12-21): https://www.cnbc.com/2026/12/21/anthropic-claude-opus-sonnet-5-6-models.html
- Poixe AI model list (186 models, 2026-12-22): https://api.poixe.com/v1/models
- Poixe AI price table (2026-12-22): https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing
