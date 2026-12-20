---
title: "Spring AI 接入第三方 API：spring.ai.openai.base-url 配置、ChatClient 与 5 个常见报错（2026）"
pubDatetime: 2026-12-20T05:20:00Z
modDatetime: 2026-12-20T05:20:00Z
description: "Spring AI 2.1.1 接 Poixe AI：base-url 必须带 /v1、chat.base-url 优先级、ChatClient 流式/工具调用/结构化输出、推理模型 token 上限，以及 401/404/400/空回复/超时怎么修。"
tags: [spring-ai, java, openai-compatible, base-url, tutorial]
draft: false
ogImage: "../../../assets/images/blog/spring-ai-openai-base-url-cover.png"
---

![Spring AI 2.1.1 文档 Connection Properties 表格：spring.ai.openai.base-url 默认值 api.openai.com](../../../assets/images/blog/spring-ai-openai-base-url-cover.png)

*Spring AI 2.1.1 参考文档 OpenAI Chat → Connection Properties（2026-12-20 截图）：一个 base URL、一个 Key，整个模块的所有模型类型共用。*

Spring AI 是 Java 程序员调大模型最省事的路子：加一个 starter，配上 `spring.ai.openai.api-key`，注入 `ChatClient.Builder`，HTTP 客户端和序列化都不用自己写。同一个模块也能接任何 OpenAI 兼容端点——改 base URL 和模型名就行。坑在于 Spring AI 2.x 会把这个 base URL 原样交给官方的 `openai-java` SDK，所以少写一个 `/v1`，你拿到的不是友好提示而是 404。

事实核对于 2026-12-20：参考文档版本 2.1.1，Maven Central 上 `spring-ai-bom` 最新也是 2.1.1。Poixe AI 有 186 个模型 ID，按官方价 8 折计费，$5 起充。

## 加依赖

```xml
<dependencyManagement>
  <dependencies>
    <dependency>
      <groupId>org.springframework.ai</groupId>
      <artifactId>spring-ai-bom</artifactId>
      <version>2.1.1</version>
      <type>pom</type>
      <scope>import</scope>
    </dependency>
  </dependencies>
</dependencyManagement>

<dependency>
  <groupId>org.springframework.ai</groupId>
  <artifactId>spring-ai-starter-model-openai</artifactId>
</dependency>
```

## 真正要改的三个配置

```yaml
spring:
  ai:
    openai:
      base-url: https://api.poixe.com/v1
      api-key: ${POIXE_API_KEY}
      chat:
        model: claude-sonnet-5-5
        temperature: 0.2
        max-completion-tokens: 4096
```

`base-url` 的规则官方写得很直白：OpenAI 模块把 base URL **原样**传给 OpenAI SDK，所以必须包含 `/v1` 路径。文档里 vLLM 的例子是 `spring.ai.openai.base-url=http://localhost:8000/v1`，Docker Model Runner 是 `http://localhost:12434/engines/v1`。不要再自己拼 `/chat/completions`，SDK 会补。

对应到 Poixe：

- **主端点**：`https://api.poixe.com/v1`，走 Cloudflare，120 秒硬超时。
- **副端点**（不走 CDN、无 120 秒限制）：`https://api-eu-central-1-dc8.poixe.com/v1` 或 `...-dc15.poixe.com/v1`。
- **Anthropic Messages 协议**（换 starter，见下文）：`https://api.poixe.com`，**不带 `/v1`**，因为 Anthropic SDK 自己会拼 `/v1/messages`。

![Spring AI 文档 OpenAI-Compatible Endpoints：用 properties 配 base-url 和 extra-body](../../../assets/images/blog/spring-ai-openai-base-url-2.png)

*Spring AI 参考文档 OpenAI-Compatible Endpoints 页（2026-12-20 截图）：接第三方服务器的标准写法——`base-url` 以 `/v1` 结尾，厂商自定义参数塞进 `extra-body`。*

## 哪个属性说了算

