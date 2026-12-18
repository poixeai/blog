---
title: "Anthropic lets Claude Platform builders offer zero data retention: what EFS ZDR covers, and what it doesn't"
pubDatetime: 2026-12-18T02:01:00Z
modDatetime: 2026-12-18T02:01:00Z
description: "On December 17, 2026 Anthropic opened Enterprise Frontier Safeguards ZDR to companies building on the Claude Platform, in public beta: no retention by Anthropic or the cloud provider, no human review, no training. The three guarantees, the two storage models, eligibility rules, and the catch for anyone calling Claude through a relay."
tags: [claude, api-security, data-retention, anthropic]
draft: false
ogImage: "../../../assets/images/blog/claude-api-zero-data-retention-efs-cover.png"
---

![Anthropic's diagram comparing legacy ZDR with EFS ZDR](../../../assets/images/blog/claude-api-zero-data-retention-efs-cover.png)

*Anthropic's comparison: legacy ZDR screens each request with classifiers; EFS ZDR adds automated safety monitoring that looks across requests. Image: Anthropic, December 2026.*

On December 17, 2026, Anthropic opened [Enterprise Frontier Safeguards](https://claude.com/resources/articles/zero-data-retention-with-enterprise-frontier-safeguards) (EFS) zero data retention to companies building on the Claude Platform: **builders can now offer ZDR to their own eligible customers**, in public beta. Until now EFS ZDR only covered a company's internal use of Claude; partners such as Blitzy, Grok Build and Harvey had been testing it with their customers in private beta.

That difference matters if you ship a product with Claude inside it: your customers usually cannot sign an Anthropic contract of their own, so their questions about "where does our data go" used to end at your data retention policy. Now there is a way to answer them with Anthropic's guarantees attached.

## The three guarantees

From Anthropic's announcement, EFS ZDR provides:

- **Zero data retention.** Neither Anthropic nor your cloud provider retains your customers' data. The storage owner (your customer or your company) configures access policies and audit logging and encrypts safety data with its own keys.
- **No human review by Anthropic or your cloud provider.** Only automated safety monitoring and the storage owner access stored inputs and outputs.
- **We never train on your data.** Inputs and outputs are used only for automated safety monitoring, never for model or classifier training.

The customer or the builder brings the storage for inputs and outputs; once delivered there, neither Anthropic nor the cloud provider keeps a copy.

## Legacy ZDR vs EFS ZDR

ZDR has historically relied on classifiers that screen individual requests for misuse. Anthropic's point is that serious attacks are usually split across many queries, and each single request can look harmless on its own. EFS adds a second layer, **automated safety monitoring**, which looks for misuse patterns across requests.

The catch is where that monitor reads from. Under EFS, it analyses data stored entirely on infrastructure controlled by your customer or your company — not inside Anthropic. When monitoring flags a risk it creates a **Safety Case** for the storage owner to review, not for Anthropic.

![Architecture diagram of EFS ZDR: your product talks to Claude, safety data is written to your own cloud storage](../../../assets/images/blog/claude-api-zero-data-retention-efs-2.png)

*Where the bytes live in EFS ZDR. Anthropic receives safety correspondence and monitoring metadata (harm scores, policy categories, record IDs, case status, transcript IDs, the Safety Case response) and never inputs, outputs or excerpts. Image: Anthropic.*

## Two storage options

| Option | Who stores safety data | Who reviews Safety Cases | Who holds EFS ZDR |
|---|---|---|---|
| Your customer manages | The customer's own cloud account | The customer's team; you only see the cases | Your customer |
| You manage | Your company's cloud account | Your team, on the customer's behalf; your team can see flagged inputs and outputs | Your company |

In both cases the storage owner uses Amazon S3 or Google Cloud Storage in its own account, billed as usual by the cloud provider. On Amazon Bedrock and Claude on Google Cloud (Google Managed), Anthropic says the content stays fully inside the cloud perimeter.

## User Profiles: telling customers apart

To give one customer ZDR without giving all of them the same treatment, you send a **User Profile** with each request you make on their behalf. It is an ID you assign — it does not need to include the customer's real name, and it is optional. You mark which customers are eligible and route their traffic to an EFS workspace.

Anthropic's note on why it wants the ID: if it ever needs to act on misuse under the Usage Policy, User Profiles let it restrict one customer instead of your entire organisation. Internal use of Claude does not need them.

## Eligibility and availability

- **Both sides must be eligible.** Your company and your customers each need to pass the eligibility check; the docs point to `platform.claude.com/docs/en/manage-claude/user-profiles/check-eligibility`.
- **If you are not eligible yet**, those customers can still use Claude under the default data retention policy; you can register interest or talk to an account team.
- **Where it runs today** (public beta): the native Claude Platform, Claude Platform on AWS, Amazon Bedrock and Claude on Google Cloud. Microsoft Foundry support is "coming soon". Accenture, KPMG and PwC are listed as consulting partners for deployment.
- **Scale claims**: Anthropic says EFS was developed with more than 100 customers, including a quarter of the Fortune 100, and names Claude Fable 5.2 as an example of the frontier models available under it.

## What it means if you call Claude through a relay

EFS ZDR is a contract between Anthropic and a company on the Claude Platform — it is not a request parameter or a toggle on an API key. If you call Claude through a proxy your customer has no Anthropic relationship at all, and the toolchain is: customer → your product → the relay → Anthropic.

Aggregators such as Poixe AI are in that last hop themselves: one key gives access to Claude models (`claude-fable-5`, `claude-fable-5-1`, `claude-opus-5` and others among the 185 models listed on December 18, 2026) at 8 折 off official prices. But your retention terms in that setup are the relay's policy plus whatever terms it has negotiated upstream. Poixe's documentation, checked December 18, 2026, does not publish a ZDR or data-retention clause. So for a deal that actually requires ZDR, the direct Claude Platform route with an eligible EFS workspace is the one with a contract you can hand to your customer's legal team; a relay is fine for everything that does not need that paper.

## Sources

- Anthropic — Offer zero data retention with Enterprise Frontier Safeguards to your eligible customers (December 17, 2026): https://claude.com/resources/articles/offer-zero-data-retention-with-enterprise-frontier-safeguards
- Anthropic — Zero data retention with Enterprise Frontier Safeguards (product page): https://claude.com/resources/articles/zero-data-retention-with-enterprise-frontier-safeguards
- Claude Platform docs — EFS eligibility: https://platform.claude.com/docs/en/manage-claude/user-profiles/check-eligibility
- Claude Platform docs — Enterprise Frontier Safeguards setup: https://platform.claude.com/docs/en/manage-claude/enterprise-frontier-safeguards/platforms
- Anthropic — Data retention practices for covered models: https://support.claude.com/en/articles/15425996-data-retention-practices-for-covered-models
- Poixe docs: https://docs.poixe.com/ · Poixe model list: https://api.poixe.com/v1/models (checked 2026-12-18)
