---
title: "Web search API pricing 2026: OpenAI and Claude charge $10 per 1,000 searches, Gemini $14 after 5,000 free"
pubDatetime: 2026-12-17T23:22:00Z
modDatetime: 2026-12-17T23:22:00Z
description: "OpenAI's web_search and Claude's web search tool bill $10 per 1,000 calls plus tokens; Gemini grounding is $14 per 1,000 queries with 5,000 free a month. Where the price crossover sits, and which built-in tools a relay will forward."
tags: [web-search, api-pricing, openai, claude, gemini]
draft: false
ogImage: "../../../assets/images/blog/web-search-api-cover.png"
---

![Claude Platform Docs, web search tool: Usage and pricing](../../../assets/images/blog/web-search-api-cover.png)

*Claude Platform Docs, Web search tool, "Usage and pricing" (captured 2026-12-18): $10 USD per 1,000 searches plus token costs.*

Every "answer with sources" feature is billed twice: once for tokens, once for the search itself. All three major vendors now run a hosted web search tool, and the search fee is the part that surprises people — it is per call, not per token, and it does not show up in the model's per-million price. Here is what each one charges, checked against the official docs on December 18, 2026, where their price curves cross, and which built-in tools a gateway actually lets through.

## The per-search fee, side by side

| Vendor | Tool | Fee | What else is billed |
|---|---|---|---|
| OpenAI | `{"type": "web_search"}` in Responses | $10 / 1,000 calls | Search content tokens at the model's rates |
| OpenAI (legacy) | `web_search_preview` on non-reasoning models | $25 / 1,000 calls | Search content tokens are free |
| Claude | `web_search` (`web_search_20250305`, `web_search_20260209`) | $10 / 1,000 searches | Search results count as input tokens, this turn and later turns |
| Gemini | Grounding with Google Search (Gemini 3 and newer) | $14 / 1,000 search requests after 5,000 free per month | Tokens only; Gemini 2.5 and older are billed per prompt |

Two caveats sit under that table. On OpenAI, `gpt-4o-mini` and `gpt-4.1-mini` with the non-preview tool are billed a fixed block of 8,000 input tokens per call for search content. On Claude, a search that fails with an error is not billed, and each search counts as one use regardless of how many results come back.

## OpenAI: $10 per 1,000 tool calls

Add `tools: [{ type: "web_search" }]` to a Responses request and the model decides whether to search. The older `web_search_preview` still works but lacks the newer controls (`filters`, `external_web_access`, `return_token_budget`), and it is the only variant with a $25 per 1,000 price.

The useful knobs are all on the tool or the request:

```python
response = client.responses.create(
    model="gpt-6.3-astra",
    tools=[{"type": "web_search",
            "filters": {"allowed_domains": ["openai.com", "arxiv.org"]},
            "search_context_size": "medium"}],
    input="What changed in today's release?",
    include=["web_search_call.action.sources"],
)
```

`filters` takes up to 100 `allowed_domains` or up to 100 `blocked_domains` (bare domains without the scheme, subdomains included; Responses API with the `web_search` tool only). `search_context_size` is `low`, `medium` or `high` and changes how much retrieved context the model reads, not the tool price. `max_tool_calls` at the top level caps all built-in tools in one response combined, and `sources` returns the full list of URLs consulted, not just the inline `url_citation` annotations.

## Claude: $10 per 1,000 searches, plus the tokens

Claude's web search tool is added to `tools` on a Messages request; settings such as `max_uses`, domain lists and `user_location` live on the tool object. A single-fact question typically takes 1–3 searches, comparative research 10 or more, so `max_uses` is the cost lever: failed searches count against the limit and overrunning it returns a `web_search_tool_result` error with `max_uses_exceeded`.

```json
{"type": "web_search_20250305", "name": "web_search", "max_uses": 5,
 "allowed_domains": ["example.com"], "user_location": {"country": "US"}}
```

`allowed_domains` or `blocked_domains`, never both — sending both returns a 400. Citations are always on, and the citation fields `cited_text`, `title` and `url` do not count toward input or output tokens; the searched pages themselves do, in this turn and in later turns if you keep them in history. Usage shows up as `server_tool_use.web_search_requests`, and the tool is available on every model, eligible for zero data retention and HIPAA, and usable inside Message Batches (where Anthropic throttles searches per organization).

## Gemini: $14 per 1,000 after 5,000 free

