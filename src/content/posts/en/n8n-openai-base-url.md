---
title: "n8n OpenAI Base URL: point the OpenAI node at a relay (and when to switch to Custom Model Endpoint)"
pubDatetime: 2026-12-18T16:10:00Z
modDatetime: 2026-12-18T16:10:00Z
description: "n8n has no separate OpenAI-compatible node. Change the Base URL on the OpenAI credential, or use the newer Custom Model Endpoint node and credential. The exact fields, the Responses API toggle, and the 404 errors each setting causes."
tags: [n8n, api-gateway, openai, tutorial]
draft: false
ogImage: "../../../assets/images/blog/n8n-openai-base-url-cover.png"
---

![n8n docs: the Base URL section of Custom Model Endpoint credentials](../../../assets/images/blog/n8n-openai-base-url-cover.png)

*n8n docs, Custom Model Endpoint credentials, the Base URL section (captured 2026-12-18).*

n8n does not ship a separate "OpenAI-compatible" node. To send an OpenAI node or an AI Agent at a relay or gateway, you change one field — the **Base URL** — or move to the newer **Custom Model Endpoint** nodes that n8n added for exactly this job. Pick the wrong one and the workflow still saves, then fails at run time with a 404 or "the gateway rejects the key".

Here is the exact field list for both routes, what each one appends to your URL, and the errors that map to each mistake.

## Route 1: change the Base URL on the OpenAI credential (works on n8n 2.x)

This is the quickest route and the one that works on current n8n 2.x releases (npm `latest` was 2.50.16 on 2026-12-18).

1. **Credentials → Create → OpenAI**.
2. Fill in **API Key** with your relay token.
3. Leave **Organization ID** empty.
4. Change **Base URL** from `https://api.openai.com/v1` to your gateway root, including `/v1`, for example `https://api.poixe.com/v1`.
5. Save. n8n tests the credential by calling `GET <Base URL>/models`.

Two details worth knowing. First, n8n's credentials docs page only documents **API Key** and **Organization ID** — the **Base URL** field is not on that page, but it is in the credential form and in the credential source (`OpenAiApi.credentials.ts`), described as "Override the default base URL for the API". There is also an **Add Custom Header** toggle with Header Name / Header Value for gateways that need one extra header.

Second, the credential test only hits the model list. A green "Connection tested successfully" does not prove `/chat/completions` works. Always run one node after saving.

## The node side: model list and the Responses API toggle

On the **OpenAI Chat Model** sub-node (or the OpenAI node), two fields decide whether the call works:

- **Model** — n8n loads the model list from the endpoint's `/models` route. On a gateway the list can be long (Poixe returned 185 models on 2026-12-18, 106 of them free). If the dropdown is empty or slow, type the exact model ID instead.
- **Use Responses API** — new nodes tend to have this on. It switches the request path from `/chat/completions` to `/responses`. A gateway that only implements Chat Completions answers with a 404 on every call. Toggle it off before debugging anything else.

With a Poixe base URL, the paths are:

| What | URL |
|---|---|
| Base URL field | `https://api.poixe.com/v1` |
| Chat Completions | `https://api.poixe.com/v1/chat/completions` |
| Responses | `https://api.poixe.com/v1/responses` |
| Model list | `https://api.poixe.com/v1/models` |

Poixe supports both OpenAI protocols (plus Anthropic Messages and Gemini Content on their own paths), so either toggle setting can work — but the model has to exist under that protocol. Model IDs on Poixe are plain hyphenated names such as `gpt-5.4`, `gpt-5.4-mini`, `claude-sonnet-5-5`, `gpt-6.3-astra`, `deepseek-v4-flash`, `gemini-4-neon` — not the namespaced `openai/gpt-5.4` form other gateways use.

## Route 2: Custom Model Endpoint (n8n 3.x)

n8n added a dedicated set of nodes and a credential for gateways. Check your version before following a tutorial, because the availability gates are strict:

| Component | Available from |
|---|---|
| Custom Model Endpoint **credential** | n8n 2.47.0 and 3.1.0 |
| Custom Endpoint **Chat Model** sub-node | n8n 2.50.0 and 3.4.0 |
| Custom Model Endpoint **node** (single call) | n8n 3.5.0 only (no 2.x) |
| **API Format** field + Responses mode | n8n 3.6.0 only |

![n8n docs: API Format in the Custom Model Endpoint node](../../../assets/images/blog/n8n-openai-base-url-2.png)

*n8n docs, Custom Model Endpoint node, API Format section (captured 2026-12-18).*

