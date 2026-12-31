---
title: "LeCun asked for one example of something he got wrong about LLMs. Someone built yann.ml with eighteen — and the chat site tested the models himself (December 2026)"
pubDatetime: 2026-12-31T09:32:00Z
modDatetime: 2026-12-31T09:32:00Z
description: "After Yann LeCun's December 5 challenge, Mikhail Samin published yann.ml: 18 dated claims LeCun made about what LLMs cannot do, each paired with a counterexample. LeCun replied on Dec 28; the site answered with IntPhys 2 numbers (GPT-6.3 Astra 98.3%) and a harder table test where GPT-6.1 Sol and Claude Opus 5.6 scored 20/20."
tags: [yann-lecun, llm, ai-safety, benchmark, model-testing]
draft: false
ogImage: "../../../assets/images/blog/yann-ml-lecun-predictions-cover.png"
---

![yann.ml/table: LeCun's January 2022 claim about a table, and the 2010 encyclopedia page that already explained it](../../../assets/images/blog/yann-ml-lecun-predictions-cover.png)

*Screenshot: yann.ml/table, 2026-12-31 — LeCun's 2022 claim, the yellow diagram of the same example, and the 2010 encyclopedia page that already spelled it out.*

On **December 5, 2026**, Yann LeCun posted a challenge on X: "Give me one example where you think I was wrong. I'll tell you how you totally misunderstood what I said." Three weeks later, Mikhail Samin — who runs the AI Governance and Safety Institute — answered with a website, **yann.ml**. It opened with eleven examples and grew to eighteen the same day. It hit Hacker News' front page on December 28, and Elon Musk quote-posted it that evening with a single "lol".

The site is not a hot take. Every row pairs a dated LeCun statement with what happened afterwards, links the original talk, slide or post, and adds a "what he could still say" section. It also concedes three claims that it says still hold.

## The eighteen, in four groups

The list is sorted into The physical world (4), Thinking (6), Math and science (6) and Acting on their own (2). A few of the sharper rows:

| LeCun said | When | The site's counterexample |
|---|---|---|
| No text explains that things on a table move when you push the table — not even a GPT-5000 could learn it | Jan 2022 | GPT-4 got it right 16 months later (and a 2010 encyclopedia page used the exact example) |
| LLMs have no intuition for physics | Jan 2023 | Two years later ChatGPT passed his own physics test |
| Auto-regressive LLMs can't reason, whatever the architecture | Jun 2024 | OpenAI's o1 shipped within twelve weeks; he later wrote "the systems you describe *do* reason" |
| Auto-regressive LLMs can't plan | Sep 2023 | Level with a leading classical planner 26 months later |
| LLMs are doomed on long answers (on his slides until Dec 2025) | 2023–2025 | 94% on AIME with ~15,000 tokens per answer |
| LLMs can't do research a top conference accepts — even in ten years | Jan 2025 | It took under five months |
| LLMs can't invent solutions to new problems | Mar 2025 | Google's AlphaEvolve did, eight weeks later |
| LLMs can't use search or calculators (slides from Apr 2023) | Apr 2023 | Meta's own Toolformer team had shown it ten weeks earlier |

Three claims the site agrees still stand: LLMs still hallucinate, they can't learn to drive in 20 hours like a teenager, and robots still can't clean the house, cook dinner or fix a toilet. The site also withdrew one of its own examples after reviewing recordings of his talks rather than just the slides: he did say LLMs could be extended to use tools.

## "By his own rule, DeepSeek's are still LLMs"

The most interesting part isn't a benchmark, it's a definition. LeCun's defence throughout has been that the systems doing these things "are no-longer auto-regressive LLMs". But on August 4, 2026 he wrote his own test: an auto-regressive LLM fine-tuned with reinforcement learning **"is still an auto-regressive LLM"**; only sampling many sequences and picking the best one turns it into something else.

yann.ml argues DeepSeek's R1 and V3.2 fail that escape hatch: they are RL fine-tuned, their inference code samples a single sequence token by token, and they reason. In December LeCun himself named RLVR — RL with verifiable rewards — as one of the ways today's assistants reason. So, the page concludes, by his own rule an auto-regressive LLM can reason.

## LeCun's reply, and the reply to the reply

LeCun answered on **December 28** (the post the site screenshots shows 50.8K views, 317 likes). He opened with "I'm not going to waste my time responding to every example", then made three moves: his statements were about *pure* auto-regressive LLMs; modern assistants work because of harnesses, search and tools; and physical intuition is missing, pointing to a non-LLM video-trained paper (arXiv 2502.11831, "It's JEPA, not an LLM"). He also said he never claimed LLMs were bad at math, only at arithmetic. He signed off: "I'm sorry for you that you don't have more productive ways to spend you life."

Samin registered lecun.ml, which redirects to a point-by-point rebuttal at **yann.ml/reply** (December 29). The strongest sections are measurements:

- **IntPhys 2**, FAIR's own intuitive-physics benchmark: guessing scores 50%, V-JEPA 2 scores 57.5%, humans 96.4%. On the Center for AI Safety's public leaderboard, GPT-6.2 Astra scores 85.6% against 63.4% for the best model a year earlier. The site's own run of GPT-6.3 Astra on IntPhys 2: **98.3%**, one answer per video, no tools.
- **Contamination check:** Meta published a paper in November 2026 showing that once the visible cuts in IntPhys 1's impossible videos are fixed, V-JEPA 2 and 2.1 drop from 87–92% to 65–69% — and that the cuts alone identify impossible videos with 99.8% accuracy.
- **Task horizon:** METR's 50%-reliability task length has gone from minutes on GPT-4 to an estimated **40 hours** for GPT-6 Astra (95% interval 13 to 2,645 hours). The page itself flags the newest estimates as rough.

The page is advocacy, not an audit — Samin picked the claims and the tests, and says outright he wants LeCun to take AI risk seriously. It also admits LLMs judged one video at a time while JEPAs compared two, which made the LLMs' task harder.

## The invented table

To answer "GPT-4 just memorised it", the site wrote a physics question that isn't on the internet: a level table with two legs on ice blocks and two on bricks, holding a marble, a book and a brimming glass of water, revisited a day later. **GPT-6.1 Sol and Claude Opus 5.6 each got it right 20 times out of 20**; Gemini 3.1 Pro 90%, DeepSeek-V4 Pro 55%, Nvidia's Nemotron 3 Ultra 50%, and Llama 3.1 5%. All 120 answers are published.

![Yann LeCun's reply on X, December 28 2026, as screenshotted by yann.ml](../../../assets/images/blog/yann-ml-lecun-predictions-2.png)

*Screenshot: LeCun's December 28 reply on X, captured by yann.ml — "I'm not going to waste my time responding to every example."*

## What it costs to check for yourself

Most models in those tests are on Poixe, so you can rerun the comparisons at the 8折 rate (list prices from the price feed, 2026-12-31 17:00 CST):

| Model | Poixe ID | List | 8折 (in / out per 1M) |
|---|---|---|---|
| Claude Opus 5.6 | `claude-opus-5-6` | $4 / $20 | $3.20 / $16 |
| GPT-6.3 Astra | `gpt-6.3-astra` | $8 / $40 | $6.40 / $32 |
| GPT-6.2 Astra | `gpt-6.2-astra` | $8 / $40 | $6.40 / $32 |
| GPT-6.1 Sol | `gpt-6.1-sol` | $2 / $10 | $1.60 / $8 |
| Gemini 3.1 Pro | `gemini-3.1-pro-preview` | $2 / $12 | $1.60 / $9.60 |
| DeepSeek-V4 Pro | `deepseek-v4-pro` | $1.32 / $3.96 peak ($0.66 / $1.98 off-peak) | $1.0746 / $3.2239 peak ($0.5373 / $1.6119 off-peak) |

The one thing neither side can test: LeCun's larger claim that LLMs are a dead end on the road to human-level intelligence. As the site itself notes, the useful lesson is smaller — very specific forecasts about what a model will never do have a short shelf life.

## Sources

- yann.ml — https://yann.ml/ (18 claims, published December 27, 2026)
- yann.ml/reply — https://yann.ml/reply (rebuttal, December 29, 2026)
- yann.ml/table and the harder question — https://yann.ml/table#harder
- yann.ml/intphys2 (GPT-6.3 Astra 98.3%) — https://yann.ml/intphys2
- Yann LeCun, challenge post, X, 2026-12-05 — https://x.com/ylecun/status/2129340287189418026
- Yann LeCun, reply post, X, 2026-12-28 — https://x.com/ylecun/status/2137661477037244685
- Center for AI Safety dashboard — https://dashboard.safe.ai/#vision
- METR, AI R&D-relevant capability update, 2026-11-20 — https://metr.org/blog/2026-11-20-q4-2026-capability-update/
- OfficeChai, "Yann.ml And Lecun.ml", 2026-12-31 — https://officechai.com/ai/yann-ml-and-lecun-ml-ai-researcher-mikhail-samin-launches-two-websites-to-fact-check-yann-lecuns-predictions-on-llms/
- Poixe `/v1/models` 与价格源 `backend.poixe.com/api/tool/price_v2`，2026-12-31 17:00 CST — https://poixe.com/pricing
