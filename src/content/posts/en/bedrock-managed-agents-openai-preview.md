---
title: "Amazon Bedrock Managed Agents for OpenAI (preview): the Codex agent loop on IAM, no OpenAI API key"
pubDatetime: 2026-12-29T04:15:00Z
modDatetime: 2026-12-29T04:15:00Z
description: "AWS opened a preview of Bedrock Managed Agents for OpenAI on December 28: OpenAI's Codex harness runs as a managed service, requests are signed with SigV4 instead of an API key, and the API sits under /openai/v1/. Four regions, three execution environments, no separate BMA charge — and the GPT-6.3 Astra math against an 8.0 折 relay."
tags: [bedrock, aws, openai, codex, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/bedrock-managed-agents-openai-preview-cover.png"
---

![AWS Machine Learning Blog featured image: Introducing Amazon Bedrock Managed Agents for OpenAI (preview)](../../../assets/images/blog/bedrock-managed-agents-openai-preview-cover.png)

*AWS's announcement graphic for the preview, published 2026-12-28.*

If you have ever written an agent loop, you know the loop is the boring half. AWS's answer, announced on December 28, 2026, is **Amazon Bedrock Managed Agents for OpenAI (BMA)**: OpenAI's Codex harness — the loop behind Codex, not just the model — runs as a managed service on Bedrock, and the credential you sign requests with is an IAM role, not an OpenAI API key.

## What actually launched

- **Status:** preview, no separate BMA charge. You pay for OpenAI model inference at Amazon Bedrock pricing plus whatever AWS resources your agent touches.
- **API shape:** it follows OpenAI's Agents API, with every path under `/openai/v1/` — for example `POST /openai/v1/agents` for a saved agent, then sessions and messages.
- **Auth:** every request is signed with AWS Signature Version 4 (SigV4) using IAM role credentials. The docs are explicit: "You don't need an OpenAI API key."
- **Regions:** four — `ap-south-1` (Mumbai), `us-east-1`, `us-east-2`, `us-west-2`.
- **What BMA runs for you:** the agent loop, session storage, context compaction, subagent orchestration (opt in with `multi_agent`), skills discovery, and tool routing.

![Amazon Bedrock User Guide page for Bedrock Managed Agents for OpenAI (preview), captured 2026-12-29](../../../assets/images/blog/bedrock-managed-agents-openai-preview-2.png)

*The Bedrock User Guide page, captured 2026-12-29. The SigV4 line in the third paragraph is the whole pitch.*

## Sessions, tools, and where your code runs

A **session** is a conversation stored by the service; it survives across messages, hours or days, and several clients can work in the same one. A new session starts fresh — context does not carry over. Each message starts a **turn**, and every turn leaves **items** (messages, reasoning summaries, command executions, MCP calls) that you can read afterwards, each tagged with its `turn_id`.

Commands and local tools need an execution environment, and there are three:

| Environment | `environment.type` | What you operate | Pick it when |
|---|---|---|---|
| None | `none` | Nothing | Conversation, structured output, images, or remote MCP tools only |
| AgentCore Runtime | `aws_bedrock_agentcore` | The runtime, its ECR image, its execution role | You want an isolated container per session without running hosts |
| Self-hosted | `self_hosted` | A machine, its network, one `codex exec-server` per session | Files or tools exist only on a particular machine |

The exec server opens an *outbound* TLS connection to BMA and accepts no inbound connections. Local MCP servers run over STDIO inside that environment and are exposed only through `allowed_tools`; remote MCP tools go through Amazon Bedrock AgentCore Gateway and work even with `environment.type: none`. Skills are folders containing a `SKILL.md`, discovered from `environment.capability_directories`.

## Model IDs need a geography prefix

This is the first thing that breaks a copy-pasted example. BMA names models by a Bedrock **cross-Region inference profile ID**, and it refuses a foundation model ID with no geography prefix such as plain `openai.gpt-5.4`. Application inference profile ARNs are not supported either.

| Prefix | Where it works | Example |
|---|---|---|
| `us.` | US Regions only | `us.openai.gpt-5.4` |
| `in.` | Asia Pacific (Mumbai) only | `in.openai.gpt-5.6-terra` |
| `global.` | Any commercial Region | `global.openai.gpt-5.4` |

The docs' own examples use `global.openai.gpt-5.4`. Outside the US you want a `global.` profile; Mumbai only offers `global.` profiles plus `in.openai.gpt-5.6-terra` and `in.openai.gpt-5.6-luna`. Also note: BMA does not check a model's capabilities when you create a session — an ID Bedrock doesn't recognise is accepted at create time and fails the first turn with `invalid_request`.

## What it costs

During the preview there is no line item for BMA itself. The bill comes from two places:

1. **Model inference at Amazon Bedrock pricing.** For GPT-6.3 Astra (launched December 11, 1,050,000-token context, 130,000 max output), the model card lists:

| Per 1M tokens, GPT-6.3 Astra (USD) | Bedrock In-Region | Bedrock Global CRIS | Poixe AI (list × 0.8) |
|---|---|---|---|
| Input, ≤272K | 8.80 | 8.00 | 6.40 |
| Cache read | 0.44 | 0.40 | 0.32 |
| Cache write | 11.00 (30-min) | 10.00 (30-min) | 8.00 (12h: 16.00) |
| Output, ≤272K | 44.00 | 40.00 | 32.00 |
| Input, >272K | 17.60 | 16.00 | 6.40 |
| Output, >272K | 66.00 | 60.00 | 32.00 |

2. **AWS resources.** AgentCore Runtime, ECR, S3, CloudWatch Logs and networking are billed separately — and the docs warn that the `s3-files` example creates a NAT gateway billed by the hour while the stack exists.

Look at the last two rows. On short prompts, Poixe's 8.0 折 price for `gpt-6.3-astra` is 20% under Bedrock's global rate and 27% under in-region. Past 272K input tokens Bedrock doubles the input price and raises output from $40 to $60; the Poixe price list (checked 2026-12-29) has exactly one input/output pair for the model, with no long-context tier. BMA compacts context for you, which usually keeps a session in the short tier — "usually" is not a billing guarantee.

Two more price details worth reading before you commit: Bedrock's cache-write column is a 30-minute write, while Poixe's list also carries a 12-hour cache-write rate; and CloudTrail records BMA API calls as Bedrock events, with management events logged automatically but data events (sending events, reading items) needing an advanced event selector — and those data events are charged.

## Where it bites

- **Preview means preview.** Subject to change, with pricing explicitly "subject to change at general availability".
- **OpenAI models only.** BMA runs OpenAI models on Bedrock. If your agent is on Claude, Gemini or Qwen, this is not the product (Bedrock's guide lists a separate Claude Managed Agents section).
- **You still operate something.** Either an AgentCore Runtime plus its image and role, or a self-hosted machine and one exec server per session.
- **The sandbox is real.** The docs warn that model-run commands can read files, reach the network and use the exec server's credentials. Limit what that environment can reach.
- **Data stays in the session's Region** in Amazon Bedrock until you delete the session, encrypted with an AWS-owned key by default or a customer KMS key if you set one.

## So who needs it

If your requirement is "inference, session state and audit inside my AWS account, authorised by IAM, visible in CloudTrail", BMA is the shortest path — there is nothing to build, no key to rotate, and a sample repo (`openai-on-aws/bedrock-managed-agents`) to start from. If your requirement is "one key for every vendor's models at the cheapest per-token rate", a relay is still the simpler shape: no AWS account, no Region prefix, no 272K cliff, and Claude, Gemini and Qwen sit behind the same endpoint.

## Sources

- [Introducing Amazon Bedrock Managed Agents for OpenAI (preview) — AWS Machine Learning Blog, 2026-12-28](https://aws.amazon.com/blogs/machine-learning/introducing-amazon-bedrock-managed-agents-for-openai-preview/)
- [Amazon Bedrock Managed Agents for OpenAI (BMA) (preview) — AWS docs: regions, endpoints, charges](https://docs.aws.amazon.com/bedrock/latest/userguide/bedrock-managed-agents-openai.html)
- [BMA prerequisites: selecting a model, inference profile prefixes — AWS docs](https://docs.aws.amazon.com/bedrock/latest/userguide/bedrock-managed-agents-openai-prerequisites.html)
- [GPT-6.3 Astra model card: context, endpoints, pricing — AWS docs](https://docs.aws.amazon.com/bedrock/latest/userguide/model-card-openai-gpt-6-3-astra.html)
- [BMA sample repository — GitHub openai-on-aws/bedrock-managed-agents](https://github.com/openai-on-aws/bedrock-managed-agents)
- [Poixe AI pricing](https://poixe.com/pricing) · `price_v2` checked 2026-12-29
