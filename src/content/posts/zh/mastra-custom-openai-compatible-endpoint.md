---
title: "Mastra 接入第三方 API：自定义 OpenAI 兼容端点怎么配 model 的 id、url、apiKey 与 responses 开关（2026）"
pubDatetime: 2026-12-20T12:20:00Z
modDatetime: 2026-12-20T12:20:00Z
description: "Mastra 的模型路由支持用 { id, url, apiKey } 接任意 OpenAI 兼容端点：Poixe AI 的可用配置、为什么 url 模型不读环境变量、api: 'responses' 什么时候开、providerOptions 的 key 该怎么写。Poixe AI 示例：https://api.poixe.com/v1，186 个模型，官方价 8 折。"
tags: [mastra, typescript, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/mastra-custom-openai-compatible-endpoint-cover.png"
---

![GitHub 上的 mastra-ai/mastra 仓库页](../../../assets/images/blog/mastra-custom-openai-compatible-endpoint-cover.png)

*GitHub 上的 `mastra-ai/mastra` 仓库（截图于 2026-12-20）：30.3k star，3.2k fork。*

Mastra 1.91.0（npm 包 `@mastra/core`，2026-12-18 发布；GitHub 30.3k star）默认让你写 `"openai/gpt-6.2-sol"` 这种字符串，环境变量里放对应的 API Key，剩下的它自己找。不在它目录里的服务——网关、代理、本地服务器——就要换成一个 model 对象：`{ id, url, apiKey }`。这个对象看着简单，但有四个坑：id 的哪一半会被发给上游、为什么 API Key 必须写在对象上、什么时候要加 `api: "responses"`、`providerOptions` 的 key 该用哪个词。下面以 Poixe AI（186 个模型、官方价 8 折、$5 起充）为例给出能跑的配置，并对照源码说明每条规则。

## 安装与最短可用配置

```bash
npm install @mastra/core
```

要求 Node 22.13 或更新版本。然后让 agent 指向这个端点：

```typescript
import { Agent } from "@mastra/core/agent";

const agent = new Agent({
  id: "poixe-analyst",
  name: "Poixe Analyst",
  instructions: "回答控制在十个字以内。",
  model: {
    id: "custom/deepseek-v4-flash",           // <标签>/<模型 id>
    url: "https://api.poixe.com/v1",          // base URL，不是 /chat/completions
    apiKey: process.env.POIXE_API_KEY,
  },
});

const result = await agent.generate("只回复 OK 两个字母。");
console.log(result.text);
```

![Mastra 文档：Use local models with Mastra，model 对象里 id 为 custom/...、url 指向自定义端点](../../../assets/images/blog/mastra-custom-openai-compatible-endpoint-2.png)

*Mastra 的 Model Providers 页面（截图于 2026-12-20）：「Use local models」一节说明了 id 的几种写法和 base URL 的规则。*

## id、url、apiKey 各自干什么

| 字段 | Mastra 怎么用 | 坑在哪 |
|---|---|---|
| `id` | 按 `/` 拆分：第一段是 provider 标签，斜杠后面的全部作为模型 id 发给上游 | `custom/deepseek-v4-flash` 发出去的是 `deepseek-v4-flash`；标签本身是随便起的 |
| 网关式 `id` | 当远端按厂商命名空间区分模型时写成 `gateway/provider/model`，例如 `openrouter/google/gemini-2.5-flash` | Poixe 的 id 是平的，所以用 `custom/<id>` 就对 |
| `url` | 作为 `baseURL` 传给 OpenAI 兼容客户端 | 必须是到 `/v1` 为止的 base URL；填完整聊天端点会变成 `/v1/chat/completions/...` |
| `apiKey` | 挂在 model 对象上，作为 Bearer token 发出 | 必填：对 `url` 模型 Mastra 不读环境变量，缺省按空字符串处理 |

最后一行不是文档漏写，而是代码就这样。路由的 `resolveAuth` 里，只要配了 `url` 就直接返回 `{ apiKey: this.config.apiKey ?? '', ... }`；自定义网关那页文档也直说了：「对 `url` 模型，Mastra 不会从环境变量读取 API Key，端点需要鉴权时也要一并设置 `apiKey`。」漏了它，你会收到网关的 401，而不是「某个环境变量没设置」的报错。

## Chat Completions 还是 Responses

自定义 `url` 时，Mastra 建的是 `createOpenAICompatible({ name: providerId, apiKey, baseURL, headers, supportsStructuredOutputs: true }).chatModel(modelId)`，也就是 OpenAI Chat Completions——Poixe 文档推荐的默认协议，也是它背后绝大多数厂商都实现了的那个。

如果端点确实提供 OpenAI Responses API，加 `api: "responses"`，路由就换成 `createOpenAI({ apiKey, baseURL, headers }).responses(modelId)`：

```typescript
model: {
  id: "custom/gpt-6.3-astra",
  url: "https://api.poixe.com/v1",
  apiKey: process.env.POIXE_API_KEY,
  api: "responses",
}
```

Poixe 文档写明：Responses 只在模型所属厂商本身支持时可用，平台不做协议转换。不写 `api` 时默认是 `"chat"`。

## providerOptions 的 key 跟 id 第一段走

这是最容易写错的地方。走 Chat Completions 时，Mastra 用模型 id 的第一段作为 `providerOptions` 的 key：`custom/deepseek-v4-flash` 就是 `custom`，`lmstudio/qwen/qwen3-30b-a3b` 就是 `lmstudio`。这段的驼峰写法也认；如果段里带点，取第一个点之前的部分。

```typescript
const response = await agent.generate("帮我总结这次故障。", {
  providerOptions: {
    custom: { reasoningEffort: "low", parallel_tool_calls: false },
  },
});
```

文档里有两条规则决定一个 key 会不会生效：

- `openaiCompatible` 只接受有类型的 `user`、`reasoningEffort`、`textVerbosity`、`strictJsonSchema`，写在它下面的其它 key 会被丢掉；在 Chat 路径上 `openai` 会被忽略，除非 id 的第一段本身就叫 `openai`；而用了 `api: "responses"` 之后，只有 `openai` 生效。
- 原样进请求体的 key 会覆盖框架预先设好的同名字段——包括 `model`、`modelSettings` 来的 `temperature`、以及结构化输出的 `response_format`。而 `reasoning_effort`、`verbosity`、`messages`、`tools`、`tool_choice`、`stream`、`stream_options` 是之后才设置的，这样覆盖不了；对应的选项请写 `reasoningEffort` 和 `textVerbosity`。

写在不生效的 key 下的选项会被静默丢掉、不报错，所以「我设了参数但没反应」多半是 key 写错了。

## AI SDK 写法与模型回落

想直接用 Vercel AI SDK 的 provider，Mastra 也接受这种对象，凡是能写模型字符串的地方都能放：

```typescript
import { Agent } from "@mastra/core/agent";
import { createOpenAI } from "@ai-sdk/openai";

const poixe = createOpenAI({
  baseURL: "https://api.poixe.com/v1",
  apiKey: process.env.POIXE_API_KEY,   // 不传会回退到 OPENAI_API_KEY
});

const agent = new Agent({
  id: "poixe-sol",
  name: "Poixe Sol",
  instructions: "回答控制在十个字以内。",
  model: poixe.chat("gpt-6.2-sol"),
});
```

注意是 `.chat(...)`：直接调 `poixe("gpt-6.2-sol")` 走的是 OpenAI Responses API，只支持 Chat Completions 的端点要用带 `.chat()` 的写法。另外 `createOpenAI()` 在 `apiKey` 为空时会回退到 `OPENAI_API_KEY` 并把它发到你的 `baseURL`，所以创建 provider 前要把自己的 key 设好。

Mastra 还支持把模型写成数组做故障切换：遇到 500、限流或超时会按顺序换下一个，每个都可以有自己的 `maxRetries`，某条网关线路不稳时挺有用。

## Poixe 这条 URL 背后的价格

按厂商官方价、再乘平台折扣，从美元余额扣。2026-12-20 的折扣是 8.0 折（× 0.8）：

| 模型 | 官方价 输入/输出（每百万） | Poixe 输入/输出（每百万） |
|---|---|---|
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 |
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8.00 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `claude-opus-5-5` | $4 / $20 | $3.20 / $16.00 |
| `deepseek-v4-flash` | $0.2985 / $1.194 | $0.24 / $0.96 |

2026-12-20 实测 `GET https://api.poixe.com/v1/models` 返回 186 个 id，官网口径约 106 个免费模型，$5 起充。长时间运行的 agent 流式请求在主接口上会撞到 120 秒的 Cloudflare 超时，文档里列了没有这个限制的副接口。

## 参考来源

- [Mastra 文档 — Model Providers](https://mastra.ai/models)（model 对象、自定义端点、`api: "responses"`、providerOptions 的 key 规则、AI SDK provider、故障切换），2026-12-20 核对
- [Mastra 文档 — Custom model gateways](https://mastra.ai/models/gateways/custom-gateways)（「Mastra doesn't read an API key from environment variables for a `url` model」）
- Mastra 源码：[`router.ts`](https://github.com/mastra-ai/mastra/blob/main/packages/core/src/llm/model/router.ts)（`resolveAuth`、`createOpenAICompatible(...).chatModel`、`createOpenAI(...).responses`）、[`gateway-resolver.ts`](https://github.com/mastra-ai/mastra/blob/main/packages/core/src/llm/model/gateway-resolver.ts)（id 解析）
- [npm 上的 `@mastra/core`](https://www.npmjs.com/package/@mastra/core)（1.91.0，2026-12-18，Apache-2.0，Node ≥ 22.13）与 [GitHub mastra-ai/mastra](https://github.com/mastra-ai/mastra)（30.3k star，2026-12-20 查询）
- [Poixe 文档 — 文本接口协议兼容性](https://docs.poixe.com/cn/api-reference/introduction/protocols) 与 [Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url)
- 2026-12-20 Poixe 实测：`GET https://api.poixe.com/v1/models` 返回 186 个 id；价格接口（`backend.poixe.com/api/tool/price_v2`）上述模型折扣 0.8
