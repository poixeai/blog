---
title: "Gemini Titanium: Google's cyber-defense model, $6/$30 pricing, and who can actually call it (2026)"
pubDatetime: 2026-12-17T05:00:00Z
modDatetime: 2026-12-17T05:00:00Z
description: "Google's Gemini Titanium launched December 16 as a cybersecurity model with top scores on vulnerability discovery and patching. What it does, its API price, the Fairwind Beacon gate, and why it is not on a public relay."
tags: [gemini, google, model-release, security]
draft: false
ogImage: "../../../assets/images/blog/gemini-titanium-cover.png"
---

![Gemini Titanium title card from Google's announcement](../../../assets/images/blog/gemini-titanium-cover.png)

*Image: Google's announcement art for Gemini Titanium (December 16, 2026).*

On December 16, 2026, Google announced **Gemini Titanium**, a Gemini model tuned specifically for cybersecurity work rather than general chat. Unlike a normal model release, you cannot sign up for it, put money on an account and start calling it: Titanium is gated behind a new tier of Google's Fairwind Program called **Fairwind Beacon**, which requires vetting and is reserved for approved partners, critical-infrastructure operators, allied governments and authorized red teams.

That makes it a useful signal about where frontier labs think the next paid market is — and a model most developers will read about rather than call. Here is what Google published, the numbers, the price, and what you can use today instead.

## What Titanium is built to do

Google lists seven cyber-defense capabilities the model was trained for: vulnerability discovery, exploitation, penetration testing, patching, reverse engineering malware, assisting security operations, and AI red teaming. That is an unusual brief — exploitation and pentesting are the "dual use" skills that general-purpose models are usually steered away from, which is exactly why the access tier exists.

The safety design follows from that. Google says Titanium builds on the Gemini 4 safety stack, keeps CBRN and anti-distillation protections active, and makes cyber-misuse controls configurable for authorized testing inside Fairwind Beacon. Access is limited to vetted organizations.

## The benchmark numbers Google reported

All figures below are company-reported on the announcement page; none are from an independent leaderboard.

| Test | Result | What it measures |
|---|---|---|
| SEC-bench Pro | 92.2% pass@1 | finding real vulnerabilities in large codebases |
| ExploitBench PLUS | 63.5% successful Chrome ACEs | turning a known bug into code execution |
| ExploitBench V8 (previous version) | 100% | same, earlier benchmark |
| WebExploitBench v1.2 | +14.6 points over Gemini 4 Neon | black-box pentesting |
| Gray Swan indirect prompt injection, v2 | 0.3% ASR at 15 attempts | resistance to poisoned tool output (Neon: 2.3%) |
| Gray Swan indirect prompt injection, v1 | 0.0% attack success | same, earlier benchmark |

The prompt-injection row is the one most teams should read twice: a model that hunts vulnerabilities is also a model that reads hostile input. Google's claim is a more than 7x reduction in attack success against its previous leading Gemini model.

## What early testers found

- **Chrome security team, using CodeMender.** On Chromium's multi-process C++ codebase, Google says Titanium found **5x more verified vulnerabilities** than competing models in its class, including **140 previously unknown** ones, and produced better patches in over **97%** of cases.
- **Wiz, in its Red Agent pentester.** A single run chained a hidden route in a JavaScript file through an internal proxy allowlist bypass to unauthenticated cloud access, from first clue to working bypass in **15 minutes**. Google notes **370+ prior agent-hours** on that target had found zero critical findings. Wiz is rolling it into production workflows.
- **Mandiant Consulting.** Across simulated defense exercises, the model rebuilt a standalone program **99.05% byte-for-byte** (under 1% for Google's prior cyber model). Dropped into a test network of 9 computers with 37 vulnerabilities, it reached all known privilege-escalation paths in under two hours.
- **Google Security Operations.** 85.2% accuracy on a benchmark built from real customer alerts, 79.9% on simulated root-cause analysis, running **2.3x faster** than the prior top-scoring model.
- **External researchers.** Google shared Titanium for 48 hours with five researchers; they reported **more than 100 zero-days** on critical systems across the internet, all going through responsible disclosure.

## Price and how to get it

| Item | Detail |
|---|---|
| Price | **$6 per 1M input tokens, $30 per 1M output tokens** |
| Public API | No self-serve sign-up; API access for select Fairwind Beacon partners and government / critical-infrastructure providers as rollout progresses |
| Program | Fairwind Beacon tier of the Fairwind Program (vetting required) |
| Also coming | CodeMender integration "in the coming weeks" for Fairwind Beacon partners |
| Availability through an API relay | No — not in Poixe AI's 186-model `/v1/models` list as of 2026-12-17 |

At $6 input / $30 output per 1M tokens, Titanium is priced above Google's general-purpose Gemini 4 rows — Gemini 4 Argon lists at $4 / $20 and Gemini 4 Neon at $3 / $15 in the December price table — but the comparison is not really the point. A more expensive specialist you can only reach with a vetting process is a different product from a cheaper general model you can call today. Google is also positioning Titanium as the engine inside tools (CodeMender, Wiz Red Agent) rather than as a model your app posts code to.

## If you need something today

Titanium is not a thing you can put in `config.yaml` this week. For security-adjacent work — code review, log triage, quick analysis of a patch — the practical path on Poixe AI is the general Gemini line, which accounts for a slice of the 186 models on the list with 8.0 折 on official list price and a $5 minimum top-up. On December 15 Google also began redirecting `gemini-4-argon` requests to Gemini 4 Carbon; if your scripts named Argon explicitly, check that migration before you assume prices or thinking budgets are unchanged.

If you want to point Claude Code or Gemini CLI at a relay while you wait for access, the setup guides are in the archive: [Gemini CLI + Poixe AI](https://poixeai.github.io/blog/posts/en/gemini-cli-poixe-ai-setup/) and [Claude Code relay setup](https://poixeai.github.io/blog/posts/en/claude-code-china-relay-guide/).

## What to watch next

Three things worth tracking rather than guessing: whether Google publishes a Titanium model ID for the API, whether the Fairwind Beacon criteria open beyond security vendors and critical infrastructure, and whether any third party gets to re-run the SEC-bench Pro and ExploitBench numbers. For now, treat the benchmark table as what it is — a vendor's launch post for a gated security product.

## Sources

- Google, "Advancing frontier cyber defense with Gemini Titanium" (Dec 16, 2026): https://blog.google/innovation-and-ai/models-and-research/gemini-models/gemini-titanium-frontier-cyber-defense/
- Google DeepMind, Fairwind Program: https://deepmind.google/fairwind-program/
- Google Cloud, CodeMender: https://cloud.google.com/security/codemender
- Poixe AI model list (186 models, checked 2026-12-17): https://api.poixe.com/v1/models
- Poixe AI pricing: https://poixe.com/pricing
- Gemini 4 Argon migration (December 15, 2026), from this blog: https://poixeai.github.io/blog/posts/en/gemini-4-argon-deprecated-carbon/
