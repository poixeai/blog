---
title: "Claude Code Router 配置自定义供应商：用一把 Poixe AI Key 路由 Claude Code（2026）"
pubDatetime: 2026-12-20T04:05:00Z
modDatetime: 2026-12-20T04:05:00Z
description: "Claude Code Router（CCR）v3 接入 Poixe AI 全流程：添加自定义 API 端点、自动发现 186 个模型、Check Connection、建客户端 Key、Agent Config 启动 Claude Code，再配路由规则、子 Agent 分流和失败回退。"
tags: [claude-code, claude-code-router, custom-provider, api-gateway, routing, tutorial]
draft: false
ogImage: "../../../assets/images/blog/claude-code-router-custom-provider-cover.png"
---

![GitHub：musistudio/claude-code-router 仓库页，38.6k star，MIT 协议](../../../assets/images/blog/claude-code-router-custom-provider-cover.png)

*GitHub musistudio/claude-code-router（2026-12-20 截图）：38.6k star，MIT 协议，最新版本 v3.1.6。*

Claude Code Router（CCR）最早只是个小代理，让 Claude Code 能说非 Anthropic 的模型。到 v3 它已经是个本地控制台：桌面应用或 npm CLI 常驻 `http://127.0.0.1:3456`，管着你的供应商和 Key，负责启动 Claude Code、Codex、Grok CLI、Kimi CLI、OpenCode、Kilo Code 等客户端，还记录每一次请求。仓库 38,646 star，MIT 协议。

下面是在 CCR v3 里加 Poixe AI 自定义供应商、通过它启动 Claude Code 的完整流程，以及几个值得打开的路由功能。

## 安装 CCR

```bash
npm install -g @musistudio/claude-code-router@latest
ccr ui
```

CLI 要求 Node.js 22 以上。`ccr ui` 会启动后台服务并打开管理界面 `http://127.0.0.1:3458`，模型网关在 `http://127.0.0.1:3456`。官方也提供 macOS、Windows、Linux 桌面安装包和 Docker 部署。注意 v3 的配置存在 `~/.claude-code-router` 的 `config.sqlite` 里（Windows 是 `%APPDATA%\claude-code-router`），老的 `config.json` 现在只当迁移来源——还在教你怎么写 JSON 配置的教程都是 v2 的。

## 把 Poixe 加为自定义供应商

1. 打开 **Providers** → **Add Provider**。
2. **Select preset provider** 选 **Other / custom API endpoint**。
3. 名字填 `Poixe`，**API endpoint** 填 `https://api.poixe.com/v1`。
4. 在凭据那步填 Poixe 的 API Key。

接着 CCR 会自动探测这个端点支持的协议和模型。它的协议列表包括 OpenAI Chat、OpenAI Responses、Anthropic Messages、Gemini Generate、Gemini Interactions；Poixe 在一个地址上同时支持其中三种文本协议且不做协议转换，所以自动探测有真东西可测。探测不准就去 Advanced settings 手动选协议，再做连通性检查。

模型方面 CCR 会读端点的模型列表——Poixe 返回 186 个 ID，扁平的连字符写法（`claude-sonnet-5-5`、`gpt-6.3-astra`、`deepseek-v4-flash`）。挑你要暴露的，漏掉的可以在 **Custom models** 手动加。然后点 **Check Connection**：CCR 会用当前端点、Key、协议和所选模型真的发一次请求。输出虽然限了长度，但照样会花几个 token，所以只勾要验证的模型就行。

Poixe 按官方价 8 折计费，$5 起充；每百万 token 的部分计费价（2026-12-20 快照）：

| 模型 ID | 输入 | 输出 |
|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 |
| deepseek-v4-flash | $0.24 | $0.96 |
| gemini-3.8-flash | $0.60 | $3.00 |
| claude-sonnet-5-5 | $1.60 | $8.00 |
| claude-opus-5-5 | $3.20 | $16.00 |
| gpt-6.3-astra | $6.40 | $32.00 |

## 建客户端 Key 和 Claude Code 配置

网关和管理界面用的是两套凭据。加完供应商，去 **API Keys** 建一个 CCR 客户端 Key——请求模型网关要带它，管理界面的 token 不能拿来推理。

然后打开 **Agent Config** → **Add Profile** → **Claude Code**：

