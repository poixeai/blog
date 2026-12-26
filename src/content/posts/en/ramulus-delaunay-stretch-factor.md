---
title: "Ramulus closes a 40-year Delaunay stretch-factor problem at 1.5934986"
pubDatetime: 2026-12-26T12:40:00Z
modDatetime: 2026-12-26T12:40:00Z
description: "A USTC preprint pins the worst-case stretch factor of planar Delaunay triangulations at 1.59349860184618…, open since 1987: two proofs over 300 pages, GPT-6.3 Astra across 137 agent tasks, and a control run where a single agent stopped short."
tags: [ai-research, math, llm-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/ramulus-delaunay-stretch-factor-cover.png"
---

![Figure 4 from the Ramulus paper: the bounds on the worst-case stretch factor since 1987](../../../assets/images/blog/ramulus-delaunay-stretch-factor-cover.png)

*Figure 4 from the paper (CC BY 4.0): upper bounds fell from 5.08 in 1987 to 1.5949 in 2026, lower bounds rose from π/2 to 1.5932, and both meet at U* = 1.5934986…*

A paper submitted to arXiv on December 24 says a question open for nearly four decades now has an exact answer: the worst-case stretch factor of planar Delaunay triangulations is **1.59349860184618…**, pinned down to 1.59349860184618 < U* < 1.59349860184619. The authors — Guanlin Mo, Kangke Cheng and Hu Ding at the University of Science and Technology of China — did not get there in one session. They built a system called **Ramulus** and let it run campaigns of 73 and 137 agent tasks, in which no single agent ever saw the whole proof.

If you want the one-sentence version: the model used was GPT-6.3 Astra, the same model that stalled on the same two problems when given a normal single-agent setup, and the difference was the scaffolding around it, not the weights.

## What the number means

Take any finite set of points in the plane, triangulate it the Delaunay way, and for two points u and v compare the shortest path along triangle edges with the straight-line distance |u − v|. The stretch factor of that triangulation is the worst ratio over all pairs; the question is how bad it can get over *all* point sets. History from the paper's Figure 4: the upper bound started at 5.08 in 1987 and the lower bound at π/2 in 1989; the lower bound reached 1.5932 in 2011, and the authors' own paper earlier this year pushed the upper bound from 1.998 to 1.5949 — a 0.0017 gap since then.

The new result closes it in two independent ways. The first proof, through chains of disks, finds explicit point sets whose ratios approach U* from below and shows no chain exceeds it. The second, the "direct proof", abandons the disk-chain reduction and works on the triangulation itself, tracking a quantity the paper calls a *reading* from triangle to triangle. Two side results come along: the supremum is unchanged if you restrict to points in general position, and no finite point set attains it — every n-point Delaunay triangulation sits at least δₙ below U*.

## How Ramulus runs

The design is less glamorous than the result. The line of research lives in a **tree of claims** that an ordinary program — the engine, which contains no language model — owns. Agents never write to the tree; they submit reports through a fixed set of tools and the engine checks each report against the campaign's rules (299 of them, by the paper's count) before accepting it. A claim is not marked established until a second, different agent has checked it, and every route in the tree gets reviewed at every third node. Each task gets a fresh agent, which is the point: the paper cites prior work finding that single agents lose coherence, ignore evidence, and stop when their session ends.

All of the campaigns ran on GPT-6.3 Astra at maximum reasoning effort, called through the Codex command-line client, with no web access for selectors, provers or checkers. (The earlier campaign that produced the 1.5949 upper bound used GPT-6 Astra.) The two proofs turned out to be long documents — over 300 pages together — so they live in the GitHub repository, not in the paper.

![Table 1 from the Ramulus paper: campaign sizes and token counts](../../../assets/images/blog/ramulus-delaunay-stretch-factor-2.png)

*Table 1 from the paper (CC BY 4.0): the two campaigns that proved the exact value, in numbers.*

