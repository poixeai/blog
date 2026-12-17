---
title: "Claude Code 接 OpenRouter 教程：配置、5.5% 手续费与更便宜的中转方案（2026）"
pubDatetime: 2026-12-17T02:05:00Z
modDatetime: 2026-12-17T02:05:00Z
description: "Claude Code 接 OpenRouter 只要三个环境变量，但有一个必须留空。附官方配置原文、5.5% 手续费怎么算到 Claude 账单上，以及打 8 折的中转路线。"
tags: [claude-code, openrouter, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/claude-code-openrouter-cover.png"
---

![OpenRouter 官方文档：Claude Code 集成页](../../../assets/images/blog/claude-code-openrouter-cover.png)

*OpenRouter 的 Claude Code 集成文档（2026-12-17 实拍）。顶部黄框是重点：Claude Code 只有走 Anthropic 一方 provider 才有保证。*

Claude Code 说的是 Anthropic Messages 协议，所以任何说同一套协议的端点都能替掉 Anthropic 官方。OpenRouter 就有这样一个端点，官方文档给的三行配置、不用装本地代理。能用，但有两个细节决定它在你机器上能不能跑通，还有一个数字决定它值不值。

## 三个环境变量，外加一个必须留空的

```bash
export OPENROUTER_API_KEY="sk-or-..."
export ANTHROPIC_BASE_URL="https://openrouter.ai/api"
export ANTHROPIC_AUTH_TOKEN="$OPENROUTER_API_KEY"
export ANTHROPIC_API_KEY=""   # 必须显式留空
export CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY=1   # 可选，开启网关模型选择器
```

| 变量 | 填什么 | 为什么 |
|---|---|---|
| `ANTHROPIC_BASE_URL` | `https://openrouter.ai/api` | **不要** `/api/v1`。Claude Code 自己会拼 `/v1/messages`，写 `/api/v1` 就变成 `/api/v1/v1/messages`，直接 404 |
| `ANTHROPIC_AUTH_TOKEN` | 你的 OpenRouter Key | Claude Code 以 `Authorization: Bearer` 发送，OpenRouter 认的是这个 |
| `ANTHROPIC_API_KEY` | `""`（空字符串） | 这个变量走 `x-api-key`，会被当作 Anthropic 直连凭据；填了真 Key 就可能绕过网关去连官方 |
| `CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY` | `1` | 可选，打开网关模型选择器 |

官方文档里点名两个坑：`OPENROUTER_API_KEY` 一定要写在 `ANTHROPIC_AUTH_TOKEN` 前面（写后面或由密钥管理器后注入，token 会展开成空串，每个请求都报鉴权错）；另外别放项目 `.env`，原生安装的 Claude Code 不读 `.env`。

## 不想写进 shell 配置？用 settings 文件

项目级配置放 `.claude/settings.local.json` 的 `env` 里（默认被 git 忽略）：

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://openrouter.ai/api",
    "ANTHROPIC_AUTH_TOKEN": "sk-or-...",
    "ANTHROPIC_API_KEY": "",
    "CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY": "1"
  }
}
```

注意 `env` 里的值是字面量，`$OPENROUTER_API_KEY` 不会展开。不想把 Key 落盘，就在 shell 里 export `OPENROUTER_API_KEY`，改用 `apiKeyHelper`；原生 Windows 走 `cmd` 执行这个 helper，要显式调 PowerShell。

改完记得在 Claude Code 里 `/logout` 清掉缓存的 Anthropic 登录，再重开 `claude`。不做这一步，常见症状是查 OpenRouter 专属模型（如 `openrouter/auto`）时报 model not found。用 `/status` 确认：

```
Auth token: ANTHROPIC_AUTH_TOKEN
Anthropic base URL: https://openrouter.ai/api
```

如果 Auth token 一行写的是 `ANTHROPIC_API_KEY`，或者 Login method 显示的是 Claude 账号，说明环境变量没进到会话里。

## 模型到底给谁跑

Claude Code 发的是标准 Anthropic Messages 请求，不带 OpenRouter 的 `provider` 字段，所以 OpenRouter 只保证 Anthropic 一方 provider。想保留回退，就建一个 `provider.order: ["anthropic"]` 的 preset，再用模型覆盖指向它，例如 `ANTHROPIC_DEFAULT_SONNET_MODEL="@preset/claude-code"`；或者在隐私设置里把账号限制为只用 Anthropic。

各档模型用 `ANTHROPIC_DEFAULT_FABLE_MODEL`、`ANTHROPIC_DEFAULT_OPUS_MODEL`、`ANTHROPIC_DEFAULT_SONNET_MODEL`、`ANTHROPIC_DEFAULT_HAIKU_MODEL`、`CLAUDE_CODE_SUBAGENT_MODEL` 分别指定。一个小坑：模型名不带 `[1m]` 后缀时，Claude Code 一律按 200K 上下文算，长上下文模型记得补上，不然会话会提前压缩。

## 5.5% 手续费怎么算到 Claude 账单上

OpenRouter 的推理按厂商原价计费，手续费收在充值时：**Standard 档 5.5%，Business 档 8%**。拿 Claude Sonnet 5.5（官方价 $2 输入 / $10 输出 每百万 token）算：

![OpenRouter 官方教程：How to Use Claude Code with OpenRouter](../../../assets/images/blog/claude-code-openrouter-blog.png)

*OpenRouter 自己的教程页（2026-12-17 实拍），讲了模型路由、Fast Mode 和费用。*

| 在哪跑 | 实际单价（每百万 in / out） | 100 万输入 + 20 万输出 |
|---|---|---|
| Anthropic 官方 | $2.00 / $10.00 | $4.00 |
| OpenRouter Standard | $2.11 / $10.55 | $4.22 |
| Poixe AI（官方价 8.0 折） | $1.60 / $8.00 | $3.20 |

一个月跑 $50 原价的量，OpenRouter 是 $52.75，Poixe 是 $40.00。BYOK 能免掉每月前 $25,000 的手续费；Free 档（25+ 免费模型、50 次/天）够冒烟测试，但并不是跑 Claude 的路子。

## 更便宜的中转路线

聚合式中转（比如 [Poixe AI](https://poixe.com/pricing)）用同样的三行就能接，只是 base URL 和凭据变量不同：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com   # 不带 /v1
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-5
```

