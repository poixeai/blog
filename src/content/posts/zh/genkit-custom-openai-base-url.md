---
title: "Genkit 接入第三方 API：openAICompatible 的 baseURL、/v1 规则与 2.x 包名变更（2026）"
pubDatetime: 2026-12-21T11:25:00Z
modDatetime: 2026-12-21T11:25:00Z
description: "Google 的 Genkit JS 怎么接到任意 OpenAI 兼容中转：openAICompatible({ name, apiKey, baseURL }) 怎么写、模型 id 为什么要带插件名前缀、baseURL 为什么必须带 /v1、openAI({ baseURL }) 为什么过不了 TypeScript，以及 1.45.0 里 maxOutputTokens 被丢掉的问题。Poixe AI 示例：https://api.poixe.com/v1，186 个模型，官方价 8 折。"
tags: [genkit, openai-compatible, base-url, typescript, google]
draft: false
ogImage: "../../../assets/images/blog/genkit-custom-openai-base-url-cover.png"
---

![genkit-ai/genkit 在 GitHub 上的社交预览图：简介“Open-source framework for building agentic apps in JavaScript, Go, Dart, and Python, built and used in production by Google”，7k star、918 fork](../../../assets/images/blog/genkit-custom-openai-base-url-cover.png)

*GitHub 给 `genkit-ai/genkit`（原 `firebase/genkit`）生成的预览图，2026-12-21 下载：7k star、918 fork，Apache-2.0 协议。*

Genkit 是 Google 开源的 Agent 应用框架，支持 JavaScript、Go、Dart、Python：`genkit-ai/genkit` 仓库 6,740 star、918 fork（2026-12-21 查询）。npm 上 JS SDK 最新是 **1.45.0**（2026 年 12 月 8 日发布），`next` 是 `2.0.0-dev.2`。OpenAI 兼容的 provider 在 `@genkit-ai/compat-oai` 1.45.0 里，而即将到来的 2.x 会把这个包改名为 `@genkit-ai/openai`。

想接中转——公司网关、本地服务，或者 Poixe AI 这类聚合平台——通用插件 `openAICompatible()` 是正确入口，不过有三个坑最好在第一次 `ai.generate()` 之前知道。

## 能跑通的写法

```ts
import { genkit } from 'genkit';
import { openAICompatible } from '@genkit-ai/compat-oai';

export const ai = genkit({
  plugins: [
    openAICompatible({
      name: 'poixe',                              // 插件命名空间
      apiKey: process.env.POIXE_API_KEY,
      baseURL: 'https://api.poixe.com/v1',        // 必须带 /v1
    }),
  ],
});

const { text } = await ai.generate({
  model: 'poixe/deepseek-v4-flash',               // <插件名>/<模型 id>
  prompt: '讲个笑话。',
});
```

我实际装了 `genkit@1.45.0` 和 `@genkit-ai/compat-oai@1.45.0`，在插件选项里塞了一个假的 `fetch` 来抓真实请求地址。上面这份配置发出去的是 `https://api.poixe.com/v1/chat/completions`；key 换成占位符后假 fetch 返回 401，Genkit 报的是 `UNAUTHENTICATED: 401 ...`。

![Genkit 文档的 OpenAI 兼容插件页面：name、apiKey、baseURL 三条 Configuration 说明，以及 openAICompatible 的代码示例](../../../assets/images/blog/genkit-custom-openai-base-url-2.png)

*Genkit 文档里 `openAICompatible` 那一页，2026-12-21 截图：`name`、`apiKey`、`baseURL`，另外可以传 OpenAI Node SDK 的 `ClientOptions`，比如 `timeout`、`defaultHeaders`。*

## 三个坑，都在本地复现过

**1. 只写模型 id 会报找不到。** `model: 'deepseek-v4-flash'` 在发 HTTP 之前就失败：`NOT_FOUND: Model 'deepseek-v4-flash' not found`。模型引用永远是 `<插件名>/<模型 id>`——这里是 `poixe/deepseek-v4-flash`，文档里的 Ollama 例子是 `localLlama/llama3`。命名空间下任何 id 都会动态解析，不用逐个注册模型。

**2. `baseURL` 必须带 `/v1`。** 写成 `baseURL: 'https://api.poixe.com'` 时，抓到的请求是 `https://api.poixe.com/chat/completions`，网关会回 404。结尾多一个斜杠倒没关系，OpenAI Node SDK 会把 `https://api.poixe.com/v1/` 规整成 `/v1/chat/completions`。

