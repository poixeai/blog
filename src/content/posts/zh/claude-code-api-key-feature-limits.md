---
title: "Claude Code 用 API Key 少哪 15 项功能：只认 claude.ai 登录的清单（2026-12）"
pubDatetime: 2026-12-29T00:15:00Z
modDatetime: 2026-12-29T00:15:00Z
description: "Anthropic 的功能可用性文档写明：Claude Code 有 15 项功能必须用 claude.ai 账号登录，API Key 和第三方中转都够不到——云会话、Desktop 的 Code 标签、/schedule、Remote Control、MCP events、computer use、语音。哪些还能用、和 20 美元 Pro 的账怎么算，都在这。"
tags: [claude-code, api-key, configuration, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-api-key-feature-limits-cover.png"
---

![Claude Code 官方文档「Feature availability」页：Features that require a Claude subscription 小节](../../../assets/images/blog/claude-code-api-key-feature-limits-cover.png)

*Claude Code 文档 → Administration → Feature availability 的「Features that require a Claude subscription」小节，2026-12-29 截图。*

Claude Code 有两种付钱方式：买 claude.ai 订阅（Pro $20、Max $100、Ultra $200 每月，免费档不含 Claude Code），或者用 API Key —— Anthropic Console 的 Key，或者像 Poixe AI 这样的中转。CLI 是同一个，区别在于登录方式能解锁哪些功能。

Anthropic 自己的[功能可用性文档](https://code.claude.com/docs/en/feature-availability)把话说得很直：**有 15 项功能必须用 claude.ai 账号登录**，官方原话是这些功能「无法通过 Anthropic Console API Key 或第三方提供商访问」。搜「Claude Code 不订阅」的人通常能找到配置教程，这篇回答的是下一句——到底少了什么。

## 只认 claude.ai 登录的 15 项

| # | 功能 | API Key 下会怎样 |
|---|---|---|
| 1 | 云会话与手机端 Claude Code | `claude --cloud`、`--teleport` 要求 `claude auth login`；云会话固定用订阅凭据，环境变量里的 Key 覆盖不了 |
| 2 | Claude Code Desktop | Code 标签需要 claude.ai 登录（下面有一条例外） |
| 3 | 云端定时任务（`/schedule`） | routines 需要 claude.ai 登录；本地 `/loop` 或用 cron 跑 `claude -p` 照旧可用 |
| 4 | Ultrareview | 订阅专属 |
| 5 | Code Review | 仅 Team / Enterprise |
| 6 | PR Steward | 仅 Team / Enterprise |
| 7 | Claude Approvals | 仅 Team / Enterprise |
| 8 | Remote Control | 文档写明「不支持 API Key」 |
| 9 | MCP events（beta） | 仅 Pro / Max / Ultra，服务器要直接加进 Claude Code，网关不能用 |
| 10 | Chrome 扩展 | 订阅专属 |
| 11 | Computer use | 订阅专属 |
| 12 | Artifacts | Pro / Max / Ultra / Team / Enterprise |
| 13 | 语音输入 | `/voice` 需要 claude.ai 账号 |
| 14 | `/access` 命令 | 订阅专属 |
| 15 | `/eval-builder` 命令 | 订阅专属 |

## API Key 还能用到什么

![Claude Code 文档：所有提供商都可用的功能清单](../../../assets/images/blog/claude-code-api-key-feature-limits-2.png)

*同一页的「Features available on every provider」清单——走中转的日常就是这些。2026-12-29 截图。*

日常主力都不在限制里：CLI 和 Agent SDK、VS Code 与 JetBrains 扩展、subagents、hooks、commands、skills、CLAUDE.md 记忆、plugins、本地配置的 MCP 服务器、checkpoints、sandboxing、workflows、OpenTelemetry 指标和 managed settings 文件。无头的 `claude -p` 也一样，所以 CI 流水线不受影响。

有三个细节决定这套配置「完整不完整」：

- **claude.ai connectors** 只在订阅是当前认证方式时才会加载；自己加的 MCP 服务器在任何提供商下都能用。
- **Web search** 是服务端工具：订阅和 Console Key 都标「可用」，Bedrock 标「不可用」。走中转能不能用，取决于中转是否把这个工具透传上去。
- **Desktop 是部分例外**。网关路由可以在应用里或由管理员配置，第三方形态的 Claude Desktop 可以在受支持的云提供商或自建 LLM 网关上跑 Code 标签。

## 订阅还是 token 账单：算一笔账

Claude Code 会用到的三个 Claude 模型，官方标价和 Poixe AI 8.0 折后的价格（每 100 万 token，2026-12-29 核对）：

| 模型 | 官方 输入 / 缓存 / 输出 | 8.0 折后 |
|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.01 / $0.50 | $0.08 / $0.008 / $0.40 |
| `claude-sonnet-5-6` | $2.00 / $0.10 / $10.00 | $1.60 / $0.08 / $8.00 |
| `claude-opus-5-6` | $4.00 / $0.20 / $20.00 | $3.20 / $0.16 / $16.00 |

按这个价，一个月只跑 `claude-sonnet-5-6`、不算缓存命中：

| 每月 输入 / 输出 | API 账单 | 和订阅比 |
|---|---|---|
| 5M / 0.5M | $12 | 低于 Pro |
| 10M / 1M | $24 | 不如买 Pro $20 |
| 10M / 1M，输入 70% 命中缓存 | $13.36 | 低于 Pro |
| 40M / 4M | $96 | 约等于 Max $100 |

Pro 每月 $20，按年付是 $17/月（一次付清 $200），5 小时窗口和每周额度都是 1x。Max $100 给 5 倍 Pro 用量，另送每月 $100 的 Claude Platform API credits；Ultra $200 对已验证账号取消 5 小时限制、每周 10 倍用量，另送 $200 credits。按 8.0 折、不算缓存，Pro 的平衡点大约在每月 700 万输入 + 70 万输出 token。另外到 2027 年 1 月 3 日，付费订阅有个假日 2 倍活动——用量按一半计入 5 小时和每周额度，API 不参加。

这些随订阅送的 credits 有个坑：Max / Ultra 的 credits 记在 Claude Platform 账户上，**不能在 Claude Code 里花**。Claude Code 走 API 得单独买 Console credits（最低 $5，一年过期，不退款），或者给中转账户充值。

## 三行切换过去

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com   # Anthropic 协议：不带 /v1
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY        # 也可以写 ANTHROPIC_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-6
claude
```

进去后先跑 `/status` 看登录方式那一行：如果还写着你的 Claude 账号，说明 export 没传进这个进程。Claude Code 取凭据的顺序是固定的——云厂商开关、`ANTHROPIC_AUTH_TOKEN`（Bearer）、`ANTHROPIC_API_KEY`（X-Api-Key）、`apiKeyHelper`、`CLAUDE_CODE_OAUTH_TOKEN`，最后才是 `/login` 的订阅会话。订阅登录和 Key 同时在时，Key 一旦点了同意就优先；想退回订阅就 `unset ANTHROPIC_API_KEY`。Poixe 的免费 CLI2API 桶给 Claude Code 每天 200 次请求、每分钟 10 次、每天 200 万 token，模型是 `claude-sonnet-4-6` 和 `claude-haiku-4-5-20251001`；付费模型按 8.0 折计费，最低充值 $5（平台 188 个模型 ID，106 个免费，2026-12-29）。

## 退订前要想清楚的三件事

- **组织策略优先级最高。** 如果机器的 managed settings 设了 `forceLoginMethod` 或 `forceLoginOrgUUID`，用 `ANTHROPIC_API_KEY`、`ANTHROPIC_AUTH_TOKEN` 或 `apiKeyHelper` 认证的会话会在启动时被直接拦下，因为无法核验组织成员身份。
- **MCP events 与网关资格。** MCP 事件订阅是 beta，明确不接受网关，走中转以后再想开也开不了。
- **auto mode 要转服务端判定。** Anthropic 的通知说 2027 年 2 月 16 日起服务端检查强制生效，网关必须原样透传请求和响应、并把流量路由到 Claude 模型；细节见我们[之前写过的网关要求](https://poixeai.github.io/blog/posts/zh/claude-code-auto-mode-gateway/)。

## TL;DR

- Claude Code 有 15 项功能只认 claude.ai 登录：API Key 和中转拿不到云会话、Desktop 的 Code 标签、`/schedule`、Remote Control、MCP events、computer use、语音输入和 Artifacts。
- CLI、Agent SDK、VS Code/JetBrains、subagents、hooks、skills、本地 MCP、sandboxing、无头 `-p` 用 Key 都能跑。
- 8.0 折下 `claude-sonnet-5-6` 是 $1.60 输入 / $8.00 输出（每百万）；Pro $20 的平衡点约每月 700 万输入 + 70 万输出。
- Claude Code 的 base URL 是 `https://api.poixe.com`，不带 `/v1`；用 `/status` 确认。

## 参考来源

- Claude Code 文档，Feature availability（15 项订阅功能、所有提供商可用清单、Desktop 例外）：https://code.claude.com/docs/en/feature-availability
- Claude Code 文档，Authentication（凭据优先级、云会话只用订阅凭据、组织策略拦截环境变量）：https://code.claude.com/docs/en/authentication
- Claude Code 文档，Remote Control（明确写「不支持 API Key」）：https://code.claude.com/docs/en/remote-control
- Claude Code 文档，Claude Code on the web（`--cloud` 需 claude.ai 登录）：https://code.claude.com/docs/en/claude-code-on-the-web
- Claude Code 文档，MCP events：https://code.claude.com/docs/en/mcp
- Claude 订阅与定价（Pro $20 / 年付 $17、Max $100、Ultra $200；credits 对照表）：https://claude.com/pricing
- Claude Platform 文档，Max / Ultra / Team 的 API credits（不能用于 Claude Code）：https://platform.claude.com/docs/en/about-claude/api-credits-for-subscribers
- Anthropic 帮助中心，2026 假日用量活动：https://support.claude.com/en/articles/19096155-holiday-2026-usage-promotion
- Poixe AI 价格数据（Claude 快照 2026-12-29）：https://backend.poixe.com/api/tool/price_v2 与 https://poixe.com/pricing
- Poixe AI 免费 CLI2API 额度：https://backend.poixe.com/api/tool/cli2api_free_model_summaries
- Poixe AI 模型统计（188 个中 106 个免费，2026-12-29）：https://backend.poixe.com/api/tool/model_statistics
- Poixe AI 模型列表：https://api.poixe.com/v1/models
