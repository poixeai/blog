---
title: "Spring AI custom base URL: point ChatClient at Poixe AI with spring.ai.openai.base-url (2026)"
pubDatetime: 2026-12-20T05:20:00Z
modDatetime: 2026-12-20T05:20:00Z
description: "Spring AI 2.1.1 with a third-party OpenAI-compatible API: spring.ai.openai.base-url must include /v1, which property wins, ChatClient streaming, tools, structured output, and the errors you actually hit."
tags: [spring-ai, java, openai-compatible, base-url, tutorial]
draft: false
ogImage: "../../../assets/images/blog/spring-ai-openai-base-url-cover.png"
---

![Spring AI 2.1.1 docs: Connection Properties table with spring.ai.openai.base-url defaulting to api.openai.com](../../../assets/images/blog/spring-ai-openai-base-url-cover.png)

*Spring AI 2.1.1 reference, OpenAI Chat → Connection Properties (captured 2026-12-20): one base URL, one key, every OpenAI model type on the module.*

Spring AI is the Spring way to call an LLM: add one starter, set `spring.ai.openai.api-key`, inject `ChatClient.Builder` and stop writing HTTP clients. The same module also talks to any OpenAI-compatible endpoint — you change the base URL and the model name. The catch is that Spring AI 2.x hands that base URL to the official `openai-java` SDK unchanged, so a missing `/v1` turns into a 404 rather than a helpful error.

Checked against the Spring AI 2.1.1 reference docs and Maven Central on 2026-12-20 (latest `spring-ai-bom` is 2.1.1). Poixe AI has 186 model IDs, bills official list price × 0.8 and accepts a $5 minimum top-up.

## Add the dependency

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

## The three properties that matter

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

The `base-url` rule is spelled out in the Spring AI docs: the OpenAI module passes the base URL to the OpenAI SDK **as it is**, so it must include the `/v1` path. The same docs show `spring.ai.openai.base-url=http://localhost:8000/v1` for vLLM and `http://localhost:12434/engines/v1` for Docker Model Runner. Do not add `/chat/completions` — the SDK appends the routes.

For Poixe that means:

- **Primary**: `https://api.poixe.com/v1` — behind Cloudflare, 120-second hard timeout.
- **Secondary** (no 120s limit, bare metal): `https://api-eu-central-1-dc8.poixe.com/v1` or `...-dc15.poixe.com/v1`.
- **Anthropic Messages** (separate starter, below): `https://api.poixe.com`, no `/v1`, because the Anthropic SDK builds `/v1/messages` itself.

![Spring AI docs: OpenAI-Compatible Endpoints, configuring base-url and extra-body with properties](../../../assets/images/blog/spring-ai-openai-base-url-2.png)

*Spring AI reference, OpenAI-Compatible Endpoints (captured 2026-12-20): the documented pattern for a third-party server — `base-url` ends in `/v1`, vendor parameters go in `extra-body`.*

## Which property wins

Spring AI 2.1.1 resolves the connection through an `OpenAiConnectionDetails` bean, and the model-level properties override it:

1. `spring.ai.openai.chat.base-url` and `spring.ai.openai.chat.api-key` (highest priority)
2. A custom `OpenAiConnectionDetails` bean, if you declare one
3. `spring.ai.openai.base-url` and `spring.ai.openai.api-key`

That layering lets you keep one key for embeddings and a second account for chat, or send `ChatModel` traffic somewhere else than `EmbeddingModel` traffic. `spring.ai.model.chat=openai` enables the chat auto-configuration; set it to `none` to turn the OpenAI chat model off without removing the starter (useful when another provider is the default).

`spring.ai.openai.chat.api` chooses the protocol: `chat-completions` (default) builds an `OpenAiChatModel`, `responses` builds an `OpenAiResponsesChatModel` that calls `/responses`. Poixe only serves Responses for models whose upstream vendor implements it, so keep `chat-completions` unless you need that endpoint.

## ChatClient in ten lines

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

`ChatClient.Builder` is auto-configured once `spring-ai-starter-model-openai` is on the classpath.

## Tools, structured output and reasoning models

- **Tools**: annotate methods with `@Tool` and pass the object: `.tools(new DateTimeTools())`. The prompt is sent with function definitions; a relay that supports tool calling in Chat Completions handles it the same as OpenAI.
- **Structured output**: `.call().entity(Invoice.class)` with a Java record. Spring AI sends a JSON schema via `response-format.json-schema`; an endpoint that does not accept `response_format` returns 400.
- **Reasoning models**: `spring.ai.openai.chat.max-tokens` cannot be used with reasoning models and is mutually exclusive with `max-completion-tokens` — setting both is an API error. `max-completion-tokens` is the required cap for GPT-5/GPT-6-class models and includes thinking tokens, so 200 leaves you an empty answer.
- **`reasoning-effort`** is forwarded to the API; only send values the model accepts.
- **`replay-reasoning-content`** sends `reasoning_content` back on the next turn. DeepSeek's thinking mode expects it; Groq rejects the field. It defaults to replaying whenever present.
- **`extra-body`** flattens arbitrary key/value pairs to the top level of the JSON request (for vLLM/Ollama style parameters). The official OpenAI API returns 400 for unknown parameters, and a relay may too.

