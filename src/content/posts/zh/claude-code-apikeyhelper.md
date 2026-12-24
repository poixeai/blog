---
title: "Claude Code apiKeyHelper 怎么配：用脚本取 API Key、settings.json 写法和「Your apiKeyHelper script is failing」报错（2026 年 12 月）"
pubDatetime: 2026-12-24T12:25:00Z
modDatetime: 2026-12-24T12:25:00Z
description: "apiKeyHelper 是 Claude Code 里用自定义 shell 命令取 API Key 的设置项。讲清楚它和 ANTHROPIC_API_KEY 的优先级、5 分钟缓存与 401 重跑条件、脚本要求（只输出一个密钥、不超过 16,384 字符、退出码 0）、接 Poixe AI 中转的写法，以及「Your apiKeyHelper script is failing」到底哪里错了。"
tags: [claude-code, api-key, 配置, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-apikeyhelper-cover.png"
---

![Claude Code 文档里的 apiKeyHelper 设置：settings.json 示例与重新运行命令的条件](../../../assets/images/blog/claude-code-apikeyhelper-cover.png)

*Claude Code 设置参考中的 apiKeyHelper 条目（2026-12-24 截图）：一条 shell 命令，stdout 就是凭证。*

如果你的 API Key 是固定的一串、粘贴一次就不再动，`ANTHROPIC_API_KEY` 就够了。`apiKeyHelper` 是给另一种场景准备的：Key 会轮换、要从 vault 或 SSO 命令里取短期令牌，或者一台机器好几个人用 Claude Code、你不想把 Key 放在环境变量里。它是 settings 里的键（不是环境变量），Claude Code 文档里关于它的行为散在好几页，容易看漏。

## apiKeyHelper 到底做什么

你在设置里写一条 shell 命令行。Claude Code 用系统 shell 执行它（macOS / Linux 是 `/bin/sh`，Windows 是 `cmd`），然后把命令的 stdout **同时**作为 `X-Api-Key` 和 `Authorization: Bearer <值>` 两个请求头发出去。两个都发是故意的：不管你的网关认 `x-api-key` 还是 bearer token，同一个设置都能用。

设置参考里的规则：

| 属性 | 值 |
|---|---|
| 作用域 | 任意设置文件（`~/.claude/settings.json`、项目、local、managed） |
| 类型 | 字符串——一条 shell 命令行 |
| 默认 | 不设置（不运行 helper） |
| 输出要求 | 单个可打印 ASCII 令牌，最长 16,384 字符，退出码 0 |
| 慢 helper 提示 | 命令超过 10 秒返回，提示栏会显示耗时警告 |

## 一个能用的配置

官方网关文档给的写法是：脚本只打印凭证，然后让 `apiKeyHelper` 指向它。

```bash
#!/bin/bash
# ~/bin/get-gateway-key.sh
vault kv get -field=api_key secret/llm-gateway/claude-code
```

```json
{
  "apiKeyHelper": "~/bin/get-gateway-key.sh"
}
```

Windows 上写 PowerShell 调用：`"powershell -NoProfile -File C:\\scripts\\get-gateway-key.ps1"`。Unix 上记得 `chmod +x`。不要在脚本里 echo 进度或横幅——从 v2.1.227 起，stdout 里除了密钥还有别的内容，helper 会直接判失败，提示 `returned output that cannot be used as an API key`。

想改缓存时间，用毫秒设置 `CLAUDE_CODE_API_KEY_HELPER_TTL_MS`（900000 = 15 分钟；默认 5 分钟，即 300000）。

## 它在凭证优先级里排第几

Claude Code 同时存在多个凭证时按固定顺序选，helper 排第四：

1. 云厂商凭证（设置了 `CLAUDE_CODE_USE_BEDROCK`、`CLAUDE_CODE_USE_VERTEX` 或 `CLAUDE_CODE_USE_FOUNDRY`）
2. `ANTHROPIC_AUTH_TOKEN`
3. `ANTHROPIC_API_KEY`
4. `apiKeyHelper` 脚本输出
5. `CLAUDE_CODE_OAUTH_TOKEN`
6. Anthropic profile 与联邦凭证
7. `/login` 的订阅登录

也就是说，只要环境或 settings 的 `env` 里还设着 `ANTHROPIC_AUTH_TOKEN` / `ANTHROPIC_API_KEY`，helper 根本轮不到。这也解释了为什么 `/login` 救不了坏掉的 helper：只要这个设置还在，helper 的输出就优先于已保存的登录态。

## Claude Code 什么时候会重新跑脚本

输出会被缓存，不是每个请求都调你的脚本。以下情况才会重跑：

- 缓存到期（默认 5 分钟，或 `CLAUDE_CODE_API_KEY_HELPER_TTL_MS` 设定的间隔）；
- 直连或经 LLM 网关的请求返回 `401` / `403`；
- 经网关的请求返回 `401`（不是 `403`），且设置了 `CLAUDE_CODE_SKIP_VERTEX_AUTH`、`CLAUDE_CODE_SKIP_ANTHROPIC_AWS_AUTH` 或 `CLAUDE_CODE_SKIP_MANTLE_AUTH`（需 v2.1.318+）；
- 缓存下来的是一个 helper 生成之后已过期的 JWT（需 v2.1.246+）。

后三条只在「helper 输出就是实际发送的凭证，且没设 `ANTHROPIC_AUTH_TOKEN`」时生效。交互式会话里，如果命令来自项目或本地设置，要等你接受工作区信任提示后才会执行。Desktop 和云端会话完全不调用 `apiKeyHelper`——它们走 OAuth（除非 Desktop 配了第三方推理端点）。

## 接 Poixe AI 这类中转怎么配

Poixe AI 的 Anthropic 兼容入口是 `https://api.poixe.com`（不带 `/v1`，路径和 Anthropic 的 Messages API 相同），它的 Claude Code 页面给的是在 `~/.bashrc` 里设 `ANTHROPIC_API_KEY`。如果你更想让 Key 从密钥库里取，settings 文件这样写：

```json
{
  "env": { "ANTHROPIC_BASE_URL": "https://api.poixe.com" },
  "apiKeyHelper": "~/bin/poixe-key.sh"
}
```

有个细节值得一提：Poixe 接受 `Authorization`、`x-api-key`、`x-goog-api-key` 三种鉴权头，只有多个头**值不同**时才返回 `400 Conflicting API keys found across multiple auth headers`。`apiKeyHelper` 两个头发的是同一个值，所以能过；反倒是同时设了 `ANTHROPIC_AUTH_TOKEN`、又被 SDK 注入另一个 `x-api-key` 的写法，请求还没到模型就被平台拒了。

Poixe 上这些模型按官方价 8.0 折计费（缓存读也折），$5 起充，`/v1/models` 在 2026-12-24 当天返回 188 个 ID：

| 模型 | 官方价 入/出 | Poixe 入/出 |
|---|---|---|
| Claude Opus 5.6 | $4 / $20 | $3.20 / $16.00 |
| Claude Sonnet 5.6 | $2 / $10 | $1.60 / $8.00 |
| Claude Haiku 5.5 | $0.10 / $0.50 | $0.08 / $0.40 |

## 报「Your apiKeyHelper script is failing」怎么查

命令报错、超时或者没打出可用的密钥时，Claude Code 手上就没有 Key——它带着占位凭证发请求，API 回 `401`，最多试三次后终端显示这条消息。面板会说明属于哪一种：命令报错或超时、stdout 为空、还是输出了密钥以外的东西；非交互模式下 stderr 还会带 `apiKeyHelper failed:` 前缀的具体原因。`/status` 会显示 `Failing` 行和上次退出码，直到某次运行成功。

![Claude Code 错误参考：apiKeyHelper 脚本失败的三种原因与修复步骤](../../../assets/images/blog/claude-code-apikeyhelper-2.png)

*Claude Code 错误参考里 apiKeyHelper 失败条目（2026-12-24 截图）。*

文档给的排查顺序是：先在 shell 里直接跑那条命令复现，如果提示会话过期就重新登录对应的 SSO 或密钥库，然后修脚本让它只输出密钥并以退出码 0 结束。如果组织设置了 `forceLoginMethod` 或 `forceLoginOrgUUID`，helper 凭证会在启动时被拒，这是策略而不是 bug。

## 怎么选

固定 Key、单人单机：用 `ANTHROPIC_API_KEY`（网关要 bearer 就用 `ANTHROPIC_AUTH_TOKEN`——Poixe 的 Claude Code 页面写的是 `ANTHROPIC_API_KEY`）。会轮换的令牌、vault、多人共用的机器、发短期凭证的网关：`apiKeyHelper`。最容易踩的两点：残留的环境变量优先级比它高；脚本除了密钥什么都不能输出。

## 参考来源

- Claude Code Docs，settings reference — apiKeyHelper：https://code.claude.com/docs/en/settings-reference#apikeyhelper
- Claude Code Docs，authentication — 凭证管理、优先级：https://code.claude.com/docs/en/authentication
- Claude Code Docs，LLM gateway — Rotate credentials with apiKeyHelper：https://code.claude.com/docs/en/llm-gateway-connect#rotate-credentials-with-apikeyhelper
- Claude Code Docs，error reference — Your apiKeyHelper script is failing：https://code.claude.com/docs/en/errors#your-apikeyhelper-script-is-failing
- Claude Code Docs，IAM — 凭证来源与管理员限制：https://code.claude.com/docs/en/iam
- Poixe AI 文档，Claude Code：https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI 文档，多个鉴权头冲突（400）：https://docs.poixe.com/cn/api-reference/introduction/errors/common/auth-header-conflict
- Poixe AI 价格（8.0 折、$5 起充）与 `/v1/models`（188 个 ID，2026-12-24 核对）：https://poixe.com/pricing
