---
title: "Claude Code 403 and 'Please run /login': which credential slot is wrong, and the 3-line fix (December 2026)"
pubDatetime: 2026-12-24T14:10:00Z
modDatetime: 2026-12-24T14:10:00Z
description: "Two messages look like the same problem and aren't: 'API Error: 403 forbidden' and 'Invalid API key · Please run /login'. Claude Code resolves credentials in seven slots, and on a relay the /login one ranks last. Here is the map, the three lines that fix most 403s, and what Poixe AI's API itself returns for a bad or missing key (verified 2026-12-24)."
tags: [claude-code, troubleshooting, api-key, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-403-please-run-login-cover.png"
---

![Claude Code docs error reference: the "Not logged in · Please run /login" entry and its fixes](../../../assets/images/blog/claude-code-403-please-run-login-cover.png)

*Claude Code's error reference, captured 2026-12-24: "Not logged in · Please run /login" means no valid credential is available for the session.*

Search **claude code 403** and you get two completely different errors back, pasted as if they were one. One is an HTTP status from the API (`API Error: 403 {"error":{"type":"forbidden","message":"Request not allowed"}}`). The other is Claude Code saying it could not find a credential at all (`Invalid API key · Please run /login`). The fix for the first is not the fix for the second, and following `/login` when you meant to use a relay key makes things worse.

## The two messages, decoded

| What you see | Where it comes from | First thing to check |
|---|---|---|
| `Invalid API key · Please run /login` | Claude Code found no credential in the shell that launched it | `env \| grep ANTHROPIC` — is `ANTHROPIC_API_KEY` exported where you ran `claude`? |
| `Invalid API key · Fix external API key` | A key was found but rejected, or blocked before sending (line break, bad header value) | Run the key through the API by hand; check for whitespace |
| `API Error: 403` + `forbidden` / `Request not allowed` | The endpoint that received the request refused the credential | Which base URL is the session actually using? (`/status`) |
| `API Error: 400 ... This organization has been disabled` | Key belongs to a disabled org — often a stale key loaded from `.env` or an IDE terminal | `unset ANTHROPIC_API_KEY`, relaunch |
| `API Error: Request blocked before it reached Anthropic's API (HTTP 403)` | Proxy or region block; the request never hit the API | Proxy settings, or point the base URL at a relay |
| `403` with `Token locked due to a potential leak` | Poixe AI system error on one token | Rotate that token only |

Poixe's own docs treat the first line as an environment-variable problem, not a login problem: their Claude Code FAQ says `Invalid API Key · Please run /login` means Claude Code did not detect the variables, and asks you to check `ANTHROPIC_API_KEY` and `ANTHROPIC_BASE_URL`, the values themselves, and whether you restarted the terminal after a permanent config change.

## Why /login is the wrong reflex behind a relay

Claude Code picks exactly one credential per session, from seven slots in a fixed order:

![Claude Code docs: Authentication precedence, the 7 credential sources in order](../../../assets/images/blog/claude-code-403-please-run-login-2.png)

*The precedence list from Claude Code's authentication docs, captured 2026-12-24: `ANTHROPIC_AUTH_TOKEN` is slot 2, `ANTHROPIC_API_KEY` is 3, `apiKeyHelper` 4, `CLAUDE_CODE_OAUTH_TOKEN` 5, and a `/login` subscription is slot 7 — last.*

1. Cloud provider credentials (`CLAUDE_CODE_USE_BEDROCK`, `_VERTEX`, `_FOUNDRY`)
2. `ANTHROPIC_AUTH_TOKEN` — sent as `Authorization: Bearer`
3. `ANTHROPIC_API_KEY` — sent as `X-Api-Key`
4. `apiKeyHelper` script output
5. `CLAUDE_CODE_OAUTH_TOKEN` (from `claude setup-token`)
6. Anthropic profile / Workload Identity Federation credentials
7. Subscription OAuth credentials from `/login`

Slot 7 is what `/login` writes. It is also the only slot that is not a gateway credential: Anthropic's gateway guide says that while a gateway credential is active, Claude Code uses it instead of your personal claude.ai login. So a session that has only ever run `/login` and has a relay in `ANTHROPIC_BASE_URL` has nothing in slots 2–6, and the credential it does send is not one a relay can bill. That is the 403 you keep seeing.

Two more details from the same guide decide whether your fix sticks:

- `ANTHROPIC_AUTH_TOKEN` replaces a saved login immediately.
- `ANTHROPIC_API_KEY` does not: interactive sessions and the IDE extension keep using the login until you approve the key once (the choice is remembered, and `/config` has a "Use custom API key" toggle), while `-p` always uses the key. Run `/status` and read the `Anthropic base URL`, `Auth token` and `API key` lines.
- To clear a login that is in the way, run `/logout`. It also clears an API key's approval, so approve the key again afterward.

## The 3-line fix

For Poixe AI's Anthropic-compatible endpoint (base URL without `/v1`, list price at 8.0 折, $5 minimum top-up):

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY    # Authorization: Bearer
claude
```

`export ANTHROPIC_API_KEY=$POIXE_API_KEY` also works — Poixe's docs use that variable, and its error message names both. Either way, run `env | grep ANTHROPIC` in the same shell, then `/status` in the session. If you also keep a claude.ai login on that machine, `/logout` once so the two don't fight. On Windows PowerShell the same variables go through `setx`, or put them in `~/.claude/settings.json` under `env`. Setting them in a new profile line is not enough for the terminal that is already open.

## What Poixe's API says when the key is wrong

If a request reaches Poixe with no usable key, you do **not** get a 403. Tested on 2026-12-24, `POST https://api.poixe.com/v1/messages` with `claude-sonnet-5-6`:

| Request | Status | Body |
|---|---|---|
| Bad key via `x-api-key` | `400` | `{"error":{"message":"Incorrect API key provided.","type":"invalid_request_error","source":"system",...}}` |
| Bad key via `Authorization: Bearer` | `400` | Same message |
| No key at all | `400` | `Incorrect API key provided. Ensure your key is valid and passed via Authorization: Bearer or x-api-key, or x-goog-api-key.` |

Notice `"source":"system"` and the note that the error was generated by the gateway, not an upstream provider. Which means: a `401` or `403` in Claude Code did not come from Poixe's auth layer. It came from Claude Code refusing the header before sending it, from a proxy or region block in front of `api.anthropic.com`, from someone else's gateway, or from a token Poixe has locked. If it is the last one, the message says so and our [token locked walkthrough](/blog/posts/en/api-key-token-locked-fix/) covers the rotation.

## A few 403s worth knowing before you debug

- **Cloud gateway** (Claude apps gateway): `Gateway refused the request · signing in again won't change this — check with your gateway administrator · API Error: 403`. Signing in again never fixes this one.
- **Bedrock / Vertex / Foundry** return 403 for authorization denials, not just expired credentials — an IAM permission or a model not enabled for the project looks identical to a dead token.
- **Remote Control and voice dictation** are unavailable while `ANTHROPIC_API_KEY`, `ANTHROPIC_AUTH_TOKEN` or an `apiKeyHelper` is active, and Remote Control is disabled whenever `ANTHROPIC_BASE_URL` points at a non-Anthropic host. If those features disappeared, you are on a gateway credential — that part is working.

## Five-minute checklist

1. `env | grep ANTHROPIC` in the shell that ran `claude`.
2. `/status`: base URL is your relay, credential line names the variable you set.
3. `curl` the same key against `https://api.poixe.com/v1/messages` — a `200` proves the key, the `400` above proves a wrong one.
4. `/logout` if a subscription login is present, then approve the key again.
5. Restart the terminal; direnv, dotenv plugins and IDE terminals load stale keys from project `.env` files without telling you.

## Sources

- Claude Code Docs, Error reference — Not logged in, Invalid API key, This organization has been disabled: https://code.claude.com/docs/en/errors
- Claude Code Docs, Authentication — Authentication precedence, conflicts with an existing login: https://code.claude.com/docs/en/authentication
- Claude Code Docs, Connect Claude Code to an LLM gateway — credential variables, conflicts with an existing login: https://code.claude.com/docs/en/llm-gateway-connect
- Poixe AI Docs, Claude Code FAQ: https://docs.poixe.com/en/use-cases/code/claude-code
- Poixe AI API, `POST https://api.poixe.com/v1/messages` with a bad and a missing key, tested 2026-12-24
- Poixe AI pricing (8.0 折, $5 minimum top-up): https://poixe.com/pricing
