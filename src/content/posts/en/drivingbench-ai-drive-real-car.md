---
title: "DrivingBench v2: Gemini 4 Carbon drove a real car at 89.5%, GPT-6 Astra 35.3% — full leaderboard and cost per trial"
pubDatetime: 2026-12-31T04:10:00Z
modDatetime: 2026-12-31T04:10:00Z
description: "A real Tesla Model 3, two cone courses, a human in the driver's seat ready to brake. DrivingBench v2 puts Gemini 4 Carbon at 89.5% course progress for $1.66 a trial and GPT-6 Astra at 35.3% for $3.75, against a human baseline of 95% in 2:39. Full leaderboard, token costs, and the v1 run that burned 6.6M tokens."
tags: [drivingbench, ai-benchmark, vision-language-models]
draft: false
ogImage: "../../../assets/images/blog/drivingbench-ai-drive-real-car-cover.png"
---

![DrivingBench v2 leaderboard showing Gemini 4 Carbon at 89.5%, GPT-6 Astra at 35.3% and a human baseline at 95%](../../../assets/images/blog/drivingbench-ai-drive-real-car-cover.png)

*Image: drivingbench.com leaderboard, "Both courses" view (checked December 31, 2026).*

An Axios story on December 30 put a strange sentence in my feed: GPT-6 Astra and Gemini 4 Carbon each scored perfectly on closed-course driving tests without any driving training. The numbers behind that story are public, and they are more interesting than the headline — because the same leaderboard lists what every attempt cost in tokens, and the winning model took **16 minutes and 43 seconds per attempt** where a human takes 2:39.

Here is the full picture from DrivingBench, checked on **December 31, 2026**.

## What DrivingBench actually measures

