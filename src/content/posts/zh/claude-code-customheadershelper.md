---
title: "Claude Code customHeadersHelper 怎么配：用命令生成额外请求头、5 分钟刷新、401 重跑，还有 5 个会让它直接失败的 header（2026 年 12 月）"
pubDatetime: 2026-12-24T13:20:00Z
modDatetime: 2026-12-24T13:20:00Z
description: "customHeadersHelper 是 Claude Code 的设置项：跑一条你自己的命令，把命令输出的 JSON 变成模型请求的 HTTP header，给需要租户 ID 或短期 token 的网关用。5 分钟缓存、JWT 快过期和 401/403 时怎么重跑、哪 5 个 header 会让命令失败，以及它和 ANTHROPIC_CUSTOM_HEADERS、apiKeyHelper 的区别。"
tags: [claude-code, 配置, api-gateway, headers]
draft: false
ogImage: "../../../assets/images/blog/claude-code-customheadershelper-cover.png"
---

![Claude Code 文档：customHeadersHelper 设置项、settings.json 示例，以及重跑与失败规则](../../../assets/images/blog/claude-code-customheadershelper-cover.png)

*Claude Code 设置参考里的 `customHeadersHelper` 小节（2026-12-24 截图）：一条命令的 stdout 会变成一组 HTTP 请求头。*

大多数网关只要 base URL 加一个 token，`ANTHROPIC_BASE_URL` 和 `ANTHROPIC_API_KEY` 两行就配完了。再往上一档的网关——带租户路由的企业代理、发 15 分钟短期 token 的 STS——要求请求头里带点不能写死的东西。`customHeadersHelper` 就是干这个的：你给它一条命令，命令往 stdout 打一个 JSON 对象，Claude Code 把这对象里的键值对变成模型请求的 header。

这个设置项在 Claude Code v2.1.341（2026 年 12 月 10 日发布）加入，正式文档里写的边界情况比发布说明多不少，配之前最好把下面几条看完。

## customHeadersHelper 是什么

| 属性 | 值 |
|---|---|
| 生效范围 | 只认用户级（`~/.claude/settings.json`）或 managed settings |
| 类型 | 字符串：可执行文件的绝对路径，或一条 shell 命令行 |
| 输出格式 | 字符串键值对组成的 JSON 对象，如 `{"X-Workspace-Token": "abc123"}` |
| 默认值 | 未设置（不跑任何命令） |
| 最低版本 | v2.1.341 |

stdout 必须是能被解析的 JSON，值必须都是字符串。JSON 不合法、值不是字符串、退出码非零，或者命令跑了超过 30 秒，都算失败。

## 一个能用的配置

```bash
#!/bin/sh
# ~/bin/gateway-headers.sh — 往 stdout 打一个 header JSON
set -eu
token=$(curl -sf --max-time 10 \
  -d grant_type=client_credentials \
  -d client_id=claude-code \
  --data-urlencode "client_secret=${GATEWAY_CLIENT_SECRET}" \
  https://sts.internal.example.com/oauth2/token | jq -r '.access_token')
[ -n "$token" ] && [ "$token" != "null" ] || { echo "no token" >&2; exit 1; }
jq -cn --arg t "$token" '{ "X-Gateway-Token": $t }'
```

```json
{
  "customHeadersHelper": "/usr/local/bin/gateway-headers.sh"
}
```

凭据别写进 settings 文件——轮换逻辑放在脚本里，settings 里只留路径。

![Claude Code 网关文档：Send additional headers 小节的 ANTHROPIC_CUSTOM_HEADERS 示例](../../../assets/images/blog/claude-code-customheadershelper-2.png)

*网关文档的「Send additional headers」小节（2026-12-24 截图）：固定不变的 header 写 `ANTHROPIC_CUSTOM_HEADERS`，会过期的 token 交给 `customHeadersHelper`。*

## ANTHROPIC_CUSTOM_HEADERS、apiKeyHelper、customHeadersHelper 三者的区别

三套机制都能往请求里塞 header，但不能混用：

| | `ANTHROPIC_CUSTOM_HEADERS` | `apiKeyHelper` | `customHeadersHelper` |
|---|---|---|---|
| 值来源 | 写死的 `Name: Value` 行 | 命令输出 | 命令输出 |
| 输出格式 | 一行一个 header | 只输出凭据本身 | 字符串键值对 JSON |
| 能设的 header | 任意 | `Authorization` 和 `X-Api-Key` | 除下面禁止的几个以外任意 |
| 刷新时机 | 从不 | TTL、401/403、token 过期 | 5 分钟 TTL、JWT 快过期、401/403 |
| 生效范围 | 环境变量或任意 settings 文件 | 任意 settings 文件 | 只限用户级或 managed |
| 最低版本 | v2.1.227 | 更早 | v2.1.341 |

