---
title: "Codex CLI invalid_prompt: \"your prompt was flagged as potentially violating our usage policy\" — why harmless prompts fail and 7 fixes (December 2026)"
pubDatetime: 2026-12-25T08:30:00Z
modDatetime: 2026-12-25T08:30:00Z
description: "Codex CLI and the Codex app reject even \"Reply only with OK\" with invalid_prompt in December 2026. Reports since 24 December cluster on GPT-6-family models under ChatGPT sign-in while GPT-5.6 still answers. What the error means, the isolation tests other users ran, and the seven things that actually get you coding again — including the API-key route and what we measured on api.poixe.com."
tags: [codex, openai, troubleshooting, api-gateway, cli]
draft: false
ogImage: "../../../assets/images/blog/codex-invalid-prompt-error-cover.png"
---

![GitHub issue openai/codex#70437 reporting invalid_prompt on harmless prompts, screenshot 25 December 2026](../../../assets/images/blog/codex-invalid-prompt-error-cover.png)

*openai/codex issue #70437, opened 24 December 2026: "Reply only with OK" rejected with invalid_prompt.*

If Codex answered you with this on 24 or 25 December 2026, you are not alone and you did nothing wrong:

> Invalid prompt: your prompt was flagged as potentially violating our usage policy. Please try again with a different prompt: https://platform.openai.com/docs/guides/reasoning#advice-on-prompting

The message looks like a moderation block on your text. The evidence in the issue tracker says it is not: accounts with the same prompt get blocked on every GPT-6-family model and answered normally on GPT-5.6, in the same session, on the same machine. Open a fresh blank session, type `hi`, and the block still fires.

## What is actually happening

Three details from the reports matter:

- Codex labels the failure `codex_error_info: "invalid_prompt"` and the request fails **after** the turn starts — one Windows user traced it to `response.in_progress` followed by `invalid_prompt` about 1.8 seconds later, with the WebSocket warmup succeeding in ~40ms.
- It tracks the **model**, not the prompt. In a clean `CODEX_HOME` containing only `auth.json`, with no `config.toml`, plugins, skills, MCP servers, memories or `AGENTS.md`, and an empty working directory: `gpt-6.3-astra`, `gpt-6.2-sol`, `gpt-6.1-sol` and `gpt-6-luna` all failed, while `gpt-5.6-luna`, `gpt-5.6-sol` and `gpt-reserve` returned `2` or `OK` on the same account. Replacing the system instructions with a five-word file changed nothing.
- Everything local was ruled out: logging out and back in, switching proxy exit nodes, a clean config directory, `codex doctor` passing connectivity (HTTP 101 on the Responses WebSocket), and chatgpt.com working normally on the same account. The users' conclusion — a server-side false positive or an account/model-route restriction on the Codex path — is a diagnosis from logs, not an OpenAI statement. OpenAI has not confirmed a cause.

![GitHub search results for the exact error text in openai/codex, screenshot 25 December 2026](../../../assets/images/blog/codex-invalid-prompt-error-2.png)

*GitHub search, 25 December 2026: 83 issues in openai/codex contain the error text, 58 mention invalid_prompt.*

The scale on 25 December 2026: a GitHub search inside `openai/codex` returned **83 issues** containing the error sentence and **58** mentioning `invalid_prompt`, going back months (#45339, #51242, #60583, #60788). What is new is the clustering: #69987 (22 December), #70437 (24 December, 01:17 UTC), #70486 (24 December, 07:29 UTC, GPT-6.3 Astra), #70685 (25 December, 06:28 UTC, three GPT-6.3/6.2 variants, eight failures across three conversations). The reporter of #70437 went from working at 15:00 UTC on 23 December to failing at 02:40 UTC on 24 December.

## Why December is worse than earlier waves

The usual advice in those issues is "switch to GPT-5.6 Sol". That escape hatch is closing. OpenAI's Codex models page says GPT-5.6 Sol and GPT-5.6 Terra were **removed from the model picker on 2 December 2026** for most users, and starting **23 December** Codex automatically switches affected threads — GPT-5.6 Sol to GPT-6.2 Sol, GPT-5.6 Terra to GPT-6.1 Terra. Accounts that still have 5.6 access (the documented exceptions are Daybreak Blue and UAE inference residency) can select it with `codex -m gpt-5.6-sol`; everyone else is now pushed onto exactly the model family that the false positive hits.

## The 7 fixes, ranked by what the reports show

| # | Action | Does it work? |
|---|---|---|
| 1 | Switch to a model outside the GPT-6 family: `/model` in the TUI, `codex -m gpt-5.6-sol`, or `model = "gpt-5.6-sol"` in `~/.codex/config.toml` | Most consistent workaround in every report; temporary, because 5.6 is retiring |
| 2 | Retry the same turn | Works "most of the time" for intermittent accounts — one harness added automatic retry on this exact error; useless for hard account-level blocks |
| 3 | Start a new thread or `/clear` | Helps some accounts; the 24 December reports reproduce in a brand-new blank session |
| 4 | Shorten or compress the prompt | Sometimes helps; contradicts the evidence that content is not the trigger, so treat it as luck |
| 5 | Change reasoning effort | Mixed: in #70685, medium effort succeeded while higher effort failed. Not a fix |
| 6 | Re-login, new `CODEX_HOME`, different proxy | Ruled out in the isolation matrix — do not burn an evening on it |
| 7 | Report it: `/feedback` in Codex, then an issue on openai/codex | Not a fix, but the reporter of #43058 says OpenAI Support confirmed that the feedback session ID plus the turn/session information is enough to log a suspected mistaken safety block |

Two things not to do: do not rewrite ordinary code prompts to dodge "unsafe" words (the block is not reading them), and do not assume your account is banned — chatgpt.com keeps working.

## The API-key route, and what we measured

Codex sessions authenticated with an API key take a different path from ChatGPT sign-in. OpenAI's own docs draw that line explicitly elsewhere: when GPT-5.5 retired from Codex for ChatGPT users, the note says "The OpenAI API and Codex sessions authenticated with an API key aren't affected." A custom provider is documented config — `base_url`, `wire_api = "responses"`, `env_key` — in the gateway guide.

So we ran the same trivial prompt through the OpenAI Responses protocol on a relay, on 25 December 2026:

| Request | Model | Result |
|---|---|---|
| `POST https://api.poixe.com/v1/responses` (`input: "Reply only with OK"`) | `gpt-6.3-astra` | **200**, output text `OK` |
| `POST https://api.poixe.com/v1/chat/completions` (same prompt) | `gpt-6.3-astra` | **200**, content `OK`, 15 total tokens |

That is one request, not a guarantee: it shows the block is tied to the ChatGPT-authenticated Codex route rather than to the model itself. It also costs money — on Poixe, which bills official price × 0.8 and lists 188 models (25 December 2026), `gpt-6.3-astra` works out to $6.40 input / $32.00 output per million tokens after the discount, `gpt-6.2-sol` to $1.60 / $8.00, and `gpt-6-luna` to $0.08 / $0.40 — against a $5 minimum top-up and a 120-second request cap on the main endpoint. If you only need to unblock a subscription workflow for an hour, switching to `gpt-6.2-sol`/`gpt-6-luna` is cheaper than moving the session to an API key.

If you do move it, the config is a two-table edit (the pattern is in the [Codex CLI with Poixe setup](/blog/posts/en/codex-cli-poixe-ai-setup/) guide): a `[model_providers.*]` block with `base_url = "https://api.poixe.com/v1"`, `wire_api = "responses"`, `env_key = "POIXE_API_KEY"`, and `model_provider` plus `model` at the top of the file.

## Sources

- [openai/codex issue #70437 — Codex suddenly rejects harmless prompts with invalid_prompt on December 24, 2026](https://github.com/openai/codex/issues/70437) — original report and the cross-model isolation matrix in the comments (24 December 2026)
- [openai/codex issue #70685 — Suspected false-positive policy filtering across Codex conversations and models](https://github.com/openai/codex/issues/70685) (25 December 2026) and [#70486](https://github.com/openai/codex/issues/70486) (24 December 2026)
- [openai/codex issue #67637 — Account-specific false positive: GPT-6 models reject all prompts while GPT-5.6 works](https://github.com/openai/codex/issues/67637) (closed) and [#43058](https://github.com/openai/codex/issues/43058) — retry and prompt-compression notes, support feedback ID
- GitHub issue search for the error text in `openai/codex` — 83 results containing the sentence, 58 mentioning `invalid_prompt`, checked 25 December 2026
- [Codex docs — Models](https://learn.chatgpt.com/docs/models) — GPT-5.6 Sol/Terra retirement (picker removal 2 December 2026, automatic switch 23 December 2026), `codex -m`, `/model`
- [Codex docs — Configuration reference](https://learn.chatgpt.com/docs/config-file/config-reference) — `model` key; [Connect to a gateway](https://learn.chatgpt.com/docs/enterprise/connect-to-a-gateway) — `base_url`, `wire_api`, `env_key`
- [Codex docs — Developer commands](https://learn.chatgpt.com/docs/developer-commands) — `/model`, `/feedback`
- [OpenAI API docs — Reasoning: Advice on prompting](https://developers.openai.com/api/docs/guides/reasoning#advice-on-prompting) — the page the error links to
- Poixe AI: [model list](https://api.poixe.com/v1/models) (188 models, 25 December 2026), [pricing](https://poixe.com/pricing), [Codex CLI setup docs](https://docs.poixe.com/en/use-cases/code/codex); `/v1/responses` and `/v1/chat/completions` tests run against `api.poixe.com` on 25 December 2026
