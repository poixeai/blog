---
title: "Claude Code GitHub Actions 接自定义网关：@claude 工作流、env 块，以及那个必须删掉的 anthropic_api_key 输入（2026）"
pubDatetime: 2026-12-25T04:05:00Z
modDatetime: 2026-12-25T04:05:00Z
description: "anthropics/claude-code-action 让你的 GitHub Runner 上跑 Claude Code：在 issue 里 @claude 一句，它改代码、提 commit、回评论。要用自己的中转 Key 或公司网关，只在 step 的 env 块里加两行——前提是先删掉 anthropic_api_key 输入。附完整 workflow YAML、五个权限、claude_args、bearer 与 x-api-key 的区别，以及它「毫无反应」的四个原因。"
tags: [claude-code, github-actions, api-gateway, ci]
draft: false
ogImage: "../../../assets/images/blog/claude-code-github-actions-cover.png"
---

![anthropics/claude-code-action 仓库页面，10.4k stars](../../../assets/images/blog/claude-code-github-actions-cover.png)

*GitHub 上的 `anthropics/claude-code-action`，2026-12-25 截图：10.4k stars、2.4k forks、31,114 个仓库在用。*

在 issue 评论里 @ 一下 Claude，让它修完 bug 自己提 commit，是少数已经很顺手的 Agent 工作流。官方实现是 `anthropics/claude-code-action`，标准装法只有一条命令：终端里开 `claude`，敲 `/install-github-app`，它会生成 workflow、装好 GitHub App、把 Key 存成仓库 secret。

问题是它自己的 README 写了：快捷安装只支持直连 Anthropic API。如果你的 Key 来自网关或中转（公司 LLM 网关、LiteLLM、Poixe AI），workflow 得自己写。大多数人卡在这一步——因为 action 有两个地方都能塞 Key，其中一个会默默盖掉另一个。

## 这个 action 是怎么跑的

它是 `.github/workflows/` 里的一个普通 step。监听仓库事件，判断要不要干活（有人 @claude、issue 被指派，或者自动化场景下直接给 `prompt` 输入），然后在 runner 上启动 Claude Code。代码在你的 runner 上执行，模型请求发往你配的那家。交互模式下过程和结果都以评论形式回到 issue 或 PR 里。

抄任何示例之前先记一条：action 和 Claude Code 本身都从环境变量读 `ANTHROPIC_BASE_URL`、`ANTHROPIC_API_KEY`、`ANTHROPIC_CUSTOM_HEADERS`，而 Anthropic 的网关文档明确写了 `anthropic_api_key` 输入会**覆盖** `ANTHROPIC_API_KEY` 变量。所以两处都写的话，env 块指向网关，请求其实还在打 Anthropic。

![仓库里的示例工作流 examples/claude.yml](../../../assets/images/blog/claude-code-github-actions-2.png)

*仓库自带的 `examples/claude.yml`，2026-12-25 截图：触发器、`if` 过滤、五个权限、`actions/checkout@v6`，然后是 action step。*

## 指向网关的完整 workflow

下面是官方文档里的 `@claude` 交互模式工作流，把 `with:` 换成了 `env:`：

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

两个细节。第一，`with:` 下面没有 `anthropic_api_key:` 行了——整个 `with:` 都没了，官方文档的原话是：删掉输入后如果 step 只剩空壳，连 `with` 键一起删。第二，Poixe 的 `ANTHROPIC_BASE_URL` 是 `https://api.poixe.com`，不带 `/v1`：它的 Anthropic Messages 端点是 `POST https://api.poixe.com/v1/messages`，所以 base URL 只到域名。Key 加到仓库 Settings → Secrets and variables → Actions 里（命名 `POIXE_API_KEY`），只放 secret，绝不写进 YAML。

## x-api-key 还是 bearer：变量不能选错

用哪个变量取决于网关读哪个 header。Anthropic 的表格写得很清楚：`ANTHROPIC_AUTH_TOKEN` 把 Key 放进 `Authorization: Bearer`，`ANTHROPIC_API_KEY` 放进 `x-api-key`，塞错变量就是 `401`。

| 变量 | 发送的 header | 什么时候用 |
|---|---|---|
| `ANTHROPIC_API_KEY` | `x-api-key` | 网关读 x-api-key（Poixe AI） |
| `ANTHROPIC_AUTH_TOKEN` | `Authorization: Bearer` | 网关方说自己是 bearer token |
| `ANTHROPIC_API_KEY` 和 `ANTHROPIC_AUTH_TOKEN` 都填 | 两个都发 | bearer 网关 + 过 action 的凭证预检 |
| `anthropic_api_key` 输入 | （直连 Anthropic） | 只有直连才用，接网关请删掉 |

