---
title: "Claude Code GitLab CI/CD 怎么配：.gitlab-ci.yml、CI 变量与中转网关接入（2026）"
pubDatetime: 2026-12-28T15:07:00Z
modDatetime: 2026-12-28T15:07:00Z
description: "Claude Code 的 GitLab CI/CD 集成怎么用：一个 job 加一个 masked 变量就能跑，@claude 评论要自己配监听器，--max-turns 和 timeout 控成本，以及把 ANTHROPIC_BASE_URL 指向中转网关时最容易踩的两个 GitLab 坑。"
tags: [claude-code, gitlab-ci, api-gateway, setup, ci]
draft: false
ogImage: "../../../assets/images/blog/claude-code-gitlab-ci-cover.png"
---

![Claude Code 文档《GitLab CI/CD》：Quick setup 里的 .gitlab-ci.yml job](../../../assets/images/blog/claude-code-gitlab-ci-cover.png)

*整套 quick setup 就是一个 masked 变量加一个 job。截图：code.claude.com/docs/en/gitlab-ci-cd，2026-12-28。*

聊 Claude Code 进 CI，大家默认说的是 GitHub Actions，但不少团队的流水线还在 GitLab 上。官方其实有 GitLab CI/CD 集成——标注为 beta，由 GitLab 维护，底层就是 Claude Code CLI 和 Agent SDK——配置确实短：`.gitlab-ci.yml` 里一个 job，加一个 masked CI 变量。Quickstart 没讲清楚的是，当这个变量里装的不是 Anthropic 官方的 key，而是中转网关的 key 时，要改哪些地方。

## 官方那个 job

集成把 Claude Code 当普通 CI job 跑：GitLab 收集 issue、MR 或 review 讨论里的上下文，拼成 prompt，执行 `claude -p`，结果通过 MR 提交回来。最小版本长这样：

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

这份 YAML 里有三处最容易忽略。安装脚本把 `claude` 装到 `~/.local/bin`，这个目录不在 Alpine 镜像的 `PATH` 里，所以那行 `export PATH` 不是可选项。`--permission-mode acceptEdits` 决定了没人值守时 Claude 能不能写文件。`--allowedTools` 里的 `mcp__gitlab` 是 GitLab 的工具权限，去掉它 job 照跑，但评论和开 MR 都会失败。

## 指向中转网关：两个变量

Quickstart 让你在 **Settings → CI/CD → Variables** 里加一个 masked 的 `ANTHROPIC_API_KEY`。网关的 key 放同一个位置就行——Claude Code 从 job 环境变量里读 `ANTHROPIC_BASE_URL` 和 `ANTHROPIC_API_KEY`，集成没有单独的“中转商”字段。Base URL 不是机密，别勾 masked，直接写在 YAML 或普通变量里：

```yaml
  variables:
    GIT_STRATEGY: fetch
    ANTHROPIC_BASE_URL: "https://api.poixe.com"
```

比起 YAML，下面这两个 GitLab 自身的坑更常见。第一，**masked 变量有格式要求**：单行、至少 8 个字符、不能含空白，不满足时 GitLab 直接拒绝保存，于是有人干脆取消 masked——结果一次 `--debug` 就把 key 打进了 job 日志。第二，**Protected** 勾选框：protected 变量只对受保护分支和 tag 的流水线可见，开发分支上的 MR 流水线拿到的是空值，报出来的是认证失败，而不是“变量没配”。

Poixe 的 Anthropic 兼容入口是不带 `/v1` 的裸域名 `https://api.poixe.com`，按官方价 8 折计费、$5 起充，`GET https://api.poixe.com/v1/models` 在 2026-12-28 返回 188 个模型 ID——里面有 `claude-sonnet-5-6`、`claude-haiku-5-5`，用 `ANTHROPIC_MODEL` 可以把 job 钉在比 CLI 默认更便宜的档位上。

## @claude 评论要自己搭监听器

Quickstart 的 job 只处理 web 和 merge request 事件。GitHub Actions 那套“评论里 @claude”在这里不是开箱即用的：你要加一个 “Comments (notes)” 的项目 webhook 指向自己的监听服务，当评论里出现 `@claude` 时由监听器调 pipeline trigger API，并带上 `AI_FLOW_INPUT`、`AI_FLOW_CONTEXT`、`AI_FLOW_EVENT` 三个变量——这正是 job 里 `-p` 那行拿到的内容。官方文档特意写了：触发词是 `@claude`，不是 `/claude`；没有监听器时，评论不会有任何反应。

写评论、开 MR 还需要权限：默认用 `CI_JOB_TOKEN`；不够的话建一个 `api` scope 的 Project Access Token，存成 masked 的 `GITLAB_ACCESS_TOKEN` 给 MCP server 用。

## 成本控制的几个开关

GitLab 文档把 CI 成本拆成 runner 分钟数和 API token 两部分。能拧的旋钮就这几个：

![Claude Code 文档《GitLab CI/CD》：CI costs 一节与省钱建议](../../../assets/images/blog/claude-code-gitlab-ci-2.png)

*runner 分钟数和 API token 是两笔账；`--max-turns` 和 `timeout:` 限制的是后一笔。截图：code.claude.com/docs/en/gitlab-ci-cd，2026-12-28。*

| 开关 | 位置 | 作用 |
| --- | --- | --- |
| `--max-turns` | job 里的 `claude` 参数 | 限制单次运行的迭代轮数 |
| `timeout:` | GitLab job 关键字，如 `timeout: 30m` | 超时杀作业 |
| `--allowedTools` | job script | 工具集越小，轮数越少 |
| 并发规则 | `rules:` / 流水线限制 | 防止并行运行把花费翻倍 |
| 写得具体的 `@claude` 指令 | issue / MR 评论 | 少绕几轮 |

按 token 计费时，每一轮重试都是真金白银，所以中转的按量账单（以及把模型钉在便宜档位）会直接体现在 CI 账单上。云厂商认证是另一条路：同一份文档给了 Amazon Bedrock 的 OIDC 示例（`CLAUDE_CODE_USE_BEDROCK=1`）和 Google Cloud Agent Platform 的 Workload Identity Federation 示例（`CLAUDE_CODE_USE_VERTEX=1`），都不需要静态 key。

## 跑挂了查哪里

| 现象 | 检查 |
| --- | --- |
| `@claude` 评论没反应 | 流水线是否被触发、该 ref 上有没有 `ANTHROPIC_API_KEY`、评论是不是写的 `@claude` |
| job 跑了但不能评论/开 MR | `CI_JOB_TOKEN` 权限或 `api` scope 的 PAT，以及 `--allowedTools` 里的 `mcp__gitlab` |
| 只有 MR 流水线报认证失败 | 变量勾了 Protected，而分支没受保护 |
| 所有流水线都报认证失败 | key 过期或选错厂商；Base URL 多写了 `/v1` |

## 参考来源

- Claude Code 文档：GitLab CI/CD — https://code.claude.com/docs/en/gitlab-ci-cd
- Claude Code 文档：GitHub Actions（对比用）— https://code.claude.com/docs/en/github-actions
- Claude Code 文档：Headless mode — https://code.claude.com/docs/en/headless
- Poixe AI：https://poixe.com/pricing · 文档 https://docs.poixe.com · 模型列表 `GET https://api.poixe.com/v1/models`（2026-12-28 查询，188 个 ID）
