---
title: "Claude API CORS error: why the browser blocks api.anthropic.com and how to fix it (2026)"
pubDatetime: 2026-12-18T18:10:00Z
modDatetime: 2026-12-18T18:10:00Z
description: "A fetch to api.anthropic.com fails with a CORS error unless the request carries the anthropic-dangerous-direct-browser-access header. The preflight responses we captured on December 19, 2026, and the three fixes: a server route, dangerouslyAllowBrowser, and streaming with fetch."
tags: [claude-api, cors, troubleshooting, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-api-cors-error-cover.jpg"
---

![Claude Platform Docs, Authentication page, Browser-based applications section](../../../assets/images/blog/claude-api-cors-error-cover.jpg)

*Claude Platform Docs, Authentication → Browser-based applications, captured 2026-12-19.*

If you call `https://api.anthropic.com/v1/messages` from browser JavaScript, the console shows something like:

> Access to fetch at 'https://api.anthropic.com/v1/messages' from origin 'http://localhost:5173' has been blocked by CORS policy: Response to preflight request doesn't pass access control check.

Nothing is wrong with your key, and the request never reached a model. The browser asked for permission first, and the permission came back 400. Here is what the API actually returns, what Anthropic's docs require, and three ways to make it work.

## What the CORS error is actually about

![MDN's Cross-Origin Resource Sharing guide explaining preflight requests](../../../assets/images/blog/claude-api-cors-error-2.jpg)

*MDN's CORS guide: the browser sends a preflight request to check the method and headers before the real one. Screenshot 2026-12-19.*

Before a cross-origin `POST` that carries JSON and auth headers, the browser sends an `OPTIONS` preflight. The API has to answer with an `Access-Control-Allow-Origin` header matching your page's origin, and list the headers the real request wants to send. If either check fails the browser throws `TypeError: Failed to fetch`, and your code never sees the response body — which is why the message in the console contains nothing useful from the server.

## What api.anthropic.com returns

We sent the preflight with `curl` on December 19, 2026, using `Origin: https://example.com`:

| Request | Response |
|---|---|
| `OPTIONS /v1/messages`, requested headers `authorization, content-type, x-api-key, anthropic-version` | `HTTP 400`, body `Disallowed CORS origin`, no `Access-Control-Allow-Origin` |
| Same, plus `anthropic-dangerous-direct-browser-access` in the requested headers | `HTTP 200`, `access-control-allow-origin: *`, `allow-headers` includes the dangerous header, `x-api-key`, `anthropic-version`, `content-type`, `max-age: 7200` |
| `POST /v1/messages` with an `Origin` header and no key | `HTTP 401` with no `Access-Control-Allow-Origin` |

The second row is the whole story: the preflight passes when, and only when, the request asks to send `anthropic-dangerous-direct-browser-access`. The origin is not compared against a list — `*` came back for both `example.com` and `localhost`. Anthropic's CORS layer gates on the header, not on who is asking.

That is also why a 401 looks like a CORS error in DevTools: the 401 response carries no CORS header, so the browser discards it before your code can read the error.

## What Anthropic's docs say

The Authentication page is direct: call the Claude API from your own back end, not from code that runs in your users' browsers. A direct browser request is a cross-origin request, and "the API accepts one only when it includes the `anthropic-dangerous-direct-browser-access: true` header." The TypeScript SDK adds that header when you set `dangerouslyAllowBrowser: true`.

Two more rules from the same page:

- Organizations and workspaces with **Legacy zero data retention (ZDR)** or **HIPAA readiness** cannot call the API from a browser even with the header. The response is a 401 `authentication_error` whose message begins `CORS requests are not allowed for this Organization`; a valid key does not override it.
- The header rule and the block apply only to requests that contain an `Origin` header. If your backend forwards a browser request as-is, the `Origin` header travels with it and the API still treats it as a browser request. Create a new request in the backend instead of passing the incoming one through.

## Fix 1: call the API from a server route

Keep the key in a server-side environment variable and proxy the call. In a Next.js App Router project that is one route handler:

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

Three details matter: `ANTHROPIC_API_KEY` has no `NEXT_PUBLIC_` prefix (that prefix compiles a value into the browser bundle); the upstream `fetch` is a new request, so it carries no `Origin` header; and `anthropic-version: 2026-10-21` is a required Messages API header — the SDK sets it for you. The same pattern works in a Vercel function, a Cloudflare Worker, an Express route or a Python backend.

## Fix 2: dangerouslyAllowBrowser (only for bring-your-own-key tools)

If the tool runs on the user's own machine, or the user pastes their own key, the header is acceptable. With the TypeScript SDK:

```ts
import Anthropic from "@anthropic-ai/sdk";

const client = new Anthropic({
  apiKey: userSuppliedKey,
  dangerouslyAllowBrowser: true,
});
```

With plain `fetch`, add the header yourself:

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

The name is the warning. Everything in the bundle is public: if the key ships with the page, any visitor can read it and spend it. Anthropic's SDK guide suggests a workspace-scoped key with a short expiration for local debugging, and nothing shared in production.

## Fix 3: streaming in the browser

`EventSource` cannot set `Authorization` or `x-api-key` headers, so it cannot call this API at all. Streaming has to use `fetch` and read the body as a stream (`res.body.getReader()`, or the SDK). The CORS rules are the same as for a non-streaming request: without the dangerous header the preflight fails before a single token arrives. With a server route, pipe the upstream stream back to the client as-is — the snippet above already does.

## OpenAI and gateways: what we measured

For comparison, the same preflight to `https://api.openai.com/v1/chat/completions` returns `HTTP 200` with `access-control-allow-origin` reflecting the origin and `access-control-max-age: 86400`, without asking for any extra header. OpenAI's API is more permissive at the CORS layer; the key-exposure problem is identical.

A relay such as Poixe AI removes the preflight wrinkle for the Anthropic protocol too. `OPTIONS https://api.poixe.com/v1/messages` and `/v1/responses` return `204` with `access-control-allow-origin` reflecting the origin and `allow-headers` covering `authorization`, `content-type`, `x-api-key` and `anthropic-version`; the 400 invalid-key response we tested also carried the CORS header, so the browser can read the error body. Poixe serves Anthropic Messages, OpenAI Chat Completions and Responses on one key — `https://api.poixe.com/v1` for OpenAI-style paths, `https://api.poixe.com` for Anthropic Messages (no `/v1`) — with 185 models on `/v1/models` (about 106 of them free) at the time of writing, billed at official list price × 0.8, $5 minimum top-up.

Passing CORS at the gateway does not make it safe to put a key in the page. Use the server route from Fix 1 in production; the gateway only means browser-side prototyping is not stopped by a preflight.

## Sources

- Anthropic, Claude Platform Docs, [Authentication → Browser-based applications](https://platform.claude.com/docs/en/manage-claude/authentication#browser-based-applications) (read 2026-12-19)
- Anthropic, Claude Platform Docs, [TypeScript SDK → Browser usage](https://platform.claude.com/docs/en/cli-sdks-libraries/sdks/typescript#browser-usage) (read 2026-12-19)
- Anthropic, Claude Platform Docs, [API versioning](https://platform.claude.com/docs/en/api/versioning) (`anthropic-version: 2026-10-21`, read 2026-12-19)
- MDN, [Cross-Origin Resource Sharing (CORS)](https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/CORS) (read 2026-12-19)
- Measured with `curl` against `api.anthropic.com`, `api.openai.com` and `api.poixe.com` on 2026-12-19 (preflight `OPTIONS` and a `POST /v1/messages` with `Origin`)
- Poixe AI Docs, [Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url), [Anthropic Messages](https://docs.poixe.com/en/api-reference/text-api/anthropic-messages/overview) (read 2026-12-19)
- Poixe AI, [Pricing](https://poixe.com/pricing) and [Free models](https://poixe.com/products/free) (read 2026-12-19)
- Related on this blog: [Anthropic-compatible API endpoint](/blog/posts/en/anthropic-compatible-api-endpoint/), [Poixe base URL guide](/blog/posts/en/poixe-base-url-guide/), [Claude Code API error fixes](/blog/posts/en/claude-code-api-error-fix/)
