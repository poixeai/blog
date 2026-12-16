---
title: "Claude Code proxy 配置指南：本地代理、中转 API 和 Ollama 怎么选（2026）"
pubDatetime: 2026-12-16T21:05:00Z
modDatetime: 2026-12-16T21:05:00Z
description: "Claude Code 只说 Anthropic Messages，ANTHROPIC_BASE_URL 是唯一的方向开关。三条路：原生中转、把请求翻译成其它模型的本地代理（Claude Code Router）、厂商自己的 Anthropic 兼容入口（Ollama）；附「只设了 BASE_URL 却还在扣订阅」的坑和排查表。"
tags: [claude-code, api-gateway, coding-agents, setup]
draft: false
ogImage: "../../../assets/images/blog/claude-code-proxy-vs-relay-cover.png"
---

![musistudio/claude-code-router 的 GitHub 仓库页，38.6k star](../../../assets/images/blog/claude-code-proxy-vs-relay-cover.png)

*截图：Claude Code Router 仓库（38.6k star，MIT 协议，2026-12-17 抓取）。它在 127.0.0.1:3456 跑一个本地网关，对 Claude Code 说 Anthropic Messages，再转发到你配好的厂商。*

「Claude Code proxy」这个词，实际指两种干不同活的东西。一种是**中转（relay）**：托管端点，原生支持 Anthropic Messages 协议，让 Claude Code 按 Token 计费而不是走订阅。另一种是**本地翻译代理**：跑在你机器上的代理，收下 Anthropic Messages，转成 OpenAI Chat Completions（或 Gemini、Ollama），让 Claude Code 能跑非 Claude 模型。

两者插在同一个位置。Claude Code 用 `ANTHROPIC_BASE_URL` 决定模型请求发去哪，任何在这个地址上以 Anthropic Messages 格式应答的东西，都会被当成 Claude API，请求打到 `POST /v1/messages`——**Base URL 是裸域名，不带 `/v1`**。你到底需要哪一种，看你要换的是「谁来收你的钱」，还是「哪个模型来回答」。

## 路子一：原生 Anthropic 兼容的中转

目标只是用 Claude 模型，这条最短。三个环境变量，除了 Claude Code 本身不用装别的：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-5
claude
```

Poixe AI 的协议文档写明系统不做协议转换：Anthropic Messages 请求就以 Anthropic Messages 的形式到模型，`cache_control`、思考块、工具定义都原样保留。它的提示词缓存文档里写了亲和性路由——把用户和模型绑定到同一个上游渠道，有效期 5 分钟或 100 次请求，缓存才真的命中，长上下文能从全价降到大约十分之一。

费用方面：所有上架模型按官方美元价 **8.0 折**从预付余额扣，**$5 起充**。2026-12-17 模型列表返回 **186 个模型**，其中约 **106 个**在每日额度内免费，适合先把链路试通，再把 `ANTHROPIC_MODEL` 换成付费模型。

## 路子二：会翻译协议的本地代理

![Ollama 文档的 Claude Code 集成页](../../../assets/images/blog/claude-code-proxy-vs-relay-2.png)

*截图：Ollama 文档的 Claude Code 集成页——「Ollama 通过它的 Anthropic 兼容 API，把 Claude Code 连到本地和云端模型」（2026-12-17 抓取）。*

如果你要的是「在 Claude Code 界面里用 GPT、Gemini、DeepSeek 或本地模型」，就必须有东西在中间双向转换消息、工具调用、流式事件和思考块。**Claude Code Router** 干这个：`npm install -g @musistudio/claude-code-router@latest`（需要 Node.js 22+），`ccr ui` 起一个浏览器管理界面（`http://127.0.0.1:3458`），给 Claude Code 用的模型网关在 `http://127.0.0.1:3456`，另外也有桌面版。它的 README 列了路由规则、凭据池、Key 轮换、有序回退和请求日志，后端支持 OpenAI Chat/Responses、Anthropic Messages、Gemini、OpenRouter、DeepSeek 以及自定义兼容厂商。用法是：在界面里加 Provider → 启动 Server → 打开 Agent Config 选 Claude Code、选模型、应用配置；日志里能看到最终命中的厂商和 Token 用量。

这条路要付的代价就是转换本身。Anthropic 独有的一些字段——提示词缓存标记、web search 这类服务端工具、思考块签名——在 OpenAI 格式的请求里没有完全等价的东西，每个适配器得自己决定丢、模拟还是拒绝。实际结果通常是：翻译器的提示词缓存折扣保不住，原生中转能保住。Anthropic 有一份 gateway 兼容指南，列出的正是网关必须转发的字段，可以拿它来检验一个翻译器。

