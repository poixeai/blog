---
title: "Claude Code API Error 怎么修：400、401、429、529 逐一排查（2026）"
pubDatetime: 2026-12-18T15:10:00Z
modDatetime: 2026-12-18T15:10:00Z
description: "Claude Code 报 API Error 先看数字再动手：400/401/403/429/500/529 分别是什么、哪些已经被自动重试过，以及走中转时才会遇到的两种额外错误。"
tags: [claude-code, troubleshooting, api-tips]
draft: false
ogImage: "../../../assets/images/blog/claude-code-api-error-cover.png"
---

![Claude Code 官方 Error reference 页面](../../../assets/images/blog/claude-code-api-error-cover.png)

*Claude Code 官方 Error reference 文档页（code.claude.com/docs/en/errors），2026-12-18 截图。*

Claude Code 里弹出一行 `API Error:`，它不是同一个 bug。400、401、429、529 是五六种完全不同的故障，唯一能区分它们的就是冒号后面那个数字。改错地方，五分钟能解决的事会变成一下午的 `unset` 和重新登录。

先读懂数字，再动手；同时知道哪些失败 Claude Code 已经替你重试过了。

## 第零步：先跑 `/status`

改任何配置文件之前，在 Claude Code 里输入 `/status`，看当前真正生效的是哪个凭据。

坑在优先级：shell 配置、项目 `.env`、direnv 或 IDE 终端里导出的 `ANTHROPIC_API_KEY`，会覆盖已经登录好的订阅账号。所以订阅用户看到 `401` 或 `Credit balance is too low`，很多根本不是套餐问题，而是忘了某个项目里还留着一把旧 key。在同一终端执行 `env | grep ANTHROPIC` 就能确认。

如果 `ANTHROPIC_BASE_URL` 指向网关或中转，记住官方文档的一句话：`401`、`429` 后面那段文字是网关返回的，不是 Anthropic 的，`/login` 不会改变它——你要修的是网关要求的那个凭据。

## 一张表：先看数字，再看修法

| 状态码 | 常见报错 | 实际含义 | 处理 |
|---|---|---|---|
| 400 | `invalid_request_error` | 请求结构不对：网关不认识的 beta 字段、CLI 版本太旧、工具/思考块历史错乱 | 升级 Claude Code、`/rewind`、关掉实验性 beta |
| 401 | `Invalid API key` / `Invalid authentication credentials` | Key 被拒、被吊销，或中转凭据不对 | 看 `/status`、换 key、按中转要求改鉴权头 |
| 403 | `Request blocked before it reached Anthropic's API` | 地区或代理拦截 | 查代理设置和支持地区 |
| 429 | `Request rejected (429)` / `Server is temporarily limiting requests` | 限流、短暂节流、额度上限，三种不同情况 | 看 `/status`、减少并行子 Agent、换小模型 |
| 500 / 529 | `Internal server error` / `Repeated 529 Overloaded errors` | 厂商侧故障或容量不足，不是你的 prompt 问题 | 等一会，查状态页 |
| 返回 HTML | `API Error: 502 Bad Gateway` 或整页 HTML | 代理、CDN 或中替代 API 回了话 | 调超时或绕开 CDN |

## 400：多数是版本或网关请求头问题

2026 年最常见的 400 有两类。

`context_management: Extra inputs are not permitted`（`defer_loading` 同理）：Claude Code 会同时发送 beta 专属字段和 `anthropic-beta` 请求头；网关转发了请求体却丢了请求头，API 就会看到它不认识的字段。升级到 v2.1.304 及以上（会自动去掉该字段重试一次）；兜底方案是启动前设置 `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1`，报错字段是 `defer_loading` 时设 `ENABLE_TOOL_SEARCH=false`。

`400 due to tool use concurrency issues`、`orphaned tool_result`、`duplicate tool_use ID`：对话历史里的 `tool_use`、`tool_result`、`thinking` 块对不上了。这是本地会话问题不是 API 问题——用 `/rewind`（或连按两次 Esc）退回到出错那一轮之前。用 Opus 4.7/4.8 且版本较旧时，先 `claude update`。

## 401：到底是哪个凭据失败？

