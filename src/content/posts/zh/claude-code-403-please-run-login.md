---
title: "Claude Code 报错 403 / Please run /login 怎么修：环境变量没生效、登录冲突与 7 级凭证优先级"
pubDatetime: 2026-12-24T14:10:00Z
modDatetime: 2026-12-24T14:10:00Z
description: "「API Error: 403 forbidden」和「Invalid API key · Please run /login」看着像同一个问题，其实不是。Claude Code 按 7 个凭证槽位依次取一个，/login 排在最后；配中转时按 3 行环境变量改对、必要时 /logout，大部分 403 就消失了。附 2026-12-24 实测的 Poixe AI 报错返回。"
tags: [claude-code, 中转, api-key, 报错排查]
draft: false
ogImage: "../../../assets/images/blog/claude-code-403-please-run-login-cover.png"
---

![Claude Code 官方错误文档：Not logged in · Please run /login 词条与修复建议](../../../assets/images/blog/claude-code-403-please-run-login-cover.png)

*Claude Code 官方 Error reference 页面，2026-12-24 截图：`Not logged in · Please run /login` 的含义是「这个会话没有可用的凭证」。*

搜「claude code 报错 403」，跳出来的其实是两种错，被大家当成一种在传：一种是接口返回的状态码（`API Error: 403 {"error":{"type":"forbidden","message":"Request not allowed"}}`），一种是 Claude Code 自己说根本没找到凭证（`Invalid API key · Please run /login`）。前者和后者修法完全不同，而且——你本来想用中转站的话，照着提示去 `/login` 只会让情况更糟。

## 先把两条报错分清楚

| 你看到的 | 来自哪里 | 第一件要查的事 |
|---|---|---|
| `Invalid API key · Please run /login` | 启动 `claude` 的那个 shell 里没有凭证 | `env \| grep ANTHROPIC`，变量导出了吗 |
| `Invalid API key · Fix external API key` | 找到了 key 但被拒，或发之前就被拦（key 里有换行、header 值非法） | 拿这个 key 手动 curl 一次，检查有没有空白字符 |
| `API Error: 403` + `forbidden` / `Request not allowed` | 收到请求的那一端拒绝了凭证 | `/status` 看这次会话到底在打哪个 base URL |
| `API Error: 400 ... This organization has been disabled` | key 属于被停用的组织，常见于 `.env` 或 IDE 终端里的旧 key | `unset ANTHROPIC_API_KEY` 再重启 |
| `API Error: Request blocked before it reached Anthropic's API (HTTP 403)` | 代理或地区拦截，请求根本没到接口 | 查代理；或把 base URL 换成中转 |
| `403` 且写明 `Token locked due to a potential leak` | Poixe AI 系统只锁了这一个令牌 | 只轮换这个令牌 |

Poixe 官方文档的 FAQ 也把第一条当成环境变量问题，而不是登录问题：出现 `Invalid API Key · Please run /login` 说明 Claude Code 没检测到环境变量，要检查 `ANTHROPIC_API_KEY` 和 `ANTHROPIC_BASE_URL` 是否设置、值对不对、永久配置之后有没有重启终端。

## 为什么配中转时 /login 是错的反射

Claude Code 每个会话只用一个凭证，按固定顺序从 7 个槽位里取：

![Claude Code 官方认证文档：Authentication precedence 7 级凭证顺序](../../../assets/images/blog/claude-code-403-please-run-login-2.png)

*Claude Code authentication 文档的优先级列表，2026-12-24 截图：`ANTHROPIC_AUTH_TOKEN` 排第 2，`ANTHROPIC_API_KEY` 第 3，`apiKeyHelper` 第 4，`CLAUDE_CODE_OAUTH_TOKEN` 第 5，`/login` 的订阅 OAuth 排第 7，也就是最后。*

1. 云厂商凭证（`CLAUDE_CODE_USE_BEDROCK`、`_VERTEX`、`_FOUNDRY`）
2. `ANTHROPIC_AUTH_TOKEN`，以 `Authorization: Bearer` 发送
3. `ANTHROPIC_API_KEY`，以 `X-Api-Key` 发送
4. `apiKeyHelper` 脚本输出
5. `CLAUDE_CODE_OAUTH_TOKEN`（`claude setup-token` 生成）
6. Anthropic profile / Workload Identity Federation 凭证
7. `/login` 写入的订阅 OAuth 凭证

第 7 号就是 `/login` 写进去的东西，也是唯一一个不是网关凭证的槽位。官方网关指南写得很清楚：只要有网关凭证生效，Claude Code 就用它，不会用你个人的 claude.ai 登录。所以一个只跑过 `/login`、`ANTHROPIC_BASE_URL` 指着中转的会话，2–6 号全是空的，它送出去的凭证又不是中转能计费的那种——这就是你反复见到 403 的原因。