**3. `openAI({ baseURL })` 过不了 TypeScript。** 除了 `openAICompatible`，这个包还导出 `openAI`（从 `@genkit-ai/compat-oai/openai` 引入），是给 OpenAI 自家模型目录用的预配置插件。1.45.0 里它的选项类型是 `Omit<PluginOptions, 'name' | 'baseURL'>`，所以 `npx tsc --noEmit` 会直接停在这行：

```
error TS2353: Object literal may only specify known properties, and 'baseURL' does not exist in type 'OpenAIPluginOptions'.
```

运行时这些选项还是会被展开进 OpenAI client，我实测 `openAI({ apiKey, baseURL }).model('openai/deepseek-v4-flash')` 确实会打到你的地址——插件解析器接受任意 `openai/<id>`。README 里的自定义模型示例仍然给 `openAI()` 传 `baseURL`，纯 JavaScript 能跑，类型检查会挂。接中转请用 `openAICompatible()`。

## 1.45.0 里 maxOutputTokens 会被丢掉

这个版本的 `toOpenAIRequestBody` 把 `maxOutputTokens` 解构出来后注释写着 `// unused`，`topK` 同理，其余配置原样展开进请求体。用 `config: { maxOutputTokens: 64 }` 抓到的请求体里只有 `model` 和 `messages`；`temperature` 正常带上，而原始键 `config: { max_tokens: 64 }` 会原样变成 `max_tokens`。走 `openAI()` 结果一样。

2.x 预发布版用 `openAICompatible` 上的 `tokenCapField` 选项修了这一点（可选 `'max_tokens'` 或 `'max_completion_tokens'`）。不设的话，README 说 2.x 会打一条警告并把 `maxOutputTokens` 丢掉——所以 2.x 上记得写 `tokenCapField: 'max_tokens'`。

另外两点：`config.strict: true` 配 output schema 会递归补上 `additionalProperties: false`，并且不接受 `.optional()`、`.default()` 和 `z.record`；OpenAI 要求 schema 根节点是对象，所以 `openAI()` 会把数组、枚举、标量包进一个 `value` 字段，再把回复解包。

## 2.x 改名了，如果你在 `next` 上

插件 README 的迁移说明列了 `@genkit-ai/compat-oai` 变成 `@genkit-ai/openai` 之后的变化（新包名在 npm 上的 `latest` 目前是 `2.0.0-dev.2`）：

- 需要 Genkit 2.x、Node.js 22.12+ 和 ESM（`"type": "module"`）。
- 安装 `@genkit-ai/openai`；`/openai` 子路径被移除，`import { openAI } from '@genkit-ai/openai'` 取代 `.../openai`。
- 默认导出变成 `openAI`，`openAICompatible` 要用具名导出。
- 其他 provider 改走子路径：`@genkit-ai/openai/xai`、`/deepseek`、`/mistral`。
- 原始返回从 `response.custom` 挪到 `response.raw`。
- 新增 `transport` 键（`'chat_completions'` 或 `'responses'`），可按请求、插件或模型引用指定协议。走自定义 base URL 时，只支持 Responses 的模型（如 `gpt-5.4-pro`）会回退到 `chat_completions`；显式写的 `transport` 永远优先。

## Poixe AI 的数字（2026-12-20 核对）

Poixe AI 四种协议各自直通、不做转换；Genkit 这个兼容插件只走 Chat Completions，挑模型时要选支持这条路由的。base URL `https://api.poixe.com/v1`；`/v1/models` 里 186 个模型 ID；约 106 个免费；$5 起充；2000 档官方价 8 折。

| 模型 | 官方价（输入 / 输出，每百万 Token） | Poixe 8 折 |
|---|---|---|
| deepseek-v4-flash | $0.2985 / $1.194 | $0.24 / $0.96 |
| gpt-6.3-astra | $8 / $40 | $6.40 / $32 |
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8 |
| gemini-helium | $1.50 / $7.50 | $1.20 / $6 |

## 参考来源

- Genkit 仓库与插件源码，`@genkit-ai/compat-oai` 1.45.0（tag `genkit@1.45.0`）：https://github.com/genkit-ai/genkit —— `js/plugins/compat-oai/README.md`、`src/index.ts`、`src/openai/index.ts`、`src/model.ts`、`js/plugins/openai/README.md`（2.x）
- Genkit OpenAI-compatible 插件文档：https://genkit.dev/docs/integrations/openai-compatible/
- npm registry，2026-12-21 查询：`genkit`、`@genkit-ai/compat-oai`、`@genkit-ai/openai`
- 本地实测（Node.js）：用假 `fetch` 抓请求 URL；对 1.45.0 的类型跑 `tsc --noEmit`
- Poixe AI 价格与文档：https://poixe.com/pricing ，https://docs.poixe.com
