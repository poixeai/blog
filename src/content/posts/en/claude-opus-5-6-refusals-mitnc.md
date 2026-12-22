---
title: "Claude Opus 5.6 Refusals, the #DeClaude Backlash and MITNC: Handling stop_reason=refusal on the API (December 2026)"
pubDatetime: 2026-12-22T12:25:00Z
modDatetime: 2026-12-22T12:25:00Z
description: "Opus 5.6 shipped on December 21 with classifiers for biology, cryptography and number theory, LLM pretraining and cybersecurity; blocked requests get rerouted to Opus 5.5 or Sonnet 5.5. Here is what Anthropic blocks, what users hit, the MITNC-1.0 license 12,719 repos adopted, and how stop_reason=refusal plus fallbacks actually work in the API."
tags: [claude-opus-5-6, anthropic, ai-safety, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-refusals-mitnc-cover.png"
---

![the-shop/mitnc repository page: MIT + NO CLAUDE License (MITNC-1.0), 21.1k stars](../../../assets/images/blog/claude-refusals-mitnc-cover.png)

*The the-shop/mitnc repository on GitHub (screenshot, December 22, 2026): the license is literally called "MIT + NO CLAUDE", created December 19, showing 21.1k stars and 568 forks.*

Anthropic did two things this week: on December 18 it announced it would block LLM pretraining research starting with its next Opus model, and on December 21 it shipped Claude Opus 5.6 and Sonnet 5.6 with those classifiers live. Hacker News has not calmed down since — a thread about a family-tree search getting blocked (537 points), one about cancelling a Max subscription (488 points), one asking where people moved to from Claude Code (465 points) — and a license that excludes Anthropic has spread to 12.7k repositories.

This post skips the argument. It covers what Anthropic blocks, what users ran into, and what API callers have to handle.

## Timeline

| Date (2026) | What happened |
| --- | --- |
| 12-18 | Anthropic publishes "Expanding our safeguards on AI research": from the next Opus on, research on pretraining data, tokenizers, architectures, optimizers and scaling is blocked |
| 12-19 | Co-founder Sam McCandlish explains the decision on X; the MITNC-1.0 license repo appears on GitHub |
| 12-21 | Opus 5.6 and Sonnet 5.6 launch with classifiers for four domains |
| 12-22 | Three related threads sit on the HN front page; the family-tree thread reaches 537 points and 83 comments |

## What the classifiers block

The launch post splits safeguards into five areas. The first four redirect to an earlier model; the last one blocks images inside the apps without a fallback.

| Area | What triggers it (per Anthropic) | Opus 5.6 falls back to | Sonnet 5.6 falls back to |
| --- | --- | --- | --- |
| Biology | High-risk biology work; Anthropic says Opus 5.6 meets its RSP CB-2 threshold without safeguards | Opus 5 | Sonnet 5.5 (first Sonnet with biology safeguards) |
| Cryptography and advanced math | "Most research" on cryptography, number theory, complexity theory and quantum algorithms, plus some algebraic geometry and combinatorics | Opus 5.5 | Sonnet 5.5 |
| LLM pretraining | Pretraining data, tokenizers, architectures, optimizers, scaling; Anthropic estimates under 0.1% of sessions | Opus 5.5 | No such classifier |
| Cybersecurity | Same classifiers as 5.5; false positives on the Defense Access tier cut by at least 60% | Apply via Cyber Verification Program | Same |
| Harmful images | Image classifier inside the apps | Blocked, no fallback | Same |

Anthropic says the pretraining classifier is not meant to block everyday coding, traditional ML research, fine-tuning, AI safety work unrelated to pretraining, or RL and kernels for standard accelerators. Sonnet 5.6 does not carry that classifier at all. The general release of Opus 5.6 was also held back to strengthen these protections, and Anthropic admits the current setup is conservative: "We would rather start too strict."

## What users hit

The thread that traveled furthest: someone ran a gist verbatim against Opus 5.6 for family-tree research and got "Opus 5.6's safeguards stopped the response above". 537 points, 83 comments; one commenter reported being blocked five times in five hours, another said it started on 5.5.

Other reactions on HN: 5.6 performs much like 5.5 "but with more blockers"; a user cancelled their Max subscription; a 233-comment thread discusses where to move from Claude Code.

Sam McCandlish's explainer (posted 02:49 UTC on December 19, checked December 22): 18,589 likes, 31.3M views, 24.0k bookmarks, 12,753 replies, 10,465 quote posts. He wrote: "I don't take this decision lightly, and I know it won't be popular. Some legitimate research will be blocked, and sometimes unrelated work, too."

Anthropic's December 21 launch post acknowledges "we have received criticism for this decision" and notes its own limits: the next major internal pretraining run was delayed by at least six weeks, and new models go through an internal deployment-delay pilot.

## MITNC: a license that names Anthropic

The the-shop/mitnc repo, created December 19, is the other kind of reply: MITNC-1.0, an MIT-style license that grants rights to everyone except Anthropic and its affiliates — crawlers, training and evaluation pipelines, internal research models — and reserves text and data mining rights.

| Metric | Number (checked December 22, 2026) |
| --- | --- |
| GitHub repo | 21,079 stars, 568 forks, created 2026-12-19 13:24 UTC |
| mitncpulse.dev tracker | 12,719 repositories, 2,749 users and organizations |
| Where it came from | 47.8% migrated from MIT, 39.8% had no root license, 4.2% from Apache-2.0, 2.2% born MITNC |

Caveats: it is source-available, not an OSI-approved open source license (OSD §5 forbids discrimination against persons or groups), the SPDX identifier is `LicenseRef-MITNC-1.0`, and GitHub lists it as Other. HN commenters also noted the count is inflated by bulk edits — two accounts changed more than 300 repos each, and some repos are just a README and a LICENSE with no code.

Simon Willison put it bluntly: Anthropic frames this as safety, but "it's hard not to see this as them pulling up the ladder behind them."

## The model itself, briefly

Willison's hands-on tests are worth reading: Opus 5.6 turning SFO airport into a stomping mech, "Make the most AI-slop video you possibly can" (it cranked for 50 minutes), and a pelican on a bicycle at all five effort levels. At one point he caught it rendering audio as an image so it could use vision to judge loudness. His take: Sonnet 5.6, now the default on claude.ai's free plan, is likely the strongest free model available.

## Three things for API callers

**1. A refusal is not an error code.** The HTTP status is still 200; `stop_reason` is `refusal` and `stop_details` carries `type`, `category` and `explanation` (the last two can be null). `content` can be empty or cut off partway. Error handlers and automatic retries never see it.

```json
{
  "id": "msg_01XFDUDYJgAACzvnptvVoYEL",
  "type": "message",
  "role": "assistant",
  "model": "claude-opus-5-5",
  "content": [],
  "stop_reason": "refusal",
  "stop_details": {
    "type": "refusal",
    "category": "cyber",
    "explanation": "This request was declined because it could enable cyber harm."
  },
  "usage": { "input_tokens": 412, "output_tokens": 0 }
}
```

In streaming responses a refusal can arrive after text is already on screen, so check `stop_reason` on every event. When `category` is `reasoning_extraction`, the docs say to change the prompt, not the model.

![Claude docs page "Refusals and fallback": A refusal has stop_reason set to refusal](../../../assets/images/blog/claude-refusals-fallback-docs.png)

*The Refusals and fallback page in the Claude docs (screenshot, December 22, 2026).*

**2. There are three ways to fall back.**

| Approach | Use it when | Trade-off |
| --- | --- | --- |
| Server-side fallback | You want the API to retry inside one request | Beta: send `anthropic-beta: server-side-fallback-2026-07-01` and set `fallbacks` to `"default"` or up to 3 permitted models; Messages API and Anthropic-managed platforms only |
| Client-side fallback | You use an SDK and want one setting | Beta too; each retry is another request |
| Your own retry | You need custom logic | You write it; fallback credit offsets a second cache write |

Server-side fallback also uses sticky routing: for about an hour, later requests in the same conversation go straight to the fallback model.

**3. Billing and rate limits.** A refused request counts against rate limits whether or not it is billed; a refusal partway through is billed. On your own retries, a retry "pays the full price of writing the fallback model's cache."

The docs' best practices are worth copying: count refusals separately from error rates, cover every request path (retry handlers, background workers, subagents, model calls inside tools), and set fallback on each request rather than through a shared flag or cached setting.

## Poixe status

As of December 22, `https://api.poixe.com/v1/models` lists 188 model IDs, including `claude-opus-5-6` and `claude-sonnet-5-6`. With the 0.8 multiplier on `claude/default` in `price_v2`:

| Model ID | Official price (input/output per million tokens) | Poixe discounted | Cache read, discounted |
| --- | --- | --- | --- |
| claude-opus-5-6 | $4 / $20 | $3.20 / $16 | $0.16 |
| claude-sonnet-5-6 | $2 / $10 | $1.60 / $8 | $0.08 |

The `fallbacks` field is a beta on the native Claude API; Anthropic lists only the Claude API and Anthropic-managed Google Cloud as beta platforms. We have not verified whether an intermediary gateway passes that beta field through, so do not assume it does. The safe pattern is to check `stop_reason == "refusal"` on the client, resend once with a different `model`, and log the event.

## Sources

- [Anthropic — Introducing Claude Opus 5.6 and Claude Sonnet 5.6](https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6) (December 21, 2026; Safeguards section)
- [Anthropic — Expanding our safeguards on AI research](https://www.anthropic.com/news/expanding-safeguards-ai-research) (December 18, 2026)
- [Sam McCandlish on X](https://x.com/Sam_McCandlish/status/2134118897267728668) (02:49 UTC, December 19, 2026; checked December 22 with 18,589 likes and 31.3M views)
- Claude docs: [Refusals and fallback](https://platform.claude.com/docs/en/build-with-claude/refusals-and-fallback), [Server-side fallback](https://platform.claude.com/docs/en/build-with-claude/refusals-and-fallback/server-side-fallback), [Fallback models](https://platform.claude.com/docs/en/build-with-claude/refusals-and-fallback/reference/fallback-models) (read December 22, 2026)
- [the-shop/mitnc](https://github.com/the-shop/mitnc) (GitHub API, December 22, 2026: 21,079 stars, 568 forks, created 2026-12-19 13:24 UTC)
- [MITNC Pulse](https://mitncpulse.dev/) (checked December 22, 2026: 12,719 repositories, 2,749 users and organizations)
- Hacker News: [Family-tree research blocked](https://news.ycombinator.com/item?id=51000903) (537 points / 83 comments), [MITNC adopted by 7,500 repos](https://news.ycombinator.com/item?id=50986383) (149 / 100), [Cancelling a Max subscription](https://news.ycombinator.com/item?id=51002983) (488 / 127), [Where did you move to from Claude Code](https://news.ycombinator.com/item?id=51002896) (465 / 233); scores and comment counts read from the HN API on December 22, 2026
- [Simon Willison — Claude 5.6 Sonnet and Opus, provided Anthropic will let them work for you](https://simonwillison.net/2026/Dec/21/claude-5-6/) (December 21, 2026)
- Poixe checks (December 22, 2026): `GET https://api.poixe.com/v1/models` returns 188 IDs; `price_v2` has `claude/default/claude-opus-5-6` at 4/0.2/20 and `claude/default/claude-sonnet-5-6` at 2/0.1/10, both with level_config 0.8
