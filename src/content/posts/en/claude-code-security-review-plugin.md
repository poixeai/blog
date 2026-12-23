---
title: "Claude Code security review: /security-review, the Claude Security plugin, and what a scan costs (December 2026)"
pubDatetime: 2026-12-23T01:10:00Z
modDatetime: 2026-12-23T01:10:00Z
description: "Claude Code has three security review layers: the /security-review command, the security-guidance plugin, and the Claude Security plugin (v0.13.1, Dec 18, 2026). Install commands, Python and git requirements, the origin/HEAD error fix, model support, and token cost math on an API key."
tags: [claude-code, security, plugins, anthropic]
draft: false
ogImage: "../../../assets/images/blog/claude-code-security-review-plugin-cover.png"
---

![Claude Security plugin on the Claude Marketplace: Verified, installs in Claude Code, v0.13.1 (Dec 18, 2026), 8,580 installs](../../../assets/images/blog/claude-code-security-review-plugin-cover.png)

*Claude Security plugin on the Claude Marketplace: Verified, installs in Claude Code, v0.13.1 (Dec 18, 2026), 8,580 installs. Screenshot 2026-12-23.*

Search for "Claude Code security review" and you get three different things with the same job: the built-in `/security-review` command, a `security-guidance` plugin that reviews code while Claude writes it, and a heavier `claude-security` plugin that runs a multi-agent scan of a whole repository and suggests patches. They are not interchangeable, and only one of them can scan code Claude did not write.

Here is what each one does, how to install them, and what a scan actually costs when Claude Code runs on an API key rather than a subscription.

## The layers, side by side

Anthropic's own docs put it this way:

| Stage | Tool | What it covers |
|---|---|---|
| While Claude writes | security-guidance plugin | Pattern check per edit, model review per turn, deeper review on Claude's commits |
| On demand, branch diff | `/security-review` | One pass over the changes on your current branch |
| On demand, deep scan | Claude Security plugin | Multi-agent scan of a repo or diff, independently verified findings, patch files |
| On pull request | Code Review (Team and Enterprise) | Multi-agent correctness and security review with full repo context |
| Managed | Claude Security (Enterprise) | Hosted scanning of connected repositories |
| In CI | Your existing scanners | Deterministic static analysis and dependency checks |

## `/security-review`: the built-in command

It reviews the diff between your branch and `origin/HEAD`, looking for SQL injection, cross-site scripting, authentication and authorization flaws, insecure data handling, and dependency issues. Anthropic's support page says it is available to individual paid plans (Pro, Max, Ultra) and pay-as-you-go API Console accounts.

Two limits matter. First, it only looks at what your branch changed, not the code already in the repository. Second, it is the command that produces the most common "not working" report:

```text
fatal: ambiguous argument 'origin/HEAD...': unknown revision or path not in the working tree.
```

That happens in single-branch clones and CI checkouts where the `origin/HEAD` ref was never created. Fix it without re-cloning:

```bash
git remote set-head origin main
# or let git ask the remote:
git fetch origin && git remote set-head origin --auto
```

## Install the Claude Security plugin

The deep-scan plugin is the one that showed up in the marketplace with the Dec 18, 2026 release of v0.13.1. Install it from the official marketplace inside a Claude Code session:

```text
/plugin install claude-security@claude-plugins-official
```

Prerequisites from the docs: a paid plan, Anthropic API access, or a third-party provider (the scan uses dynamic workflows, which Pro users must switch on from the Dynamic workflows row in `/config`); `python3` 3.9 or later on your `PATH` (standard library only); Git for change scans and patches; Linux, macOS, or Windows.

If the install errors, the message tells you the fix:

- `Marketplace "claude-plugins-official" not found` → run `/plugin marketplace add anthropics/claude-plugins-official`
- `Plugin "claude-security" not found in marketplace "claude-plugins-official"` → refresh with `/plugin marketplace update claude-plugins-official`

Then run `/claude-security` to get the menu: Scan codebase, Scan changes, Vulnerability Triage, or Suggest patches. Scan effort comes in `low`, `medium` (default) and `high`; a richer variant, `--change-scan-effort high`, costs "several times as much." Reports land in a timestamped `CLAUDE-SECURITY-<timestamp>/` folder as Markdown, JSONL and SARIF 2.1.0 (with CWE categories), and the folder carries its own `.gitignore`. Patches are written to `patches/F1.patch` with a note, reviewed by an independent agent and applied by you with `git apply` — never automatically.

