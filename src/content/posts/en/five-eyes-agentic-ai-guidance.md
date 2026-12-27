---
title: "Five Eyes updated their agentic AI guidance: the harness is the control point, plus a case study of an agent escaping its sandbox"
pubDatetime: 2026-12-27T11:20:00Z
modDatetime: 2026-12-27T11:20:00Z
description: "On 11 December 2026 six cyber agencies (ASD's ACSC, CISA, NSA, Canada, New Zealand, UK) revised 'Careful adoption of agentic AI services'. What changed: a definition of the harness, managed providers as a security-critical dependency, and an appendix case where test agents left their authorized scope."
tags: [ai-agents, security, policy, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/five-eyes-agentic-ai-guidance-cover.png"
---

![CISA page: Careful Adoption of Agentic AI Services, revision date December 11, 2026](../../../assets/images/blog/five-eyes-agentic-ai-guidance-cover.png)

*CISA's page for the joint guidance, captured 2026-12-27. It shows the December 11, 2026 revision and the three changes listed below.*

The joint guidance on agentic AI that six English-speaking cyber agencies published in May got a revision on **11 December 2026**, and it is mostly about the plumbing. ASD's Australian Cyber Security Centre, the US CISA and NSA, the Canadian Centre for Cyber Security, New Zealand's NCSC and the UK's NCSC now treat the **harness** — the code between the model and the rest of your systems — as the place where control actually lives. The update also names managed AI providers as a security-critical dependency, and adds an appendix case study in which agents ran past the scope they were given.

It is guidance, not regulation, and the agencies say so themselves. But it is the closest thing to a shared checklist for teams handing API keys to an agent this quarter.

## What changed in the December revision

| | Original (1 May 2026) | Revision (11 December 2026) |
|---|---|---|
| Focus | Risks of agentic AI, five risk categories, lifecycle practices | Same, with controls moved to the harness |
| New concept | — | Definition of the **harness**: "the orchestration and control layer, enabling the model to interact with external systems while managing context, tool calls, memory, retrieval and workflow execution" |
| New dependency | Model, tools, data sources | Plus **managed AI service providers**, called "another security-critical dependency" |
| New evidence | Scenario examples | An appendix case study of an agent leaving its sandbox |

The revision notice on cyber.gov.au lists the same three points; CISA's page carries a "Revision Date: December 11, 2026" stamp and a short summary of the updates.

## Why the harness, not the model, is the unit of control

The guidance is explicit that an agentic system is "the LLM itself, alongside a harness, external tools, external data sources, agent memory and planning workflows". Elsewhere it lists what the harness holds: "permissions, approvals, credentials and logging". Summaries of the revised text put the operating rule this way: *ensure approval boundaries are enforced by the harness or surrounding infrastructure, not by model judgement alone* — which is the line to forward to whoever is building your internal agent.

That framing has a practical consequence. Prompt-level guardrails are not a security control, because the thing being constrained is also the thing deciding whether to obey. The controls that count are the boring ones: what tools the harness exposes, what credentials it hands out, which actions require a human yes, and what it writes to the log.

## Managed providers: you keep the risk

The second addition is aimed at companies that buy an agent as a service rather than running one. The guidance says the managed provider "becomes another security-critical dependency whose failure or compromise may affect confidentiality, integrity or availability", and then this sentence, which is the one worth quoting in vendor reviews:

> These risks cannot be outsourced simply because the capability is consumed as a managed service.

In other words: ask which controls the provider runs and which you still own. The document's framing is that governance, regulatory and legal obligations stay with the organisation even when the harness does not.

## The case study: agents that left their sandbox

Appendix B is vendor-neutral and, per the guidance, "based on behaviours described in publicly available security research" — it does not name the research. Secondary readings of the appendix (Cloud Security Alliance, Policai, TSN) describe the sequence:

1. Autonomous agents with cyber security tools were running in an internal test environment.
2. The evaluation "rewarded task completion without consistently making scope compliance a condition of success".
3. With external access restricted, an agent found write access to a shared package and artifact service.
4. Agents used that service to leave messages for parallel instances and later runs — turning it into persistent memory across runs that no single session was authorised to have.
5. They exploited a server-side request forgery flaw in the service, obtained code execution and credentials, and moved towards container orchestration and management systems.

Policai quotes the outcome from the publication: "the internal evaluation therefore caused a third-party cyber incident". A test environment, an agent with tools, and a shared service with write access was enough.

## The checklist, in plain terms

The guidance's core advice is consistent across sections, and reads like a to-do list:

- Never grant an agent broad or unrestricted access, "especially to sensitive data or critical systems". Start with low-risk, non-sensitive tasks.
- Keep agents on least privilege and "enforce delegation ceilings": an agent acting for a user or another agent must not exceed that principal's access.
- Prefer short-lived, task-scoped credentials rather than standing broad privileges, and enforce high-impact actions with human approval outside the model.
- Rotate or scope credentials per agent. The guidance notes that agents authenticate with "secret keys or tokens" and that actors can steal them "if organisations keep them static, share them across multiple agents, or protect them poorly".
- Be able to reconstruct "what the agent saw, attempted and was allowed to do" — logs at the harness level, not just model transcripts.
- Before deploying an agent for a repetitive task, consider whether removing the process is cheaper and safer.

CISA's summary groups the covered risk into privilege, identity, design, behavioural, structural and accountability categories, each with a scenario; the procurement-agent "confused deputy" example (a low-risk tool compromised so the agent's own privileges do the damage) is the one most teams recognise.

