---
title: "GitHub now blocks Anthropic OAuth tokens at push: where Claude Code stores them and how to fix a blocked push (December 2026)"
pubDatetime: 2026-12-28T00:00:00Z
modDatetime: 2026-12-28T00:00:00Z
description: "On December 26, 2026 GitHub added Anthropic OAuth access tokens, refresh tokens and client secrets to secret scanning, and made push protection block them by default. Where Claude Code keeps those credentials (~/.claude/.credentials.json, Keychain, CLAUDE_CONFIG_DIR), why they are harder to revoke than an API key, and the fix order: remove, revoke, re-login."
tags: [claude-code, oauth, github, secret-scanning, security]
draft: false
ogImage: "../../../assets/images/blog/github-anthropic-oauth-push-protection-cover.png"
---

![GitHub changelog entry "Secret scanning adds Anthropic and Baseten detectors", December 26, 2026](../../../assets/images/blog/github-anthropic-oauth-push-protection-cover.png)

*GitHub's December 26, 2026 changelog: Anthropic OAuth tokens and client secrets join secret scanning, and push protection blocks them by default.*

On **December 26, 2026** GitHub added Anthropic OAuth credentials to secret scanning: access tokens, refresh tokens and client secrets, plus Baseten API keys and two smaller detectors. The important half for anyone running Claude Code is the second bullet — **push protection now blocks Anthropic OAuth tokens and client secrets by default** whenever push protection is enabled.

This is a different credential from the `sk-ant-...` API key that earlier leak guides cover. If you signed in to Claude Code with a claude.ai or Console account, your machine is holding an OAuth login, and on Linux it sits in a plaintext JSON file. Here is what changed, where the file is, and what to do when `git push` is rejected.

## What changed on December 26

GitHub's [supported secret scanning patterns](https://docs.github.com/en/code-security/reference/secret-security/supported-secret-scanning-patterns) now lists three Anthropic OAuth patterns next to the existing API-key one. The flags matter more than the names:

| Pattern | Secret type | Push protection | Validity check |
|---|---|---|---|
| Anthropic OAuth Access Token | `anthropic_oauth_access_token` | Yes (default) | No |
| Anthropic OAuth Refresh Token | `anthropic_oauth_refresh_token` | Yes (default) | No |
| Anthropic OAuth Client Secret | `anthropic_oauth_client_secret` | Yes (default) | No |
| Anthropic API Key | `anthropic_api_key` | Yes | Yes |

Two rows to read twice. First, push protection for OAuth tokens is **on by default only when push protection is enabled** for the repo — it is not a new org-wide switch you can ignore. Second, the OAuth patterns have **no validity check**, unlike `anthropic_api_key`. GitHub can spot the string; it can't tell whether the token is still live, and there is no documented auto-revocation path like the one Anthropic runs for leaked API keys. Treat a blocked OAuth token as live until you revoke it yourself.

Availability follows the usual split: scanning for user secrets is free on public repositories, and organization-owned private or internal repositories need GitHub Secret Protection (GHAS).

## Where Claude Code keeps the credential

