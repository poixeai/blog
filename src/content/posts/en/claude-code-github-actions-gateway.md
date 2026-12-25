---
title: "Claude Code GitHub Actions on your own API key: the @claude workflow, the env block, and the one input you have to delete (2026)"
pubDatetime: 2026-12-25T04:05:00Z
modDatetime: 2026-12-25T04:05:00Z
description: "anthropics/claude-code-action runs Claude Code on your own GitHub runner and turns @claude comments into commits. Pointing it at a gateway is two lines in the step's env block — but only if you remove the anthropic_api_key input first. Full workflow YAML, permissions, claude_args, bearer vs x-api-key, and the four ways it silently does nothing."
tags: [claude-code, github-actions, api-gateway, ci]
draft: false
ogImage: "../../../assets/images/blog/claude-code-github-actions-cover.png"
---

![The anthropics/claude-code-action repository on GitHub, 10.4k stars](../../../assets/images/blog/claude-code-github-actions-cover.png)

*`anthropics/claude-code-action` on GitHub, screenshot 2026-12-25: 10.4k stars, 2.4k forks, 31,114 repositories using it.*

Ask Claude to fix a bug from an issue comment, and have it open the commit, is one of the few agent workflows that already feels normal. The official action for that is `anthropics/claude-code-action`, and the standard setup is one command: run `claude` in a terminal and type `/install-github-app`. That command writes the workflow, creates the GitHub App install and stores your key as a repository secret.

It has a limitation in its own README: the quickstart only works for direct Anthropic API users. If your key comes from a gateway or relay — a company LLM gateway, LiteLLM, or Poixe AI — you write the workflow yourself. That is the part people get wrong, because the action accepts a key in two different places and one of them silently wins.

## How the action runs

The action is a normal step in a workflow file in `.github/workflows/`. It watches your repository events, decides whether to run (an `@claude` mention, an issue assignment, or an explicit `prompt` input for automation), then starts Claude Code on the runner. Code runs on your runner; model calls go to whichever provider you configured. In interactive mode the progress and the final answer show up as comments on the issue or PR.

There is one thing worth knowing before copying any example: the action and Claude Code itself read `ANTHROPIC_BASE_URL`, `ANTHROPIC_API_KEY` and `ANTHROPIC_CUSTOM_HEADERS` from environment variables, and Anthropic's gateway guide is explicit that the `anthropic_api_key` input **overrides** the `ANTHROPIC_API_KEY` variable. So a workflow with both will keep talking to Anthropic while your env block points somewhere else.

![The example workflow file examples/claude.yml in the repository](../../../assets/images/blog/claude-code-github-actions-2.png)

*The repo's `examples/claude.yml`, screenshot 2026-12-25: triggers, `if` filter, five permissions, `actions/checkout@v6`, then the action step.*

## The workflow, pointed at a gateway

This is the interactive `@claude` workflow from Anthropic's docs, with the `with:` block replaced by an `env:` block:

```yaml
name: Claude Code
on:
  issue_comment:
    types: [created]
  pull_request_review_comment:
    types: [created]
jobs:
  claude:
    if: contains(github.event.comment.body, '@claude')
    runs-on: ubuntu-latest
    permissions:
      contents: write
      pull-requests: write
      issues: write
      id-token: write
      actions: read
    steps:
      - uses: actions/checkout@v6
        with:
          fetch-depth: 1
      - uses: anthropics/claude-code-action@v1
        env:
          ANTHROPIC_BASE_URL: https://api.poixe.com
          ANTHROPIC_API_KEY: ${{ secrets.POIXE_API_KEY }}
```

Two details matter. First, there is no `anthropic_api_key:` line under `with:` — in fact there is no `with:` at all; Anthropic's guide says to delete the `with` key if the removed input was the only one. Second, `ANTHROPIC_BASE_URL` for Poixe is `https://api.poixe.com`, without `/v1`: its Anthropic Messages endpoint is `POST https://api.poixe.com/v1/messages`, so the base URL is the host only. Add the key as a repository secret (`POIXE_API_KEY`) in Settings → Secrets and variables → Actions; store it there, never in the YAML.

## x-api-key or bearer: pick the right variable

Which variable carries your key depends on what the gateway reads. Anthropic's table is unambiguous: `ANTHROPIC_AUTH_TOKEN` sends the key as `Authorization: Bearer`, `ANTHROPIC_API_KEY` sends it as `x-api-key`, and putting the key in the wrong one returns `401`.

