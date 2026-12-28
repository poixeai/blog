---
title: "Claude Code GitLab CI/CD: the .gitlab-ci.yml job, the masked variable, and the gateway setup the docs skip"
pubDatetime: 2026-12-28T15:06:00Z
modDatetime: 2026-12-28T15:06:00Z
description: "How the Claude Code GitLab CI/CD integration works: one job in .gitlab-ci.yml, a masked ANTHROPIC_API_KEY, the @claude mention listener, --max-turns cost caps, and the two variables that point the job at an API gateway instead of Anthropic."
tags: [claude-code, gitlab-ci, api-gateway, setup, ci]
draft: false
ogImage: "../../../assets/images/blog/claude-code-gitlab-ci-cover.png"
---

![Claude Code docs, GitLab CI/CD: Quick setup with the .gitlab-ci.yml job](../../../assets/images/blog/claude-code-gitlab-ci-cover.png)

*The whole quick setup is one masked variable plus one job. Screenshot of code.claude.com/docs/en/gitlab-ci-cd, captured 2026-12-28.*

GitHub Actions gets the headlines, but a lot of teams keep their pipelines in GitLab. Anthropic ships a GitLab CI/CD integration for Claude Code — marked beta, maintained by GitLab, built on the Claude Code CLI and Agent SDK — and its setup is genuinely short: one job in `.gitlab-ci.yml` and one masked CI/CD variable. What the quickstart doesn't cover is what changes when the key in that variable comes from a gateway rather than from Anthropic directly.

## The job GitLab documents

The integration runs Claude Code as a normal CI job. GitLab collects context from the issue, MR or review thread, builds a prompt, runs `claude -p`, and the job commits results back through a merge request. The minimal job looks like this:

```yaml
stages:
  - ai

claude:
  stage: ai
  image: node:24-alpine3.21
  rules:
    - if: '$CI_PIPELINE_SOURCE == "web"'
    - if: '$CI_PIPELINE_SOURCE == "merge_request_event"'
  variables:
    GIT_STRATEGY: fetch
  before_script:
    - apk update
    - apk add --no-cache git curl bash
    - curl -fsSL https://claude.ai/install.sh | bash
    - export PATH="$HOME/.local/bin:$PATH"
  script:
    - /bin/gitlab-mcp-server || true
    - >
      claude
      -p "Task: ${AI_FLOW_INPUT:-'Review this MR and implement the requested changes'}"
      --permission-mode acceptEdits
      --allowedTools "Bash Read Edit Write mcp__gitlab"
      --debug
```

Three details in that file trip people up. The installer puts `claude` in `~/.local/bin`, which is not on the Alpine image's `PATH`, so the `export PATH` line is not optional. `--permission-mode acceptEdits` is what lets Claude write files with nobody at the keyboard. And `--allowedTools` is what grants the GitLab MCP tools; drop `mcp__gitlab` and the job will run but can't comment or open MRs.

## Pointing the job at a gateway

The quick setup stores `ANTHROPIC_API_KEY` as a masked variable under **Settings → CI/CD → Variables**. A gateway key goes in the same place — Claude Code reads `ANTHROPIC_BASE_URL` and `ANTHROPIC_API_KEY` from the job environment, and the integration has no separate provider field for a relay. Add the base URL as a plain variable (it isn't a secret, so don't mask it) and keep the key masked:

```yaml
  variables:
    GIT_STRATEGY: fetch
    ANTHROPIC_BASE_URL: "https://api.poixe.com"
```

Two GitLab-specific pitfalls matter more than the YAML. First, **masked variables must meet GitLab's format rules** (no whitespace, at least eight characters from the allowed set); a malformed key makes GitLab refuse to save the variable, and people work around it by un-masking — which then prints the key in job logs on a debug run. Second, the **Protected** checkbox: a protected variable is only exposed to pipelines on protected branches and tags, so merge-request pipelines from a developer's branch get an empty `ANTHROPIC_API_KEY` and the job fails as an auth error, not as a missing variable.

On Poixe the Anthropic-compatible entry point is the bare host `https://api.poixe.com` with no `/v1` suffix, billing is 8 折 against vendor list price with a $5 minimum top-up, and `GET https://api.poixe.com/v1/models` returned 188 model IDs on 2026-12-28 — `claude-sonnet-5-6` and `claude-haiku-5-5` among them, which is what you put in `ANTHROPIC_MODEL` if you want the job pinned to a cheaper model than the CLI default.

## @claude mentions are a separate piece

The quickstart job runs on web and merge-request events. The `@claude` comment workflow from GitHub Actions does not exist out of the box here: you add a project webhook for "Comments (notes)" to your own listener, and when a comment contains `@claude` the listener calls the pipeline trigger API with `AI_FLOW_INPUT`, `AI_FLOW_CONTEXT` and `AI_FLOW_EVENT`. Those three variables are exactly what the job's `-p` line echoes and passes along. The docs are explicit that the mention is `@claude`, not `/claude`, and that a comment without a configured listener does nothing at all.

For posts or MR comments you also need write access. The default is `CI_JOB_TOKEN`; if its permissions are too narrow, create a Project Access Token with `api` scope, store it as a masked `GITLAB_ACCESS_TOKEN`, and let the MCP server use that.

## Cost controls that actually exist

GitLab's own docs split CI cost into runner minutes and API tokens. The knobs are few:

![Claude Code docs, GitLab CI/CD: the CI costs section and its optimization tips](../../../assets/images/blog/claude-code-gitlab-ci-2.png)

*Runner minutes and API tokens are separate bills; `--max-turns` and `timeout:` cap the second one. Screenshot of code.claude.com/docs/en/gitlab-ci-cd, 2026-12-28.*

| Knob | Where | Effect |
| --- | --- | --- |
| `--max-turns` | `claude` flags in the job | Caps agent iterations per run |
| `timeout:` | GitLab job keyword, e.g. `timeout: 30m` | Kills a runaway job |
| `--allowedTools` | job script | Smaller tool set, fewer turns |
| Concurrency rules | `rules:` / pipeline limits | Stops parallel runs from multiplying spend |
| Specific `@claude` prompts | issue / MR comment | Shorter, fewer-round trips |

On pay-per-token pricing every retry in a loop costs real money, which is where a relay's per-token bill (and a cheap model pin) shows up in the CI invoice. Cloud-provider auth is separate: the same docs show OIDC jobs for Amazon Bedrock (`CLAUDE_CODE_USE_BEDROCK=1`) and Workload Identity Federation for Google Cloud's Agent Platform (`CLAUDE_CODE_USE_VERTEX=1`), neither of which needs a static key.

## When the job fails

| Symptom | Check |
| --- | --- |
| `@claude` comments do nothing | Pipeline actually triggered, `ANTHROPIC_API_KEY` present on that ref, comment says `@claude` |
| Job runs but can't comment or open an MR | `CI_JOB_TOKEN` permissions, or PAT with `api` scope, and `mcp__gitlab` in `--allowedTools` |
| Authentication error on MR pipelines only | The variable is marked Protected and the branch isn't protected |
| Auth error everywhere | Key expired or wrong provider; base URL has a stray `/v1` |

## Sources

- Claude Code docs: GitLab CI/CD — https://code.claude.com/docs/en/gitlab-ci-cd
- Claude Code docs: GitHub Actions (for comparison) — https://code.claude.com/docs/en/github-actions
- Claude Code docs: Headless mode — https://code.claude.com/docs/en/headless
- Poixe AI: https://poixe.com/pricing · docs https://docs.poixe.com · model list `GET https://api.poixe.com/v1/models` (188 IDs, queried 2026-12-28)