- **配置名称**：比如 `Claude Code - Poixe`。桌面端启动命令是 `ccr-app "<名称>"`，CLI 是 `ccr "<名称>"`。
- **生效范围**：`仅从 CCR 打开时生效`（默认）只影响从 CCR 启动的 Claude Code；`系统默认` 会写成全局 Claude Code 配置。同一个 Agent 只允许一个启用的系统默认配置。
- **入口模式**：CLI 与 APP / 仅 CLI / 仅 App。
- **模型**：默认走哪个 CCR 模型。留空则保留 Claude Code 自己的默认；还能按档位单独覆盖——Fable、Opus、Sonnet、Haiku 各自指定供应商模型（比如 Opus 用强模型，Haiku 用便宜的）。

保存后从配置卡片启动，或者跑 `ccr "Claude Code - Poixe"`。进入 Claude Code 后用 `/model` 能看到 CCR 暴露的模型并随时切换；请求日志会告诉你实际是哪个供应商、哪个模型接的活。

![Claude Code Router 桌面端总览仪表盘：供应商额度卡、token 与费用指标](../../../assets/images/blog/claude-code-router-custom-provider-2.png)

*CCR v3 桌面端仪表盘（官方图）：网关监听 127.0.0.1:3456，页面展示各供应商额度、token 和费用指标。*

## 值得打开的路由与回退

- **内置 Claude Code 路由**：客户端没选 CCR 认识的模型时，主请求走配置里的默认模型。CCR 还会自动去掉 Claude Code 注入的 `x-anthropic-billing-header` 系统消息，免得干扰路由判断。
- **子 Agent 自动分流**：给模型填好 **Description** 字段，CCR 会把这些模型描述注入 `Agent` / `Task` / `Workflow` 的工具说明；子 Agent 的 prompt 会以 `<CCR-SUBAGENT-MODEL>供应商/模型</CCR-SUBAGENT-MODEL>` 标签开头，CCR 收到后把这条请求路由到标签指定的模型。不填描述就不会注入。
- **失败回退**：全局或按规则配 Retry / 按顺序的 Fallback targets；回退触发时响应头会带 `x-ccr-fallback-attempts`、`x-ccr-fallback-failures`、`x-ccr-fallback-model`。
- **凭据池**：要轮换 Key 或分摊额度，可以在 Advanced 里加多个上游 Key，配优先级、权重和本地限额（`rpm`、`tpm`、`rpd`…）。

## 四个报错

- **请求没走 CCR** — Claude Code 是直接从系统打开的，或者配置没启用、生效范围没覆盖当前项目。
- **供应商返回 401 / 403** — Key 错、凭据被禁用，或者端点和协议不匹配；回供应商页重跑连通性检查。
- **`model not found`** — 模型名在供应商列表里有，但路由规则或配置里没有（或反过来），三处对照着改。
- **请求打到错的模型** — 先看日志里的 `request model`、`resolved provider`、`resolved model`，再看规则顺序：自定义规则从上往下匹配，第一条启用的命中即生效。

如果 Poixe 模型的预估费用显示 `$0.00`，只是 CCR 的模型目录里没有这个 ID 的价格——在模型元数据里填上每百万 token 的单价，新请求的估算就对了。

## 参考来源

- [Claude Code Router — Add a provider](https://ccrdesk.top/en/guides/provider/) 与 [Provider config](https://ccrdesk.top/en/configuration/providers/)：自定义端点、协议、模型发现、Check Connection、凭据池（2026-12-20 查）
- [Claude Code Router — Install and start](https://ccrdesk.top/en/guides/install/) 与 [CLI 参考](https://ccrdesk.top/en/guides/cli/)：Node 22+、`ccr ui`、3456/3458 端口、配置目录（2026-12-20 查）
- [Claude Code Router — Connect Agent Config](https://ccrdesk.top/en/guides/agent-profile/) 与 [Claude Code 接入配置](https://ccrdesk.top/configuration/agents/claude-code/)：生效范围、入口模式、档位模型、`/model`（2026-12-20 查）
- [Claude Code Router — Routing](https://ccrdesk.top/en/routing/) 与 [Q&A](https://ccrdesk.top/en/troubleshooting/)：子 Agent 标签、回退、排错（2026-12-20 查）
- [GitHub — musistudio/claude-code-router](https://github.com/musistudio/claude-code-router)：38,646 star、MIT、v3.1.6 发布于 2026-11-21（2026-12-20 查）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)（186 个 ID）· [价格页](https://poixe.com/pricing)（8 折、$5 起充）· [免费模型](https://poixe.com/products/free)（约 106 个）（2026-12-20 查）
- 站内相关：[Claude Code 中转站怎么选](/blog/posts/zh/claude-code-china-relay-guide/)、[不订阅也能用 Claude Code](/blog/posts/zh/claude-code-without-subscription/)、[Poixe API 报错与超时](/blog/posts/zh/poixe-api-errors-timeout-troubleshooting/)