- `Invalid API key · Fix external API key`：`ANTHROPIC_API_KEY`（或 `apiKeyHelper` 输出）里的 key 被拒或根本没发出去。核对是否已吊销、是否有拼写错误，以及值里有没有换行或非 ASCII 字符。
- `401 Invalid authentication credentials`：格式没问题，但账号或组织被吊销/停用。用 `/status` 看清这是你的登录态还是一把 API Key。
- 走中转时：`/login` 没用。如果网关该有的 key 都配对了仍全部 401，检查网关和上游是否接受 tool search 字段（默认会带 beta 请求头发送 `defer_loading` 和 `tool_reference`；v2.1.304 之前，走网关必须靠 `ENABLE_TOOL_SEARCH` 才开启）。

## 429：三句长得很像的话，处理完全不同

1. `Request rejected (429)`：你的 key 或网关在限流。订阅用户先看 `/status`（残留 key 可能把你的请求路由到低档 key），再减少并行子 Agent，或用 `/model` 换小模型。
2. `Server is temporarily limiting requests (not your usage limit)`：短暂节流。v2.1.199 起会自动退避重试，通常不会弹到你面前。
3. `You've hit your monthly spend limit` / `Credit balance is too low`：这不是限流。前者是套餐/信用额度上限，后者是 Console 组织的预付余额用完，或者一把 Console key 盖过了你的订阅。

## 500 和 529：重试已经跑完了

Claude Code 在给你显示错误之前，会对可恢复失败做最多 10 次指数退避重试：5xx、过载、请求超时、还没开始流式输出就断开的连接，以及临时 429。`CLAUDE_CODE_MAX_RETRIES` 可以改次数（默认 10，上限 15）。

所以当你看到 `Repeated 529 Overloaded errors`，说明十次机会已经用完——API 全局容量不足。529 不是你的额度，也不计入配额。等一分钟，查 status.claude.com（走网关时看报错里点名的网关地址）。从 v2.1.281 起，代理返回的 HTML 错误页会显示成 `API Error: 502 Bad Gateway` 加页面标题，不再糊一屏源码。

## 走 Poixe 中转时才会遇到的两种错

如果把 Claude Code 接到 Poixe（`ANTHROPIC_BASE_URL=https://api.poixe.com`，不带 `/v1`，Anthropic Messages 协议挂在根路径），实际使用中还会多出两种错误：

- **`400 Conflicting API keys found across multiple auth headers`**：同时传了 `Authorization: Bearer`、`x-api-key`、`x-goog-api-key` 且值不一样。Poixe 接受任意一种，或者多个但值完全相同；值不同会直接返回 400，请求不会转发到上游。把 SDK 或中间件自动注入的重复鉴权头去掉。
- **返回 HTML 而不是 JSON**：主接口经过 Cloudflare，有 120 秒强制超时。长输出、慢工具链、长流式都会被它截断，客户端拿到的是一个 HTML 页面，不是错误 JSON。两条路：换副接口 `https://api-eu-central-1-dc8.poixe.com`（裸机直连，无 CDN，理论上限约 600 秒），或者用 Recoveries API 把上游已经跑完的响应取回来。格式化的非 200 响应带 `Poixe-Error-Source` 和 `Poixe-Request-Id` 响应头——联系支持前先把请求 ID 记下来。Poixe 按官方价 8 折计费，$5 起充。

## 五分钟排查清单

1. 跑 `/status`，确认生效的凭据就是你以为的那个。
2. 读 `API Error:` 后面的数字，按表选修法。
3. 400 且提到 beta 字段：升级 Claude Code，或设 `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1`。
4. 走中转时 401/429：修网关凭据或限流，不要去动订阅。
5. 重试后仍 5xx：等一下，看报错里点名的状态页。

## 参考来源

- Claude Code 官方文档，[Error reference](https://code.claude.com/docs/en/errors)（2026-12-18 查阅）
- Claude Platform 文档，[API errors](https://platform.claude.com/docs/en/api/errors)（2026-12-18 查阅）
- Poixe AI 文档，[错误类型概览](https://docs.poixe.com/cn/api-reference/introduction/errors/overview)、[多个鉴权头冲突](https://docs.poixe.com/cn/api-reference/introduction/errors/common/auth-header-conflict)、[接口地址](https://docs.poixe.com/cn/api-reference/introduction/base-url)（2026-12-18 查阅）
- 本站相关：[Poixe API 错误全解](/blog/posts/zh/poixe-api-errors-timeout-troubleshooting/)、[Claude Code API Key 环境变量](/blog/posts/zh/claude-code-api-key-env-var/)、[Recoveries API](/blog/posts/zh/recoveries-api-recover-timed-out-response/)
