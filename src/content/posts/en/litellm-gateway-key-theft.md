---
title: "LiteLLM gateways drained of AI provider keys: a $1M virtual key and a 251-character secret read 10 characters at a time (December 2026)"
pubDatetime: 2026-12-30T12:35:00Z
modDatetime: 2026-12-30T12:35:00Z
description: "Lupovis published the working files of two separate crews that emptied LiteLLM gateways of AI provider keys: one through a Next.js bug and a stolen master key, one through a critical SQL injection fixed in April and still unpatched in December. Plus the five advisories LiteLLM shipped on 18 December, the SQL and log lines to hunt for tonight, and what actually protects a key on a hosted gateway."
tags: [litellm, security, api-keys, ai-gateway]
draft: false
ogImage: "../../../assets/images/blog/litellm-gateway-key-theft-cover.png"
---

![BerriAI/litellm security advisories page on GitHub, 30 December 2026: the five advisories published on 18 December, two marked Critical and three High](../../../assets/images/blog/litellm-gateway-key-theft-cover.png)

*GitHub's advisory list for `BerriAI/litellm` on 30 December 2026. The top five rows are the 18 December batch: two Critical, three High, no CVE identifiers.*

LiteLLM is the open-source proxy a lot of teams put between their applications and their model providers. Its whole selling point is that applications never hold the real keys: they get scoped "virtual keys" from the proxy, and the proxy holds the OpenAI, Anthropic, Gemini and Bedrock keys.

On **30 December**, The Hacker News and iThome picked up a Lupovis report (published 21 December) that reads like a direct answer to that promise. Two unrelated operators had working files showing them emptying LiteLLM gateways of exactly the thing the gateway exists to hold. Different entry points, same database table at the end of both routes.

## Two crews, one table

| | Crew 1 (`172.86.86[.]97`) | Crew 2 (`15.235.119[.]50`) |
|---|---|---|
| Way in | React2Shell (CVE-2025-55182) against a Turkish company's Next.js front end | An internet-facing gateway, through CVE-2026-42208 |
| Path | Next.js RCE → Kubernetes cluster → `LITELLM_MASTER_KEY` in the Node process environment | Blind SQL injection in the proxy's key lookup |
| What they took | 9 working provider keys: 2 each Anthropic, OpenAI, Gemini, Replicate, 1 ElevenLabs | Encrypted provider credentials from `LiteLLM_CredentialsTable`, one character at a time |
| Persistence | A virtual key named `<victim>-audit`, `max_budget` 1,000,000, `duration` 30d, no model list | None seen; ciphertext is useless without the salt key |
| Footprint | 53 numbered payload stages; workspace obtained 16 November | 79 hostnames on the hit list; workspace obtained 20–21 December |

Crew 1 never attacked LiteLLM. It got code running inside the cluster through the site next door, pulled the master key out of the app's environment, and asked the gateway's own API for everything an admin can see. When `/model/info` masked the provider keys — "the gateway did its job", Lupovis writes — it went around the API: read the Postgres password, connected to the `litellm` database, and queried the credentials table directly. From there it moved to an Infisical secrets manager in the same cluster, validated nine live provider keys against the real APIs (`Reply with exactly: CL_OK`, `say OK` with `max_tokens` 8), and kept going into a finance database. Stage 51 is named `money`.

Crew 2 went the other way: it pulled the fix commit for an eight-month-old SQL injection and ran blind extraction against gateways that never took the fix. Its log reads the names of the stored credentials (`VolcEngine|BytePlus`, 19 characters), then reads a 251-character value ten characters at a time. The saved blob was LiteLLM's default XSalsa20-Poly1305 ciphertext — 76 bytes, a 36-byte secret inside a nonce and tag. One of the two values came back corrupted, because blind extraction over the internet does that.

## The hole nobody applied

That SQL injection is **CVE-2026-42208**, GHSA-r75f-5x8p-qvmc, rated **Critical 9.3**: "a database query used during proxy API key checks mixed the caller-supplied key value into the query text instead of passing it as a separate parameter." No authentication needed — a crafted `Authorization` header on any LLM route such as `POST /chat/completions` reached the query through the error-handling path. Affected versions `>=1.81.16, <1.83.7`; fixed in `1.83.7`; stopgap `disable_error_logs: true` under `general_settings`. Credit: Tencent YunDing Security Lab. The Hacker News notes it was exploited in the wild within about 36 hours of publication in April.

![GHSA-r75f-5x8p-qvmc on GitHub: Critical 9.3, affected versions >=1.81.16 <1.83.7, patched in 1.83.7, CVE-2026-42208](../../../assets/images/blog/litellm-gateway-key-theft-2.png)

*The advisory page for the April SQL injection, screenshotted on 30 December 2026.*

## And the five from 18 December

Separately, LiteLLM shipped five advisories on 18 December — two Critical (9.9 and 9.8), three High (8.8, 8.2, 7.5), **none with a CVE identifier**:

