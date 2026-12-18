---
title: "Claude Code API Key 环境变量怎么设：ANTHROPIC_API_KEY 还是 ANTHROPIC_AUTH_TOKEN？3 个静默失败与 settings.json 写法"
pubDatetime: 2026-12-18T11:12:00Z
modDatetime: 2026-12-18T11:12:00Z
description: "Claude Code 有三个凭据设置——ANTHROPIC_API_KEY、ANTHROPIC_AUTH_TOKEN 和 apiKeyHelper——按固定优先级生效。该设哪个变量、写在哪里，以及 3 个让你以为在走 API、其实还在扣订阅额度的静默失败。"
tags: [claude-code, api-key, configuration, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-api-key-env-var-cover.png"
---

![Claude Code 官方文档：网关凭据该用哪个变量](../../../assets/images/blog/claude-code-api-key-env-var-cover.png)

*Claude Code 官方网关文档把凭据分成三种选择。来源：code.claude.com/docs/en/llm-gateway-connect，2026-12-18 截图。*

明明导出了 Key，`claude` 也能跑起来，可 `/usage` 里被扣的还是 Pro 订阅额度；或者反过来，每个请求都回 `401`。Claude Code 有两个环境变量加一个 settings 键可以放 API Key，它选哪一个、以及什么时候退回你的订阅登录，有一套固定顺序。设对变量只是一半，另一半是知道另外六个来源里哪个会赢。

## 三个凭据设置

Anthropic 网关文档给的规则很简单：提供方让你用哪个，就用哪个。

| 设置 | 发送方式 | 什么时候用 |
|---|---|---|
| `ANTHROPIC_API_KEY` | `X-Api-Key` 请求头 | 对方说「API key」或 `x-api-key` |
| `ANTHROPIC_AUTH_TOKEN` | `Authorization: Bearer <值>` | 对方说「bearer token」或 `Authorization` 头 |
| `apiKeyHelper`（settings 键，不是环境变量） | 同时发 `X-Api-Key` 和 `Authorization: Bearer` | 凭据会轮换，或从 vault 取 |

没人告诉你的话，官方文档建议先用 `ANTHROPIC_AUTH_TOKEN`，验证请求返回 `401` 再换。而 Poixe AI 的 Claude Code 文档写的是 `ANTHROPIC_API_KEY`——所以走中转站时按中转站的文档来，用 401 测试做裁决。

## 优先级：七个来源，只有一个生效

同时存在多个凭据时，Claude Code 按下面的顺序选（企业托管网关登录会替代第 2–7 项）：

1. 设置了 `CLAUDE_CODE_USE_BEDROCK`、`CLAUDE_CODE_USE_VERTEX` 或 `CLAUDE_CODE_USE_FOUNDRY` 时的云厂商凭据；
2. `ANTHROPIC_AUTH_TOKEN`；
3. `ANTHROPIC_API_KEY`；
4. `apiKeyHelper` 脚本输出；
5. `CLAUDE_CODE_OAUTH_TOKEN`（`claude setup-token` 生成）；
6. Anthropic profile 与联邦身份凭据；
7. `/login` 的订阅登录——Pro、Max、Ultra、Team、Enterprise 的默认项。

也就是说，环境里有 `ANTHROPIC_AUTH_TOKEN` 时，它压过同样设了的 `ANTHROPIC_API_KEY`，而两者都压过你上个月登录的订阅。

## 写在哪：shell export 还是 settings.json

两个都行，但分量不同：**同一个变量同时在 shell 和 settings 文件的 `env` 块里出现时，settings 文件的值生效**。在会话里跑 `/status` 看实际加载了什么——`Anthropic base URL` 一行、`Auth token` 或 `API key` 一行，以及 `Login method` 一行。如果 `Login method` 写的是你的 claude.ai 账号，说明凭据变量根本没被读到。

![Claude Code 官方文档：settings 文件里的 env 块](../../../assets/images/blog/claude-code-api-key-env-var-2.png)

*`env` 块可以写在 `~/.claude/settings.json` 或项目的 `.claude/settings.local.json` 里。来源：code.claude.com/docs/en/llm-gateway-connect，2026-12-18 截图。*

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.poixe.com",
    "ANTHROPIC_API_KEY": "sk-...",
    "ANTHROPIC_MODEL": "claude-sonnet-5-5"
  }
}
```

个人凭据放在 `~/.claude/settings.json` 或项目的 `.claude/settings.local.json`——后者由 Claude Code 保存时会自动写进全局 gitignore。**别放进项目的 `.claude/settings.json`**：文档明确警告那个文件会被提交，所有 clone 这个仓库的人都能看到。

## 静默失败 1：还在扣你的订阅

有 Claude 订阅、又设了 `ANTHROPIC_API_KEY` 时，Key 会赢——但要先经你同意。交互模式里 Claude Code 只问一次用 Key 还是用订阅，并记住选择；`/config` 里的 "Use custom API key" 开关只在环境里设了 `ANTHROPIC_API_KEY` 时才出现。非交互模式（`claude -p`）下只要有 Key 就永远用 Key。

两个后果：想回到订阅，`unset ANTHROPIC_API_KEY`；如果这个 Key 属于被停用或过期的组织，请求会直接报错，尽管你的订阅一切正常。云会话是例外——它永远用订阅凭据，不读这些变量。

## 静默失败 2：改的地方不是生效的地方

三种常见情况：

- 在 A 终端 export 的变量，对 B 终端里已经运行的 `claude` 无效；settings 文件会热加载，shell 环境不会。
- 设了 `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB=1` 后，Claude Code 会把 `ANTHROPIC_API_KEY` 从 Bash 命令、hooks 和 stdio MCP 服务器的环境里清掉。会话本身照常工作，里面的脚本却悄悄没了 Key。
- 在 hook 或 Bash 命令里套跑 `claude -p` 永远不会继承 `CLAUDE_CODE_OAUTH_TOKEN`，哪怕没开 scrub。它会报 "Not logged in"，除非你在那条 hook 里显式设 `ANTHROPIC_API_KEY`。

另外要看作用范围：CLI、VS Code 插件、Agent SDK 和 GitHub Actions 会读这些变量；Claude Desktop 和云会话不读（Desktop 只有在跑第三方推理配置时读）。

## 静默失败 3：Key 对了，请求头错了

`ANTHROPIC_API_KEY` 走 `X-Api-Key`，`ANTHROPIC_AUTH_TOKEN` 走 `Authorization: Bearer`。只认其中一种头的中转或代理，会对着一个完全有效的 Key 回 `401`。先在 Claude Code 外面测一次：

```bash
curl -s https://api.poixe.com/v1/messages \
  -H "x-api-key: $ANTHROPIC_API_KEY" \
  -H "anthropic-version: 2023-06-01" \
  -H "content-type: application/json" \
  -d '{"model":"claude-sonnet-5-5","max_tokens":16,
       "messages":[{"role":"user","content":"hi"}]}'