The credential takes a **Base URL** (same rule: include `/v1` if your gateway needs it), an **Authentication** method — Bearer Token, API Key in Header, Basic Auth, OAuth2 Client Credentials, or None — and **Gateway Headers**, which are encrypted and sent on every request including the model list. Compared with the OpenAI credential, this one can send more than one gateway header, Basic auth or no auth at all, and an OAuth2 client flow.

The node's **Model** field defaults to **By ID**; **From List** only works when the gateway serves a compatible `GET /models`. One limitation to remember: the Custom Model Endpoint node reads the whole answer before passing it on — it does not stream. If you need streaming, attach the **Custom Endpoint Chat Model** sub-node to an AI Agent.

Already running the OpenAI node with a Base URL override? You can swap the node first and keep the old OpenAI credential, then build the new credential later.

## The three errors you will actually see

| Message | Cause | Fix |
|---|---|---|
| `404 Not Found` (or "resource you are requesting could not be found") | Base URL missing `/v1` or has it twice, or **Use Responses API** is on for a gateway without `/responses` | Fix the version segment; turn Responses off |
| `The gateway rejects the key` | Authentication method doesn't match what the gateway expects | Bearer Token for `Authorization: Bearer` keys; API Key in Header otherwise |
| `This gateway does not publish a model list` | `From List` on a gateway without a compatible `/models` | Switch Model to **By ID** and paste the ID |
| `The credential has no usable Base URL` | Base URL is empty or not an absolute http/https URL | Set the full root, e.g. `https://api.poixe.com/v1` |

## Long workflows: the 120-second wall

n8n's default **Timeout** option on the OpenAI Chat Model node is a client-side limit in milliseconds, with **Max Retries** next to it. The relay also has a limit. On Poixe's main endpoint (`https://api.poixe.com`) Cloudflare enforces a hard 120-second timeout, so a slow agent step or long stream can come back as an HTML page instead of JSON. Poixe's docs list two sets of endpoints without that cap — the direct secondary endpoints `https://api-eu-central-1-dc8.poixe.com` and `...-dc15.poixe.com`, and the newer standby domains `https://de-fsn-std.api-px.com` (DE, throughput) and `https://nl-ams-cn.api-px.com` (NL, routing). For OpenAI-compatible calls through n8n, append `/v1` to any of them.

Pricing on Poixe is the official list price at 0.8× (20% off), with a $5 minimum top-up.

## Five-minute checklist

1. Decide route: OpenAI credential with a custom Base URL (n8n 2.x) or Custom Model Endpoint (2.47.0+ credential).
2. Enter `https://api.poixe.com/v1` — one `/v1`, no trailing `/chat/completions`.
3. Turn **Use Responses API** off unless you checked the gateway serves `/responses`.
4. Pick the model by ID from the live list (`GET /v1/models`).
5. Run one node; if it 404s, check that toggle before touching the key.

## Sources

- n8n Docs, [OpenAI node](https://docs.n8n.io/integrations/builtin/app-nodes/n8n-nodes-langchain.openai/), [OpenAI Chat Model](https://docs.n8n.io/integrations/builtin/cluster-nodes/sub-nodes/n8n-nodes-langchain.lmchatopenai/), [OpenAI credentials](https://docs.n8n.io/integrations/builtin/credentials/openai/) (read 2026-12-18)
- n8n Docs, [Custom Model Endpoint credentials](https://docs.n8n.io/integrations/builtin/credentials/custommodelendpoint/), [Custom Model Endpoint node](https://docs.n8n.io/integrations/builtin/app-nodes/n8n-nodes-langchain.custommodelendpoint/), [Custom Endpoint Chat Model](https://docs.n8n.io/integrations/builtin/cluster-nodes/sub-nodes/n8n-nodes-langchain.lmchatcustomendpoint/) (read 2026-12-18)
- n8n source, [OpenAiApi.credentials.ts](https://github.com/n8n-io/n8n/blob/master/packages/nodes-base/credentials/OpenAiApi.credentials.ts)
- Poixe AI Docs, [Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url), [Protocol compatibility](https://docs.poixe.com/cn/api-reference/introduction/protocols) (read 2026-12-18)
- `GET https://api.poixe.com/v1/models` and `backend.poixe.com/api/tool/model_statistics` (185 models, 106 free; 2026-12-18)
- Related on this blog: [OpenAI SDK base URL relay](/blog/posts/en/openai-sdk-base-url-relay/), [Anthropic-compatible API endpoint](/blog/posts/en/anthropic-compatible-api-endpoint/), [Poixe API errors and timeouts](/blog/posts/en/poixe-api-errors-timeout-troubleshooting/)