第三行不是笔误。官方文档让 bearer 网关的用户两个变量填同一个 Key，因为 action 在启动 Claude Code 之前会跑一次凭证检查，那次检查读的是 `ANTHROPIC_API_KEY`。留着它，真正的鉴权走 `ANTHROPIC_AUTH_TOKEN` 的 `Authorization` 头。Poixe 的 Anthropic 协议是 x-api-key，所以上面 YAML 里只写 `ANTHROPIC_API_KEY`，这也和它文档给的配法一致（`ANTHROPIC_BASE_URL=https://api.poixe.com`、`ANTHROPIC_API_KEY`）。

## 五个权限与 GITHUB_TOKEN 的坑

示例里那五行权限不是装饰：

- `contents: write` — Claude 要推 commit。
- `pull-requests: write`、`issues: write` — 它要回评论。
- `id-token: write` — action 默认的 GitHub App 鉴权需要，就算你传自己的 token 也要留。
- `actions: read` — 让 Claude 能读 PR 上的 CI 结果。

还有一个官方排错清单里的坑：用默认 `GITHUB_TOKEN` 推的 commit 不会触发 workflow。如果你给 action 传了 `github_token: ${{ secrets.GITHUB_TOKEN }}`，删掉它，让它以 Claude GitHub App 身份鉴权，否则 Claude 提的 commit 永远带不动你的 CI。

## 用 claude_args 控制这一轮

`claude_args` 接受 Claude Code CLI 参数，走网关时最值得设的是这三个：

```yaml
        claude_args: |
          --model claude-sonnet-5-6
          --max-turns 10
          --allowedTools "Bash(npm run build),Bash(npm run test:*)"
```

`--model` 在中转上比在官方上更重要，因为模型 ID 必须在网关里存在。`claude-sonnet-5-6` 和 `claude-opus-5-6` 都在 Poixe 的模型列表里（2026-12-25 查到 188 个 ID）。`--max-turns` 限制一条评论最多跑几轮，`--allowedTools` 限定预先放行的 shell 命令。不写 `--model` 的话，action 用它装的那个 Claude Code 版本的默认模型，官方文档提醒这个版本可能比最新 release 旧。

价格方面：Poixe 上绝大多数模型按厂商官方价 0.8 折收费（2026-12-25 查它的价格源，`level_config` 是 `0.8` 的条目占了绝大多数），同样的 token 走网关比直接看 Anthropic 账单便宜；但评论驱动的循环每有人写一次 `@claude` 就烧一轮 token，所以 `--max-turns` 是最便宜的保险。

## 它毫无反应的四个原因

1. **`401`，提示 Key 不对。** Key 到了网关不读的那个 header。在 `ANTHROPIC_API_KEY` 和 `ANTHROPIC_AUTH_TOKEN` 之间换一下，或者把覆盖 env 的 `anthropic_api_key` 输入删掉。
2. **action 还没启动 Claude Code 就停了。** 那是凭证预检，bearer 网关也得设 `ANTHROPIC_API_KEY`。
3. **`@claude` 没人理。** 触发词必须是完整单词，`/claude`、`@claude-bot` 都不算；workflow 里那句 `if:` 过滤注释写错，runner 根本不会启动。
4. **快捷安装被拒。** `/install-github-app` 要仓库管理员权限，而且只走直连 Anthropic 这条路——接网关就自己提交 YAML。

## 参考来源

- Claude Code 文档「Claude Code GitHub Actions」（快捷安装、示例工作流、权限、`claude_args`、输入表、排错，2026-12-25）：https://code.claude.com/docs/zh-CN/github-actions
- Claude Code 文档「Connect Claude Code to an LLM gateway」GitHub Actions 一节（bearer 与 x-api-key、`anthropic_api_key` 覆盖说明）：https://code.claude.com/docs/zh-CN/llm-gateway-connect#github-actions
- Claude Code 文档「CLI reference」（`claude_args` 可用的参数）：https://code.claude.com/docs/zh-CN/cli-reference
- `anthropics/claude-code-action` 仓库、`examples/claude.yml` 与 README（10.4k stars，2026-12-25 经 GitHub API 查询）：https://github.com/anthropics/claude-code-action
- Poixe AI 文档，Claude Code 配置（`ANTHROPIC_BASE_URL=https://api.poixe.com`）：https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI 文档，Anthropic Messages 概览（`POST https://api.poixe.com/v1/messages`、`X-Api-Key`、`anthropic-version`）：https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview
- Poixe AI 模型列表（188 个 ID，含 `claude-sonnet-5-6` / `claude-opus-5-6`）与价格源 `price_v2`（`level_config` 0.8），均于 2026-12-25 核对：https://api.poixe.com/v1/models · https://poixe.com/pricing
