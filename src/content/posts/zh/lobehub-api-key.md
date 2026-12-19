---
title: "LobeHub API Key 怎么配置：添加自定义 OpenAI 兼容服务商、Proxy URL 与模型选择（2026）"
pubDatetime: 2026-12-19T05:05:00Z
modDatetime: 2026-12-19T05:05:00Z
description: "手把手把自备 API Key 填进 LobeHub（原 LobeChat）：内置 OpenAI 服务商和 Add Custom Provider 两条路、Proxy URL 必须带 /v1 的原因、模型 ID 写法，以及 401、404、429、空回复的排查。"
tags: [lobehub, openai-compatible, api-gateway, setup]
draft: false
ogImage: "../../../assets/images/blog/lobehub-api-key-cover.png"
---

![LobeHub 官网首页](../../../assets/images/blog/lobehub-api-key-cover.png)

*LobeHub 官网首页（2026-12-19 截图）。项目已从 LobeChat 改名，现在定位是 Agent 工作台；客户端依然可以接任何 OpenAI 兼容的 Key。*

LobeHub（原来的 LobeChat）是装机量最大的开源 AI 客户端之一：GitHub 86.8k stars，全平台桌面端，支持 Docker 自托管（PostgreSQL + S3 兼容存储）。文档里列了 90 多家模型服务商，和同类客户端一样，不在列表里的服务商也能接——只要对方说的是 OpenAI Chat Completions 协议。

在 LobeHub 里有两种接法，用的字段还不一样。下面把两条路都走一遍，讲清楚 Proxy URL 为什么必须带 `/v1`、模型 ID 怎么加，以及每个报错到底是什么意思。

## 开始前准备三样东西

- **API Key**：在服务商控制台创建。Poixe AI 的充值 $5 起。
- **带 `/v1` 的基础地址**：Poixe 是 `https://api.poixe.com/v1`。
- **准确的模型 ID**：以 `GET /v1/models` 返回的为准。中转站的 ID 一般是连字符（`claude-haiku-5-5`），不是点号（`claude-haiku-5.5`）。

## 路线一：直接用内置的 OpenAI 服务商

这是最短的路，因为 LobeHub 已经内置了 OpenAI 这张卡片。

1. 打开 **App Settings → AI Providers**（旧版本是 **Settings → Provider**），选中 **OpenAI**。
2. 打开开关，把 Key 粘进 **API Key**。
3. 在 **Proxy URL**（API Proxy URL）里填 `https://api.poixe.com/v1`。官方文档对这个字段的说明就是「使用代理或兼容端点时填它的 URL」。
4. 点 **Check** 测试连接。
5. 在模型列表里启用你要用的模型（有 Fetch / Add 选项时可以直接拉取或添加），然后到 Agent 设置里选中它。

代价是：你改的是 OpenAI 那张卡片，之后想切回真正的 OpenAI Key 就得再改一次。

## 路线二：Add Custom Provider 单独加一张卡

想把 OpenAI 留着不动，就自己加一个服务商。

1. 打开 **App Settings → AI Providers**，点 **Add Custom Provider**。
2. 填这些字段：
   - **Provider ID**：小写字母、数字、连字符和下划线，创建后不能改。
   - **Provider Name**：比如 `Poixe AI`。
   - **Request Format**：`openai`。
   - **Proxy URL**：`https://api.poixe.com/v1`。
   - **API Key**：你的 Poixe 令牌。
3. 点 **Create**。
4. 在 **Connectivity Check** 里选一个模型点 **Check**，直到显示 **Check passed**。
5. 启用要用的模型，回到 Agent 设置里选中它。

## Proxy URL 的坑：结尾必须是 `/v1`

自定义服务商最常见的反馈是「模型回了个空的」。LobeHub 的指南说得很直接：自定义服务商的 Proxy URL 必须以 `/v1` 结尾。内置 OpenAI 卡片宽松一些，但两边填一样的值最省心。

| 字段 | Poixe 填什么 | 说明 |
|---|---|---|
| Request Format | `openai` | Chat Completions 协议 |
| Proxy URL | `https://api.poixe.com/v1` | 自定义服务商必须带 `/v1` |
| 别填成 | `https://api.poixe.com/v1/chat/completions` | 路径由 LobeHub 自己拼，填完整端点会 404 |
| Claude 走 Anthropic 服务商 | `https://api.poixe.com` | Anthropic 卡片的代理地址不带 `/v1` |

