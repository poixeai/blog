---
title: "n8n OpenAI Base URL 怎么改：把 OpenAI 节点接到中转 API（2026）"
pubDatetime: 2026-12-18T16:10:00Z
modDatetime: 2026-12-18T16:10:00Z
description: "n8n 没有单独的 OpenAI 兼容节点：要么改 OpenAI 凭据里的 Base URL，要么用新的 Custom Model Endpoint 节点。把字段、Responses API 开关和每个设置对应的 404 报错一次讲清楚。"
tags: [n8n, api-gateway, openai, tutorial]
draft: false
ogImage: "../../../assets/images/blog/n8n-openai-base-url-cover.png"
---

![n8n 文档：Custom Model Endpoint 凭据的 Base URL 一节](../../../assets/images/blog/n8n-openai-base-url-cover.png)

*n8n 官方文档 Custom Model Endpoint credentials 的 Base URL 一节（2026-12-18 截图）。*

n8n 里没有独立的「OpenAI 兼容」节点。想让 OpenAI 节点或 AI Agent 走中转站 / 网关，只有两条路：改 OpenAI 凭据里的 **Base URL** 一个字段，或者换成 n8n 专门为网关新增的 **Custom Model Endpoint** 节点。选错了工作流照样能保存，一运行就报 404 或「the gateway rejects the key」。

下面把两条路的字段、每个 URL 后面会自动拼什么、以及每种错误对应哪个设置讲清楚。

## 路线一：改 OpenAI 凭据的 Base URL（n8n 2.x 就能用）

这是最快的做法，现在的 n8n 2.x 稳定版都能用（2026-12-18 查 npm `latest` 是 2.50.16）。

1. **Credentials → Create → OpenAI**。
2. **API Key** 填中转站的令牌。
3. **Organization ID** 留空。
4. 把 **Base URL** 从 `https://api.openai.com/v1` 改成你的网关根地址，带上 `/v1`，例如 `https://api.poixe.com/v1`。
5. 保存。n8n 会用 `GET <Base URL>/models` 测试这个凭据。

两个容易踩的细节。第一，n8n 的凭据文档页只写了 **API Key** 和 **Organization ID**，没提 **Base URL**；但这个字段在表单里就有，凭据源码 `OpenAiApi.credentials.ts` 里定义的是「Override the default base URL for the API」。同一个凭据里还有 **Add Custom Header** 开关（Header Name / Header Value），给需要额外请求头的网关用。

第二，凭据测试只请求模型列表。测试显示「Connection tested successfully」只代表 `/models` 通了，不代表 `/chat/completions` 能用，保存后一定手动跑一次节点。

## 节点侧：模型列表和 Responses API 开关

在 **OpenAI Chat Model** 子节点（或 OpenAI 节点）上，两个字段决定请求能不能发出去：

- **Model**：n8n 会从端点的 `/models` 拉模型列表。中转站的列表可能很长（Poixe 2026-12-18 实测 185 个模型，其中 106 个免费）。下拉框空着或加载很慢时，直接按 ID 填模型名。
- **Use Responses API**：新节点默认常常是开着的。它会把请求路径从 `/chat/completions` 换成 `/responses`，只实现了 Chat Completions 的网关会每次都 404。排查任何问题之前，先把它关掉试一次。

用 Poixe 的 Base URL 时，各路径是：

| 项目 | 地址 |
|---|---|
| Base URL 字段 | `https://api.poixe.com/v1` |
| Chat Completions | `https://api.poixe.com/v1/chat/completions` |
| Responses | `https://api.poixe.com/v1/responses` |
| 模型列表 | `https://api.poixe.com/v1/models` |

Poixe 同时支持 OpenAI 的两种协议（另外还有 Anthropic Messages 和 Gemini Content 各自的路径），所以开关开或关都行，但模型必须在对应协议下存在。Poixe 的模型 ID 是连字符写法，比如 `gpt-5.4`、`gpt-5.4-mini`、`claude-sonnet-5-5`、`gpt-6.3-astra`、`deepseek-v4-flash`、`gemini-4-neon`，不是别家常见的 `openai/gpt-5.4` 这种带命名空间的写法。

## 路线二：Custom Model Endpoint（n8n 3.x）

n8n 为网关专门做了一套节点和凭据。跟教程操作前先看版本门槛，卡得很严格：

| 组件 | 从哪个版本开始有 |
|---|---|
| Custom Model Endpoint **凭据** | n8n 2.47.0 和 3.1.0 |
| Custom Endpoint **Chat Model** 子节点 | n8n 2.50.0 和 3.4.0 |
| Custom Model Endpoint **节点**（单次调用） | 只有 n8n 3.5.0（2.x 没有） |
| **API Format** 字段 + Responses 模式 | 只有 n8n 3.6.0 |

![n8n 文档：Custom Model Endpoint 节点的 API Format 一节](../../../assets/images/blog/n8n-openai-base-url-2.png)

*n8n 官方文档 Custom Model Endpoint 节点的 API Format 一节（2026-12-18 截图）。*