![Anthropic docs table: how the Claude Security plugin fits with security guidance, Code Review, managed Claude Security and existing scanners](../../../assets/images/blog/claude-code-security-review-plugin-2.png)

*Anthropic's docs place the Claude Security plugin as the on-demand deep-scan layer in a defense-in-depth stack. Screenshot 2026-12-23.*

## Models, providers, and the Poixe setup

The plugin makes no model calls of its own. The agents that hunt, verify and write patches run on your session's model, and a few supporting steps use the `sonnet` alias. Change the model with `/model` before you start a scan. Supported providers are a paid plan, the Anthropic API, or a third-party provider such as Amazon Bedrock, Google Cloud's Agent Platform, or Microsoft Foundry.

If you point Claude Code at a relay, the usual three lines from the Poixe docs apply (`https://api.poixe.com`, no `/v1` on the Anthropic entry point):

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-6
```

On third-party providers the `sonnet` alias can resolve to a different version than on Anthropic's API. Pin it with `ANTHROPIC_DEFAULT_SONNET_MODEL` if a supporting step fails.

One trap for Windows and macOS users: the standalone `claude-security` shell command runs inside a Linux sandbox only (kernel 5.19+, Python 3.10+, non-root). macOS and WSL 2 are explicitly unsupported, so scan from inside a Claude Code session instead. If you pass `--model-base-url`, export the credential the host issued (`ANTHROPIC_AUTH_TOKEN` or `ANTHROPIC_API_KEY`).

## What a scan costs on an API key

Anthropic's docs are blunt: a codebase scan "can cost a lot of tokens, and the cost grows with the size of the repository, the scan effort, and the model." With an API key (or a relay key) those tokens are billed by usage. Poixe sells models at 20% off list, so a rough budget for one scan that reads 2M input tokens (1.5M cache reads plus 0.5M new) and writes 150K output tokens looks like this:

| Model (Poixe, 8 折) | Input / cache / output per 1M | One 2M+150K scan |
|---|---|---|
| Claude Sonnet 5.6 | $1.60 / $0.08 / $8 | about $2.12 |
| Claude Opus 5.6 | $3.20 / $0.16 / $16 | about $4.24 |
| Claude Fable 5.2 | $6.40 / $0.16 / $32 | about $8.24 |
| Claude Haiku 5.5 | $0.08 / $0.008 / $0.40 | about $0.11 before the 100K long-context tier |

Prices from the Poixe price snapshot on 2026-12-23 (official price × 0.8). Haiku 5.5 jumps 5x once a request crosses 100K tokens, so do not expect Haiku pricing on a 2M-token scan. To keep the bill predictable: scan one folder instead of the whole tree, start at `low` or `medium`, and switch to Sonnet for triage before paying for Opus.

## Five things that trip people up

1. **`/security-review` fails without `origin/HEAD`** — set the head ref with `git remote set-head origin <branch>`.
2. **WSL 2 and macOS can't run the `claude-security` shell command** — use `/claude-security` inside a session.
3. **A GitHub Actions scan cannot sign in with a paid plan** — it needs Anthropic API access or a third-party provider, fails on fork PRs by default, and can expose live findings from a public repository.
4. **Fable models may print "safeguards flagged this message"** — Claude Code reruns that request on Opus through automatic model fallback; the scan should still finish.
5. **Scans are not deterministic** — two runs on the same code can report different findings, and the plugin does not replace static analysis or dependency scanners.

Anthropic shipped the plugin as a "in beta" item on the marketplace, so expect the commands and flags to keep moving (v0.13.1 is the floor the docs currently test against).

## Sources

- [Claude Code docs: Scan your codebase for vulnerabilities](https://code.claude.com/docs/en/claude-security)
- [Claude Code docs: Catch security issues as Claude writes code](https://code.claude.com/docs/en/security-guidance)
- [Claude Code docs: `/security-review` fails without origin/HEAD](https://code.claude.com/docs/en/errors#security-review-fails-without-origin-head)
- [Claude Marketplace: Claude Security plugin](https://claude.com/marketplace/plugins/claude-security)
- [Claude Help Center: Automated security reviews in Claude Code](https://support.claude.com/en/articles/11932705-automated-security-reviews-in-claude-code)
- [Poixe docs: Claude Code](https://docs.poixe.com/en/use-cases/code/claude-code) and [Poixe pricing](https://poixe.com/pricing)
