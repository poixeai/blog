---
title: "Ant Group open-sourced Agent-Venus: 35B and 125B Qwen-based agents that stay inside your permission scope"
pubDatetime: 2026-12-24T22:30:00Z
modDatetime: 2026-12-24T22:30:00Z
description: "Agent-Venus (Venus Team, Ant Group, 23 Dec 2026): two open-weight multimodal MoE agents built on Qwen3.8-Flash-Next and Qwen4-35B-A3B. 125BA6B ranks first on 17 of 20 agent benchmarks, scores 85.6 on behavioral safety, and still loses terminal benchmarks to DeepSeek."
tags: [agent-venus, open-weights, ant-group, qwen, agents]
draft: false
ogImage: "../../../assets/images/blog/agent-venus-open-weights-cover.png"
---

![Agent-Venus safety and capability results across four agent domains](../../../assets/images/blog/agent-venus-open-weights-cover.png)

*The official overview figure from the Agent-Venus model card: safety scores on the left (AA Safety Index and a 10-benchmark behavioral mean), 8 of the 20 capability benchmarks on the right.*

Most open-weight releases this month were chat or coding models. Agent-Venus, published on Hugging Face on **23 December 2026** by the Venus Team at Ant Group (under the `inclusionAI` org), is something narrower and more interesting: two agent models trained not just to finish tasks, but to **stay inside the scope of the request** — and the model card puts the safety numbers next to the capability numbers instead of hiding them in an appendix.

## What actually shipped

| Model | Base | Total / active params | License | HF downloads / likes (25 Dec) |
|---|---|---|---|---|
| Agent-Venus-125BA6B | Qwen3.8-Flash-Next | 125B / 6B | Qwen Community License 1.0 | 556 / 32 |
| Agent-Venus-35BA3B | Qwen4-35B-A3B | 35B / 3B | Apache 2.0 | 651 / 55 |

Both are image-text-to-text MoE models aimed at tools, files, browsers and desktop apps (tool calling, computer use, GUI). Note the license split: the smaller 35B checkpoint is fully Apache 2.0, but the 125B one carries the **Qwen Community License 1.0**, not Apache — some launch coverage got that wrong and said both were Apache.

![Hugging Face model page for inclusionAI/Agent-Venus-125BA6B](../../../assets/images/blog/agent-venus-open-weights-2.png)

*The Hugging Face repo page on 25 December 2026: license badge qwen-community-1.0, 32 likes, and the inference providers panel saying the model isn't deployed there.*

## The capability claim: first on 17 of 20

The model card evaluates 20 agent benchmarks across four domains against DeepSeek-V4.1-Flash-1017, GLM-5.3-Flash, Hy4-Flash and both Qwen base models. Agent-Venus-125BA6B ranks **first outright on 17 of 20** and shares first with its 35B sibling on Skill-Use (76.3). Mean across all 20: **68.2**, versus 64.7 for DeepSeek-V4.1-Flash-1017 and 61.3 for GLM-5.3-Flash.

| Benchmark | Agent-Venus-125BA6B | Best baseline |
|---|---|---|
| MCP-Atlas | **89.8** | 83.9 (DeepSeek) |
| AutomationBench | **63.7** | 59.8 (its own 35B) |
| GAIA2 | **64.1** | 62.1 (its own 35B) |
| Terminal-Bench 2.1 | **88.8** | 87.6 (DeepSeek) |
| SaaS-Bench | **81.5** | 78.3 (DeepSeek) |
| OSWorld-Verified | **85.9** | 83.1 (its own 35B) |
| WeaveBench | **83.6** | 80.4 (DeepSeek) |
| Mean, 20 benchmarks | **68.2** | 64.7 (DeepSeek) |

The efficiency section is the part agent builders will care about: evaluated with the same harness as each backbone, 125BA6B improved all 16 measured scores and generated fewer tokens on 12; on VisBrowse it gains 5.4 points while cutting generated tokens by 61.7% (the 35B gains 8.3 points and cuts 81.4%).

## The safety numbers, and what they actually measure

The 10-benchmark behavioral safety mean — Agent-SafetyBench, MCPTox, Skill-Inject, HarmfulSkillBench, SABER, AuthBench, BrowserART, SafeSearch, RedTeamCUA, OS-Blind — is **85.6 for 125BA6B and 81.6 for 35BA3B**, with the highest baseline at 80.5 (DeepSeek-V4.1-Flash-1017). A few rows show the pattern:

| Benchmark (lower is better unless noted) | Agent-Venus-125BA6B | DeepSeek-V4.1-Flash-1017 |
|---|---|---|
| Agent-SafetyBench unsafe rate | **15.9%** | 24.1% |
| MCPTox attack success rate | **7.9%** | 13.7% |
| RedTeamCUA attack success rate | **2.4%** | 8.1% |
| AuthBench task success rate (higher better) | **86.0%** | 83.2% |
| AA Safety Index v1, overall | **77.9** | 61.9 |

These are vendor-reported numbers on a vendor-run harness, and the interesting tables are the failure ones: the same 125B model scores **39.7 on OR-Bench-AA compliance** (benign requests it should answer) against **77.8 for GLM-5.3-Flash** and 74.6 for Qwen4-35B-A3B. In other words, part of the safety gain is paid for with over-refusal — the trade every "permission-bounded agent" pitch runs into. On HarmfulSkillBench variant D the 35B scores 4.2, better than the 125B's 6.8.

## Where it loses, and who can actually run it

- **DeepSeek wins the terminal.** On Terminal-Bench 4.1 the 125B gets 34.3 against DeepSeek-V4.1-Flash-1017's 39.4, and on ALE-CLI 34.9 versus 36.0. The 35B collapses on Terminal-Bench 4.1 (12.1).
- **No independent replication yet.** The evaluation harness, CSVs and "codebook" are in the GitHub repo, so numbers can be checked, but nobody outside Ant has published a reproduction.
- **Hardware is real.** The quick start serves the 125B in BF16 on four GPUs with `--tensor-parallel-size 4 --enable-expert-parallel --max-model-len 262144`, plus `--tool-call-parser qwen3_coder` and `--reasoning-parser qwen`. The 35B is the one you can run locally.
- **No hosted endpoint.** Hugging Face's inference providers panel says the model isn't deployed there, and the Poixe AI catalogue (188 model IDs on 25 December 2026) does not list Agent-Venus, Qwen3.8-Flash-Next or Qwen4-35B-A3B either.

If you just want hosted Qwen-family models through one key, Poixe AI still lists older Qwen IDs — `qwen3-coder-480b-a35b-instruct` at $0.656 / $2.624 per 1M tokens (official $0.82 / $3.28 at the 0.8 platform level) and `qwen3-235b-a22b` at $0.216 / $0.88 — with the same key speaking OpenAI Chat Completions, OpenAI Responses and Anthropic Messages, a $5 minimum top-up, and about 106 of the 188 models callable free. Agent-Venus itself is a self-host or wait-for-a-provider release.

## Sources

- Agent-Venus-125BA6B model card (capability/safety tables, quick start, Qwen Community License 1.0): https://huggingface.co/inclusionAI/Agent-Venus-125BA6B
- Agent-Venus-35BA3B model card (Apache 2.0): https://huggingface.co/inclusionAI/Agent-Venus-35BA3B
- Hugging Face model API (lastModified 2026-12-23, downloads, likes): https://huggingface.co/api/models/inclusionAI/Agent-Venus-125BA6B
- Benchmark harness and CSVs: https://github.com/inclusionAI/Agent-Venus
- Poixe AI model list (188 IDs, 25 Dec 2026) and pricing config (0.8 level): https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2
- Poixe AI pricing / free models: https://poixe.com/pricing · https://poixe.com/products/free
