---
title: "MITNC-1.0: the 'MIT + NO CLAUDE' license that excludes Anthropic — and how to apply it (2026)"
pubDatetime: 2026-12-20T06:30:00Z
modDatetime: 2026-12-20T06:30:00Z
description: "MITNC-1.0 is an MIT-style license with one carve-out: Anthropic, PBC and everything it runs get no rights at all. What the text actually says, how to add it to package.json, Cargo.toml or pyproject.toml, and why it is source-available, not open source."
tags: [license, open-source, anthropic, claude, mit]
draft: false
ogImage: "../../../assets/images/blog/mitnc-1-0-license-cover.png"
---

![the-shop/mitnc repository page on GitHub, showing the MIT + NO CLAUDE License and about 3.9k stars](../../../assets/images/blog/mitnc-1-0-license-cover.png)

*The `the-shop/mitnc` repository on GitHub, captured 2026-12-20: one commit, 3.9k stars and 106 forks in under a day.*

On December 19, 2026, a GitHub account called `the-shop` published a single-commit repository containing [one license text](https://github.com/the-shop/mitnc): **MIT + NO CLAUDE License (MITNC-1.0)**. It grants MIT-style rights to everyone — except Anthropic, PBC, which gets no rights at all. By the next afternoon the repository had **3,918 stars and 106 forks** (checked 2026-12-20), and the Hacker News thread about it was sitting at **1,809 points and 427 comments**.

It is a reaction to something specific. Here is what the license says, how to apply it, and what it can and cannot do.

## What happened

On **December 18, 2026**, Anthropic co-founder and Responsible Scaling Officer Sam McCandlish published [Expanding our safeguards on AI research](https://www.anthropic.com/news/expanding-safeguards-ai-research). Starting with Anthropic's next Opus model, the company will block research on pretraining — pretraining data, tokenizers, architectures, optimizers, scaling — at all model sizes. Blocks will be visible to users, and blocked work can still be continued on an earlier model. Anthropic's own internal research models are not subject to the limits.

![Anthropic's 'Expanding our safeguards on AI research' post, published December 18, 2026](../../../assets/images/blog/mitnc-1-0-license-2.png)

*Anthropic's announcement (December 18, 2026), the post that triggered the license.*

Within a day, MITNC-1.0 appeared as a counter-move: permissive terms for all public builders, nothing for the lab that restricts public AI R&D. On Hacker News the same weekend, the backlash thread "Anthropic is becoming one of the greatest threats to scientific freedom" had 2,260 points and a "Tell HN" post claiming Opus 5.5 refuses biology-adjacent code had 1,314. The "Tell HN" claim is a user report and we have not independently verified it — but Anthropic's own post does warn that "the blocks won't be perfect and may flag some work we didn't mean to block".

## What MITNC-1.0 actually says

The license is MIT with one section inserted. Section 2 defines the "Excluded Party" and reserves all rights against it:

- **Who is excluded:** Anthropic, PBC; any entity it controls, is controlled by, or shares more than 50% voting control with; its officers, directors, employees, contractors and agents when acting for it; and any crawler, pipeline, product or internal research model it runs — the text names Claude, Claude Code, ClaudeBot, Claude-Web, Claude-User, Claude-SearchBot and anthropic-ai.
- **What is reserved:** accessing, copying, crawling, indexing, training on, fine-tuning on, distilling from, evaluating on or generating synthetic data from the work — code, prose, benchmarks, datasets, weights, prompts, configs.
- **Text and data mining opt-out:** Section 2 is written as an express machine-readable opt-out under Article 4(3) of EU Directive 2019/790, plus equivalent laws.
- **Flow-down:** redistributions and derivative works (including weights, datasets and benchmarks derived from the work) must stay under Section 2, and a sublicense to an Excluded Party is void.
- **Termination:** a violation ends the breaching party's rights automatically; a non-excluded licensee that fixes an unintentional breach within 30 days of written notice gets its rights back.
- **Everyone else:** Section 2(c) says independent licensees can use the work with their own chosen tools; it only withholds any license or right from Anthropic.

## How to apply it to your repo

1. Copy [`LICENSE`](https://github.com/the-shop/mitnc/blob/main/LICENSE) into the repository root and replace the copyright line.
2. Point your package metadata at it. This is where people trip:

| Ecosystem | Field | Value |
|---|---|---|
| npm / Node | `license` in `package.json` | `SEE LICENSE IN LICENSE` |
| Rust | `license-file` in `Cargo.toml` | `LICENSE` (remove any `license = "..."` key) |
| Python (PEP 639) | `license` in `pyproject.toml` | `LicenseRef-MITNC-1.0` |

3. Optional: add the `License: MITNC-1.0` README badge.
4. Optional: if you host your own docs site, block the crawlers in its `robots.txt` — `ClaudeBot`, `Claude-Web`, `Claude-User`, `Claude-SearchBot`, `anthropic-ai`.

## The gotchas

- **`MITNC-1.0` is not a valid SPDX expression.** The SPDX identifier in the license header is `LicenseRef-MITNC-1.0`. Put the bare string in a field that is validated as an SPDX expression and tooling will reject it — npm users should use `SEE LICENSE IN LICENSE` instead.
- **Cargo rejects both fields at once.** `license` and `license-file` are mutually exclusive in `Cargo.toml`; delete `license` when you add `license-file`.
- **You cannot relicense code you do not own.** Upstream MIT, Apache-2.0, BSD or GPL files keep their own terms; only apply MITNC-1.0 to your own work, and leave third-party notices intact.
- **`robots.txt` on a GitHub repo does nothing.** The README says it plainly: `robots.txt` does not govern GitHub-hosted repositories. The snippet is only for sites you host.
- **GitHub will not call it open source.** MITNC-1.0 is a *source-available* license derived from MIT. The Open Source Definition's section 5 forbids discrimination against persons or groups, so the repo itself notes it will show up as "Other" / custom license.

## What it can and cannot do

It is a statement more than a shield. The top-voted Hacker News comment called it "probably not legally enforceable in any realistic way, but nice to be able to make intentions clear"; another compared it to Douglas Crockford's "The Software shall be used for Good, not Evil" line in the JSON license — a restriction that was never tested in court. Critics on the same thread argued that a non-open-source license carries all the downsides of proprietary terms: compliance scanners and company policies often block "Other" licenses outright.

There is also a practical ambiguity being argued in the thread: the exclusion names Claude and Claude Code, but Section 2(c) says independent users may use the work with their own tools. Whether running Claude Code over an MITNC-licensed repo is a violation is not something the text settles cleanly — it depends on whether the use counts as being "for the benefit of" Anthropic. And the license only points at one company: several commenters asked why OpenAI and Google are not on the list.

The repo is explicit that none of this is legal advice, and that it is an as-is license without legal representation.

## If you just want to keep building

A license row does not change what your code runs on. If you are evaluating open-weights models — DeepSeek, Qwen, Gemma, GLM, Kimi — or the frontier models behind an API while you decide, [Poixe AI](/blog/posts/en/openrouter-vs-poixe-ai-2026/) puts **186 model IDs** behind one key and one base URL (`https://api.poixe.com/v1`), billed at official list price × 0.8 with a $5 minimum top-up and roughly 106 free IDs for testing. Swapping providers is one `model` field, which is useful when the terms of one vendor are the thing that changed.

## Sources

- [the-shop/mitnc — README](https://github.com/the-shop/mitnc): license rationale, application steps, package metadata, robots.txt, OSI note (checked 2026-12-20)
- [MITNC-1.0 LICENSE text](https://github.com/the-shop/mitnc/blob/main/LICENSE): Section 2 exclusions, TDM reservation, flow-down, termination (checked 2026-12-20)
- [GitHub API — repos/the-shop/mitnc](https://api.github.com/repos/the-shop/mitnc): created 2026-12-19T13:24:49Z, 3,918 stars, 106 forks (checked 2026-12-20)
- [Anthropic — Expanding our safeguards on AI research](https://www.anthropic.com/news/expanding-safeguards-ai-research), December 18, 2026: pretraining block from the next Opus model, internal research models exempt
- [Hacker News discussion, item 50966598](https://news.ycombinator.com/item?id=50966598): 1,809 points, 427 comments (checked 2026-12-20)
- [Open Source Definition §5](https://opensource.org/osd): no discrimination against persons or groups
- [Poixe AI](/blog/posts/en/openrouter-vs-poixe-ai-2026/) · [model list](https://api.poixe.com/v1/models) (186 IDs, checked 2026-12-20) · [pricing](https://poixe.com/pricing) (×0.8, $5 minimum) · [free models](https://poixe.com/products/free) (~106)
