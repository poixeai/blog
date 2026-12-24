---
title: "Gemini Helium for cyber: what gemini-helium-cyber-permissive does, who can call it, and the price Google didn't publish (December 2026)"
pubDatetime: 2026-12-24T13:22:00Z
modDatetime: 2026-12-24T13:22:00Z
description: "On December 23, 2026 Google opened Gemini Helium for cyber (gemini-helium-cyber-permissive) to approved Fairwind Program accounts — five days after the general Helium model. The model ID, the allowlist, the benchmark numbers (and one number that differs between Google's blog and docs), the 30-day logging rule, and what it costs."
tags: [gemini, google, security, model-release]
draft: false
ogImage: "../../../assets/images/blog/gemini-helium-cyber-cover.png"
---

![Google DeepMind's benchmark table for Gemini Helium: 47.2% on WebExploitBench v1.2, 70.5% on CWE-Bench v2, 1.3% prompt injection success](../../../assets/images/blog/gemini-helium-cyber-cover.png)

*Google DeepMind's benchmark table for Gemini Helium, published with the December 18, 2026 launch. The 70.5% CWE-Bench v2 and 47.2% WebExploitBench v1.2 figures are the same ones Google quotes for the cyber variant. Image: Google DeepMind, via The Decoder.*

On December 23, 2026, Google added Gemini Helium for cyber to every approved Fairwind Program account — five days after the general Gemini Helium model shipped on December 18. This is not a separate product page with its own pricing table. It is a model ID, `gemini-helium-cyber-permissive`, documented in the Gemini platform docs and delivered through a Google Cloud allowlist.

If you only need one sentence: it is the cheap, fast member of Google's cybersecurity family — most of Gemini Neon for cyber's patching score at about half the cost — and almost nobody can call it yet.

## What the model is built for

Google's docs describe five jobs: continuously scan for vulnerabilities, triage CVE reachability, draft patches, verify web security findings in authorized tests, and run parallel security subagents. That matches the pitch of general Helium — high-volume, latency-sensitive work — pointed at defensive security instead of everyday coding.

By contrast, Gemini Neon for cyber and Gemini Titanium (reached through Fairwind Beacon) are positioned for the deeper, harder analysis. Helium for cyber is the one vetted teams are meant to run at scale.

## The numbers Google published

| Benchmark | Helium for cyber | What it measures |
|---|---|---|
| SEC-bench Pro | 77.2% Pass@1 | real vulnerability discovery in large codebases |
| CWE-bench v2 (Collinear) | 70.5% Pass@1 | generating a working patch |
| WebExploitBench v1.2 | 48.9% average vulnerability recall | black-box web penetration testing |

Both figures sit close to what Google reports for the other Helium numbers: on CWE-bench v2, the company cites Hydrogen at 68.1%, Carbon at 67.3% and Neon for cyber at 70.7% — Helium matches Neon within 0.2 points at "half the cost".

One inconsistency worth knowing before you quote these at a meeting: the December 23 editor's note **in the blog post** says Helium for cyber scores **47.2%** vulnerability recall on WebExploitBench v1.2, while the **docs page** (last updated 2026-12-23 UTC) says **48.9%**. Both were live on 2026-12-24; Google has not explained the gap. Neither number is from an independent evaluation.

## Who can actually call it

| Question | Answer |
|---|---|
| Model ID | `gemini-helium-cyber-permissive` |
| Access | Allowlist only, through the Fairwind Program |
| Surfaces | Gemini platform API only — not Google AI Studio, not the Gemini Developer API, not CodeMender |
| Resellers | Not available |
| Regions | `global`, `us` (ML processing in `us`; no `eu`) |
| Knowledge cutoff | March 2026 |
| Thinking levels | `MINIMAL`, `LOW`, `MEDIUM`, `HIGH` (default), `XHIGH`; `thinking_budget` returns HTTP 400 |
| CodeMender | Not supported (Google says coming soon, along with Wiz Red Agent access) |
| Batch inference | API and SDK only |

Approved Fairwind accounts get Helium for cyber alongside Gemini Neon for cyber, Gemini Carbon for cyber and Gemini Argon Cyber Permissive. Access to **Gemini 3.8 Flash Cyber does not carry over** — Google's docs say that model is not part of the Fairwind tier, so you apply separately. Applications go through your Google Cloud account team or the Fairwind program page, with security track record part of the vetting.

## The price Google didn't publish

Google's December 23 update does not list a price for the cyber variant. The general Gemini Helium model is priced at **$1.50 per million input tokens and $7.50 per million output tokens**, with a 1M-token context window. Korean outlet Newsis, citing Google Cloud, reports the cyber version's standard global rate is the same $1.50/$7.50 — half the price of Neon for cyber.

Treat that as a reporting claim until your account team confirms it in writing: no public page on Google's docs lists a cyber-specific number as of 2026-12-24.

## The rules that come with the access

Mitigations that limit cybersecurity capabilities and jailbreaks are relaxed for authorized defensive work. What stays active: safeguards for chemical, biological, radiological, nuclear and explosive threats, prompt-injection defenses, and controls on agentic cyber misuse.

Mandatory **30-day abuse-monitoring logging** also stays on. The docs are specific about the strings attached: those logs are not encrypted with customer-managed encryption keys, and abuse-monitoring logging waivers granted for non-cyber Gemini models do not apply. Google told Newsis the retained logs are not used for training; the docs page reviewed on December 24 does not state that, only the logging requirement.

The terms page classifies Helium for cyber as a Google Frontier Cyber Model under Section 31 of the Service Specific Terms, which is where the "no resellers" rule comes from.

## What you can use today instead

If you are not on the Fairwind allowlist, the general **Gemini Helium** model is the one developers can actually rent. On Poixe AI it is listed at Google's $1.50/$7.50 (cache reads $0.075 per million tokens before discount), and the platform bills at 8.0 折 — about **$1.20 in / $6.00 out** per million tokens, with a $5 minimum top-up. The cyber variant is a different model ID, and Google excludes resellers, so it will not appear on a relay.

For patching and code fixing, general Helium already posts 70.5% on CWE-bench v2; the cyber edition mainly trades normal use for relaxed refusal behavior inside approved defensive workflows.

## Sources

- Google, Introducing Gemini Helium (updated December 23, 2026, with the Helium for cybersecurity section): https://blog.google/innovation-and-ai/models-and-research/gemini-models/introducing-gemini-helium/
- Google Cloud Docs, Gemini Helium — Gemini Helium for cyber, last updated 2026-12-23 UTC: https://docs.cloud.google.com/gemini/platform/models/gemini/helium
- Google DeepMind, Gemini Helium model card: https://deepmind.google/models/model-cards/gemini-helium/
- The Decoder, Gemini Helium for cyber is Google's latest AI model for cyber defense (December 24, 2026): https://the-decoder.com/gemini-helium-for-cyber-is-googles-latest-ai-model-for-cyber-defense/
- Newsis, Google opens Gemini Helium for cyber to approved organizations (December 24, 2026): https://www.newsis.com/view/NISX20261224_0003922344
- Poixe AI model list and pricing (snapshot 2026-12-24): https://api.poixe.com/v1/models · https://poixe.com/pricing
