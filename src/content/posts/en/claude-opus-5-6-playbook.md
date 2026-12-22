---
title: "How to get the most out of Claude Opus 5.6: Anthropic's own playbook, six rules, and the API settings that matter (December 2026)"
pubDatetime: 2026-12-22T20:10:00Z
modDatetime: 2026-12-22T20:10:00Z
description: "Anthropic's Opus 5.6 playbook (published 21 December 2026) says Opus 5.6 checks its own work more and is far better at drawings, 3D and mouse control: 144 of 144 jigsaw pieces against 24 for 5.5, and a Python-Markdown slowdown found in 5 of 5 runs against 2 of 5. The six prompting rules, the CLAUDE.md review cap, and the six API settings Anthropic calls out."
tags: [claude-opus-5-6, prompting, claude-code, workflow, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-opus-5-6-playbook-cover.jpg"
---

![Opus 5.5 versus Opus 5.6 3D dinosaur render from Anthropic's playbook](../../../assets/images/blog/claude-opus-5-6-playbook-cover.jpg)

*Anthropic's comparison from its Opus 5.6 playbook: the same short-video prompt, Opus 5.5 on the left, Opus 5.6 on the right. Caption: "Visuals made by Claude using 3D software."*

**Anthropic published a playbook for Claude Opus 5.6 on 21 December** — the same day the model launched — and it is far more specific than a launch post. It runs the same prompt on Opus 5.5 and Opus 5.6 side by side, reports the pass rates, and then tells users to *stop* doing things: add fewer steps, send fewer reviews, test less. If you are deciding whether Opus 5.6 is worth the price bump on your own tasks, the numbers below are the ones Anthropic put its name on.

## What the head-to-head runs actually showed

| Task | Opus 5.6 | Opus 5.5 |
|---|---|---|
| 144-piece on-screen jigsaw, mouse only | 5 of 5 finished, up to 900 actions | 0 of 5 (action limit) |
| Real repair drawings, 31 quantities checked | 31/31, five times in five runs | missed a cornice height (read 15 ft for 25) |
| Python-Markdown perf fix, medium effort | found the main slowdown 5/5; 0.03 s to convert the test paragraph | 2/5; 3.96 s |
| Chess engine, one hour each, played head to head | won 98 of 100 games | — |
| Circuit board rework after a 12→22 mm hole change | 70/70 checks in 3/5 runs, 4/5 after one review round | 0/5 in both rounds |

![Opus 5.5 versus Opus 5.6 jigsaw comparison, 24/144 pieces against 144/144](../../../assets/images/blog/claude-opus-5-6-playbook-2.jpg)

*The jigsaw demo from the playbook: Opus 5.5 stopped at 24 of 144 pieces; Opus 5.6 finished 144 of 144.*

These are Anthropic's own runs, not a third-party benchmark, and the company also warns that Opus 5.6 does more self-checking, so some tasks take longer than they did on Opus 5.5. The playbook is mostly about managing that.

## Six rules worth copying

**1. Give the full problem, plus a way to check.** The chess-engine prompt was one line: rules in `RULES.md`, one hour, scored on what is in the workspace. Opus 5.6 built a basic engine and then trained a small neural network against itself to judge positions — without being asked. The lesson: describe the outcome and the score, not the steps.

**2. Attach the drawing or screenshot.** This is the first thing Anthropic suggests trying. The repair-bid prompt loaded 12 National Park Service drawings and asked for a single interactive page with a 3D model, a bid worksheet and a list of what in the drawings does not match. Asking "what doesn't match" is offered as a general trick for any multi-source task.

**3. Plan on a follow-up prompt.** The best outputs came from a second, specific message — "make every crop look good enough to eat", "give each part of the season its own light" — not from "improve it". If a quick-and-dirty first pass is fine, say so up front.

**4. Cap the self-review in CLAUDE.md.** Anthropic's suggested block:

```
Run the tests for what you changed, once. Run the full suite once at the end.
Don't benchmark, compare old and new, or re-run passing tests unless I ask.
Do what I asked. If you notice other work worth doing, list it at the end and leave it alone.
For a bug that's hard to reproduce, or a risky change like a migration, check as much as you need to.
```

Line three is the one that stops Opus 5.6 wandering. "Aim for about 60 minutes" also sped up long tasks, and `/doctor prompt-audit` in current Claude Code finds stale writing rules ("sacrifice grammar" is called out as one that hurts 5.6's output).

**5. Let screen tasks run, and spell out the controls.** Opus 5.6 spent almost six minutes planning the jigsaw before placing a piece. For computer use, describe every input in the prompt — scroll, drag, click — or you pay for the exploration in screenshots.

**6. Start at medium effort and reset expectations.** Effort levels do not map across models: whatever you settled on with Opus 5.5 should be retested. Use `low` on tasks you will read and check yourself.

## The API settings Anthropic flags

For anyone calling the model outside Claude Code:

- **`max_tokens` 128,000 and stream it** for agentic coding — thinking counts toward the limit even when you cannot see it, and a low cap cuts long turns short.
- **Reserve compaction budget:** at least 16,000 tokens, or 64,000 at `xhigh` / `max` effort, because Opus 5.6 writes longer summaries than 5.5.
- **1-hour cache** is worth testing if your agent pauses over five minutes for commands or tests; cache writes cost more, so compare on your own runs.
- **Thinking summaries arrive once per block, not streamed.** For progress UI, use the `thinking-token-count-2026-05-13` beta header.
- **Do not modify earlier messages, tools or the system prompt** when you send thinking back — Opus 5.6 validates it and returns a 400.
- **Check `stop_reason` before parsing structured output:** `schema_enforcement_failed` means the JSON may be incomplete and the request should be resent.

## Which Claude to reach for

| Task | Start with |
|---|---|
| Drawings, screenshots, 3D, mouse control | Opus 5.6 |
| Open problems with a score to beat | Opus 5.6 |
| Everyday features and bug fixes | Opus 5.6 at medium, review capped |
| Fast back-and-forth you read yourself | Opus 5.6 or Sonnet 5.6 at low effort |
| Leading a large agent team, days unattended | Fable 5.2 |
| A prompt that already works on Opus 5.5 | Run both and compare time and cost |

Opus 5.6 and Sonnet 5.6 are both on Poixe AI as `claude-opus-5-6` and `claude-sonnet-5-6`, with the platform's 8.0 折 pricing: $3.20/$16 and $1.60/$8 per million input/output tokens, $0.16/$0.08 cache reads (list price $4/$20 and $2/$10; model list checked 22 December 2026, 188 IDs). Nothing in the playbook depends on the vendor path — `max_tokens`, streaming and `stop_reason` behave the same on the Anthropic-compatible endpoint at `https://api.poixe.com`.

## Sources

- Anthropic, Getting the most out of Opus 5.6 (21 December 2026): https://claude.dev/blog/getting-the-most-out-of-opus-5-6/
- Anthropic, Claude Opus 5.6 and Claude Sonnet 5.6 launch post: https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6
- Claude Platform docs, What's new in Claude Opus 5.6: https://platform.claude.com/docs/en/models/opus-5-6/whats-new-opus-5-6
- Poixe AI model list, 188 IDs checked 22 December 2026: https://api.poixe.com/v1/models
- Poixe AI pricing: https://poixe.com/pricing
- Poixe docs, Anthropic Messages protocol: https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview
