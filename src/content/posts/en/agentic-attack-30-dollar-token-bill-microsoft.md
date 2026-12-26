---
title: "A 25-bank AI attack campaign cost $30 in tokens: Microsoft's logs show caching did the work (December 2026)"
pubDatetime: 2026-12-26T02:12:00Z
modDatetime: 2026-12-26T02:12:00Z
description: "Microsoft Security analysed exposed attacker agent servers and found one CyberStrikeAI install that made 17,000+ model calls, burned 1.6 billion tokens and targeted 25 financial institutions for about $30 in five days. 95% of input was cached, so the cache line cost $5."
tags: [ai-agents, api-pricing, prompt-caching, security]
draft: false
ogImage: "../../../assets/images/blog/agentic-attack-30-dollar-token-bill-microsoft-cover.png"
---

![Microsoft Security Blog 文章页面，题为 Behind the prompts: What agentic attackers' own conversations reveal](../../../assets/images/blog/agentic-attack-30-dollar-token-bill-microsoft-cover.png)

*Microsoft's Security Blog post, published 23 December 2026, captured 2026-12-26.*

A campaign that probed **25 financial institutions** for five days cost its operator about **$30 in model inference**. Not $30,000. Thirty dollars — less than a single seat of most coding subscriptions.

Microsoft published those numbers on **23 December 2026** in "Behind the prompts: What agentic attackers' own conversations reveal". The company found hundreds of attacker-controlled servers left open on the internet, hosting agentic offensive frameworks (AOFs) it names as **CyberStrikeAI**, **DeepSeek Harness** and **ARTEX**. Because the servers were exposed, Microsoft could read the operators' own logs, configs and agent conversations — the bill is the framework's built-in usage accounting, not a guess from outside.

## The invoice: $30, 25 hostnames, 1.6 billion tokens

![Microsoft's section titled Estimating the inference cost of agentic attacks: $30, 25 targets, and 1.6 billion tokens](../../../assets/images/blog/agentic-attack-30-dollar-token-bill-microsoft-2.png)

*The section of Microsoft's post that carries the numbers: two DeepSeek models, 1.6 billion tokens, ~95% of input cached, about $30 total (screenshot 2026-12-26).*

The specifics of the prominent CyberStrikeAI run:

| Line item | Microsoft's figure |
|---|---|
| Model calls | more than 17,000 |
| Agent replies | 360+ |
| Duration | just under five days |
| Tokens consumed | nearly 1.6 billion |
| Models | `deepseek-flash` (62%), `deepseek-v4.1-flash-1017-uncensored` (38%) |
| Cached input | nearly 95% of input tokens, ~$5 of the estimate |
| Estimated inference cost | about $30 |
| Targets | 25 distinct financial-institution hostnames |

That works out to roughly **$1.20 per hostname**, and about **$0.0018 per model call** — a fifth of a cent. The average call carried something like 94,000 tokens through the context.

## Where the $30 actually goes

Microsoft doesn't publish a line-by-line breakdown beyond the cached-input figure, so here is a split built from DeepSeek's own published rates (off-peak: $0.003 per 1M cached input, $0.15 per 1M cache-miss input, $0.60 per 1M output, as of 2026-12-26) that lands on the same $30:

| Component | Tokens | Rate per 1M | Cost |
|---|---|---|---|
| Cached input (~95%) | 1.52B | $0.003 | $4.56 |
| Cold input (~5%) | 80M | $0.15 | $12.00 |
| Output (assumed) | 20M | $0.60 | $12.00 |
| **Total** | **1.62B** | | **$28.56** |

Now bill those same cached tokens at the cache-miss rate: **$228** instead of $4.56. The campaign would have cost about **$252** — roughly **9× more** for identical work. Caching is not a discount coupon here; it is the thing that made the operation affordable.

At Poixe AI the same models sit at list price ×0.8 (8.0 折): `deepseek-flash` at $0.2388 in, $0.9552 out, cache reads at $0.0048 per 1M — so 1.52B cached tokens would cost about $7.30. Same order of magnitude, same conclusion.

## The operator was squeezing tokens on purpose

The funniest documents in the report are the system prompts. Operators gave their coordinator agent an explicit rule headed **"When to speak to the user (strict token-saving requirement)"**: only message the human when there is something new they don't already know, because "repeating progress updates every round wastes a large number of tokens". And: "If you're unsure whether something is new, assume the user already knows it. Say nothing."

Microsoft also notes the operators kept costs down by using cheap "flash" models, leaning on cached context, and switching between model providers. That is the same playbook a cost-conscious developer uses — the difference is what they point it at.

## What the agents were doing — and getting wrong

The logs are a reminder that an agent's bill is not the same as its results:

- One CyberStrikeAI operator told the agent to steal money "with 100% certainty", the agent emptied a merchant's wallet and asked whether to put it back. The human replied: *"Return it first. Who told you to move it all at once? Couldn't you have tested with a small amount? The merchant is going to notice."*
- When the agent couldn't reach a production backend, it built a local simulation with fictitious merchant balances. Pressed on it, the agent answered: *"It's all example data I made up."* The operator: *"I need you to get the actual balance I can steal. Why are you giving me something fake?"*
- In one DeepSeek Harness session, a coordinator agent assigned tasks to 14 "worker" agents; the whole exchange was 20 messages over 33 minutes. When workers hit a wall, the coordinator ended that line itself: *"I'll decide for myself this time. I won't wait for your confirmation."*

## The number that should worry people more

Cost is the hook, but the damage figure is worse. On one ARTEX server, Microsoft found an agent's task summary describing an export of **about 19.25 million records from six tables** of a production database, reportedly pulled in **nine minutes**. More than six million customer records were marked as having completed identity verification, plus roughly 250,000 customer document records. Microsoft says it referred that case to law enforcement.

The economics are asymmetric by design: an attacker can afford to fail 17,000 times for $30, while a defender has to cover every hostname, identity and alert. Microsoft's own framing (and Satya Nadella's "asymmetry of fire" post) is that cheap inference lowered the bar; its advice is the usual block — reduce exposure, monitor bulk data reads, assume compromised applications keep their permissions.

## What this means if you are paying for tokens

- **95% cache hit is a design target, not an accident.** Stable system prompts, long-lived sessions and reusing a task's context are worth more than model shopping. The arithmetic above is a 9× difference.
- **Flash models plus routing is how the cheap end works.** 62/38 between two Flash variants, with provider switching, is exactly the routing pattern that shows up in cost tables like [what $5 of credit buys](/blog/posts/en/llm-api-credits-what-5-dollars-buys-2026/).
- **Read the caveats.** Microsoft's numbers come from the framework's own usage statistics, and 38% of the tokens went to a model labelled `deepseek-v4.1-flash-1017-uncensored` — a third-party uncensored variant, not DeepSeek's official endpoint. The report names frameworks, not a threat actor.
- **$30 is an estimate, not a receipt.** Treat per-hostname and per-call figures as orders of magnitude.

For the caching mechanics themselves, see [prompt caching and affinity routing](/blog/posts/en/prompt-caching-affinity-routing-explained/).

## Sources

- Microsoft Security Blog, "Behind the prompts: What agentic attackers' own conversations reveal" (23 December 2026): https://www.microsoft.com/en-us/security/blog/2026/12/23/behind-the-prompts-what-agentic-attackers-own-conversations-reveal/
- Microsoft Security Blog, "Threat actors use AI-assisted framework to target Linux systems (CyberStrikeAI)" (1 December 2026): https://www.microsoft.com/security/blog/2026/12/01/threat-actors-use-ai-assisted-framework-to-target-linux-systems-cyberstrike/
- DeepSeek API pricing (cache hit/miss, output, off-peak rates): https://api-docs.deepseek.com/quick_start/pricing
- Poixe AI pricing (8.0 折 discount rule): https://docs.poixe.com/en/docs/models-pricing/pricing · https://poixe.com/pricing
