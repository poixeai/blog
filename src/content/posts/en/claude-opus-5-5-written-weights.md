---
title: "Claude Opus 5.5 wrote all 19,936 weights of a transformer by hand: 100% on Maze-Hard, no training, about $19"
pubDatetime: 2026-12-28T06:30:00Z
modDatetime: 2026-12-28T06:30:00Z
description: "MBZUAI's Looped Weight-Space Programming paper had Claude Opus 5.5 set every weight of a small looped transformer inside a Claude Code session: 39 minutes, about $19 of list-price tokens, 100% of the 1,000 Maze-Hard test mazes. The same architecture trained by gradient descent solved 0%. What the weights actually compute, why the loop is the trick, and where the claim stops."
tags: [claude-opus-5-5, ai-research, interpretability, transformer, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-opus-5-5-written-weights-cover.png"
---

![The paper's own comparison: asked to solve the maze, Claude Opus 5.5 gets 26% of the test mazes; asked to write the transformer, 100%](../../../assets/images/blog/claude-opus-5-5-written-weights-cover.png)

*Figure from the paper's project page. Left: Claude Opus 5.5 searching for the shortest path in text, 26% of Maze-Hard test mazes solved. Right: the transformer whose 19,936 weights Claude wrote by hand, 100%.*

The number people keep quoting from this paper is **0%**. On Maze-Hard — 30×30 mazes whose shortest paths run past 110 steps — a small transformer that Claude Opus 5.5 set **weight by weight, with no training**, solves **100%** of the 1,000 test mazes. Train the same architecture from random weights on the same 1,000 mazes and it solves **0%**. The whole build took **39 minutes** and cost about **$19** at Claude API list prices.

The paper is *Looped Weight-Space Programming: LLM-Written Transformers for Long Algorithmic Reasoning* from MBZUAI's Oryx group (Abdelrahman Elsayed, Ahmed Heakl, Abdelrahman Shaker, Fahad Khan, Salman Khan; the project page's author list ends with "Claude Opus 5.5* — equal contribution"). arXiv:2612.41432 went up on 24 December 2026, and the weights, code and two in-browser demos are public on [github.com/mbzuai-oryx/LoopedWSP](https://github.com/mbzuai-oryx/LoopedWSP).

## What "writing the weights" means here

Claude worked inside a Claude Code session under hard rules: no gradient updates, every tensor assigned by a closed-form formula, at most 20 development runs, test set touched once at the end. It first decided what each of a maze cell's 35 numbers stands for (wall / start / goal, row, column, distance from the goal, which neighbour is the next step, whether the cell is on the path, plus scratch space), then set every weight so that **one pass through the single block advances a shortest-path search by one step**. Four attention heads, one per direction, each read exactly one neighbour.

Then the block loops. A 30×30 maze gets 1,800 loops, a 60×60 gets 7,200, a 100×100 gets 20,000. A bigger maze costs more passes, not more weights.

![The written transformer: one block with 4 attention heads and an 86-neuron MLP, looped 1,800 times, reading a 30x30 maze as 900 tokens of 35 numbers each](../../../assets/images/blog/claude-opus-5-5-written-weights-2.png)

*The written transformer's structure, from the project page: 900 cell tokens, 35 numbers per cell, one block with four attention heads looped 1,800 times, then a linear readout.*

| Model on Maze-Hard (30×30) | Weights | Test mazes solved | Training |
|---|---|---|---|
| Transformer Claude wrote | 19,936 | **100%** | none |
| Smallest version Claude wrote (1K cap) | 928 | 100% | none |
| LDT | 1.8M | 99.8% | gradient descent |
| EBR | 1.8M | 93.5% | 1,160 PFLOPs |
| TRM | 5–7M | 91.6% | gradient descent |
| HRM | 27M | 81.7% | gradient descent |
| Standard transformer encoder (TRM-size) | 6.4M | 46% | 8 h on one H200 |
| **Same architecture, gradient descent** | 19.9K–2.8M | **0%** | 8 h runs, curriculum, extra losses |
| Claude Opus 5.5 in text | — | 26% | none |
| GPT-6.2 Sol in text | — | 94% | none |
| GPT-6.1 Sol in text | — | 12% | none |

Under a 1,000-weight cap, a fresh session wrote a transformer with **928 weights** that still solves 100% — about 1,900× fewer than LDT. All five capped attempts (1K, 5K, 10K, 20K, 40K) held 100%.

## The 0%, and the caveat the authors attach to it

Gradient descent did not just do worse. On the written architecture, reset to random, it never solved a single test maze: six plain runs, then six 8-hour runs with RMSNorm added, twice the loops, 2 or 4 blocks per loop, and up to 16× width (2.8M weights); a 10×10 → 30×30 curriculum; a class-balanced loss; and per-loop supervision of the distance and pointer states — 185 checkpoints, 0%. It learned to copy the maze back (87.4% of cells are right that way, because only about one cell in eight is on the path) and stopped there.

The authors' own limit on that result: those runs used about 5 PFLOPs, 230–2,000× less compute than the trained baselines, so **it shows gradient descent did not find these weights under the tested settings, not that they cannot be learned**. Worth repeating, because "GD gets 0%" is the version that travels.

## Why the loop is the whole trick

The block executes one deterministic step, and only its input size changes how many times it runs. Claude checked the maze transformer only on 30×30 training mazes and self-generated ones up to 45×45; the paper then ran the same weights on 50 mazes of 60×60 and 40 of 100×100 and solved all of them. An appendix argument puts its range at any maze under 10^40 cells. Extra loops don't break it either: once the path is complete every cell already holds its final numbers, whereas DeepThinking, a trained looped model, peaks at 86% on 13×13 mazes and collapses below 1% by loop 82.

## It's not only mazes

- **Nine benchmarks, one written transformer each**, built in 18 Claude Code sessions (Maze-Hard, Sudoku-Extreme, BBH, BBEH, CLRS-Text, PlanBench, SATLIB, and the generalisation tasks below). Every row in the paper's table reaches 100%. Each session cost between **$1.19 and $37.06** in list-price tokens, median about **$4**.

Some highlights:

- **Tower of Hanoi:** solves 1 to 20 disks with no mistakes, though Claude only checked it up to 6; on a 20-disk puzzle it loops over 2 million times.
- **Checker Jumping:** built for 40 checkers per side (the Apple paper's largest is 15), checked only up to 3, solves every size to 40 in the fewest possible moves.
- **Chess:** one loop = one alpha-beta search step. With a 65,536-position table the network has about 470M weights, only 160,878 of them nonzero. Against Stockfish 17.1 pinned at fixed levels from 2,000 to 3,190 Elo, it rates **2,970** at about 1.5 s/move (2,825 at a quarter second).

Cost note from the paper: solving mazes *in text* cost $0.14–$0.34 per maze, so a written transformer that runs for free pays for itself after roughly 55–134 mazes. And the $19 figure is a list-price equivalent computed from token counts — the builds ran on a Claude subscription, and most of that cost was cache reads, which is exactly why a gateway with 8 折 pricing changes the arithmetic.

## Where the claim stops

- **It compiles a procedure Claude already knows** — BFS, backjumping Sudoku backtracking, Hanoi. There is no new algorithm being discovered here, and the authors pitch the results as known solutions for testing optimisation and interpretability methods.
- **Weights are per task.** Nine benchmarks, nine transformers. This is not a smaller general model.
- **Hard limits exist.** The Sudoku transformer holds 24 saved grids and runs 40,000 loops; past its limit it returns a full grid with wrong digits, not an error. The Hanoi one needs 64-bit arithmetic and caps at 20 disks. The GraphWalks and BIG-Bench transformers read only the prompt format they were built for.
- **The writer isn't perfect.** On SAT, Claude's own text answers included 10 assignments that don't satisfy their formula and missed 9 of the 50 unsatisfiable formulas, after a median of 88,309 output tokens.
- **"LLMs can't solve mazes" is not the finding.** GPT-6.2 Sol gets 94% in text. The gap is about executing long deterministic procedures, not about maze skill.

The interpretability payoff is the part that will outlast the headline. Because Claude named every number before setting any weight, three frontier models (Claude Opus 5.5, GPT-6.2 Sol, Gemini 4 Carbon) recovered the whole algorithm from the weights without being told the task, and removing any one attention head makes the distance wave stall after 8.2–8.6% of the cells it should visit — 0% solved. Try that on a gradient-descent model.

## Running the same experiment yourself

Everything needed to reproduce it is public: the project page has a maze demo that runs the real weights in your browser, and the repo carries the weights and build prompts. If you want to try the writing side without Anthropic's console, `claude-opus-5-5` is one of the **188 model IDs** Poixe AI listed on 28 December 2026, priced at **8 折**: $3.20 per million input tokens, $16 output, $0.16 cache read, $4 cache write (list $4 / $20 / $0.20 / $5). At that rate the $19 maze build works out to about **$15** for the same token mix. Base URL `https://api.poixe.com/v1`, top-ups from $5.

## Sources

- Project page (paper, figures, in-browser demos): https://mbzuai-oryx.github.io/LoopedWSP/
- arXiv:2612.41432 (submitted 24 December 2026): https://arxiv.org/abs/2612.41432
- Code, weights, build prompts: https://github.com/mbzuai-oryx/LoopedWSP
- Poixe AI model list and price table, queried 28 December 2026: https://api.poixe.com/v1/models , https://backend.poixe.com/api/tool/price_v2
- Pricing and docs: https://poixe.com/pricing , https://docs.poixe.com