同一个指南里还有两个细节决定你改完能不能生效：

- `ANTHROPIC_AUTH_TOKEN` 会立刻替换掉已保存的登录。
- `ANTHROPIC_API_KEY` 不会：交互会话和 IDE 插件会继续用登录状态，直到你批准一次这个 key（批准结果会被记住，`/config` 里有「Use custom API key」开关）；`-p` 非交互模式则只要设了就用。改完运行 `/status`，看 `Anthropic base URL`、`Auth token`、`API key` 三行。
- 想让登录别挡路就 `/logout`。注意它同时会清掉 API key 的批准状态，之后要再批准一次。

## 3 行修好

接 Poixe AI 的 Anthropic 兼容端点（base URL 不带 `/v1`，标价 8.0 折，$5 起充）：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY    # Authorization: Bearer
claude
```

写 `export ANTHROPIC_API_KEY=$POIXE_API_KEY` 一样能用——Poixe 文档用的就是这个变量，它的报错信息里两个头也都列出来了。设完在同一个 shell 里 `env | grep ANTHROPIC`，进会话再 `/status`。机器上还留着 claude.ai 登录的话，先 `/logout` 一次，省得两边打架。Windows PowerShell 用 `setx`，或者把这两行写进 `~/.claude/settings.json` 的 `env`。只写进 profile 文件对已经开着的终端没用。

## Poixe 自己遇到错 key 会返回什么

请求到了 Poixe 但 key 不可用时，返回的**不是** 403。2026-12-24 实测 `POST https://api.poixe.com/v1/messages`，模型 `claude-sonnet-5-6`：

| 请求 | 状态码 | 返回 |
|---|---|---|
| `x-api-key` 传错 key | `400` | `{"error":{"message":"Incorrect API key provided.","type":"invalid_request_error","source":"system",...}}` |
| `Authorization: Bearer` 传错 key | `400` | 同上 |
| 完全不传 key | `400` | `Incorrect API key provided. Ensure your key is valid and passed via Authorization: Bearer or x-api-key, or x-goog-api-key.` |

注意 `"source":"system"` 和那句「这个错误由系统生成，不是上游厂商返回」。也就是说，你在 Claude Code 里看到的 `401` / `403` 不是 Poixe 鉴权层给的，而是：Claude Code 发之前就拦下了 header、代理或地区挡住了 `api.anthropic.com`、你其实打到了别人的网关，或者令牌被 Poixe 锁了。最后一种报错里会写明，轮换方法见我们这篇 [Token locked 处理](/blog/posts/zh/api-key-token-locked-fix/)。

## 排查前值得先认得的几种 403

- **企业网关**（Claude apps gateway）：`Gateway refused the request · signing in again won't change this — check with your gateway administrator · API Error: 403`，重新登录永远不会好。
- **Bedrock / Vertex / Foundry** 的 403 不只代表凭证过期，也可能是 IAM 权限不够、项目没开这个模型，看起来跟死 key 一模一样。
- **Remote Control 和语音听写**在 `ANTHROPIC_API_KEY`、`ANTHROPIC_AUTH_TOKEN` 或 `apiKeyHelper` 生效时不可用，`ANTHROPIC_BASE_URL` 不是 Anthropic 域名时 Remote Control 也会被禁用。这些功能突然没了，反而说明你已经走在网关凭证上。

## 五分钟检查清单

1. 在启动 `claude` 的那个 shell 里 `env | grep ANTHROPIC`。
2. `/status`：base URL 是中转地址，凭证那一行写着你要用的变量。
3. 用同一个 key `curl` 一次 `https://api.poixe.com/v1/messages`：200 说明 key 没问题，上面的 400 说明 key 不对。
4. 有订阅登录就 `/logout`，之后重新批准 key。
5. 重启终端；direnv、dotenv 插件和 IDE 内置终端会从项目 `.env` 里悄悄加载旧 key。

## 参考来源

- Claude Code Docs, Error reference — Not logged in / Invalid API key / This organization has been disabled：https://code.claude.com/docs/en/errors
- Claude Code Docs, Authentication — Authentication precedence：https://code.claude.com/docs/en/authentication
- Claude Code Docs, Connect Claude Code to an LLM gateway — 凭证变量与登录冲突：https://code.claude.com/docs/en/llm-gateway-connect
- Poixe AI 文档，Claude Code 常见问题：https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI API，`POST https://api.poixe.com/v1/messages`，错误 key 与不传 key 实测（2026-12-24）
- Poixe AI 价格（8.0 折、$5 起充）：https://poixe.com/pricing