## 路子三：厂商自己提供的 Anthropic 兼容入口

有些厂商直接开了 Anthropic 格式的前端。Ollama 是最省事的例子：`ollama launch claude` 一条命令就把 Claude Code 接到本地模型。手动写法是 `export ANTHROPIC_BASE_URL=http://localhost:11434`，然后 `claude --model qwen3.5`；用 Ollama 云端模型时 Base URL 是 `https://ollama.com`，配 `ANTHROPIC_AUTH_TOKEN="$OLLAMA_API_KEY"`、`ANTHROPIC_API_KEY=""`。不用起代理进程，但也没有路由规则和回退，模型仍必须是这家提供商的。

## 只设了 BASE_URL，为什么还在扣订阅

Anthropic 文档点出了最常见的错：**只设 `ANTHROPIC_BASE_URL` 并不会替换订阅。** 没有网关凭据变量（或公司登录），之前保存的 claude.ai 登录仍是生效的凭据，订阅的额度和账单照旧适用。只有 `ANTHROPIC_AUTH_TOKEN` 或网关 Key 生效时，请求才改带那个凭据，订阅额度才不再适用。

第二个坑：Claude Code 的设置会覆盖 shell 变量。如果 `~/.claude/settings.json` 的 `env` 块里留着旧的 Base URL 或 Key，你导出的变量会输。改完跑一次 `/status`——它显示真正在用的端点和凭据。团队场景可以在托管设置里写 `allowedProviders: ["customEndpoint"]`，把 Base URL 钉死，会话不能指去别处（需 Claude Code v2.1.285+）。

## 怎么选

| 你的目标 | 用哪条 | 注意 |
|---|---|---|
| 用 Claude 模型、价格更低、不想运维 | 原生中转（`https://api.poixe.com`，不带 `/v1`） | 主入口 120 秒上限 |
| 在 Claude Code 里用 GPT / Gemini / DeepSeek | 本地翻译（Claude Code Router） | 转换后的请求可能丢缓存和思考字段 |
| 就接一个本地模型，配置越少越好 | Ollama（`ollama launch claude`） | 没有路由和回退 |

## 排查表

| 现象 | 大概率原因 | 怎么修 |
|---|---|---|
| 还在消耗 claude.ai 的额度 | 只设了 `ANTHROPIC_BASE_URL`，没设凭据变量 | 导出 `ANTHROPIC_AUTH_TOKEN`，用 `/status` 确认 |
| 401 / invalid key | `settings.json` 的 `env` 块盖住了 shell 变量 | 看 `~/.claude/settings.json`，`echo $ANTHROPIC_AUTH_TOKEN` |
| 404 model not found | 模型 ID 网关上没有 | 对照 `GET https://api.poixe.com/v1/models`（186 个，2026-12-17） |
| 卡到 120 秒、返回 HTML 页面 | 主入口的 Cloudflare 上限 | 换 Base URL 文档里的直连或备用节点 |
| 3456 端口 connection refused | Router 的网关没启动 | 先起 Router，或跑 `claude` 前先取消 `ANTHROPIC_BASE_URL` |

最后一句：如果目的只是换计费方式，别「为了保险」再加一层翻译代理。每多一跳，就多一个缓存标记和思考块丢掉的地方，而中转本来就原生收 Anthropic Messages。

## 参考来源

- Anthropic — Claude Code 文档，Gateways overview：https://code.claude.com/docs/en/gateways
- Anthropic — Claude Code 文档，Other LLM gateways：https://code.claude.com/docs/en/llm-gateway
- Anthropic — Claude Code 文档，Gateway compatibility guide：https://code.claude.com/docs/en/llm-gateway-protocol
- Claude Code Router 仓库：https://github.com/musistudio/claude-code-router
- Ollama — Claude Code 集成：https://docs.ollama.com/integrations/claude-code
- Poixe AI — 文本接口协议兼容性：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe AI — 提示词缓存（缓存亲和性路由）：https://docs.poixe.com/cn/api-reference/introduction/prompt-caching
- Poixe AI — 接口地址（Base URL）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI 价格：https://poixe.com/pricing
- 模型列表：https://api.poixe.com/v1/models（186 个模型，2026-12-17 核对）
