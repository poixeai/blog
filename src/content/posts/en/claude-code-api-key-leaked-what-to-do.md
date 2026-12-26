---
title: "Claude Code API key leaked? Delete it first, then read these four logs (2026)"
pubDatetime: 2026-12-26T06:20:00Z
modDatetime: 2026-12-26T06:20:00Z
description: "A leaked API key is a billing problem before it is a security problem. What Anthropic, OpenAI, GitHub and Poixe AI do automatically when a key leaks (GitHub secret scanning, Poixe's 403 'Token locked' error), where to revoke it in one minute, the four logs worth reading, and the per-key limits that cap the next bill."
tags: [api-key, security, claude-code, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-code-api-key-leaked-what-to-do-cover.png"
---

![Poixe Docs page "Token Locked" showing a 403 response whose message reads "Token locked due to a potential leak. Please generate a new token to continue."](../../../assets/images/blog/claude-code-api-key-leaked-what-to-do-cover.png)

*Poixe's docs for the 403 "Token locked" error: the platform locks a token itself when it thinks the key leaked, before any abuse shows up. Screenshot: docs.poixe.com.*

You pushed `.env`. Or your coding agent wrote a key into a file it committed, or you pasted a config into a screenshot. Either way, the first hour after you notice is the cheap hour: the bill comes before the security audit, and every serious provider has a "kill it now" button that takes less time than reading this paragraph.

What most people get wrong is the order. They go hunting through logs to see if anything bad happened, and only then think about rotating. Rotate first. The logs will still be there — though on some platforms, only for three days.

## What happens automatically, and what doesn't

| Where the key leaked | Runs automatically | Still on you |
| --- | --- | --- |
| Anthropic key in a public GitHub repo | GitHub secret scanning notifies Anthropic, Anthropic deactivates the key and emails you | Delete that key (don't re-enable), create a replacement, deploy it, review usage |
| OpenAI key in a public GitHub repo | GitHub secret scanning covers OpenAI key formats with push protection and validity checks | Rotate from the API Keys page, delete the old key, check spend |
| Gist, CI log, chat, screenshot, private repo, frontend bundle | Nothing | Revoke it yourself, today |
| Poixe AI token | Platform locks tokens it judges at risk of leaking: HTTP 403, `Token locked due to a potential leak`, status `compromised` in the token API | Create a new token, swap it in, delete the locked one, read the 3-day logs |

[Anthropic's help center](https://support.claude.com/en/articles/9767949-api-key-best-practices-keep-your-keys-safe-and-secure) (page last updated December 22, 2026) is explicit about its GitHub partnership: GitHub scans public repositories for Claude keys, notifies Anthropic, and Anthropic **automatically deactivates** the exposed key and emails the account. If you get that email, the advice is to delete the key rather than turn it back on, create a new one and update the apps that used it.

GitHub's [supported secret scanning patterns](https://docs.github.com/en/code-security/reference/secret-security/supported-secret-scanning-patterns) list both `anthropic_api_key` and `openai_api_key` with push protection and validity checks enabled. Two caveats matter. Secret scanning on public repositories is automatic and free, but scanning a private repo needs GitHub Secret Protection; and partner alerts go straight to the provider, not into your repository's alert list — so a leak can be dead without you seeing a GitHub notification.

## Step 1: revoke before you investigate

- **Anthropic:** open the API keys page at `platform.claude.com/settings/keys`, click the three-dot menu next to the key, choose **Delete API key**. If the key isn't there, check each Workspace and any other Console organization you belong to. The docs distinguish *Disable* (reversible, you can re-enable) from *Delete* (permanent) — for a key you know leaked, delete.
- **OpenAI:** `platform.openai.com/api-keys`, trash-can icon next to the key. OpenAI's help center notes deleted keys cannot be used, so anything still relying on them stops working; its guidance for a suspected leak is to rotate immediately from the API Keys page.
- **Poixe:** `poixe.com/token` → create a new token → replace it in your app → delete the old one. Poixe's docs for the [Token Locked error](https://docs.poixe.com/en/api-reference/introduction/errors/common/token-locked) say the lock only kills that token; the account, balance and your other tokens keep working.

## Step 2: read four logs, not one

1. **Anthropic Console:** Logs at `platform.claude.com/logs` and the Usage page. Anthropic's own guide recommends reviewing both regularly, and one key per environment so a single compromised key maps to a single use case.
2. **OpenAI usage:** check spend against your projects, then set a monthly spend limit with hard enforcement. The help center is blunt that spend alerts alone don't stop API traffic.
3. **Poixe:** `poixe.com/log` keeps **only the most recent three days**, rolling. Each entry has time, token name, requested model, the model that actually served it, vendor, prompt/completion/cache tokens, theoretical cost, actual cost and discount, latency and streaming flag; the detail view adds request ID and source IP. Filter by token name to find a key you no longer recognize. For per-token totals beyond three days, call the system API with a *system* token (it can't call models, and API tokens can't call this API): `GET https://sys.poixe.com/api/tokens?status=compromised` returns `key_mask`, `status`, `accessed_time` and `usage` with `used_cash`, `remain_cash` and `request_count`.
4. **Your own history:** the leak is usually in a commit, a CI log, a shell history or a screenshot. `git log -S "sk-" --all --oneline` finds the commit that introduced the string faster than a secret scanner does.

![Anthropic help center section "Anthropic's partnership with GitHub for API key protection" listing the four steps: scan, notify, deactivate, email the user](../../../assets/images/blog/claude-code-api-key-leaked-what-to-do-2.png)

*Anthropic's own description of the GitHub partnership — and the instruction that follows: delete the deactivated key, don't re-enable it. Screenshot: support.claude.com.*

## Step 3: deleting the commit does not delete the key

Rewriting a commit, or deleting the branch, leaves the string in Git history and in every clone and fork. GitHub's scanning covers the full history of all branches, plus issue and PR text, so removing the tip commit buys you nothing. Treat the key as burned: revoke it, then clean history with `git filter-repo` or BFG if the repo is public, and add a pre-commit secret scan. Anthropic's guide recommends Gitleaks for exactly this and putting secret scanning in CI so the next key never reaches the main branch.

## Step 4: make the next leak cheaper

| Control | Where it exists |
| --- | --- |
| Expiry date on the key | OpenAI project keys (requests rejected after expiry); Poixe token 过期时间 |
| Per-key budget | Poixe 授权额度 / Key 余额 — each key gets its own cap in USD |
| Spend cap with hard enforcement | OpenAI org and project monthly limits |
| Model restriction per key | Poixe 模型限制 — e.g. text-only keys |
| Per-key rate limit | Poixe 速率限制 (N requests per M seconds) |
| IP allowlist | OpenAI IP allowlisting |
| One key per environment, rotate ~90 days | Anthropic's recommended baseline, and good advice everywhere |

One Poixe subtlety worth knowing before you rely on a budget: account balance and key balance both constrain a request. If the account is empty, the request fails even when the key is loaded; if the key's own balance runs out while the account still has money, the key is automatically disabled.

## Honest limits

Poixe's auto-lock is defensive — the docs say a token can be locked even with no abnormal calls, so "my logs look clean" proves nothing. The log window is three days, so a leak discovered on day four loses the request-level evidence on-platform (per-token totals survive in the token API). And none of these platforms scan your repositories for you; that part is GitHub's job, or your own.

If you are moving keys into one place anyway, Poixe AI lists **188 model IDs** as of December 26, 2026, at the platform's 8.0 折 rate. Claude Code points at `https://api.poixe.com` (Anthropic Messages, no `/v1`), Codex and OpenAI SDKs at `https://api.poixe.com/v1`. Top-ups start at $5, and each token can carry its own budget, model whitelist and rate limit — which is the whole point of Step 4.

## Sources

- [Claude Help Center: API key best practices](https://support.claude.com/en/articles/9767949-api-key-best-practices-keep-your-keys-safe-and-secure) — GitHub partnership, rotation every ~90 days, separate keys per environment, Gitleaks
- [Claude Help Center: What should I do if I suspect my API key has been compromised?](https://support.claude.com/en/articles/8384961-what-should-i-do-if-i-suspect-my-api-key-has-been-compromised) — delete path on `platform.claude.com/settings/keys`, check Workspaces and orgs
- [Claude Platform docs: Developer API keys](https://platform.claude.com/docs/en/manage-claude/api-keys) — Disable is reversible, Delete is permanent
- [OpenAI Help Center: Best practices for API key safety](https://help.openai.com/en/articles/5112595-best-practices-for-api-key-safety) — rotate immediately on suspected leak, spend limits with hard enforcement, IP allowlisting
- [GitHub Docs: Supported secret scanning patterns](https://docs.github.com/en/code-security/reference/secret-security/supported-secret-scanning-patterns) — Anthropic and OpenAI patterns, push protection, validity checks, partner alerts
- [Poixe Docs: Token Locked (403)](https://docs.poixe.com/en/api-reference/introduction/errors/common/token-locked), [Create tokens](https://docs.poixe.com/en/docs/dashboard/create-tokens), [Logs](https://docs.poixe.com/en/docs/dashboard/logs) — 3-day retention, lock behaviour, per-token limits
- [Poixe System API: token list](https://docs.poixe.com/en/api-reference/system-api/token/list) — `status=compromised`, `usage.used_cash`, `request_count`
- [Poixe AI models endpoint](https://api.poixe.com/v1/models) — 188 IDs queried December 26, 2026; [pricing](https://poixe.com/pricing)
