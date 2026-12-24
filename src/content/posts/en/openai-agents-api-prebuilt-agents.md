---
title: "OpenAI Agents API adds three prebuilt engineering agents: code review, CI diagnosis and security review (December 2026)"
pubDatetime: 2026-12-24T08:30:00Z
modDatetime: 2026-12-24T08:30:00Z
description: "OpenAI published three prebuilt agents in the Agents API beta on 23 December 2026: openai-code-review-v1, openai-ci-v1 and openai-security-v1, each with a model, instructions and read-only GitHub tools drawn from OpenAI's internal PR and CI tooling. Here are the agent IDs, the inputs each one needs, the GitHub token scopes, the billing rules, five real limitations, and why a relay key cannot run them."
tags: [openai, agents-api, code-review, ci, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/openai-agents-api-prebuilt-agents-cover.png"
---

![OpenAI Developers API docs card for the Code review agent](../../../assets/images/blog/openai-agents-api-prebuilt-agents-cover.png)

*OpenAI's official docs card for the prebuilt code review agent, published with the other two prebuilt agents on 23 December 2026.*

OpenAI added three prebuilt agents to its Agents API public beta on **23 December 2026**: a pull-request code review agent, a CI diagnosis agent and a security review agent. Each ships with a model, instructions and read-only GitHub tools, and the docs say they draw on "many of the prompts, skills, and configurations we use in OpenAI's internal tools and agents" for pull-request and CI work. In plain terms, these are OpenAI's own engineering agents sold as templates — you create a session, pass a PR or a failed GitHub Actions run, and get a Markdown report back.

## The three agents at a glance

| Agent | Agent ID | What you put in `input` | GitHub read access | Defaults worth knowing |
|---|---|---|---|---|
| Code review | `openai-code-review-v1` | PR URL, `base_tip`, `head`, `merge_base` (full SHAs) and `changed_files` | Contents, Pull requests | Subagents off |
| CI diagnosis | `openai-ci-v1` | Repository `OWNER/REPO` and the GitHub Actions run ID | Contents, Actions | Reasoning effort `"high"`, subagents off |
| Security review | `openai-security-v1` | Repository, PR number, merge-base and head SHAs, the diff, plus allowed paths | Contents only | Subagents off |

All three are documented under [Prebuilt agents](https://developers.openai.com/api/docs/guides/agents-api/configuration#start-with-a-prebuilt-agent), run without a sandbox (`environment: {"type": "none"}`), and talk to GitHub through a credential stored in a **vault** — the docs point it at the read-only MCP server `https://api.githubcopilot.com/mcp/readonly`, so the agents can read but never push, comment or merge.

## How a session actually runs

The flow is the same for all three, per the [code review](https://developers.openai.com/api/docs/guides/agents-api/prebuilt-agents/code-review) and [CI diagnosis](https://developers.openai.com/api/docs/guides/agents-api/prebuilt-agents/ci-diagnosis) pages:

1. Create a fine-grained GitHub token with **read** access to Contents plus Pull requests (code review), Contents plus Actions (CI), or Contents only (security). Set it as `GITHUB_TOKEN` on the server next to `OPENAI_API_KEY`.
2. Create a vault and store the token as a credential against that MCP URL.
3. Call `client.beta.agents.sessions.create({ agent_id, environment: { type: "none" }, vault_ids: [...], input })`.
4. Poll `GET /v1/agents/sessions/{session_id}/turns` until the turn is completed, failed or cancelled, then read `GET /v1/agents/sessions/{session_id}/items` and take the report from the final assistant message.

The quickstart has two requirements that are easy to miss. The API key needs the scopes `api.agents.read` and `api.agents.write` for session operations, plus `api.responses.write` for model inference, and the SDKs set the `OpenAI-Beta: agents=v1` header for you — so a hand-rolled HTTP client has to send it itself.

![OpenAI docs page for the Security review agent, showing the GitHub token steps and vault code](../../../assets/images/blog/openai-agents-api-prebuilt-agents-2.png)

*The [Security review agent](https://developers.openai.com/api/docs/guides/agents-api/prebuilt-agents/security-review) docs page: a fine-grained token with read access to Contents, stored in a vault before the session starts.*

## Five limitations the docs admit

- **The security agent cannot fetch the diff itself.** Its only GitHub tool is `get_file_contents`, which reads files at the merge-base and head commits but cannot pull the PR diff. You have to paste the diff and an approved path list into `input`; if a policy file sits outside that list, the report will flag the missing evidence instead of looking it up.
- **The CI agent cannot retry jobs or change code.** It reads logs, finds the first relevant error and compares earlier runs; a skipped test or a cache hit does not count as a pass, and one successful retry does not prove flakiness. GitHub keeps the same run ID across reruns, so the agent re-checks the run attempt and commit SHA before reporting — if either changed, you need a new diagnosis.
- **Code review stops if the snapshot moves.** It verifies the base tip, head commit and changed-file count against GitHub before and after the review; if any of them changed mid-run, the report is abandoned and you refresh the PR details.
- **You cannot edit a prebuilt agent's saved config.** Overrides go on the session, next to `agent_id`: `agent.instructions` replaces the prebuilt instructions entirely, `agent.tools` replaces the whole tool list including the GitHub tools, and `agent.model` swaps the model. Setting `agent.instructions` to nudge the agent wipes the original prompt rather than appending to it.
- **Subagents cost money and are off by default.** Setting `agent.multi_agent.enabled` to `true` with `max_concurrent_subagents: 2` lets one subagent check callers while another checks tests, but that is extra tokens. A second independent review is a separate session, not a subagent.

## What it costs

The [Agents API pricing page](https://developers.openai.com/api/docs/guides/agents-api) is short: model usage is billed at the selected model's API rates, OpenAI tools at their standard rates, and OpenAI-hosted sandboxes at standard container rates. Since the prebuilt agents default to no sandbox and use only read-only GitHub tools, your bill is essentially tokens — one review of a medium PR with reasoning effort `high` on CI diagnosis is not a single request, it is a whole session of log fetches and comparisons. The docs also point to the observability guide for token usage and prompt caching if you want to see how much input a turn reused.

## Can you run them through a relay? No — and here is the check

These agents are not plain Chat Completions calls, so an OpenAI-compatible relay does not serve them. On 24 December 2026, `POST https://api.poixe.com/v1/agents/sessions` returned `404 page not found`, the same answer as a deliberately nonexistent path, while `/v1/chat/completions` and `/v1/responses` both answered with a key error (routes exist). To use `openai-code-review-v1` you need an OpenAI Platform key with the `api.agents.*` scopes.

That does not make a relay useless for the same job. Poixe listed **188 models on 24 December 2026** at official list price × 0.8 with top-ups from $5, and the review loop these agents run — fetch the diff, read the surrounding files, rank findings — is something you can build yourself against the Chat Completions or Responses endpoint, with any model in the list. You will be writing the prompts and tool loop that OpenAI is giving away here for free, which is a fair trade only if you also want custom tools or a non-OpenAI model.

## Sources

- OpenAI Developers, [Agents API — Configuring Agents (Start with a prebuilt agent)](https://developers.openai.com/api/docs/guides/agents-api/configuration), [Code review agent](https://developers.openai.com/api/docs/guides/agents-api/prebuilt-agents/code-review), [CI diagnosis agent](https://developers.openai.com/api/docs/guides/agents-api/prebuilt-agents/ci-diagnosis), [Security review agent](https://developers.openai.com/api/docs/guides/agents-api/prebuilt-agents/security-review), [Agents API overview and pricing](https://developers.openai.com/api/docs/guides/agents-api) and [Quickstart](https://developers.openai.com/api/docs/guides/agents-api/quickstart) (read 2026-12-24)
- OpenAI Developers, [Agents API announcement in the changelog](https://developers.openai.com/api/docs/changelog) (public beta entry; the prebuilt agent pages themselves carry no date)
- Third-party coverage of the 23 December release: [Midnight AI](https://www.midnightai.dev/2026/12/openai-agents-api-prebuilt-agents.html), [Aileron Daily](https://ailerondaily.com/openai-adds-three-prebuilt-agents-to-its-agents-api-beta-that-review-pull-requests-diagnose-failed-tests-and-check-code-for-security-problems) and [AI Model Tracker](https://aimodeltracker.com/article/openai-ships-prebuilt-code-review-agent-0e4be0b7)
- Poixe AI, `GET https://api.poixe.com/v1/models` (188 IDs) and `POST https://api.poixe.com/v1/agents/sessions` (404) checked 2026-12-24; [Pricing](https://poixe.com/pricing)
- Related on this blog: [Anthropic-compatible API endpoint](/blog/posts/en/anthropic-compatible-api-endpoint/) and [AI code review pricing 2026](/blog/posts/en/ai-code-review-pricing-2026/)
