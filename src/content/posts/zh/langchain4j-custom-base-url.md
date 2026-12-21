---
title: "LangChain4j 接入第三方 API：OpenAiChatModel 的 baseUrl、/v1 后缀规则与三个 OpenAI 模块怎么选（2026）"
pubDatetime: 2026-12-21T11:20:00Z
modDatetime: 2026-12-21T11:20:00Z
description: "LangChain4j 1.25 怎么接到任意 OpenAI 兼容中转：OpenAiChatModel.builder().baseUrl(...) 怎么写、为什么地址必须带 /v1、三个 OpenAI 模块选哪个，以及你会继承的 60 秒读超时、3 次尝试和 404 一律报 ModelNotFoundException。Poixe AI 示例：https://api.poixe.com/v1，186 个模型，官方价 8 折。"
tags: [langchain4j, java, openai-compatible, base-url, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/langchain4j-custom-base-url-cover.png"
---

![langchain4j/langchain4j 在 GitHub 上的社交预览图：14k star、3k fork，简介“an idiomatic, open-source Java library for building LLM-powered applications on the JVM”](../../../assets/images/blog/langchain4j-custom-base-url-cover.png)

*GitHub 给 `langchain4j/langchain4j` 生成的预览图，2026-12-21 下载：14k star、3k fork，Apache-2.0 协议。*

LangChain4j 是 JVM 上做 LLM 应用最顺手的 Java 库：13,536 star（2026-12-21 查询），Apache-2.0，最新版本 **1.25.0** 于 2026 年 12 月 10 日发布。官方示例基本都直连 OpenAI。想换成中转——公司网关、自建 vLLM，或者 Poixe AI 这类聚合平台——只需一行 builder，但这个仓库里有三个不同的 OpenAI 模块，还有几个默认值决定了你第一次请求是 200 还是一个让人摸不着头脑的 `ModelNotFoundException`。

## 五行代码接上

```java
ChatModel model = OpenAiChatModel.builder()
    .baseUrl("https://api.poixe.com/v1")            // 必须带 /v1
    .apiKey(System.getenv("POIXE_API_KEY"))
    .modelName("deepseek-v4-flash")
    .timeout(Duration.ofSeconds(120))
    .maxRetries(1)
    .build();
```

依赖坐标是 `dev.langchain4j:langchain4j-open-ai:1.25.0`（1.25.0 这个 tag 下该模块的 pom 写的就是这个 group、artifact 和版本）。`baseUrl` 默认值是 `https://api.openai.com/v1`，即同模块里的 `OpenAiUtils.DEFAULT_OPENAI_URL`。

## 为什么地址必须到 /v1 为止

`DefaultOpenAiClient` 不把你的字符串当 origin，而是往后拼路径：对话是 `.url(baseUrl, "chat/completions")`，向量是 `"embeddings"`，审核是 `"moderations"`，模型列表是 `"models"`。默认值拼出来就是 `https://api.openai.com/v1/chat/completions`。

如果你漏了 `/v1`，LangChain4j 会老老实实 POST 到 `https://api.poixe.com/chat/completions`。网关返回 404，而 LangChain4j 把**所有** 404 都映射成 `ModelNotFoundException`——于是报错看起来像是模型名写错了。如果你确认 id 是从 `/v1/models` 抄来的还报 model not found，先查 `baseUrl`。

有一个模块例外：`OpenAiResponsesChatModel` 直接用字符串拼 `baseUrl + "/responses"`，所以它那边千万别留结尾斜杠，否则会变成 `.../v1//responses`。

## 三个 OpenAI 模块，选第一个

官方文档列了三个 OpenAI 对话模型集成，页面 NOTE 里直接写明这一篇是 #1：

- **OpenAI**（`langchain4j-open-ai`）——自己用 Java 实现的 OpenAI REST 客户端，在 Quarkus 下走 Quarkus REST client、在 Spring 下走 Spring 的 `RestClient`。所有模型类都带 `baseUrl` 的就是它。
- **OpenAI Official SDK**（`langchain4j-open-ai-official`）——包的是 OpenAI 官方 Java SDK（`OpenAiOfficialChatModel`、`OpenAiOfficialResponsesChatModel`）。
- **Azure OpenAI**——用微软 Azure SDK，面向 Azure 的认证体系。

同样的 `.baseUrl(...)` 也存在于 `OpenAiStreamingChatModel`、`OpenAiEmbeddingModel`、`OpenAiModerationModel`、`OpenAiImageModel`、`OpenAiTextToSpeechModel`、`OpenAiAudioTranscriptionModel`。`OpenAiResponsesChatModel` 及流式版本走 Responses 协议，1.25.0 里标了 `@Experimental`。

![LangChain4j 官方文档的 OpenAI 集成页，NOTE 框里对比了三种 OpenAI 集成方式](../../../assets/images/blog/langchain4j-custom-base-url-2.png)

*LangChain4j 文档的 OpenAI 集成页，2026-12-21 截图：三种集成方式，这一篇是 #1。*

## 你继承了这几个默认值

- **不读环境变量。** LangChain4j 不会自动读 `OPENAI_API_KEY` 或 `OPENAI_BASE_URL`，官方示例都是自己 `System.getenv(...)` 传进去。`apiKey` 不设，`DefaultOpenAiClient` 干脆不加 `Authorization` 头，结果就是中转回 401，而不是本地提前报错。
- **读超时 60 秒，连接超时 15 秒。** `.timeout(Duration)` 两个一起设。Poixe 网关的单次请求上限约 120 秒，所以长文本生成可能先在 Java 客户端这边断掉——先调大 `.timeout(...)`，别急着怪网关。
- **`maxRetries` 默认 2，也就是最多 3 次尝试。** `RetryUtils` 的文档注释写得很清楚：动作最多执行 `maxRetries + 1` 次。
- **404 一律是 `ModelNotFoundException`。** `ExceptionMapper` 的映射是：401/403 → `AuthenticationException`，404 → `ModelNotFoundException`，408 → `TimeoutException`，429 → `RateLimitException`，5xx → `InternalServerException`，其余 4xx → `InvalidRequestException`，域名解析失败 → `UnresolvedModelServerException`。这套映射很好用，但它会把“路径错了”和“模型名错了”压成同一个异常。
- **`logRequests` / `logResponses` 默认关闭。** 接新端点时建议临时打开，能看到真正发出去的请求体。

用 Spring Boot 的话，同样的配置项对应 `langchain4j.open-ai.chat-model.base-url`、`api-key`、`model-name`、`timeout`、`max-retries`、`log-requests`、`log-responses`（Boot starter 在独立仓库 `langchain4j/langchain4j-spring`，394 star，2026-12-17 有推送）。

## Poixe AI 的数字（2026-12-20 核对）

Poixe AI 四种协议各自直通、不做协议转换，所以像 `OpenAiChatModel` 这种 Chat Completions 客户端只能用到走这条路由的模型。OpenAI 风格调用的 base URL 是 `https://api.poixe.com/v1`（Anthropic Messages 不带 `/v1`）；`/v1/models` 里 186 个模型 ID；约 106 个免费；$5 起充；2000 档官方价 8 折。

| 模型 | 官方价（输入 / 输出，每百万 Token） | Poixe 8 折 |
|---|---|---|
| deepseek-v4-flash | $0.2985 / $1.194 | $0.24 / $0.96 |
| gpt-6.3-astra | $8 / $40 | $6.40 / $32 |
| claude-sonnet-5-5 | $2 / $10 | $1.60 / $8 |
| gemini-helium | $1.50 / $7.50 | $1.20 / $6 |

## 参考来源

- LangChain4j 仓库与源码，tag 1.25.0（2026-12-10）：https://github.com/langchain4j/langchain4j —— `langchain4j-open-ai/.../OpenAiChatModel.java`、`internal/DefaultOpenAiClient.java`、`internal/OpenAiUtils.java`、`OpenAiResponsesClient.java`、`langchain4j-core/.../ExceptionMapper.java`、`RetryUtils.java`
- LangChain4j 的 OpenAI 集成文档：https://docs.langchain4j.dev/integrations/language-models/open-ai
- Spring Boot starter 仓库：https://github.com/langchain4j/langchain4j-spring
- Poixe AI 价格与文档：https://poixe.com/pricing ，https://docs.poixe.com
