---
title: "Claude API 报 401 invalid x-api-key 怎么解决：鉴权头换了、Key 会过期、中转回的是 400（2026 年 12 月）"
pubDatetime: 2026-12-25T04:15:00Z
modDatetime: 2026-12-25T04:15:00Z
description: "Claude API 的 401 authentication_error 原因比想象中少：官方文档现在把 Authorization: Bearer 写为主用鉴权头（x-api-key 是旧写法），新建 Key 可选 3 小时到 30 天过期且过期只能删不能恢复，Admin Key 永远不能调 Claude，浏览器被拦截时也回 401；另外中转站给的是 400，附实测 400 错误体与接口地址。"
tags: [claude, api-errors, api-key, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-api-401-invalid-x-api-key-cover.png"
---

![Claude Platform Docs 的 Developer API keys 页面：Key 类型、作用域与过期时间](../../../assets/images/blog/claude-api-401-invalid-x-api-key-cover.png)

*截图：platform.claude.com/docs/en/manage-claude/api-keys，2026-12-25 抓取。*

401 是那种「重新生成一个 Key」就以为能解决、结果一半没解决的报错。剩下那一半其实都写在 Anthropic 的三页文档里——错误参考、鉴权说明、Developer API keys——而且从客户端看长得一模一样。这篇把原因列全，顺带说清走中转时为什么会收到 400 而不是 401。

## 401 authentication_error 到底涵盖什么

官方错误页对 401 的定义只有一句：凭据有问题，「比如格式不对、已撤销、已过期的 API Key」。响应体固定这个形状：

```json
{
  "type": "error",
  "error": { "type": "authentication_error", "message": "..." },
  "request_id": "req_011CSHoEeqs5C35K2UUqR7Fy"
}
```

`message` 不会告诉你是哪一种原因，所以真正有用的是 `request_id`（响应头 `request-id` 里也有），找支持时对方一定问这个。重试之前先把它记下来。

## 鉴权头变了：Bearer 是主用，x-api-key 是旧写法

API keys 页现在的说法是：SDK 和 CLI 读 `ANTHROPIC_API_KEY`；直接发 HTTP 请求把 Key 放在 `Authorization` 头的 `Bearer` 后面，也可以放进「旧写法 `x-api-key`」头里，但「只发一个」（Send only one）。

最后这句比看上去重要。如果你的客户端从环境变量设了 `Authorization`，SDK 或中间件又顺手加了 `x-api-key`，在官方那边是隐患，在某些中转站上直接就是硬报错，下面会看到实测。

## Key 会过期，而且过期后只能删

过期时间在建 Key 时于 `platform.claude.com/keys/api-keys` 选定，之后改不了。选项：3 小时、1 天、7 天、30 天四个预设，加自定义日期时间，加 **Never**（适合放密钥管理器里手动轮换的 Key）。如果组织设了最长有效期策略，Console 会把预设限制在策略之内，并且不再提供 Never。

过期之后请求一律回 401 `authentication_error`，官方原话是「过期的 Key 只能删掉，不能重新打开」，要恢复就得新建一个。有效期 ≥3 天的 Key 到期前会给创建者发邮件；Admin API 的 List API Keys / Retrieve API Key 会返回 `expires_at`，可以据此提前轮换。

## Key 的种类用错了

同一页还有两种坑：

- **Admin API Key 永远不能调 Claude**，它管的是组织（Admin API、Compliance API）。调 Messages 要用 Developer API Key。
- **作用域是整个组织的 Key**，每个 Claude API 请求都必须用 `anthropic-workspace-id` 头点名 workspace；作用于单个 workspace 的 Key 可以不传，传了就必须和它所属的 workspace 一致。

另外，Key 的拥有者离开组织、service account 被归档、所属 workspace 被归档，Key 都会失效；legacy workspace key 则随 workspace 归档而失效。

## 旧 Key 赢了新 Key

凭据优先级是最容易被忽略的原因：官方写的是「如果 `ANTHROPIC_API_KEY` 有值，SDK 和 CLI 就用它，不再去找 CLI 登录态或 Workload Identity Federation；代码里传给 SDK 的凭据又在这个变量之前」。于是配置文件里写死的旧 Key，会安静地压过你终端里刚 export 的新 Key。想彻底赶走它：把所有运行环境里的 `ANTHROPIC_API_KEY` 都 unset，再用 `ant auth status` 看剩下的是哪个凭据。

## 不是 Key 问题的那个 401

带 `Origin` 头的请求（浏览器发的，或者中间层把浏览器请求原样转发的）算 CORS 请求。如果组织或 workspace 禁了浏览器直连——legacy zero data retention 和 HIPAA readiness 都会禁——那么即使凭据完全正确，API 也回 **401 `authentication_error`**。message 以 `CORS requests are not allowed for this Organization` 开头，结尾是 `because of custom retention settings` 或 `because of its settings`。

修法：从自己的后端发请求；浏览器直连需要 `anthropic-dangerous-direct-browser-access: true`（TypeScript SDK 里是 `dangerouslyAllowBrowser: true`），而被策略拦掉的情况没有任何 Console 设置可以绕过。

## 别重试：401 不在重试名单里

SDK 默认最多重试 2 次（共 3 次尝试），规则是：响应带 `x-should-retry` 就按它说的来，否则重试连接错误、超时，以及 408、409、429 和 500 以上。401 不在其中——对着鉴权失败循环重试只是浪费时间。旁边几个状态码顺手记一下：402 `billing_error`、403 `permission_error`、429 `rate_limit_error`（在 Console 自设的消费上限也会走 429，Messages 上带 `details.error_code: "enforced_spend_limit_reached"`）、500 `api_error`、529 `overloaded_error`。

## 走中转时收到的是 400，不是 401

2026-12-25 拿一个故意写错的 Key 打 `https://api.poixe.com/v1/messages`：

```bash
curl https://api.poixe.com/v1/messages \
  -H "x-api-key: sk-bogus-test-key" -H "anthropic-version: 2023-06-01" \
  -H "content-type: application/json" \
  -d '{"model":"claude-sonnet-5-6","max_tokens":16,"messages":[{"role":"user","content":"hi"}]}'
```

返回状态码是 **400**，不是 401，body 是 `{"error":{"message":"Incorrect API key provided.","type":"invalid_request_error","source":"system",...}}`。完全不带鉴权头时，message 会补上提示：「Ensure your key is valid and passed via Authorization: Bearer, x-api-key, or x-goog-api-key.」

![Poixe 文档「多个鉴权头冲突（400）」：几个鉴权头值不一致时平台直接返回的错误](../../../assets/images/blog/claude-api-401-invalid-x-api-key-2.png)

*截图：docs.poixe.com/en/api-reference/introduction/errors/common/auth-header-conflict，2026-12-25 抓取。*

按 Poixe 文档，三个鉴权头（`Authorization: Bearer`、`x-api-key`、`x-goog-api-key`）任意协议都能用。但如果同时传了**值不同**的两个，请求不会转发给模型，平台直接回 400：「Conflicting API keys found across multiple auth headers (Authorization, x-api-key, x-goog-api-key)」；传多个但值完全一样则正常通过。这就是官方「只发一个」的中转落地版，也解释了为什么有的客户端「有时能跑有时不能跑」。

中转侧配置：Anthropic 协议 base URL 是 `https://api.poixe.com`（不带 `/v1`，SDK 自己拼 `/v1/messages`），OpenAI 兼容是 `https://api.poixe.com/v1`，模型 ID 是裸名 `claude-sonnet-5-6`、`claude-opus-5-6`。2026-12-25 实测 `GET /v1/models` 有 188 个 ID。计费按官方价 8 折：Sonnet 5.6 从 $2 / 缓存 $0.10 / 输出 $10 变为 **$1.60 / $0.08 / $8.00**，Opus 5.6 从 $4 / $0.20 / $20 变为 **$3.20 / $0.16 / $16.00**（每百万 token）。

## 60 秒排查清单

1. 在报错的那个进程里打印 `len(key)` 和前 6 位（别打全 Key），同时确认它用的 base URL。
2. 用同一个 Key `curl` 一下 `/v1/models`：200 说明鉴权没问题，锅在别处；401（中转是 400）才是凭据本身的问题。
3. 到 Console 的 API keys 页看状态和过期时间：停用的可以重新启用；过期或删除的只能新建。
4. 确认它是 Developer Key，组织级作用域的 Key 要带 `anthropic-workspace-id`。
5. 数一数客户端到底发了几个鉴权头，只能是一个。
6. 请求里有 `Origin` 头就走服务端发。
7. 走中转的话记 body 别只看状态码：`error.source: system` 表示平台直接拒了，根本没到模型。

## 参考来源

- Claude API errors（401 定义、错误体、重试策略、request ID、消费上限错误码）：https://platform.claude.com/docs/en/api/errors（2026-12-25 访问）
- Authentication（凭据优先级、Admin 与 Developer Key、CORS 拦截后的 401）：https://platform.claude.com/docs/en/manage-claude/authentication（2026-12-25 访问）
- Developer API keys（鉴权头写法变化、Key 类型、作用域、过期时间）：https://platform.claude.com/docs/en/manage-claude/api-keys（2026-12-25 访问）
- Poixe AI 文档，多个鉴权头冲突（400）：https://docs.poixe.com/cn/api-reference/introduction/errors/common/auth-header-conflict.md（2026-12-25 访问）
- Poixe AI 文档，Anthropic Messages 协议：https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview.md（2026-12-25 访问）
- 2026-12-25 实测 https://api.poixe.com/v1/messages 与 GET /v1/models（188 个 ID）；价格来自 https://backend.poixe.com/api/tool/price_v2（`level_config` 0.8 即 8 折）