如果只用 Claude，第二条路也值得知道：LobeHub 的 **Anthropic** 服务商走的是 Anthropic Messages 协议，Poixe 的对应地址是 `https://api.poixe.com`（基础地址不带 `/v1`）。GPT、Gemini、DeepSeek、Kimi、Qwen 这些则统一走 OpenAI 兼容路线。

## 模型 ID 和能力开关

LobeHub 会根据你在每个模型上勾的能力决定发什么请求，所以自定义模型的能力取决于你填了什么。打开模型设置，只在模型真正支持时打开工具调用、视觉和上下文窗口——官方指南明确说 LobeHub 靠这些标记来组装请求。

Poixe AI 官方价 8 折，2026-12-19 实测 `/v1/models` 共 185 个模型，其中约 106 个免费。下面是当天在线的 ID 和每百万 Token 的 8 折价：

| 模型 ID | 适合 | 输入 / 输出 |
|---|---|---|
| `claude-haiku-5-5` | 日常对话、翻译 | $0.08 / $0.40 |
| `gemini-3.8-flash` | 便宜的长上下文 | $0.60 / $3.00 |
| `gemini-4-hydrogen` | 通用助手 | $1.20 / $6.00 |
| `claude-sonnet-5-5` | 写代码、长文档 | $1.60 / $8.00 |
| `gemini-4-neon` | 多模态、难任务 | $2.40 / $12.00 |
| `kimi-k3` | 中文长上下文 | $2.35 / $11.77 |

先用便宜模型测：只要能出回复，就说明 Key、地址和格式都对了，再往上换贵模型。

## 常见报错排查

| 看到的现象 | 怎么办 |
|---|---|
| 自定义服务商回了空内容 | Proxy URL 少了 `/v1`，改成 `https://api.poixe.com/v1`。 |
| Check 通过，聊天却失败 | 连通性检查用的可能不是你正在聊的模型，用同一个模型再点一次 Check。 |
| 只有浏览器里报错 | 在服务商页面关掉 **Use Client Request Mode**，改为由 LobeHub 服务端发请求。 |
| `401` API Key 无效 | Key 错了、被吊销或过期，或者粘贴时带了空格。 |
| `404` / `403` 指向模型 | 模型 ID 在该服务商不存在，或当前 Key 无权使用。对照 `GET /v1/models` 核对。 |
| `402` 余额不足 | 账户没余额了，去控制台充值。 |
| `429` 请求过多 | 触发限流或额度，降低请求频率或并发。 |

不放心的话，先在 LobeHub 外面用一条请求验证 Key：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-haiku-5-5","messages":[{"role":"user","content":"ping"}]}'
```

curl 能通、LobeHub 不通，那问题就在服务商配置面板里——先查 Proxy URL 和模型 ID，别急着怀疑网络。

![LobeHub 文档中的多服务商横幅](../../../assets/images/blog/lobehub-api-key-2.webp)

*LobeHub 官方文档里的「Multi AI Providers」横幅：OpenAI 只是众多可替换的服务商之一，把 Proxy URL 换成 Poixe 即可。*

## 参考来源

- [LobeHub 文档 — 使用多个模型服务商](https://lobehub.com/docs/usage/providers)
- [LobeHub 文档 — 在 LobeHub 中使用 OpenAI](https://lobehub.com/docs/usage/providers/openai)
- [LobeHub 文档 — 模型服务商环境变量](https://lobehub.com/docs/self-hosting/environment-variables/model-provider)
- [LobeHub 文档 — 自托管](https://lobehub.com/docs/self-hosting/start)
- [LobeHub 指南 — 自定义服务商配置步骤](https://lobebase.com/docs/lobehub)
- [lobehub/lobehub GitHub 仓库](https://github.com/lobehub/lobehub)
- [Poixe AI 模型列表接口](https://api.poixe.com/v1/models) 与 [docs.poixe.com](https://docs.poixe.com)
- [Poixe AI 价格页](https://poixe.com/pricing)