| Variable | Header it sends | Use it when |
|---|---|---|
| `ANTHROPIC_API_KEY` | `x-api-key` | Gateway reads x-api-key (Poixe AI) |
| `ANTHROPIC_AUTH_TOKEN` | `Authorization: Bearer` | Gateway team said "bearer token" |
| Both `ANTHROPIC_API_KEY` and `ANTHROPIC_AUTH_TOKEN` | Both | Bearer gateway + the action's credential check |
| `anthropic_api_key` input | (direct Anthropic) | Direct Anthropic API only — remove it for gateways |

The "both" row is not a mistake. Anthropic's docs tell bearer-gateway users to set both variables to the same key, because the action runs a credential check before it starts Claude Code and that check reads `ANTHROPIC_API_KEY`. Keep it, and the bearer token goes out in the `Authorization` header. Poixe's Anthropic protocol is x-api-key, so the plain `ANTHROPIC_API_KEY` form in the YAML above is what its docs use (`ANTHROPIC_BASE_URL=https://api.poixe.com`, `ANTHROPIC_API_KEY`).

## Permissions and the GITHUB_TOKEN trap

The five permissions in the example are not decoration:

- `contents: write` — Claude pushes commits.
- `pull-requests: write`, `issues: write` — it comments back on the PR or issue.
- `id-token: write` — required for the action's default GitHub App authentication, even if you pass your own token.
- `actions: read` — lets Claude read CI results on a PR.

And a trap from Anthropic's troubleshooting list: GitHub does not trigger workflows on commits made with the default `GITHUB_TOKEN`. If you pass `github_token: ${{ secrets.GITHUB_TOKEN }}` to the action, remove it so it authenticates as the Claude GitHub App instead; otherwise Claude's own commits never kick off your CI.

## Shaping the run with claude_args

`claude_args` accepts Claude Code CLI flags. Three are worth setting on a gateway:

```yaml
        claude_args: |
          --model claude-sonnet-5-6
          --max-turns 10
          --allowedTools "Bash(npm run build),Bash(npm run test:*)"
```

`--model` matters more on a relay than on Anthropic, because the model ID has to exist in the gateway. `claude-sonnet-5-6` and `claude-opus-5-6` are both in Poixe's model list (188 IDs as of 2026-12-25). `--max-turns` caps how many iterations one comment can burn; `--allowedTools` limits which shell commands are pre-approved. Without `--model`, the action uses the default for the Claude Code version it installs, which the docs warn can be older than the latest release.

On price: most models on Poixe are billed at 0.8× the vendor list price (the `level_config` in its price feed is `0.8` for the large majority of entries, checked 2026-12-25), so a gateway run is cheaper than the same tokens on Anthropic's invoice — but a comment-driven loop still spends tokens every time someone writes `@claude`, so `--max-turns` is the cheapest guardrail you can add.

## Four reasons it does nothing

1. **`401` with a "wrong key" message.** The key reached the gateway in the header it doesn't read. Switch between `ANTHROPIC_API_KEY` and `ANTHROPIC_AUTH_TOKEN`, or remove the `anthropic_api_key` input that is overriding the env block.
2. **The action stops before Claude Code starts.** That is the credential pre-check; `ANTHROPIC_API_KEY` must be set even on a bearer gateway.
3. **No reaction to `@claude`.** The trigger phrase has to be a whole word: `/claude` or `@claude-bot` won't match, and a workflow-level `if:` that filters comments will stop the runner from even starting.
4. **Setup command refused.** `/install-github-app` needs a repository admin, and it is the direct-Anthropic path only — for a gateway, commit the YAML yourself.

## Sources

- Claude Code docs, "Claude Code GitHub Actions" — quickstart, example workflow, permissions, `claude_args`, input table, troubleshooting (2026-12-25): https://code.claude.com/docs/en/github-actions
- Claude Code docs, "Connect Claude Code to an LLM gateway" — GitHub Actions section, bearer vs x-api-key, the `anthropic_api_key` override note: https://code.claude.com/docs/en/llm-gateway-connect#github-actions
- Claude Code docs, "CLI reference" — flags accepted by `claude_args`: https://code.claude.com/docs/en/cli-reference
- `anthropics/claude-code-action` repository, `examples/claude.yml` and README (10.4k stars, checked 2026-12-25 via GitHub API): https://github.com/anthropics/claude-code-action
- Poixe AI docs, Claude Code setup (`ANTHROPIC_BASE_URL=https://api.poixe.com`): https://docs.poixe.com/en/use-cases/code/claude-code
- Poixe AI docs, Anthropic Messages overview (`POST https://api.poixe.com/v1/messages`, `X-Api-Key`, `anthropic-version`): https://docs.poixe.com/en/api-reference/text-api/anthropic-messages/overview
- Poixe AI model list (188 IDs, `claude-sonnet-5-6` / `claude-opus-5-6` present) and `price_v2` feed (`level_config` 0.8), both checked 2026-12-25: https://api.poixe.com/v1/models · https://poixe.com/pricing