| | Proof through chains (later campaign) | Direct proof |
|---|---:|---:|
| Nodes of the research tree | 26 | 44 |
| Routes opened | 9 | 10 |
| Agent tasks | 73 | 137 |
| Checks | 21 | 42 |
| Input tokens (millions) | 486.9 | 889.5 |
| — read from cache | 470.4 | 861.5 |
| Output tokens (millions) | 2.04 | 3.83 |

Over 96% of input tokens came from the prompt cache, which is what you would expect when many short agents read the same growing tree.

## What happened without the harness

The paper runs the control you would want. It gave the same two problems, with the same accepted sources, to the same model two ways: GPT-6.3 Astra Pro in the ChatGPT web interface, and a single Codex agent at the same reasoning effort and without web access. All four answers proved the lower bound. None proved the upper bound. On the chains problem, both reported upper bounds slightly below 1.5949; on the direct proof, the web interface reported 7/4 and the single agent 1.8, and both declared the exact value still open. The single agent ended its own session after 223 commands on the first problem and 174 on the second. Ramulus's two campaigns needed 73 and 137 tasks to get from 1.782 to U*.

## What is verified, and what is not

Both proofs were read by the authors, who say they take responsibility for correctness. Their numerical steps are machine-checked with interval arithmetic, and the repository ships the checker programs and the results so they can be re-run. This is *not* a Lean formalization — the proofs are in natural language, checked by people plus programs.

There is a separate, independent formalization: a Zenodo record by Yutong Ai, dated December 20, 2026, proves the same constant in Lean 4, with the exported proof replayed by the Lean 4.38.0-rc1 kernel using only the three standard axioms, covering 584 local comparisons and certifying 1.59349860184618149760 < U < 1.59349860184618149764. The Ramulus paper cites Ai's proof in a remark. Two different authors, two different methods, digits that agree to 20 places — that is about as strong as pre-refereeing evidence gets.

## It also asks its own questions

The second half of the paper is about starts, not just finishes. Given one paragraph on using Delaunay triangulations to analyse the representations of large models, Ramulus posed ten research questions, had each attempted, and scored the attempts with four fresh judge agents (importance of goal and impact of answer weighted 0.4 each, plus novelty/precision and feasibility, with a referee able to declare a fatal flaw). Three questions were answered on a first attempt; the short campaigns' answers passed both independent checks, the single agents' answers did not.

Limits are stated plainly: one closed problem does not show how often such campaigns succeed, people set the topic paragraph, chose the accepted sources, approved each problem statement and picked which question became a full campaign.

## Run the same model yourself

`gpt-6.3-astra` — the ID the campaigns actually called — is one of the 188 model IDs on Poixe AI as of December 26, 2026, at $6.40 input / $32.00 output per million tokens (the $8 / $40 list price at 8.0 折), with a $5 minimum top-up. Same endpoint, OpenAI-compatible:

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-6.3-astra","messages":[{"role":"user","content":"What is the worst-case stretch factor of planar Delaunay triangulations?"}]}'
```

The harness, of course, is your job. The paper's code and both proofs are on GitHub under Apache-2.0.

## Sources

- Paper (arXiv:2612.41435, submitted 2026-12-24): https://arxiv.org/abs/2612.41435
- Full HTML text (Figure 4, Figure 8, Table 1, Sections 3–6): https://arxiv.org/html/2612.41435v1
- Earlier upper bound 1.5949 (arXiv:2609.07979): https://arxiv.org/abs/2609.07979
- Code, problem statements and the two proofs: https://github.com/MoGuanlin/Ramulus
- Independent Lean 4 formalization by Yutong Ai (Zenodo, 2026-12-20): https://zenodo.org/records/25453688
- Poixe AI model list (`GET https://api.poixe.com/v1/models`, 188 IDs, 2026-12-26): https://api.poixe.com/v1/models
- Poixe AI pricing: https://poixe.com/pricing