## Timeouts, retries and headers

The docs are explicit that the OpenAI module does **not** use `spring.ai.retry`: the `openai-java` SDK retries by itself, controlled by `spring.ai.openai.max-retries` (default 3; `spring.ai.openai.chat.max-retries` for chat only). Other defaults:

| Property | Default | Note |
|---|---|---|
| `spring.ai.openai.timeout` | 60 sec | Raise it for long generations |
| `spring.ai.openai.max-retries` | 3 | SDK-level retries |
| `spring.ai.openai.custom-headers` | empty | Extra headers on every request |
| `spring.ai.openai.proxy` | – | Proxy for the OpenAI client |
| `spring.ai.openai.chat.http-headers` | – | Per-request headers; to replace the key use `Authorization: Bearer …` |

Spring AI also sends `User-Agent: spring-ai` on every request, which a gateway can use for analytics. Because Poixe's primary endpoint cuts requests at 120 seconds, a long stream needs both a higher `spring.ai.openai.timeout` and a secondary endpoint — otherwise Cloudflare returns an HTML timeout page that the SDK reports as a parse error.

## The Anthropic protocol route

If you want Claude's native Messages protocol, swap the starter and the URL rule changes:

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
      base-url: https://api.poixe.com      # no /v1
      api-key: ${POIXE_API_KEY}
      chat:
        model: claude-sonnet-5-5
```

Defaults on this module: timeout 60s, `max-retries` 2, model `claude-haiku-4-5`. Note that in 2.1.1 `temperature` and `top-p` are deprecated and ignored with a warning on the Anthropic options, while `max-tokens` defaults to 4096.

## Five errors and what they mean

| Symptom | Likely cause |
|---|---|
| 401 Unauthorized | Key not loaded (`${POIXE_API_KEY}` empty) or a `chat.api-key` override still holds an old value |
| 404 on every call | `base-url` missing `/v1`, or contains `/v1/v1`, or a full `/chat/completions` was appended |
| 400 "unknown parameter" | `extra-body` or `reasoning-effort` sent to a model/relay that rejects it, or both token caps set |
| Empty `content` on a reasoning model | `max-completion-tokens` too small — thinking tokens consume the budget |
| Timeout / HTML in the error body | Default 60s timeout or the 120s Cloudflare limit on the primary endpoint; switch to a secondary endpoint and raise the timeout |

## What it costs

Billed price per 1M tokens on Poixe AI (official list × 0.8, snapshot 2026-12-20):

| Model ID | Input | Output | 100K in + 10K out |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| deepseek-v4-flash | $0.24 | $0.96 | $0.034 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| gemini-helium | $1.20 | $6.00 | $0.180 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

About 106 of the 186 models are free to call, so Spring integration tests can run against free IDs.

## Sources

- [Spring AI reference — OpenAI Chat](https://docs.spring.io/spring-ai/reference/integrations/models/openai/chat.html): connection properties, `chat.base-url` precedence, `OpenAiConnectionDetails`, retry defaults, reasoning options (checked 2026-12-20, docs version 2.1.1)
- [Spring AI reference — OpenAI-Compatible Endpoints](https://docs.spring.io/spring-ai/reference/integrations/models/openai-compatible/index.html): `base-url` with `/v1`, `extra-body` (checked 2026-12-20)
- [Spring AI reference — Docker Model Runner Chat](https://docs.spring.io/spring-ai/reference/integrations/models/openai-compatible/docker-model-runner.html): "passes the base URL to the OpenAI SDK as it is, so it must include the `/v1` path" (checked 2026-12-20)
- [Spring AI reference — Anthropic Chat](https://docs.spring.io/spring-ai/reference/integrations/models/anthropic/chat.html): `spring.ai.anthropic.base-url`, defaults, deprecated options (checked 2026-12-20)
- [Maven Central — spring-ai-bom](https://repo1.maven.org/maven2/org/springframework/ai/spring-ai-bom/maven-metadata.xml): latest 2.1.1 (checked 2026-12-20)
- [Poixe docs — Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url) · [models](https://api.poixe.com/v1/models) (186 IDs) · [pricing](https://poixe.com/pricing) (×0.8, $5 minimum) · [free models](https://poixe.com/products/free) (~106) (checked 2026-12-20)
- Related on this blog: [LangChain ChatOpenAI base_url](/blog/posts/en/langchain-chatopenai-base-url/), [Vercel AI SDK custom base URL](/blog/posts/en/vercel-ai-sdk-openai-compatible-provider/), [OpenAI SDK base_url](/blog/posts/en/openai-sdk-base-url-relay/)