- **9.9** (GHSA-6g5v-v6mm-qqfv): a mixed-case form `Content-Type` header made authentication see an empty body while the route handler read the same body as JSON. Any virtual key, even one limited to a single model, could point a provider request at an address of its choosing and receive that model's provider API key — plus environment variables including the master key.
- **9.8** (GHSA-pr9m-xfj5-j534): unauthenticated `proxy_admin` takeover via the spend-log query injection.
- **8.8** (GHSA-w3rf-r5cc-8jcg): a crafted spend-log field creates a `proxy_admin`, and a `custom_code` guardrail escapes its sandbox into the container.
- **8.2** (GHSA-9wxp-g93x-vmcv): failed requests can forge spend; with `litellm_settings.max_budget` set, one caller can lock every key out.
- **7.5** (GHSA-p8hg-wgxh-3m7x): OAuth endpoints taken from an MCP server's discovery document turn the proxy into an SSRF relay.

Fixed in 1.108.33, 1.112.9, 1.113.7 and 1.114.1. Note that 1.114.0 is inside the affected range; the earlier 1.108.21 and 1.111.1 only closed the no-key route. Vero Security published a proof of concept chaining the 9.9 flaw to code execution on a coding agent (reported 7 October; no in-the-wild use shown).

## What to check on your proxy tonight

Lupovis's hunting list is short enough to run:

- **Rogue virtual keys:** query `LiteLLM_VerificationToken` for keys created in the last 120 days with `max_budget` ≥ 10,000, no model list, or an alias matching `%audit%`.
- **The injection in Postgres logs:** `string_agg`, `information_schema`, `pg_sleep`, `credential_values::text`, `litellm_params::text`.
- **Request shapes in the access log:** external `GET /model/info`, `POST /key/generate` from an address that is not your admin network, `POST /mcp-rest/test/connection` with `"transport":"stdio"` (the CVE-2026-42271 command-injection shape, attempted against Lupovis's sensors on 21 December).
- **Test prompts in spend logs:** `Reply with exactly: CL_OK`, `say OK`, `max_tokens` of 8 or 64, several models in a row from one key.
- **Rotate at the provider, not just in LiteLLM.** Anthropic, OpenAI and Google all show per-key usage; revoke there. Rotating a key inside LiteLLM leaves the stolen copy alive.

The fixes are mechanical: upgrade; give `LITELLM_SALT_KEY` its own random value instead of letting it fall back to the master key; keep the master key out of `.env` files that the application pods and image can read; hand applications a budgeted virtual key, not the admin one; keep `/ui`, `/key/*`, `/config/*`, `/mcp-rest/*` off the internet.

Scale explains the interest: Shodan counted **7,795 internet-facing hosts** with "LiteLLM" in the page title on 21 December — 1,891 in the US, 1,118 in China, 597 in Germany, 386 in Singapore. A separate honeypot campaign Broadcom calls Mooncrack sent 267 requests at LiteLLM and MCP endpoints between 10 and 16 October, trying SSRF against cloud metadata, MCP code injection and SQL injection through the `Authorization` header. None of that needed a bug in the model.

## If you don't run the gateway

If you call a hosted gateway, the first two routes above don't apply to you — there is no database, no master key and no pod environment in your reach. The third one does: a leaked key is someone else's inference on your balance. That is the same shape as this report, just with fewer steps.

On Poixe AI, each token can carry its own expiry date, a USD spending cap, a rate limit and a model allow-list, and requests are logged per token name (logs are kept 3 days, rolling). Create one token per client or per job, give it a cap you would not mind losing, and delete it when the work is done. Poixe lists 188 model IDs on 30 December, priced at 8.0 折 (20% off) list, $5 minimum top-up, one OpenAI-compatible base at `https://api.poixe.com/v1` (Anthropic Messages at `https://api.poixe.com`, no `/v1`).

The uncomfortable line in Lupovis's post is the one worth keeping: a gateway is only as safe as the most exposed application that holds its master key.

## Sources

- [Two crews, one table: how attackers are emptying LiteLLM gateways of AI provider keys — Lupovis, 21 December 2026](https://www.lupovis.io/blog/litellm-gateways-ai-provider-keys-two-crews)
- [React2Shell Attacker Steals LiteLLM Master Key, Creates Virtual Key With $1 Million Budget — The Hacker News, 30 December 2026](https://thehackernews.com/2026/12/react2shell-attacker-steals-litellm.html)
- [Critical LiteLLM Proxy Flaws Enable Admin Takeover and AI Provider API Key Theft — The Hacker News, 18 December 2026](https://thehackernews.com/2026/12/critical-litellm-proxy-flaws-enable.html)
- [GHSA-r75f-5x8p-qvmc: SQL injection in Proxy API key verification (CVE-2026-42208) — GitHub](https://github.com/BerriAI/litellm/security/advisories/GHSA-r75f-5x8p-qvmc) · [Advisory index](https://github.com/BerriAI/litellm/security/advisories)
- [LiteLLM API key to RCE on every coding agent — Vero Security](https://www.vero.security/blog/litellm-api-key-to-rce-on-every-coding-agent)
- [Mooncrack: AI gateway credential theft — Symantec / Broadcom Threat Intelligence](https://www.security.com/threat-intelligence/mooncrack-ai-gateway-credential-theft)
- [创建令牌（过期时间、授权额度、速率/模型限制）— Poixe AI 文档](https://docs.poixe.com/cn/docs/dashboard/create-tokens) · [查看日志（保留 3 天）](https://docs.poixe.com/cn/docs/dashboard/logs) · [Poixe AI pricing](https://poixe.com/pricing)