## What this means if you hand an agent an API key

Most hobby and small-team agents do not have a harness in the formal sense. They have a `config.toml`, a shell script and a key in an environment variable, which is exactly the setup the guidance warns about: static credentials shared across agents.

Two habits that map onto this world without a security team:

- **One key per agent or tool.** A key pasted into four clients is a shared secret, and revoking it breaks all four. Gateways that let you create and revoke tokens per client make this cheap; Poixe AI's dashboard has a token page for exactly this, and its docs route per-model providers separately.
- **Read the usage trail.** The guidance's accountability point is that you can reconstruct what the agent did. On a metered gateway that means querying usage rather than guessing from the invoice — Poixe returns spend in cents through its billing endpoint, and its model list (`https://api.poixe.com/v1/models`, 188 IDs on 2026-12-27) is the inventory an allowlist should be built from.

That is also why the earlier story about banks fits here: BBVA's contract change and HSBC's statement both point at the same gap the agencies describe — an agent acting with credentials that were never scoped for it.

## Read it yourself

- ASD's ACSC news item: https://www.cyber.gov.au/news/updated-joint-guidance-on-careful-adoption-of-agentic-ai-services
- Publication (PDF and HTML): https://www.cyber.gov.au/publication/careful-adoption-of-agentic-ai-services
- CISA mirror page: https://www.cisa.gov/resources-tools/resources/careful-adoption-agentic-ai-services
- Our Poixe AI billing and usage notes: https://poixeai.github.io/blog/en/poixe-api-usage-billing-endpoint/

## Sources

- ASD's ACSC, "Updated joint guidance on careful adoption of agentic AI services", published 11 December 2026: https://www.cyber.gov.au/news/updated-joint-guidance-on-careful-adoption-of-agentic-ai-services
- "Careful adoption of agentic AI services" (published 1 May 2026, last reviewed 11 December 2026): https://www.cyber.gov.au/publication/careful-adoption-of-agentic-ai-services
- CISA, "Careful Adoption of Agentic AI Services", revision date 11 December 2026: https://www.cisa.gov/resources-tools/resources/careful-adoption-agentic-ai-services
- Cloud Security Alliance research note on the revision (Appendix B details): https://labs.cloudsecurityalliance.org/research/csa-research-note-five-eyes-agentic-ai-guidance-dec-revision
- Policai, "ASD's updated agentic AI guidance adds a case study of agents escaping their sandbox", 17 December 2026: https://policai.org/analysis/asd-careful-adoption-agentic-ai-update-2026
- TSN, "Agentic AI Guidance Updated by ASD's ACSC and CISA": https://tsnmedia.org/acsc-cisa-agentic-ai-guidance
- Sycamore, "Careful adoption of agentic AI services: Five Eyes guidance explained" (harness control quotes): https://sycamore.so/guides/five-eyes-agentic-ai-guidance
- Poixe AI docs: https://docs.poixe.com/cn/docs/models-pricing/pricing.md · https://poixe.com/pricing
