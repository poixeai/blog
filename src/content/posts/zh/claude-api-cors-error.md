---
title: "Claude API CORS 跨域报错怎么修：浏览器为什么调不通 api.anthropic.com（2026）"
pubDatetime: 2026-12-18T18:10:00Z
modDatetime: 2026-12-18T18:10:00Z
description: "从浏览器 fetch api.anthropic.com 会报 CORS 错，除非请求带上 anthropic-dangerous-direct-browser-access 头。2026-12-19 实测的预检响应，以及三种解法：后端路由、dangerouslyAllowBrowser、fetch 流式。"
tags: [claude-api, cors, troubleshooting, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-api-cors-error-cover.jpg"
---

![Claude 官方文档 Authentication 页的 Browser-based applications 一节](../../../assets/images/blog/claude-api-cors-error-cover.jpg)

*Claude 官方文档 Authentication → Browser-based applications，2026-12-19 截图。*

在浏览器里直接 `fetch("https://api.anthropic.com/v1/messages")`，控制台通常会看到：

> Access to fetch at 'https://api.anthropic.com/v1/messages' from origin 'http://localhost:5173' has been blocked by CORS policy: Response to preflight request doesn't pass access control check.

这跟你的 Key 没关系，请求根本没到模型。浏览器先替你去问了一句“能不能跨域”，对方回了 400。下面是我们实测到的响应、官方文档的规则，以及三种解法。

## CORS 报错到底卡在哪一步

![MDN 的 CORS 指南，解释预检请求](../../../assets/images/blog/claude-api-cors-error-2.jpg)

*MDN 的 CORS 指南：带自定义头和 JSON 的跨域请求，浏览器会先发一个预检请求。2026-12-19 截图。*

跨域 `POST` 如果带了 JSON 和鉴权头，浏览器会先发一个 `OPTIONS` 预检。服务端必须回一个和页面 origin 匹配的 `Access-Control-Allow-Origin`，并把真实请求要用到的头列进 `Access-Control-Allow-Headers`。任一项不满足，浏览器就抛 `TypeError: Failed to fetch`，你的代码拿不到响应体——所以控制台里的报错信息什么细节都没有。

## api.anthropic.com 实际回了什么

2026-12-19 用 `curl` 带 `Origin: https://example.com` 实测：

| 请求 | 响应 |
|---|---|
| `OPTIONS /v1/messages`，要求头 `authorization, content-type, x-api-key, anthropic-version` | `HTTP 400`，body 是 `Disallowed CORS origin`，没有 `Access-Control-Allow-Origin` |
| 同上，但要求头里加上 `anthropic-dangerous-direct-browser-access` | `HTTP 200`，`access-control-allow-origin: *`，`allow-headers` 含该危险头、`x-api-key`、`anthropic-version`、`content-type`，`max-age: 7200` |
| `POST /v1/messages`，带 `Origin` 且没带 Key | `HTTP 401`，响应里**没有** `Access-Control-Allow-Origin` |

关键在第二行：只有当请求本身要求发送 `anthropic-dangerous-direct-browser-access` 这个头时，预检才放行。它并不校验 origin 白名单——`example.com` 和 `localhost` 拿到的都是 `*`。Anthropic 的 CORS 层是“按头放行”，不是按来源放行。

这也解释了为什么 401 在 DevTools 里看起来像 CORS 错：401 响应没带 CORS 头，浏览器在你读到错误信息之前就把它丢了。

## 官方文档怎么规定的

Anthropic 的 Authentication 页写得很直接：Claude API 应该从自己的后端调用，不要从跑在用户浏览器里的代码调用。浏览器直连属于跨域请求，“只有带上 `anthropic-dangerous-direct-browser-access: true` 头才接受”。TypeScript SDK 在你设置 `dangerouslyAllowBrowser: true` 时会自动加这个头。

同一页还有两条规则：

- 开启了 **Legacy zero data retention（ZDR）** 或 **HIPAA readiness** 的组织/工作区，就算带了头也不能从浏览器调。返回 401 `authentication_error`，消息以 `CORS requests are not allowed for this Organization` 开头，Key 有效也没用。
- 这个头规则和封禁只针对带 `Origin` 头的请求。如果后端把浏览器请求原样转发给 API，`Origin` 也跟着过去了，API 仍当它是浏览器请求。正确做法是在后端**新建**一个请求，而不是透传。

## 解法一：从后端路由调用（推荐）

Key 放在服务端环境变量里，浏览器只调自己的接口。Next.js App Router 一个 route handler 就够：

```ts
// app/api/claude/route.ts
import { NextRequest } from "next/server";

export async function POST(req: NextRequest) {
  const body = await req.json();
  const upstream = await fetch("https://api.anthropic.com/v1/messages", {
    method: "POST",
    headers: {
      "x-api-key": process.env.ANTHROPIC_API_KEY!,
      "anthropic-version": "2026-10-21",
      "content-type": "application/json",
    },
    body: JSON.stringify(body),
  });
  return new Response(upstream.body, {
    status: upstream.status,
    headers: { "content-type": upstream.headers.get("content-type") ?? "application/json" },
  });
}
```

三个细节：`ANTHROPIC_API_KEY` 不能加 `NEXT_PUBLIC_` 前缀（加了会被打进浏览器包）；上游的 `fetch` 是新请求，不带 `Origin`；`anthropic-version: 2026-10-21` 是 Messages API 必填头，用 SDK 的话会自动带上。同样的模式适用于 Vercel 函数、Cloudflare Worker、Express 路由或 Python 后端。

## 解法二：dangerouslyAllowBrowser（只适合自带 Key 的工具）

如果工具跑在用户自己电脑上，或者 Key 是用户自己填的，带这个头可以接受。TypeScript SDK：

```ts
import Anthropic from "@anthropic-ai/sdk";

const client = new Anthropic({
  apiKey: userSuppliedKey,
  dangerouslyAllowBrowser: true,
});
```

直接 `fetch` 就自己加头：

```js
const res = await fetch("https://api.anthropic.com/v1/messages", {
  method: "POST",
  headers: {
    "x-api-key": apiKey,
    "anthropic-version": "2026-10-21",
    "content-type": "application/json",
    "anthropic-dangerous-direct-browser-access": "true",
  },
  body: JSON.stringify({
    model: "claude-sonnet-5-5",
    max_tokens: 512,
    messages: [{ role: "user", content: "hi" }],
  }),
});
```

名字本身就是警告。打进包里的东西都是公开的：Key 跟着页面一起发出去，任何访客都能拿走拿去花。官方 SDK 指南建议本地调试用限定工作区、带短过期时间的 Key，生产环境别这么干。

## 解法三：浏览器里做流式输出

`EventSource` 不能自定义 `Authorization` 或 `x-api-key` 头，所以它根本调不了这个 API。流式只能用 `fetch` 读响应流（`res.body.getReader()` 或 SDK）。CORS 规则和不流式时一样：没有那个危险头，预检就过不去，第一个 token 都到不了。用后端路由的话，把上游的流原样 pipe 回客户端即可——上面的代码已经这么做了。

## 顺手测了 OpenAI 和中转网关

同样方法测 `https://api.openai.com/v1/chat/completions`：预检直接返回 `HTTP 200`，`access-control-allow-origin` 回显 origin，`access-control-max-age: 86400`，不要求任何额外头。OpenAI 的 CORS 层更宽松，但 Key 暴露的问题一模一样。

中转网关（如 Poixe AI）在 Anthropic 协议上也没有预检这个坎。`OPTIONS https://api.poixe.com/v1/messages` 和 `/v1/responses` 返回 `204`，`access-control-allow-origin` 回显 origin，`allow-headers` 覆盖 `authorization`、`content-type`、`x-api-key`、`anthropic-version`；实测的 400 无效 Key 响应同样带 CORS 头，浏览器能直接读到错误 body。Poixe 一把 Key 同时提供 Anthropic Messages、OpenAI Chat Completions 和 Responses——OpenAI 风格路径用 `https://api.poixe.com/v1`，Anthropic Messages 用 `https://api.poixe.com`（不带 `/v1`）——写稿时 `/v1/models` 列出 185 个模型（约 106 个免费），按官方价 8 折计费，$5 起充。

不过网关过了 CORS，不等于可以把 Key 放进页面里。生产环境还是老老实实用解法一的后端路由；网关只是让浏览器端做原型时不会再被预检拦住。

## 参考来源

- Anthropic, Claude Platform Docs, [Authentication → Browser-based applications](https://platform.claude.com/docs/en/manage-claude/authentication#browser-based-applications)（2026-12-19 读取）
- Anthropic, Claude Platform Docs, [TypeScript SDK → Browser usage](https://platform.claude.com/docs/en/cli-sdks-libraries/sdks/typescript#browser-usage)（2026-12-19 读取）
- Anthropic, Claude Platform Docs, [API versioning](https://platform.claude.com/docs/en/api/versioning)（`anthropic-version: 2026-10-21`，2026-12-19 读取）
- MDN, [Cross-Origin Resource Sharing (CORS)](https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/CORS)（2026-12-19 读取）
- 实测：2026-12-19 用 `curl` 对 `api.anthropic.com`、`api.openai.com`、`api.poixe.com` 发预检 `OPTIONS` 及带 `Origin` 的 `POST /v1/messages`
- Poixe AI Docs, [Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url)、[Anthropic Messages](https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview)（2026-12-19 读取）
- Poixe AI, [Pricing](https://poixe.com/pricing) 和 [Free models](https://poixe.com/products/free)（2026-12-19 读取）
- 本站相关：[Anthropic 兼容 API 端点](/blog/posts/zh/anthropic-compatible-api-endpoint/)、[Poixe Base URL 指南](/blog/posts/zh/poixe-base-url-guide/)、[Claude Code API Error 排查](/blog/posts/zh/claude-code-api-error-fix/)