官方网关文档说得很直白：凭据放在 `Authorization` 或 `x-api-key` 里就用 `apiKeyHelper`，短期 token 放在额外 header 里就用 `customHeadersHelper`。只是轮换 Key 本身的场景，可以看我们之前写的 [apiKeyHelper 那篇](/blog/posts/zh/claude-code-apikeyhelper/)。

## 哪些请求会带这些 header

- 所有模型请求，包括不发往你网关的那些。
- 如果写在 managed settings 文件或 MDM 策略里，Claude apps gateway 的请求（比如登录）也会带上。
- MCP、WebFetch、插件市场、遥测流量**不带**。
- 带了这些 header 的请求**不跟随重定向**。
- 会话的 provider 如果来自 Claude Desktop 配置或 Enterprise Admin Console，这个设置项**直接忽略**。

最后一条最容易浪费一整个下午：如果团队是通过 Desktop 或 Admin Console 登录的，helper 根本不会跑，界面上也不会有任何提示告诉你为什么。

## 命令什么时候会重跑

header 是缓存的，以下情况才会重新执行命令：

1. header 超过 5 分钟，或超过 `CLAUDE_CODE_CUSTOM_HEADERS_HELPER_TTL_MS` 设的间隔（单位毫秒，默认 `300000`）；
2. header 里的 JWT 在 30 秒内过期——前提是命令打印它的时候还剩 30 秒以上；
3. 请求返回 `401` 或 `403`，并且新生成的 header 和旧的不一样时，Claude Code 会重发一次请求。

## 命令失败后会发生什么

退出码非零、执行超过 30 秒，或者试图设置 `Authorization`、`Host`、`x-api-key`、`If-*`、`anthropic-*` 这几类 header，命令就算失败。

请求能不能发出去，取决于这次命令是为什么跑的：

| 运行的时机 | 结果 |
|---|---|
| 5 分钟（或你设的 TTL）后的常规刷新 | 请求**继续用上一次的 header** |
| 首次运行，或因 JWT 快过期 / 401 / 403 触发的重跑 | 请求会**不带这组 header** 发出去，`/status` 里显示报错 |

也就是说，日常刷新时 helper 挂了还能撑一会儿；首次运行就挂、或者 401 之后重跑挂掉，请求就直接裸奔，问题只体现在 `/status` 的那个错误里。

## managed settings 的优先级坑

如果 managed settings 文件或 MDM 策略里设了 `ANTHROPIC_CUSTOM_HEADERS`，那么 managed 之外设置的 `customHeadersHelper` 会被忽略。`customHeadersHelper` 和 `apiKeyHelper` 等 helper 键一样，属于「只读最高优先级来源」的那一档——低优先级文件里的 helper 不会被合并，只会被丢掉。一个例外：和 `forceLoginGatewayUrl` 写在同一个 managed 文件里的命令，优先级高于 server-managed settings。

## 如果只是接 Poixe AI

这些都不用配。Poixe AI 的 Anthropic 兼容端点只要 base URL 加一个 token，按官方价 8.0 折计费，$5 起充：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
```

只有当网关明确要求带租户、路由或短期 token 之类的 header 时，`customHeadersHelper` 才派得上用场——而真到那时候，先出问题的大概率就是上面这些小规则。

## 参考来源

- Claude Code 文档，All settings — `customHeadersHelper`：https://code.claude.com/docs/en/settings-reference#customheadershelper
- Claude Code 文档，Connect Claude Code to an LLM gateway — Send additional headers：https://code.claude.com/docs/en/llm-gateway-connect#send-additional-headers
- Claude Code 文档，环境变量 — `ANTHROPIC_CUSTOM_HEADERS`、`CLAUDE_CODE_CUSTOM_HEADERS_HELPER_TTL_MS`：https://code.claude.com/docs/en/env-vars
- Claude Code 更新日志 v2.1.341（2026-12-10）：https://github.com/anthropics/claude-code/releases/tag/v2.1.341
- Poixe AI，Claude Code 接入文档：https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI 价格（8.0 折、$5 起充）：https://poixe.com/pricing