Spring AI 2.1.1 通过 `OpenAiConnectionDetails` Bean 解析连接信息，模型级属性优先级最高：

1. `spring.ai.openai.chat.base-url` 与 `spring.ai.openai.chat.api-key`（最高）
2. 你自己声明的 `OpenAiConnectionDetails` Bean
3. `spring.ai.openai.base-url` 与 `spring.ai.openai.api-key`

这套层级可以让你 embeddings 用一个 Key、chat 用另一个账号，或者让 `ChatModel` 和 `EmbeddingModel` 走不同地址。`spring.ai.model.chat=openai` 打开 chat 自动配置，设成 `none` 可以在保留 starter 的情况下关掉它（比如默认换成别家供应商时）。

`spring.ai.openai.chat.api` 选协议：默认 `chat-completions` 生成 `OpenAiChatModel`；设 `responses` 生成 `OpenAiResponsesChatModel`，请求打 `/responses`。Poixe 的 Responses 只在对应厂商自己支持时才可用，不需要就保持默认。

## ChatClient 十行写完

```java
@RestController
class ChatController {

    private final ChatClient chatClient;

    ChatController(ChatClient.Builder builder) {
        this.chatClient = builder.build();
    }

    @GetMapping("/chat")
    String chat(@RequestParam String message) {
        return chatClient.prompt()
                .user(message)
                .call()
                .content();
    }

    @GetMapping(value = "/stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    Flux<String> stream(@RequestParam String message) {
        return chatClient.prompt().user(message).stream().content();
    }
}
```

只要 classpath 上有 `spring-ai-starter-model-openai`，`ChatClient.Builder` 就会自动装配。

## 工具调用、结构化输出和推理模型

- **工具调用**：方法上加 `@Tool`，然后 `.tools(new DateTimeTools())`。请求会带上函数定义，支持 Chat Completions 工具调用的中转能照常处理。
- **结构化输出**：`.call().entity(Invoice.class)`，配 Java record。Spring AI 通过 `response-format.json-schema` 发 JSON Schema；不接受 `response_format` 的端点会返回 400。
- **推理模型**：`spring.ai.openai.chat.max-tokens` 不能用于推理模型，而且和 `max-completion-tokens` 互斥——两个都设直接报 API 错误。GPT-5/GPT-6 这一类必须用 `max-completion-tokens`，它把思考 token 也算进去，设太小（比如 200）你会拿到空内容。
- **`reasoning-effort`**：原样转发给 API，只填模型支持的档位。
- **`replay-reasoning-content`**：多轮时把 `reasoning_content` 回传。DeepSeek 的思考模式要求这个字段，Groq 反而拒绝它；默认有就回传。
- **`extra-body`**：任意键值对会被拍平到 JSON 请求顶层（给 vLLM、Ollama 这类自定义参数用）。官方 OpenAI API 对未知参数回 400，中转也可能一样。

## 超时、重试与请求头

文档明确说 OpenAI 模块**不用** `spring.ai.retry`：`openai-java` SDK 自己重试，由 `spring.ai.openai.max-retries` 控制（默认 3；只想改 chat 用 `spring.ai.openai.chat.max-retries`）。其余默认值：

| 属性 | 默认值 | 说明 |
|---|---|---|
| `spring.ai.openai.timeout` | 60 秒 | 长回复要调大 |
| `spring.ai.openai.max-retries` | 3 | SDK 级重试 |
| `spring.ai.openai.custom-headers` | 空 | 每个请求都带的自定义 Header |
| `spring.ai.openai.proxy` | – | OpenAI 客户端代理 |
| `spring.ai.openai.chat.http-headers` | – | 单请求 Header；想换 Key 用 `Authorization: Bearer …` |

Spring AI 还会在每个请求上发 `User-Agent: spring-ai`，网关可以用它做统计。注意 Poixe 主端点 120 秒会被 Cloudflare 切断，跑长流式要同时把 `spring.ai.openai.timeout` 调大、并且换副端点——否则 Cloudflare 会回一个 HTML 超时页，SDK 报出来的会是解析错误。

