---
title: "Thinking Machines opens Inkling Interaction: a full-duplex model that keeps talking while its forks run tools"
pubDatetime: 2026-12-17T21:25:00Z
modDatetime: 2026-12-17T21:25:00Z
description: "Inkling Interaction (December 17, 2026) is a 410B/11.6B-active full-duplex model that listens, watches and speaks while forked branches call tools. Playground open in the US, API still a waitlist."
tags: [thinking-machines, inkling, real-time, voice]
draft: false
ogImage: "../../../assets/images/blog/inkling-interaction-cover.jpg"
---

![Inkling Interaction cover from Thinking Machines](../../../assets/images/blog/inkling-interaction-cover.jpg)

*Thinking Machines' cover image for Inkling Interaction, published December 17, 2026.*

Thinking Machines Lab opened **Inkling Interaction** to public testing on December 17, 2026. It is a full-duplex model: it keeps listening, watching and speaking at the same time, and — the part that separates it from a voice-mode chatbot — it spawns short-lived forks of itself to call tools or run longer background sessions while the main conversation never pauses.

## What is actually open today

For now the playground is a preview, and a US-only one. Access requires 18+, a verified payment method (a hold may appear on the card, but the service is free), and any Tinker account works. You get up to 15 sessions a day, each up to 6 minutes, with voice, camera and the full tool set; some features are missing on mobile. Artifacts you build last only for the session and cannot be exported. Pages you generate are single HTML files whose links do not leave the page. Proactive MCP tool access is reserved for the API, not the playground. The session data is recorded and may be reviewed for trust and safety, and the company says playground sessions are not used to train its models.

The **Interaction API** is a preview for a small group of design partners. A waitlist is open, and Thinking Machines says it will widen access in stages — partners and enterprise first, everyone else "in the coming months." The API is more flexible than the demo: your own tools, your own system prompt, your own backend model, longer sessions and higher video frame rates.

## Inside the model

Inkling Interaction belongs to the Inkling 2 family, with roughly **410B total and 11.6B active parameters**. Vision is tokenized by a Perception Encoder; audio skips the encoder entirely via dMel, and the audio token rate was halved from 20Hz to 10Hz — two tokens per 200ms frame in each direction instead of four. That cuts the sequence the model has to carry and, the company says, buys about 1.5× more audio training inside the same token budget with negligible quality loss.

Full-duplex pretraining data grew 4× to **400B tokens**, with multi-speaker recordings split into two clean channels: what the model hears and what it learns to say. A 500B-token long-context mid-training stage followed, covering video conversation, STEM, agentic and multilingual data. Then there is the detail I like most: Thinking Machines built separate scaling laws for real-time intelligence and for interactivity, splitting the loss into "what the model says" and "when it says it," because a factually correct answer can still be temporally wrong.

## The fork trick

The serving design is the interesting part. At any micro-turn the model can fork a short-lived branch from the main stream. The fork is a new branch of the same radix tree, taken by reference, so the conversation so far is not copied or re-read. The main stream spends one token to start the fork; the branch writes the tool call or kicks off a longer backend session; when the result arrives it merges back into the main stream. The model keeps listening and speaking the whole time.

That turns it into what Thinking Machines calls a "real-time harness": it can start, steer and coordinate several short and long-horizon sessions at once. To keep long sessions alive, the system compacts context asynchronously — history goes to a separate model for compaction while the session continues, and a replacement session catches up on the frames that arrived in the meantime. The team also contributed fork support to SGLang (PRs 55134 and 55135), plus speculative decoding for non-audio tokens and a one-step distilled flow-matching head to cut per-frame latency.

## The numbers, with the usual caveat

These are the company's own tables, with independent Artificial Analysis scores where noted. Standalone means no backend model; "+ Inkling 2" means delegating to an in-house Inkling 2 at medium reasoning effort.

| Benchmark | Inkling standalone / + backend | GPT-Live-1 + Astra | Gemini 4 Live (high) | Gemini 3.8 Live | Grok Voice 3 | GPT-Realtime-2.1 |
|---|---|---|---|---|---|---|
| AA Speech-to-Speech Index | 86.9 / **87.4** | 83.6 | 86.6 | 76.0 / 79.1 | 85.5 | 73.4 |
| τ-Voice 2.0 (voice agents with tools) | 78.9 / **88.4** | 80.4 | 79.3 | 35.6 / 65.1 | 66.9 | 35.8 |
| τ-Banking | 12.4 / **34.0** | 32.0 | – | 5.2 / 24.7 | 13.4 | 7.2 |
| Big Bench Audio | 97.7 / **99.1** | 90.1 | 98.3 | 91.7 / 97.7 | 98.5 | 95.8 |
| ProactiveQA | **52.3** / – | N/A | 49.8 | 46.1 / 42.5 | N/A | 44.7 |
| InteractionBench | **48.9** / – | – | 31.3 | – | – | – |

It also starts answering in about half a second on clear questions from Big Bench Audio, according to Artificial Analysis measurements, and had the shortest delay of any model Thinking Machines tested for live speech-to-English translation on mTEDx — slightly behind Gemini 4 Live Translate on quality, ahead on delay.

## Where it still fails

Thinking Machines is unusually direct about four limits. Tool-call timing: it often waits until you finish speaking even when your intent is already clear, "Find me a ramen place near the office… with vegetarian options" included — the post says RL currently leans toward waiting because unnecessary calls cost inference. Complex tool chains: in standalone mode it can lose track of dependencies across dozens of dependent calls; those workflows work better with a backend model. Frame rate: the playground runs at 1 FPS, so fast motion can slip between frames (the API supports higher rates). And text: when words are only roughly legible it may hallucinate them rather than say it cannot read them, especially standalone.

Safety is the other caveat worth noting: it uses a fixed set of reference voices and is not designed to impersonate anyone; the camera is off by default; it is not HIPAA compliant.

## What it means if you build with APIs

The Interaction API is not open yet, and **Inkling Interaction is not in Poixe AI's model catalog** — we checked `/v1/models` on December 18, 2026, and it returns 185 models with no Inkling entry. If you are shipping real-time voice today, the realistic path is still the mainstream realtime APIs; if you want to experiment with the fork-based harness idea right now, the free US playground is where it lives.

The broader point is that "full duplex" stopped being a speech feature and became an architecture property: listening, speaking and tool use decoded in parallel instead of taking turns. The pricing question for that architecture — how many forked tokens a single companion call costs — has not been answered, because the API is not publicly priced.

## Sources

- https://thinkingmachines.ai/news/inkling-interaction/ (published 2026-12-17, checked 2026-12-18)
- https://thinkingmachines.ai/news/inkling-2-small/
- https://api.poixe.com/v1/models (185 models, checked 2026-12-18)
- https://poixe.com/pricing