Google's grounding is priced per search query the model decides to run, for Gemini 3 and newer. The first 5,000 search requests each month are free across all Gemini 3+ models; after that it is $14 per 1,000 search requests. If one prompt triggers several queries, each one bills — Google's own example counts "UEFA Euro 2024 winner" and "Spain vs England Euro 2024 final score" as two uses. Empty queries are ignored when counting. Gemini 2.5 and older are billed per prompt instead, not per query, and the default cap on the paid tier is 1,500 requests per day per project.

Do not try to count billed queries from `google_search_call.queries`: Google says that field is for attribution and debugging, and `groundingMetadata.webSearchQueries` can omit intermediate reasoning queries.

## Where the price curves cross

Search fees only, no tokens, assuming OpenAI or Claude at $10 and Gemini at $14 with its 5,000 free:

| Searches / month | OpenAI or Claude | Gemini (3+) |
|---|---|---|
| 1,000 | $10 | $0 |
| 5,000 | $50 | $0 |
| 10,000 | $100 | $70 |
| 15,000 | $150 | $140 |
| 17,500 | $175 | $175 |
| 20,000 | $200 | $210 |
| 50,000 | $500 | $630 |

Below 17,500 searches a month, the 5,000 free queries make Gemini's grounding cheaper; above it, the $10 tools win and the gap widens by $4 per 1,000. The crossover is purely the free allowance — if you spread work across projects, each project carries its own 5,000.

## What one research run costs, and what a relay passes through

A thousand searches with 2M input tokens and 200k output tokens (search results included) looks like this at list prices:

| Model | Search fee | Tokens | Total |
|---|---|---|---|
| `gpt-6-luna` | $10 | $0.30 | $10.30 |
| `claude-haiku-5-5` | $10 | $0.30 | $10.30 |
| `claude-sonnet-5-5` | $10 | $6.00 | $16.00 |
| `gemini-3.7-flash` (past the free tier) | $14 | $2.25 | $16.25 |

Token prices are the 2026-12-18 list prices; through Poixe the token part is billed at 8.0 折 ($0.24, $0.24, $4.80 and $1.80 respectively), while the docs say hosted search tools are "billed with the same rules as the official ones" — whether the per-search fee is discounted too is not spelled out, so budget it at $10 or $14 and check the log page.

More importantly, not every built-in tool survives a gateway. Poixe's "Tool Calling Restrictions" page lists what it forwards:

![Poixe Docs, Tool Calling Restrictions](../../../assets/images/blog/web-search-api-2.png)

*Poixe Docs, Tool Calling Restrictions (captured 2026-12-18): OpenAI Responses web_search is supported and billed like the official API; code_interpreter, computer_use_preview, file_search and image_generation are disabled.*

- Allowed, billed like the official API: OpenAI Responses `web_search`, Claude Messages `web_search`, Gemini Content `google_search` and `google_maps`.
- Disabled: OpenAI's `code_interpreter`, `computer_use_preview`, `file_search`, `image_generation`; Claude's `code_execution_20250522` and `code_execution_20250825`; Gemini's `code_execution` and `file_search`.
- Your own `function` tools are not restricted; the stated principle is "enable whatever can be enabled, only disable what cannot be billed or controlled".

So a search-first agent built on web_search, google_search or Claude's web search runs through a relay unchanged; anything that reaches for a hosted code sandbox or file search has to be replaced with a custom function. And because a gateway does not convert protocols, you call each tool on its native protocol — Responses for OpenAI, Messages for Claude, generateContent for Gemini.

## Checklist

1. Count searches, not prompts: use `max_uses` on Claude and `max_tool_calls` on OpenAI; both count failed or parallel searches.
2. Keep prompts single-query on Gemini when cost matters — every query the model runs bills separately.
3. Compare the free tier first: under 17,500 searches a month, Gemini grounding at 5,000 free is the cheaper meter.
4. Verify what your gateway forwards before you design around `file_search` or `code_interpreter`.

## Sources

- OpenAI — Web search guide: https://developers.openai.com/api/docs/guides/tools-web-search
- OpenAI — API pricing, built-in tools: https://developers.openai.com/api/docs/pricing
- Anthropic — Web search tool: https://platform.claude.com/docs/en/agents-and-tools/tool-use/web-search-tool
- Google — Grounding with Google Search: https://ai.google.dev/gemini-api/docs/google-search
- Poixe — Tool calling restrictions: https://docs.poixe.com/en/api-reference/introduction/differences/tools
- Poixe — Pricing docs: https://docs.poixe.com/en/docs/models-pricing/pricing
- Poixe — Price snapshot (checked 2026-12-18 CST): https://poixe.com/pricing