## Anthropic 协议这条路

想用 Claude 原生 Messages 协议，换 starter，URL 规则跟着变：

```xml
<dependency>
  <groupId>org.springframework.ai</groupId>
  <artifactId>spring-ai-starter-model-anthropic</artifactId>
</dependency>
```

```yaml
spring:
  ai:
    anthropic:
      base-url: https://api.poixe.com      # 不带 /v1
      api-key: ${POIXE_API_KEY}
      chat:
        model: claude-sonnet-5-5
```

这个模块的默认值：超时 60 秒、`max-retries` 2、默认模型 `claude-haiku-4-5`。另外 2.1.1 里 Anthropic 的 `temperature` 和 `top-p` 已经废弃，设了只会打一条 WARN 然后被忽略；`max-tokens` 默认 4096。

## 5 个报错对应什么

| 现象 | 大概率原因 |
|---|---|
| 401 Unauthorized | Key 没读到（`${POIXE_API_KEY}` 为空），或 `chat.api-key` 覆盖值还是旧的 |
| 每次调用都 404 | `base-url` 漏了 `/v1`、写成 `/v1/v1`，或者自己拼了 `/chat/completions` |
| 400 unknown parameter | `extra-body` / `reasoning-effort` 被当前模型或中转拒绝，或者两个 token 上限同时设了 |
| 推理模型 `content` 为空 | `max-completion-tokens` 太小，思考 token 把预算吃完了 |
| 超时 / 错误正文里是 HTML | 默认 60 秒超时，或主端点 120 秒 Cloudflare 限制；换副端点并调大超时 |

## 换过去多少钱

Poixe AI 每百万 token 计费价（官方价 × 0.8，2026-12-20 快照）：

| 模型 ID | 输入 | 输出 | 10 万输入 + 1 万输出 |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| deepseek-v4-flash | $0.24 | $0.96 | $0.034 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| gemini-helium | $1.20 | $6.00 | $0.180 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

186 个模型里约 106 个可以免费用，Spring 集成测试可以先用免费 ID 跑通。

## 参考来源

- [Spring AI 参考文档 — OpenAI Chat](https://docs.spring.io/spring-ai/reference/integrations/models/openai/chat.html)：连接属性、`chat.base-url` 优先级、`OpenAiConnectionDetails`、重试默认值、推理参数（2026-12-20 核对，文档版本 2.1.1）
- [Spring AI 参考文档 — OpenAI-Compatible Endpoints](https://docs.spring.io/spring-ai/reference/integrations/models/openai-compatible/index.html)：带 `/v1` 的 base-url、`extra-body`（2026-12-20 核对）
- [Spring AI 参考文档 — Docker Model Runner Chat](https://docs.spring.io/spring-ai/reference/integrations/models/openai-compatible/docker-model-runner.html)：原话「passes the base URL to the OpenAI SDK as it is, so it must include the `/v1` path」（2026-12-20 核对）
- [Spring AI 参考文档 — Anthropic Chat](https://docs.spring.io/spring-ai/reference/integrations/models/anthropic/chat.html)：`spring.ai.anthropic.base-url`、默认值、已废弃选项（2026-12-20 核对）
- [Maven Central — spring-ai-bom](https://repo1.maven.org/maven2/org/springframework/ai/spring-ai-bom/maven-metadata.xml)：最新 2.1.1（2026-12-20 核对）
- [Poixe 文档 — Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url) · [模型列表](https://api.poixe.com/v1/models)（186 个）· [价格页](https://poixe.com/pricing)（8 折、$5 起充）· [免费模型](https://poixe.com/products/free)（约 106 个）（2026-12-20 核对）
- 本站相关：[LangChain ChatOpenAI base_url](/blog/posts/zh/langchain-chatopenai-base-url/)、[Vercel AI SDK 自定义 Base URL](/blog/posts/zh/vercel-ai-sdk-openai-compatible-provider/)、[OpenAI SDK base_url](/blog/posts/zh/openai-sdk-base-url-relay/)
