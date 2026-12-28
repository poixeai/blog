---
title: "Claude Code on a legacy codebase: the past-bugs prompt from its creator, and what two real runs actually caught (2026)"
pubDatetime: 2026-12-28T01:15:00Z
modDatetime: 2026-12-28T01:15:00Z
description: "Boris Cherny's prompt tells Claude Code to walk a repo's whole history and add checks that would have stopped every past bug. Two people ran it: one went from 69% to 77%, the other put 60 real bugs back and got 32 → 36 (Codex) and 32 → 34 (Claude Code). The prompt, the scores and why 90% is out of reach."
tags: [claude-code, codex-cli, coding-agents, workflow, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-code-legacy-codebase-past-bugs-prompt-cover.png"
---

![Sulat news article, 28 December 2026: "Boris Cherny's prompt for old codebases", tested in Codex and Claude Code](../../../assets/images/blog/claude-code-legacy-codebase-past-bugs-prompt-cover.png)

*news.sulat.com/2026/12/28/cherny-past-bugs-prompt, captured 2026-12-28: JP Caparas ran the prompt on a 7-year-old budgeting app and scored the results on 120 real bugs.*

Using **Claude Code on a legacy codebase** is the case everyone asks about and nobody has clean numbers for. On December 26, 2026, Claude Code's creator Boris Cherny replied to a thread about big jobs worth handing to an agent with a prompt he calls "1b" — and it went viral because the ask is absurdly direct: read every bug the project ever had, and write the checks that would have stopped them.

## The prompt

```text
Look at every past bug and regression, and implement the ci checks that
would have prevented them. Prefer simple checks like using types and lint
rules where possible. Make sure your fixes are robust and won't quickly
regress as the codebase evolves. Hill climb until you find the guardrails
that would have prevented 90% of past breakages.
```

Cherny's own footnote in the same post is the honest part: "Claude struggles to hit 90% but on the Claude Code codebase it hit like 30-40% pretty easily after working overnight." So the target is a hill to climb toward, not a result to expect.

## First reported run: 69% → 77%

Product designer Vivian Cromwell (ex-Google) ran it that night on a project that already had a test for every fix and reported back: coverage of past bugs went from **69% to 77%**, with **18 new checks**. One of the new checks caught a mistake in another new check before either was merged — which is roughly what you want a guardrail to do.

## An independent test on a 7-year-old app

On December 28, Sulat's JP Caparas published a controlled version of the experiment. Target: Actual Budget, an open-source budgeting app whose public history starts in 2019, with **5,600+ commits and 2,200+ code files** — already strict-typed in much of the code, already carrying 13 custom lint rules and a large test suite. The clock was frozen at **31 October 2026**, and GitHub was blocked so neither agent could read the November–December fixes.

| | Codex (GPT-6.3 Astra) | Claude Code (Opus 5.6) |
|---|---|---|
| Runtime | 45 minutes | just over 3 hours |
| Files changed | 45 | 315 (about 230 only removed comments that switched strict types off) |
| What it built | tests for the shared core, calendar tests in New York and Auckland time | strict types everywhere, 8 new lint rules, property rules, a browser robot with 978 clicks |
| Self-reported score | 84 of 92 selected core regressions (91%), could not establish 90% repo-wide | 347 past bugs re-inserted, 55 caught (16%), "slightly flattering" |

The two headline numbers (91% vs 16%) are not comparable: Codex scored a hand-picked core set and counted tests that were already there; Claude scored bugs from all over the app and counted its own new checks. So the author built a neutral test: pick **60 old bugs at random, put each one back**, and run all three copies of the app.

| Copy of the app | Old bugs caught (of 60) |
|---|---|
| Original (no agent) | 32 |
| + Codex's checks | 36 |
| + Claude Code's checks | 34 |

Codex's four extra catches were all on target; Claude's two alarms fired on something else in the same code. And on **60 bugs fixed in November–December** — bugs neither agent had ever seen — no new check rang at all. That second result is the one to internalize: a check has to pass before it lands, so it stays quiet about a live bug unless the agent trips over it.

![Bar chart titled "How many bugs can a check catch?" — general checks about 40%, scripted browser tests about 20%, no sensible check about 30%, from Claude Code's estimate after reading 1,523 old bugs](../../../assets/images/blog/claude-code-legacy-codebase-past-bugs-prompt-2.png)

*Sulat's chart from the same test. Claude Code sorted 1,523 real bugs by what could have stopped them.*

## What was actually worth the tokens

Both agents found **live bugs nobody had reported**, which the project then fixed: blank Windows-style lines breaking bank imports (Codex), the same files failing on a whitespace-only line, report pages loading forever, a budget set to a 6- or 12-month average reporting done before saving, and a `%` in a filter matching everything (Claude Code). Five of six were fixed by the project between 3 and 16 December. One — a schedule starting on the wrong day in time zones behind UTC, found by Codex — was still there on 26 December.

There is also a cautionary tale about strict types. Turning them on surfaced about **3,500 errors at once**, so Claude filed them into an "old errors that can only shrink" list. Two of those filed lines were real bugs — a missing `await` in a delete path and a bank import that could turn a missing amount into 0.00. Both checks stayed green while the bugs sat in the pile.

## Why 90% is out of reach

Many bugs are valid code doing the wrong thing: a menu too narrow in Italian, a button showing the wrong word. Claude's own breakdown after reading 1,523 old bugs: about **40%** could be caught by general checks (types, rules, generated tests), about **20%** by a scripted browser test each, and about **30%** had no sensible automated check. That lines up with older research — a 2017 study found adding types would have caught **15%** of 400 real JavaScript bugs, and a 2018 study ran three bug-finders over 594 Java bugs and got **27** between them.

## How to run it without wasting a night

- Use it where it fits: **long history, thin tests**. A repo that already adds a test per fix has picked the cheap wins; that habit alone caught 32 of 60 old bugs before any agent arrived.
- **Read the live-bug list first.** It is worth more than the score.
- **Ask how the score was counted** — and put back the bugs yourself.
- **Split the diff.** Nobody reviews 315 changed files in one sitting.
- Add these lines from the Sulat write-up: hold back the last two months of fixes, make the agent show each check going red then green on a re-inserted bug, and report only bugs the existing checks miss.

If you drive this through **Poixe AI**, the plumbing is the same: Claude Code wants `ANTHROPIC_BASE_URL=https://api.poixe.com` (no `/v1` on the Anthropic endpoint) and a Poixe token; Codex CLI uses the OpenAI-compatible base `https://api.poixe.com/v1`. The catalog showed **188 model IDs on 2026-12-28**, billed at the platform's 8.0 折 rate with a $5 minimum top-up. At that rate Opus 5.6 is **$3.20 / $16** per million in/out (list $4 / $20), Sonnet 5.6 **$1.60 / $8**, and Codex's GPT-6.3 Astra **$6.40 / $32** (list $8 / $40) — a multi-hour run on Opus is a few million tokens, so budget accordingly. Long runs also eat a subscription's weekly limit: both agents in the test ran on subscriptions, and Cherny said he had been "hacking with a personal Ultra plan all week" without coming close.

## Sources

- [Boris Cherny on X, Dec 26, 2026 — the prompt (item 1b) and the 30–40% footnote](https://x.com/bcherny/status/2136639215517786301)
- [Sulat: Boris Cherny's prompt for old codebases — tested in Codex and Claude Code, 2026-12-28](https://news.sulat.com/2026/12/28/cherny-past-bugs-prompt) — Actual Budget setup, 60+60 bug re-insertion, live-bug table, scoring caveats
- [Vivian Cromwell's result thread (69% → 77%, 18 new checks)](https://x.com/viviancromwell/status/2136687102658220108)
- To Type or Not to Type, Gao, Bird & Barr (2017); How Many of All Bugs Do We Find?, Habib & Pradel (2018) — cited via Sulat
- [Poixe AI model list](https://api.poixe.com/v1/models) and [price table](https://backend.poixe.com/api/tool/price_v2) — 188 IDs and rates queried 2026-12-28; [poixe.com/pricing](https://poixe.com/pricing)