这个凭据要填 **Base URL**（规则一样，网关需要 `/v1` 就带上）、**Authentication**（Bearer Token、API Key in Header、Basic Auth、OAuth2 Client Credentials 或 None）和 **Gateway Headers**（加密保存，每次请求包括拉模型列表时都会发）。跟 OpenAI 凭据相比，它能发多个网关请求头、能 Basic 认证或不认证、还能走 OAuth2 客户端流程。

节点的 **Model** 字段默认是 **By ID**；**From List** 只在网关提供兼容的 `GET /models` 时可用。还有一个限制要记住：Custom Model Endpoint 节点会把整段回答读完再往下传，**不会流式输出**；需要流式就把 **Custom Endpoint Chat Model** 子节点挂到 AI Agent 上。

已经在用 OpenAI 节点 + Base URL 覆盖的，可以先把节点换掉、继续用旧的 OpenAI 凭据，之后再造新凭据。

## 一定会遇到的三个报错

| 报错 | 原因 | 处理 |
|---|---|---|
| `404 Not Found`（或 "resource you are requesting could not be found"） | Base URL 少了 `/v1` 或写了两次；或者开了 **Use Responses API** 但网关没有 `/responses` | 改对版本段；关掉 Responses |
| `The gateway rejects the key` | 认证方式跟网关要求不一致 | `Authorization: Bearer` 的网关选 Bearer Token，其余选 API Key in Header |
| `This gateway does not publish a model list` | 网关没有兼容的 `/models`，却用了 `From List` | 把 Model 切成 **By ID**，直接填模型 ID |
| `The credential has no usable Base URL` | Base URL 为空，或者不是完整的 http/https 地址 | 填完整根地址，例如 `https://api.poixe.com/v1` |

## 长工作流：120 秒那道墙

OpenAI Chat Model 节点的 **Timeout** 是客户端超时（毫秒），旁边还有 **Max Retries**。中转站自己也有上限：Poixe 主接口 `https://api.poixe.com` 经过 Cloudflare，有硬性的 120 秒超时，慢的 Agent 步骤或长流式请求可能拿到一页 HTML 而不是 JSON。Poixe 文档给了两组没有这个限制的地址——副接口 `https://api-eu-central-1-dc8.poixe.com` 和 `...-dc15.poixe.com`，以及新的备用域名 `https://de-fsn-std.api-px.com`（德国，高吞吐）和 `https://nl-ams-cn.api-px.com`（荷兰，线路优化）。走 n8n 的 OpenAI 兼容调用时，这些地址都要在后面加 `/v1`。

Poixe 的计费是官方价 8 折（官方价的 80%），最低充值 $5。

## 五分钟检查清单

1. 先选路线：改 OpenAI 凭据 Base URL（n8n 2.x），还是用 Custom Model Endpoint（凭据要 2.47.0+）。
2. Base URL 填 `https://api.poixe.com/v1`，只写一个 `/v1`，不要带 `/chat/completions`。
3. 除非确认网关支持 `/responses`，否则关掉 **Use Responses API**。
4. 从在线模型列表（`GET /v1/models`）里按 ID 选模型。
5. 跑一次节点；报 404 先看那个开关，再动 Key。

## 参考来源

- n8n 官方文档：[OpenAI node](https://docs.n8n.io/integrations/builtin/app-nodes/n8n-nodes-langchain.openai/)、[OpenAI Chat Model](https://docs.n8n.io/integrations/builtin/cluster-nodes/sub-nodes/n8n-nodes-langchain.lmchatopenai/)、[OpenAI credentials](https://docs.n8n.io/integrations/builtin/credentials/openai/)（2026-12-18 读取）
- n8n 官方文档：[Custom Model Endpoint credentials](https://docs.n8n.io/integrations/builtin/credentials/custommodelendpoint/)、[Custom Model Endpoint node](https://docs.n8n.io/integrations/builtin/app-nodes/n8n-nodes-langchain.custommodelendpoint/)、[Custom Endpoint Chat Model](https://docs.n8n.io/integrations/builtin/cluster-nodes/sub-nodes/n8n-nodes-langchain.lmchatcustomendpoint/)（2026-12-18 读取）
- n8n 源码：[OpenAiApi.credentials.ts](https://github.com/n8n-io/n8n/blob/master/packages/nodes-base/credentials/OpenAiApi.credentials.ts)
- Poixe AI 文档：[接口地址（Base URL）](https://docs.poixe.com/cn/api-reference/introduction/base-url)、[文本接口协议兼容性](https://docs.poixe.com/cn/api-reference/introduction/protocols)（2026-12-18 读取）
- `GET https://api.poixe.com/v1/models` 与 `backend.poixe.com/api/tool/model_statistics`（185 个模型，106 个免费；2026-12-18）
- 站内相关：[OpenAI SDK base URL 中转](/blog/posts/zh/openai-sdk-base-url-relay/)、[Anthropic 兼容 API 端点](/blog/posts/zh/anthropic-compatible-api-endpoint/)、[Poixe API 错误与超时](/blog/posts/zh/poixe-api-errors-timeout-troubleshooting/)
