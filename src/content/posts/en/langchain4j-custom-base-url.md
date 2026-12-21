---
title: "LangChain4j custom base URL: baseUrl on OpenAiChatModel, the /v1 rule and the three OpenAI modules (2026)"
pubDatetime: 2026-12-21T11:20:00Z
modDatetime: 2026-12-21T11:20:00Z
description: "How to point LangChain4j 1.25 at any OpenAI-compatible relay: OpenAiChatModel.builder().baseUrl(...), why the URL must end in /v1, which of the three OpenAI modules to pick, plus the 60-second read timeout, 3 attempts and 404-to-ModelNotFound mapping you inherit. Poixe AI example: https://api.poixe.com/v1, 186 models, list price × 0.8."
tags: [langchain4j, java, openai-compatible, base-url, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/langchain4j-custom-base-url-cover.png"
---

![GitHub social preview for langchain4j/langchain4j, showing 14k stars, 3k forks and the description "an idiomatic, open-source Java library for building LLM-powered applications on the JVM"](../../../assets/images/blog/langchain4j-custom-base-url-cover.png)

*GitHub's social preview for `langchain4j/langchain4j`, downloaded 2026-12-21: 14k stars, 3k forks. The repository is Apache-2.0 licensed.*

LangChain4j is the idiomatic Java library for LLM apps on the JVM: 13,536 stars (queried 2026-12-21), Apache-2.0, with release **1.25.0** published on December 10, 2026. Most examples call OpenAI directly. Pointing it at a relay — a team gateway, vLLM, or an aggregator such as Poixe AI — is one builder line, but the repo ships three different OpenAI modules and a handful of defaults that decide whether your first request is a 200 or a confusing `ModelNotFoundException`.

## The five lines that connect

```java
ChatModel model = OpenAiChatModel.builder()
    .baseUrl("https://api.poixe.com/v1")            // must include /v1
    .apiKey(System.getenv("POIXE_API_KEY"))
    .modelName("deepseek-v4-flash")
    .timeout(Duration.ofSeconds(120))
    .maxRetries(1)
    .build();
```

The dependency is `dev.langchain4j:langchain4j-open-ai:1.25.0` (the module pom at tag 1.25.0 declares exactly that group, artifact and version). `baseUrl` defaults to `https://api.openai.com/v1`, defined as `OpenAiUtils.DEFAULT_OPENAI_URL` in the same module.

## Why the URL must end in /v1

`DefaultOpenAiClient` never treats your string as an origin — it appends a path to it. Chat calls use `.url(baseUrl, "chat/completions")`, embeddings use `"embeddings"`, moderation `"moderations"`, the model list `"models"`. With the default that gives `https://api.openai.com/v1/chat/completions`.

Drop the `/v1` and LangChain4j cheerfully posts to `https://api.poixe.com/chat/completions`. The gateway answers 404, and LangChain4j maps **every** 404 to `ModelNotFoundException`, so the stack trace points at your model name instead of your URL. If "model not found" appears with an id you copied from `/v1/models`, check `baseUrl` first.

One module behaves differently: `OpenAiResponsesChatModel` builds its URL as `baseUrl + "/responses"` (plain string concatenation). Do not leave a trailing slash there, or you get `.../v1//responses`.

## Three OpenAI modules — pick the first one

The official docs list three OpenAI integrations for chat models, and the page's own note says this article is #1:

- **OpenAI** (`langchain4j-open-ai`) — a custom Java implementation of the OpenAI REST API that uses the Quarkus REST client or Spring's `RestClient`. This is the one that exposes `baseUrl` on every model class.
- **OpenAI Official SDK** (`langchain4j-open-ai-official`) — wraps the official OpenAI Java SDK (`OpenAiOfficialChatModel`, `OpenAiOfficialResponsesChatModel`).
- **Azure OpenAI** — uses Microsoft's Azure SDK, aimed at Azure's auth stack.

The same `.baseUrl(...)` builder option exists on `OpenAiStreamingChatModel`, `OpenAiEmbeddingModel`, `OpenAiModerationModel`, `OpenAiImageModel`, `OpenAiTextToSpeechModel` and `OpenAiAudioTranscriptionModel`. `OpenAiResponsesChatModel` and its streaming twin cover the Responses API and are annotated `@Experimental` in 1.25.0.

![LangChain4j documentation page for the OpenAI integration, showing the note that compares the three OpenAI modules](../../../assets/images/blog/langchain4j-custom-base-url-2.png)

*The LangChain4j docs page for OpenAI, captured 2026-12-21: three integrations, this is #1.*

## Five defaults you inherit

- **No environment variables.** LangChain4j does not read `OPENAI_API_KEY` or `OPENAI_BASE_URL`; examples call `System.getenv(...)` themselves. Leave `apiKey` unset and `DefaultOpenAiClient` simply omits the `Authorization` header, so the relay answers 401 instead of failing locally.
- **60-second read timeout, 15-second connect timeout.** `.timeout(Duration)` sets both. Poixe cuts a request off at about 120 seconds, so a slow long-form generation can die inside the Java client first — raise `.timeout(...)` before blaming the gateway.
- **`maxRetries` defaults to 2, meaning 3 attempts.** The `RetryUtils` doc comment is explicit: the action runs up to `maxRetries + 1` times.
- **404 is always `ModelNotFoundException`.** `ExceptionMapper` maps 401/403 to `AuthenticationException`, 404 to `ModelNotFoundException`, 408 to `TimeoutException`, 429 to `RateLimitException`, 5xx to `InternalServerException`, any other 4xx to `InvalidRequestException`, and a bad host to `UnresolvedModelServerException`. That mapping is handy, but it flattens "wrong path" and "wrong model" into one error.
- **`logRequests` / `logResponses` are off by default.** Turn them on while wiring a new endpoint; bodies are printed as sent.

Spring Boot users get the same knobs as properties: `langchain4j.open-ai.chat-model.base-url`, `api-key`, `model-name`, `timeout`, `max-retries`, `log-requests` and `log-responses` (the Boot starters live in the separate `langchain4j/langchain4j-spring` repo, 394 stars, pushed 2026-12-17).

## Poixe AI numbers (checked 2026-12-20)

Poixe AI exposes four protocols without converting between them, so a Chat Completions client such as `OpenAiChatModel` only sees the models that speak that route. Base URL `https://api.poixe.com/v1` for OpenAI-style calls (Anthropic Messages is served without `/v1`); 186 model IDs in `/v1/models`; about 106 free; $5 minimum top-up; the 2,000 tier applies a 0.8 multiplier.

| Model | List price (in / out per 1M) | Poixe at 0.8 |
|---|---|---|
| deepseek-v4-flash | $0.2985 / $1.194 | $0.24 / $0.96 |
| gpt-6.3-astra | $8 / $40 | $6.40 / $32 |
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8 |
| gemini-helium | $1.50 / $7.50 | $1.20 / $6 |

## Sources

- LangChain4j repository and source, tag 1.25.0 (Dec 10, 2026): https://github.com/langchain4j/langchain4j — `langchain4j-open-ai/.../OpenAiChatModel.java`, `internal/DefaultOpenAiClient.java`, `internal/OpenAiUtils.java`, `OpenAiResponsesClient.java`, `langchain4j-core/.../ExceptionMapper.java`, `RetryUtils.java`
- LangChain4j OpenAI integration docs: https://docs.langchain4j.dev/integrations/language-models/open-ai
- Spring Boot starters: https://github.com/langchain4j/langchain4j-spring
- Poixe AI pricing and docs: https://poixe.com/pricing , https://docs.poixe.com
