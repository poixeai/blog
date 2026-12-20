---
title: "Vercel AI SDK 自定义 Base URL：用 @ai-sdk/openai-compatible 接入 Poixe AI 中转（2026）"
pubDatetime: 2026-12-20T03:10:00Z
modDatetime: 2026-12-20T03:10:00Z
description: "Vercel AI SDK 接中转只要一个 provider 实例：createOpenAICompatible 填 baseURL https://api.poixe.com/v1，开 includeUsage 拿流式用量，再配 generateText、工具调用和 Anthropic Messages 路由。附 4 个常见报错。"
tags: [vercel-ai-sdk, openai-compatible, base-url, typescript, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/vercel-ai-sdk-openai-compatible-provider-cover.png"
---

![Vercel AI SDK 文档：OpenAI Compatible Providers 页面和 createOpenAICompatible 示例](../../../assets/images/blog/vercel-ai-sdk-openai-compatible-provider-cover.png)

*AI SDK v7 文档 OpenAI Compatible Providers（2026-12-20 截图）：装 `@ai-sdk/openai-compatible`，建一个 provider 实例就完事。*

在 Vercel AI SDK（`ai` 包）里，模型永远来自某个 provider 实例。官方和社区包有几十个，不在名单里的端点统一走 **`@ai-sdk/openai-compatible`**——只要对方实现了 OpenAI Chat Completions，就能接。拿它接 Poixe AI 这种中转最省事：一个 `baseURL`、一把 Key、186 个模型 ID，官方价 8 折，$5 起充（2026-12-20 核对）。

下面是可以直接复制的配置、几个真会改行为的选项，以及实际会撞上的报错。

## 安装

```bash
pnpm add ai @ai-sdk/openai-compatible zod
```

`ai` 是核心，`@ai-sdk/openai-compatible` 是 provider，`zod` 只在加工具或结构化输出时才用得到。

## 建 provider 实例

统一放一个文件里导出：

```ts
// lib/poixe.ts
import { createOpenAICompatible } from '@ai-sdk/openai-compatible';

export const poixe = createOpenAICompatible({
  name: 'poixe',
  baseURL: 'https://api.poixe.com/v1',
  apiKey: process.env.POIXE_API_KEY!,
  includeUsage: true,
});
```

官方文档里有四个点值得留意：

- **`baseURL` 是前缀不是完整 URL。** Poixe 的 OpenAI 兼容根路径是 `https://api.poixe.com/v1`，`/v1` 要带上，后面的 `/chat/completions` 是 SDK 自己拼的。
- **`name`** 只是报错和元数据里的标签，不会进 URL。
- **`apiKey`** 可以是字符串、Promise，或者每次请求前执行的函数——要轮换 token、发短期 key 就用函数。
- **`includeUsage: true`** 会给流式请求加上 `stream_options.include_usage`，流式调用才能拿到 token 用量；默认是关的。

另外两个开关和转发平台有关：`supportsStructuredOutputs: true` 让 `generateObject` 能用 JSON Schema（模型得支持）；`supportsMultiPartToolContent: true` 只在对方接受 `tool` 消息里的 content 数组时才开。

## generateText 和 streamText

```ts
import { generateText } from 'ai';
import { poixe } from './lib/poixe';

const { text, usage } = await generateText({
  model: poixe('claude-sonnet-5-5'),
  prompt: '给「修 README 错别字」写一行 git commit message。',
});

console.log(text);
console.log(usage.inputTokens, usage.outputTokens);
```

```ts
import { streamText } from 'ai';

const result = streamText({
  model: poixe('gpt-5.3-codex'),
  prompt: '用两句话解释 302 状态码。',
});

for await (const chunk of result.textStream) process.stdout.write(chunk);
const usage = await result.usage; // inputTokens / outputTokens / totalTokens
```

模型 ID 以 `GET https://api.poixe.com/v1/models` 为准（2026-12-20 是 186 个）。写代码常用的：`gpt-5.3-codex`、`claude-sonnet-5-5`、`gemini-3.8-flash`、`deepseek-v4-flash`、`kimi-k3`、`qwen3-coder-480b-a35b-instruct`。这里是精确字符串，点号的 `claude-sonnet-5.5` 在 Poixe 上不是同一个模型。

## 一把 Key，三种协议

Poixe AI 在一个入口地址上支持四种文本协议，而且不做协议转换：Chat Completions 请求直接走厂商自己的 Chat Completions 实现。所以默认推荐 `@ai-sdk/openai-compatible`——这个协议在平台上的模型覆盖最广。

![Poixe 文档：文本接口协议兼容性，四种协议一览](../../../assets/images/blog/vercel-ai-sdk-openai-compatible-provider-2.png)

*Poixe 文档「文本接口协议兼容性」（2026-12-20 截图）：Chat Completions、Responses、Anthropic Messages、Gemini Content，无转换层。*

想走 Claude 原生的 Messages 协议，装 `@ai-sdk/anthropic`，前缀这样填：

```ts
import { createAnthropic } from '@ai-sdk/anthropic';

export const claude = createAnthropic({
  baseURL: 'https://api.poixe.com/v1',
  apiKey: process.env.POIXE_API_KEY!,
});
```

坑在这里：AI SDK 的 Anthropic provider 默认值是 `https://api.anthropic.com/v1`，自己拼 `/messages`，所以前缀里已经含 `/v1`。Claude Code 正好相反——它的 `ANTHROPIC_BASE_URL` 写 `https://api.poixe.com`（**不带** `/v1`），因为 Anthropic 客户端会自己拼完整的 `/v1/messages`。抄错就是 404。

`@ai-sdk/openai` 又是另一回事：AI SDK 5 起它的默认调用走 **Responses API**（`openai.chat()` 才走 Chat Completions）。Poixe 的 Responses 只在厂商本身支持时才可用，所以模型列表杂的时候老老实实用 `openai-compatible`。

## 工具调用

```ts
import { generateText, tool, isStepCount } from 'ai';
import { z } from 'zod';
import { poixe } from './lib/poixe';

const result = await generateText({
  model: poixe('gemini-3.8-flash'),
  tools: {
    price: tool({
      description: '查某个模型每百万 token 的计费价',
      inputSchema: z.object({ modelId: z.string() }),
      execute: async ({ modelId }) => ({ modelId, input: 0.48, output: 2.4 }),
    }),
  },
  stopWhen: isStepCount(5),
  prompt: 'gemini-3.8-flash 每百万输入 token 多少钱？',
});
```

工具调用要求模型支持 function calling，Poixe 上的旗舰模型都行，小的本地系模型可能不行，失败通常表现为 400 或空的 tool 块，不会给你一句人话。AI SDK v7 里工具 schema 字段叫 `inputSchema`，步数上限是 `stopWhen: isStepCount(n)`。

## 账单

每百万 token 的计费价（官方价 × 0.8，2026-12-20 快照）：

| 模型 ID | 输入 | 输出 | 10 万输入 + 1 万输出 |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| deepseek-v4-flash | $0.24 | $0.96 | $0.034 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| gpt-6.2-sol | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

186 个模型里约 106 个是免费模型，调试和跑评测先用它们，定稿再换付费模型 ID。开了 `includeUsage` 之后每次请求的 `usage` 都能写进日志，算真实成本不用估。

## 四个报错

- **每次调用都 401** — 运行时环境变量是空的，或者 Key 粘贴时前面带了 `Bearer `。`createOpenAICompatible` 会自己加这个头。
- **404，路径少了 `/v1`** — `baseURL` 写成了 `https://api.poixe.com`。要写全 `https://api.poixe.com/v1`。
- **404 model not found** — ID 拼错，或者抄了 OpenRouter 那种带命名空间的写法（`anthropic/claude-sonnet-5-5`）。Poixe 是扁平的连字符 ID。
- **返回 HTML 或约 120 秒卡死** — 主端点走 Cloudflare 有 120 秒强制超时，超时返回的是 HTML 不是 JSON。长 Agent 任务把 base URL 换成裸金属节点 `https://api-eu-central-1-dc8.poixe.com/v1`（无 120 秒限制）；另外 Poixe 有 Recoveries API，超时的响应可以取回，不用重新付费重试。

## 参考来源

- [AI SDK 文档 — OpenAI Compatible Providers](https://ai-sdk.dev/providers/openai-compatible-providers)：安装、`createOpenAICompatible`、选项与能力（2026-12-20 查）
- [AI SDK 文档 — Anthropic provider](https://ai-sdk.dev/providers/ai-sdk-providers/anthropic)：默认 `baseURL` 为 `https://api.anthropic.com/v1`，`apiKey` 走 `x-api-key`（2026-12-20 查）
- [AI SDK 文档 — OpenAI provider](https://ai-sdk.dev/providers/ai-sdk-providers/openai) 与[迁移说明](https://ai-sdk.dev/docs/migration-guides/migration-guide-5-0)：`openai()` 默认 Responses，`openai.chat()` 才是 Chat Completions（2026-12-20 查）
- [AI SDK 文档 — Tools and tool calling](https://ai-sdk.dev/docs/ai-sdk-core/tools-and-tool-calling)：`tool()`、`inputSchema`、`stopWhen: isStepCount(n)`（2026-12-20 查）
- [Poixe 文档 — 文本接口协议兼容性](https://docs.poixe.com/cn/api-reference/introduction/protocols)：四种协议、不做转换（2026-12-20 查）
- [Poixe 文档 — Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url)：主端点、120 秒超时、裸金属副端点（2026-12-20 查）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)（186 个 ID）· [价格页](https://poixe.com/pricing)（8 折、$5 起充）· [免费模型](https://poixe.com/products/free)（约 106 个）（2026-12-20 查）
- 站内相关：[LangChain ChatOpenAI base_url](/blog/posts/zh/langchain-chatopenai-base-url/)、[Poixe base URL 说明](/blog/posts/zh/poixe-base-url-guide/)、[Poixe API 报错与超时](/blog/posts/zh/poixe-api-errors-timeout-troubleshooting/)
