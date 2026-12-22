---
title: "Micro1 buys OpenHands for over $100 million: 96k stars, 60M downloads, and free credits for devs who share their agent data (December 2026)"
pubDatetime: 2026-12-22T04:20:00Z
modDatetime: 2026-12-22T04:20:00Z
description: "Micro1, a training-data company, agreed to acquire OpenHands for more than $100 million in a mostly-stock deal reported at an $8B valuation for micro1. Graham Neubig becomes VP of Research, Robert Brennan will merge OpenHands with Cortex — and the first growth lever is free product credits for developers who contribute agent data."
tags: [openhands, micro1, acquisition, coding-agent, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/openhands-micro1-acquisition-cover.jpg"
---

![Official announcement card from micro1: micro1 acquires OpenHands](../../../assets/images/blog/openhands-micro1-acquisition-cover.jpg)

*micro1's announcement card, 21 December 2026.*

OpenHands, the open-source coding agent that began in 2024 and grew into a platform for running swarms of agents, is being acquired by **micro1** — a company that sells human-made training data, not developer tools. The deal is valued at **more than $100 million including retention packages**, according to micro1's own announcement on 21 December 2026.

That combination is the story. A coding agent is now worth nine figures to a data company because the most useful training data for the next generation of models is not scraped text — it is **records of agents doing real work**.

## What was announced

| Item | Detail |
|---|---|
| Buyer | micro1 (training data, Realm platform, Cortex evaluation) |
| Target | OpenHands (open-source agent, MIT licensed) |
| Price | More than $100M, including retention packages |
| Structure | Mainly stock; Business Insider reports the stock issued values micro1 at $8B |
| People | Robert Brennan (CEO) and Graham Neubig (co-founder, CMU professor) join, plus ~25 staff |
| Roles | Neubig becomes VP of Research; Brennan leads merging OpenHands and Cortex |
| Scale | 95,000+ GitHub stars and 60M+ downloads at announcement |

Business Insider, which broke the deal, puts OpenHands at 28 full-time employees and notes that a third co-founder, Xingyao Wang, had already left. OpenHands had raised roughly **$23.4 million** (Madrona, Fujitsu Ventures, Hugging Face co-founder Thom Wolf among the investors), and micro1 was **one of OpenHands' largest customers** before the acquisition. Micro1's last funding round valued it at $4 billion, per SignalDesk — meaning the stock it is paying with has been the appreciating part of this trade.

On 22 December the GitHub repository still resolves at `OpenHands/OpenHands` (the old `All-Hands-AI` org redirects), shows 96,061 stars and 12,931 forks, and shipped v1.58.0 the same morning. Nothing has been archived.

![The OpenHands GitHub repository on 22 December 2026: 96.1k stars, 12.9k forks, MIT licence, v1.58.0](../../../assets/images/blog/openhands-micro1-acquisition-2.png)

*The OpenHands repository on 22 December 2026 — still MIT, still shipping.*

## Why a data company bought a coding agent

Micro1's blog post says it plainly: agents finishing real tasks in production are how you see "how models perform outside of controlled environments", and that data is what builds realistic training environments and evaluations. It was already buying that view as a customer; now it owns the harness.

The enterprise pitch is a loop: run OpenHands in the customer's environment, score the runs with micro1's **Cortex**, feed the results back to improve the agent. The company calls the human-data market a "$1 trillion a year" opportunity. A coding agent that executes thousands of multi-step tasks a day is a very efficient way to watch models fail — and failures are the expensive part of the dataset.

## The line to read twice: free credits for "contributed" data

The announcement ends with an offer to current users:

> "We're adding free product credits for developers who want to build with open source agents and contribute data that helps train the next generation of models."

Business Insider's reporting is more specific: developers can use OpenHands free or at a subsidised price **if they allow micro1 to pass their coding interactions to AI model developers** for training. Micro1 says details are coming "soon", and that the product experience for existing users does not change.

That is a familiar trade — the same shape as ChatGPT's data-sharing free tokens or Gemini's free-tier terms — but with a sharper edge. Coding sessions contain your repository names, your error messages, your stack traces, sometimes your keys if you were careless. A free tier that is paid for with "coding interactions" is worth reading the telemetry settings for before you opt in.

## What to do about it

If you use OpenHands on code you don't own, or under a client NDA, three habits cover most of the risk:

1. **Check what leaves the machine.** Self-hosted OpenHands talks to whichever model endpoint you configure; if the endpoint is your own key, the interaction log is between you and that provider.
2. **Keep model traffic on a provider with explicit retention terms.** A relay such as [Poixe AI](https://poixe.com/docs) gives you one key for 186 IDs (checked 22 December 2026) and a single place to audit; the point is that *you* pick the endpoint, not the agent vendor.
3. **Read the credit terms before taking the free tier.** "Free credits" in this deal is explicitly tied to data contribution; a paid seat or your own API key is the version with no strings.

Our [OpenHands custom model guide](https://poixeai.github.io/blog/posts/en/openhands-custom-model/) walks through pointing a local OpenHands install at an OpenAI-compatible endpoint. If micro1's free tier wants your logs, the alternative is about four lines of config.

## Sources

- [micro1 acquires OpenHands](https://www.micro1.ai/blog/micro1-acquires-openhands) — micro1 blog, 21 December 2026
- [AI data lab Micro1 is buying the startup OpenHands for over $100 million](https://www.businessinsider.com/micro1-buys-coding-company-openhands-for-100-million-2026-12) — Business Insider, 21 December 2026
- [Micro1 Acquires AI Agent Startup OpenHands for Over $100 Million](https://signaldesk.news/micro1-acquires-ai-agent-startup-openhands-for-100m) — SignalDesk
- [OpenHands/OpenHands](https://github.com/OpenHands/OpenHands) — stars, forks, licence and v1.58.0 checked 22 December 2026
- [OpenHands Raises $18.8M Series A](https://www.vcaonline.com/news/2025111804/openhands-raises-18-8m-series-a-to-bring-open-source-cloud-coding-agents-to-enterprises/) — prior funding context