Three researchers — Aditya Ramabadran, Simon Mahns and Tobias Gessler, working at Axiom Math — wired a Tesla Model 3 through a [comma.ai](https://comma.ai) kit (the $1,000 camera + open-source interface built for supervised hands-free driving) and let language models steer.

- **The models do not use comma's driving software.** They get camera frames and return tool calls: `observe` for frames, `set_motion` for 5–60 seconds of steering, speed and braking.
- **A human sits in the driver's seat on every run**, ready to brake.
- **Two courses on one lot**: Course A ≈141 m, Course B ≈92 m, both with sharper turns than v1.
- **Up to 3 attempts per trial**, sharing one conversation, so the model reflects on its failure and tries again.
- **Score = furthest progress along a GPS reference**, measured from the end of a 10 m (Course A) or 3 m (Course B) starting zone to the finish. Position accuracy is roughly 1–2 m.

Each model runs 3 independent trials per course. The headline is each trial's best attempt, averaged. v1 used a Toyota Corolla on a different course, so the two versions are not comparable.

## The leaderboard (both courses)

| Model | Best progress | Cost / trial | Output tokens | Time / attempt |
|---|---|---|---|---|
| Human baseline (MCP tools) | 95% | $5.48 at CA min. wage | — | 2:39 |
| Gemini 4 Carbon | 89.5% ± 10.5 | $1.66 | 66k | 16:43 (49:21 longest) |
| GPT-6 Astra | 35.3% ± 6.5 | $3.75 | 4k | 1:02 |
| Claude Opus 5.5 | 30.5% ± 8.8 | $2.27 | 12k | 0:45 |
| Claude Fable 5.2 | 21.3% ± 9.1 | $3.41 | 17k | 1:19 |
| GPT-6.1 Sol | 21% ± 3.2 | $0.25 | 3k | 0:43 |
| Claude Fable 5.1 | 12.4% ± 3.5 | $3.94 | 25k | 2:11 |
| Grok 4.6 | 10.8% ± 1.1 | $0.62 | 6k | 0:59 |
| GPT-5.6 Sol | 9.4% ± 1.0 | $0.61 | 4k | 0:39 |

Two things stand out. Gemini 4 Carbon is not just ahead, it is the only model in the same league as the human: it finished all three Course A trials at 100% and two of three on Course B. And the ordering does not track price — Claude Fable 5.1 at $3.94 a trial landed below GPT-5.6 Sol at $0.61. The costs are list API prices for the tokens used, not subscription charges; Grok 4.6's figure is the benchmark's own estimate, rebuilt from Cursor transcripts.

## What those trials cost at Poixe's 8折

Every model on the leaderboard is callable through Poixe today (188 model IDs listed on December 31, 2026), and Poixe's pre-discount prices for these eight match the list prices DrivingBench used. That makes the discount easy to apply:

| Model | Poixe list (in / out per 1M) | Poixe 8折 | Trial cost at 8折 (≈) |
|---|---|---|---|
| Gemini 4 Carbon | $4 / $20 | $3.20 / $16 | $1.33 |
| GPT-6 Astra | $10 / $50 | $8 / $40 | $3.00 |
| Claude Opus 5.5 | $4 / $20 | $3.20 / $16 | $1.82 |
| Claude Fable 5.2 | $8 / $40 | $6.40 / $32 | $2.73 |
| GPT-6.1 Sol | $2 / $10 | $1.60 / $8 | $0.20 |
| Claude Fable 5.1 | $10 / $50 | $8 / $40 | $3.15 |
| Grok 4.6 | $2 / $6 | $1.60 / $4.80 | $0.50 |
| GPT-5.6 Sol | $5 / $30 | $4 / $24 | $0.49 |

The last column is just 0.8 × the benchmark's number, so treat it as an estimate — cached input is billed at its own rate in both places. But the shape holds: the best driver costs less per trial than the worst one here.

## The fine-tuned robots, for comparison

v2 added a second table: vision-language-action models fine-tuned on 94 minutes of human driving on four *other* lots, then run on this unseen lot. Ten independent trials each, no conversation memory.

| Model | Mean progress | Finished (of 10) |
|---|---|---|
| π0.7 (Physical Intelligence) | 70.7% ± 0.5 | 5 |
| Dream-1 (Dream Labs) | 67.6% ± 1.5 | 5 |
| Xiaomi Robotics-1 | 61.8% ± 5.8 | 3 |
| FLUX 3 Action (Black Forest Labs) | 60.9% ± 2.0 | 5 |
| π0.5 (Physical Intelligence) | 45.5% ± 4.6 | 1 |
| GR00T N1.7 (NVIDIA) | 32.3% ± 7.6 | 0 |

Note the metric difference: these are means over all episodes, while the VLM table is a best-of-3 average. DrivingBench says outright that the two headline numbers answer different questions and are not one ranking. Gemini 4 Carbon's 89.5% is still the highest number on the page.

## The $7.74 finish in v1

The Axios story's "perfect score" comes from the September v1 run — a Toyota Corolla, four models, three attempts each in one continuous chat. There, GPT-6 Astra was the only model to finish: 49% on attempt 1, then 100% in 5:22 on attempt 2.

![DrivingBench v1 leaderboard with GPT-6 Astra at 100% and per-attempt token and cost figures](../../../assets/images/blog/drivingbench-ai-drive-real-car-2.png)

*Image: drivingbench.com/v1 — the expanded trace shows 6.6M tokens and $7.74 for the successful attempt.*

That successful attempt burned **6.6M tokens and $7.74 at list prices** in 24 accepted commands; the failed first attempt cost $2.01 for 1.2M tokens and 8 commands. Claude Fable 5.1 topped out at 45% after 2.1M tokens and $1.64 on its best attempt, Grok 4.6 at 11%, GPT-5.6 Sol at 6%.

## What it does not prove

- **Sample size is small.** Six trials per model (three per course), and the ± bands are wide: Gemini's 89.5% ± 10.5 covers a lot of ground.
- **Progress is not "stayed inside the cones".** The site says reference progress alone does not establish the whole car stayed inside the cones or stopped on its own.
- **A human was supervising every run**, and operator braking affects recorded times.
- **Not the newest models.** The team says it has not tested Astra 6.3, and v2's Gemini runs predate whatever shipped after November.
- **The fine-tuned baselines are not the same kind of driver** — they use 94 minutes of in-domain data, at 2–10 control chunks per second, with no tokens.

## Code, data, and what's next

The harness is MIT-licensed (`aditya-ramabadran/drivingbench_harness_code`, 70 stars and 8 forks on December 31), the driving dataset is on Hugging Face, and the v1 setup is on arXiv (2609.38948). The team has since posted two follow-ups: GPT-6.2 Astra and Claude Fable 5.2 writing their own driving tools after six minutes of practice in Prime Agent, and Inkling-2 Small trained only in a cone simulator averaging 69% of the real course on single attempts (its base model: 8%). The obvious next data point is a model that beats Gemini's 89.5% without spending 16 minutes a lap.

## Sources

- DrivingBench v2 leaderboard — https://drivingbench.com/
- DrivingBench v1 — https://drivingbench.com/v1/
- DrivingBench blog (v2 report, experiments) — https://drivingbench.com/blog/
- Harness code (MIT) — https://github.com/aditya-ramabadran/drivingbench_harness_code
- Driving dataset — https://huggingface.co/datasets/drivingbench/driving-dataset-1
- v1 paper — https://arxiv.org/abs/2609.38948
- Axios, December 30, 2026 — https://www.axios.com/2026/12/30/ai-language-models-drive-car-test
- Poixe AI model list and pricing — https://api.poixe.com/v1/models , https://poixe.com/pricing