```

官方文档提醒：哪怕返回的是「未知模型」的报错，也说明 URL 和凭据通过了，因为鉴权发生在查模型之前。回 `401` 才是要换变量的信号。走 Poixe 时 base URL 是 `https://api.poixe.com`，**不带 `/v1`**，带了会变成 `/v1/v1/messages` 直接 404。

## 凭据会轮换？用 apiKeyHelper

如果凭据是短期的，`apiKeyHelper` 会执行一条 shell 命令，把输出同时当作两种请求头发出去。Claude Code 会缓存结果，并在这些时机重跑：缓存过期（默认 5 分钟，或 `CLAUDE_CODE_API_KEY_HELPER_TTL_MS`）、API 返回 `401`/`403`、缓存的 JWT 已过期，以及未设 `ANTHROPIC_AUTH_TOKEN` 时部分云厂商配置下的网关 `401`。脚本超过 10 秒会在输入栏显示警告；脚本失败、超时或没输出，连续 3 次后会报 "Your apiKeyHelper script is failing"。交互会话里，写在项目或 local settings 的 helper 要等你通过工作区信任提示才会执行。

## 中转站用户多看一眼这个变量

`CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY=1` 会让 `/model` 选择器从网关的 `/v1/models` 拉模型列表。它默认关闭，因为共享 Key 会把 Key 能用的模型全列出来；拉到的模型仍会被 `availableModels` 白名单过滤。2026-12-18 实测 Poixe 的 `/v1/models` 有 **185 个模型**，按官方价 8.0 折计费，$5 起充。

## TL;DR

- `ANTHROPIC_API_KEY` → `X-Api-Key`；`ANTHROPIC_AUTH_TOKEN` → `Authorization: Bearer`；`apiKeyHelper` → 两者都发，且可轮换。
- 优先级：云厂商 > `AUTH_TOKEN` > `API_KEY` > `apiKeyHelper` > `CLAUDE_CODE_OAUTH_TOKEN` > profile > 订阅。
- settings 文件的 `env` 压过 shell export；`/status` 看当前生效来源。
- `ANTHROPIC_API_KEY` 一经批准就覆盖订阅；`unset` 才能回去。
- 遇到 `401`，先怀疑变量用错，而不是 Key 坏了。

## 参考来源

- Claude Code 文档，Connect to an LLM gateway（凭据表、settings 文件、验证请求）：https://code.claude.com/docs/en/llm-gateway-connect
- Claude Code 文档，Authentication（优先级、凭据管理、apiKeyHelper 作用范围）：https://code.claude.com/docs/en/authentication
- Claude Code 文档，Environment variables（`ANTHROPIC_API_KEY`、`ANTHROPIC_AUTH_TOKEN`、`CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY`、环境清理）：https://code.claude.com/docs/en/env-vars
- Claude Code 文档，Settings reference（`apiKeyHelper` 缓存与失败）：https://code.claude.com/docs/en/settings-reference
- Poixe AI 文档，Claude Code 配置（不带 `/v1` 的 base URL、`ANTHROPIC_API_KEY`、`ANTHROPIC_MODEL`）：https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI 模型列表（2026-12-18 实测 185 个）：https://api.poixe.com/v1/models