From the [Claude Code authentication docs](https://code.claude.com/docs/en/authentication#credential-management) (read 2026-12-28):

| Platform | Storage | Path / notes |
|---|---|---|
| macOS | Encrypted Keychain | Falls back to `~/.claude/.credentials.json` (mode `0600`) when the Keychain rejects the write, e.g. a locked Keychain over SSH |
| Linux | JSON file, mode `0600` | `~/.claude/.credentials.json` |
| Windows | JSON file | `%USERPROFILE%\.claude\.credentials.json`, inherits profile ACLs |
| Any, with `CLAUDE_CONFIG_DIR` | Directory override | `.credentials.json` (and the macOS Keychain entry) live under that directory instead |

So the realistic leak is not someone typing a key. It is a dotfiles repo that tracks `~/.claude`, a `Dockerfile` that does `COPY . .` from your home directory, a CI cache uploaded after a test run, or a backup tarball pushed to a private repo that later goes public. The file is JSON in plaintext on Linux — mode `0600` protects it from other users on the box, not from `git add -A`.

![Claude Code docs, Credential management: ~/.claude/.credentials.json with mode 0600 on Linux](../../../assets/images/blog/github-anthropic-oauth-push-protection-2.png)

*code.claude.com/docs/en/authentication, captured 2026-12-28: the three storage locations and the `CLAUDE_CONFIG_DIR` override.*

## Why an OAuth token is worse than an API key

An API key is listed at `platform.claude.com/settings/keys`: you click Delete and the exposure stops. An OAuth login isn't on that page. It is tied to your claude.ai or Console sign-in, and docs describe the lifecycle as managed through `/login` and `/logout`. The docs are also explicit about what revokes it: `/logout` "removes and revokes the credential this sign-in wrote". For a keyless sign-in created by `claude auth login`, `claude auth logout` in your shell is the logout command.

That gives you a clean order of operations. Revoke first with `/logout` (or `claude auth logout`), then fix the repo.

## If your push was just blocked

1. **Don't bypass it.** Push protection has an "allow secret" escape. Using it keeps the token in the commit and in every clone that fetches it.
2. **Remove it from every commit, not just the tip.** Amend only helps the last commit. For anything already pushed onto a branch, rewrite with `git filter-repo` or BFG, then force-push, and assume forks still hold it.
3. **Revoke the login.** Run `/logout` in Claude Code — in each profile that shares the affected `CLAUDE_CONFIG_DIR`, not just the default one — and sign in again. If you also minted a long-lived token with `claude setup-token`, check that path too; docs place it under the same login restrictions.
4. **Check the other copies.** `git grep` the repo for `credentials.json`, check gists, Docker Hub layers and CI caches, and search your other repos for JSON fragments that look like a login file.
5. **Only then re-login and re-push.**

## Keeping the next push clean

- Add `.credentials.json` to the repo `.gitignore` and to your global gitignore (`core.excludesFile`), and never track the home directory of a machine you run agents on.
- A pre-commit secret scan catches this before push protection does — and works on GitLab and Gitee remotes too.
- If you only need model access on build boxes and CI, skip the login entirely: an API key plus `ANTHROPIC_BASE_URL` never writes `.credentials.json`. Pointed at Poixe AI that is `ANTHROPIC_BASE_URL=https://api.poixe.com` (no `/v1` on the Anthropic endpoint) with a token that has its own budget, model whitelist and rate limit — and Poixe locks tokens it judges at risk of leaking with a 403 `Token locked`. 188 model IDs, 8.0 折 pricing, $5 minimum top-up as of 2026-12-28.
- Keep one `CLAUDE_CONFIG_DIR` per account and per purpose so a single leaked directory maps to a single login.

## Honest limits

Push protection only blocks new pushes: it does not rewrite history you already pushed, and it does nothing on non-GitHub remotes. Private repos only get it with Secret Protection. And because these OAuth patterns have no validity check, a green "no alerts" dashboard doesn't prove your token wasn't already scraped. After a block, the only safe read is that the token was one push away from being public.

## Sources

- [GitHub Changelog: Secret scanning adds Anthropic and Baseten detectors](https://blog.github.com/changelog/2026-12-26-secret-scanning-adds-anthropic-and-baseten-detectors/) — December 26, 2026, new detectors and default push protection
- [GitHub Docs: Supported secret scanning patterns](https://docs.github.com/en/code-security/reference/secret-security/supported-secret-scanning-patterns) — `anthropic_oauth_access_token`, `anthropic_oauth_refresh_token`, `anthropic_oauth_client_secret` flags, public vs private availability (read 2026-12-28)
- [Claude Code Docs: Authentication — Credential management](https://code.claude.com/docs/en/authentication#credential-management) — Keychain, `~/.claude/.credentials.json` mode 0600, Windows path, `CLAUDE_CONFIG_DIR`, `/logout` revokes (read 2026-12-28)
- [Claude Code Docs: Authentication — Login and logout commands](https://code.claude.com/docs/en/authentication) — `claude auth login` / `claude auth logout`, `claude setup-token`
- [Poixe Docs: Token Locked (403)](https://docs.poixe.com/en/api-reference/introduction/errors/common/token-locked), [Poixe AI models](https://api.poixe.com/v1/models) — 188 IDs queried 2026-12-28, [poixe.com/pricing](https://poixe.com/pricing)