Poixe 文档用的是 `ANTHROPIC_API_KEY`（走 `x-api-key`），所以 OpenRouter 那套「必须留空」在这里不用管。同一个 Key 能调 186 个模型，覆盖 Chat Completions、Responses、Anthropic Messages 三种协议；其中 106 个带 `:free` 后缀可免费用，$5 起充，上架模型按官方价 80% 计费。一个平台限制要记住：主域名经 Cloudflare 在 120 秒断流，长任务要换文档里列的直连或备用域名。

## 怎么选

- **主要跑 Claude、对价格敏感、或者人在国内** → 中转：官方价 8 折比「原价 + 5.5%」便宜约三分之一。
- **要 100+ 厂商、故障切换、企业预算管控** → OpenRouter，超过免费额度用 BYOK。
- **只是验证能不能通** → 两边都行，起步价都是 $5–$10。

## 一句话总结

| 问题 | 答案 |
|---|---|
| Base URL | `https://openrouter.ai/api`（不带 `/v1`，否则 404） |
| Key 放哪 | `ANTHROPIC_AUTH_TOKEN`，`ANTHROPIC_API_KEY` 留空 |
| 缓存登录 | `/logout` 后重开，用 `/status` 检查 |
| 网关加价 | 充值加 5.5%（Standard）/ 8%（Business） |
| 更便宜的 Claude Code | Poixe AI：8.0 折、$5 起充、186 个模型、106 个免费 |

## 参考来源

- OpenRouter — Claude Code 集成文档（base URL、环境变量、`/logout`、`/status`、preset、`[1m]`）：https://openrouter.ai/docs/cookbook/coding-agents/claude-code-integration
- OpenRouter — How to Use Claude Code with OpenRouter：https://openrouter.ai/blog/claude-code-openrouter/
- OpenRouter 定价（5.5% / 8% 平台费、BYOK 额度、免费档上限）：https://openrouter.ai/pricing
- Anthropic — Claude Code LLM 网关文档（Bearer 网关的凭据变量）：https://code.claude.com/docs/en/llm-gateway-connect
- Poixe AI — Claude Code 配置文档：https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI — Base URL 与 120 秒超时：https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI 价格（8.0 折）与免费模型：https://poixe.com/pricing · https://poixe.com/products/free
- 模型列表（186 个，2026-12-17 实测）：https://api.poixe.com/v1/models
