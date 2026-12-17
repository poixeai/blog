---
title: "联网搜索 API 价格 2026：OpenAI、Claude 每千次搜索 10 美元，Gemini 送 5,000 次后 14 美元"
pubDatetime: 2026-12-17T23:22:00Z
modDatetime: 2026-12-17T23:22:00Z
description: "OpenAI 的 web_search 和 Claude 的 web search 工具每次搜索按每 1,000 次 10 美元计，另收检索内容的 Token；Gemini 接地搜索每月送 5,000 次、之后每 1,000 次 14 美元。附价格交叉点算例，以及哪些内置工具能过中转。"
tags: [web-search, api-pricing, openai, claude, gemini]
draft: false
ogImage: "../../../assets/images/blog/web-search-api-cover.png"
---

![Claude Platform Docs 的 web search tool「Usage and pricing」](../../../assets/images/blog/web-search-api-cover.png)

*Claude Platform Docs 的 Web search tool「Usage and pricing」（2026-12-18 截图）：每 1,000 次搜索 10 美元，另加 Token。*

每个「带来源回答」的功能都会被记两次账：一次是 Token，一次是搜索本身。三家厂商现在都提供托管联网搜索工具，而真正让人算错预算的是搜索费——按次数收，不是按 Token 收，也不写在模型每百万 Token 的价目表里。下面按 2026 年 12 月 18 日各家官方文档核对单价、价格交叉点，以及走中转时哪些内置工具还留着。

## 每次搜索多少钱：三家对照

| 厂商 | 工具 | 费用 | 还要算什么 |
|---|---|---|---|
| OpenAI | Responses 里的 `{"type": "web_search"}` | 每 1,000 次调用 $10 | 检索内容 Token 按该模型单价计 |
| OpenAI（旧版） | `web_search_preview`（非推理模型） | 每 1,000 次调用 $25 | 检索内容 Token 免费 |
| Claude | `web_search`（`web_search_20250305`、`web_search_20260209`） | 每 1,000 次搜索 $10 | 搜索结果算输入 Token，本轮及后续轮都算 |
| Gemini | Grounding with Google Search（Gemini 3 及更新） | 每月 5,000 次免费，之后每 1,000 次搜索请求 $14 | 只算 Token；Gemini 2.5 及更早按 prompt 计费 |

表下还有两个坑。OpenAI 这边，`gpt-4o-mini` 和 `gpt-4.1-mini` 用非 preview 版工具时，检索内容按每次调用固定 8,000 个输入 Token 计。Claude 这边，报错的搜索不计费，而且每次搜索算一次使用，不管返回多少条结果。

## OpenAI：每千次调用 10 美元

在 Responses 请求里加 `tools: [{ type: "web_search" }]`，模型自己决定要不要搜。旧版 `web_search_preview` 还能用，但没有 `filters`、`external_web_access`、`return_token_budget` 这些新参数，而且只有它按每 1,000 次 25 美元计。

常用参数都在工具对象或请求顶层：

```python
response = client.responses.create(
    model="gpt-6.3-astra",
    tools=[{"type": "web_search",
            "filters": {"allowed_domains": ["openai.com", "arxiv.org"]},
            "search_context_size": "medium"}],
    input="What changed in today's release?",
    include=["web_search_call.action.sources"],
)
```

`filters` 最多写 100 个 `allowed_domains` 或 100 个 `blocked_domains`（不带 http 前缀，子域名一起生效，仅 Responses API 的 `web_search` 工具支持）。`search_context_size` 取 `low`、`medium`、`high`，只影响模型读到多少检索内容，不改工具单价。顶层的 `max_tool_calls` 限制一条响应里所有内置工具的总调用次数；`sources` 返回模型查过的完整 URL 列表，比只给最相关的行内 `url_citation` 注释更全。

## Claude：每千次搜索 10 美元，外加 Token

Claude 的 web 搜索工具加在 Messages 请求的 `tools` 里，`max_uses`、域名名单、`user_location` 这些设置写在工具对象上。单事实问题通常搜 1–3 次，对比类调研可能 10 次以上，所以 `max_uses` 就是省钱的那个旋钮：失败的搜索也占次数，超了会返回 `web_search_tool_result` 错误，错误码 `max_uses_exceeded`。

```json
{"type": "web_search_20250305", "name": "web_search", "max_uses": 5,
 "allowed_domains": ["example.com"], "user_location": {"country": "US"}}
```

`allowed_domains` 和 `blocked_domains` 只能写一个，两个同时传会 400。引用（citations）始终开启，其中 `cited_text`、`title`、`url` 三个字段不计入输入或输出 Token；但搜回来的页面内容本身要算输入 Token，本轮算，留在对话历史里以后每轮都算。用量在 `server_tool_use.web_search_requests` 里；这个工具全模型可用，支持零数据保留和 HIPAA，也能放进 Message Batches（批次里 Anthropic 会按组织对搜索限流）。

## Gemini：送 5,000 次，之后每千次 14 美元

Google 的接地按模型决定执行的搜索查询次数计费，适用于 Gemini 3 及更新模型。每月前 5,000 次搜索请求免费，所有 Gemini 3+ 模型共享；之后每 1,000 次 14 美元。一个 prompt 触发多条查询就分别计费——Google 自己的例子把「UEFA Euro 2024 winner」和「Spain vs England Euro 2024 final score」算两次。空查询会被忽略。Gemini 2.5 及更早模型按 prompt 计费而不是按查询，付费层默认上限是每项目每天 1,500 次请求。

别拿 `google_search_call.queries` 去数计费次数：Google 说这个字段只用于归属和调试，`groundingMetadata.webSearchQueries` 可能漏掉推理过程中的中间查询。

## 价格曲线的交叉点

只算搜索费，不算 Token，OpenAI/Claude 按 $10，Gemini 按 $14 且每月 5,000 次免费：

| 每月搜索次数 | OpenAI / Claude | Gemini（3+） |
|---|---|---|
| 1,000 | $10 | $0 |
| 5,000 | $50 | $0 |
| 10,000 | $100 | $70 |
| 15,000 | $150 | $140 |
| 17,500 | $175 | $175 |
| 20,000 | $200 | $210 |
| 50,000 | $500 | $630 |

每月 17,500 次以下，5,000 次免费额度让 Gemini 接地更便宜；超过之后每千次 10 美元的方案更划算，而且每千次差距 4 美元。这个交叉点纯粹是免费额度决定的——如果你把任务分散到不同项目，每个项目各有自己的 5,000 次。

## 跑一轮调研要多少钱，中转又放行什么

1,000 次搜索 + 200 万输入 Token + 20 万输出 Token（检索内容已算进去），按官方价：

| 模型 | 搜索费 | Token | 合计 |
|---|---|---|---|
| `gpt-6-luna` | $10 | $0.30 | $10.30 |
| `claude-haiku-5-5` | $10 | $0.30 | $10.30 |
| `claude-sonnet-5-5` | $10 | $6.00 | $16.00 |
| `gemini-3.7-flash`（超出免费额度） | $14 | $2.25 | $16.25 |

Token 单价是 2026-12-18 的官方价；走 Poixe 时 Token 部分按 8 折计（分别是 $0.24、$0.24、$4.80 和 $1.80），内置搜索工具的文档原话是「计费规则同官方」——搜索次数费是否也跟着打折文档没写，所以按 $10 或 $14 做预算，实际扣费看日志页。

更要紧的是，并不是所有内置工具都能过中转。Poixe 的「工具调用限制」页列了放行清单：

![Poixe Docs 的 Tool Calling Restrictions 页](../../../assets/images/blog/web-search-api-2.png)

*Poixe Docs 的 Tool Calling Restrictions 页（2026-12-18 截图）：OpenAI Responses 的 web_search 可用、计费同官方；code_interpreter、computer_use_preview、file_search、image_generation 被禁用。*

- 可用、计费同官方：OpenAI Responses 的 `web_search`、Claude Messages 的 `web_search`、Gemini Content 的 `google_search` 和 `google_maps`。
- 禁用：OpenAI 的 `code_interpreter`、`computer_use_preview`、`file_search`、`image_generation`；Claude 的 `code_execution_20250522`、`code_execution_20250825`；Gemini 的 `code_execution`、`file_search`。
- 自己定义的 `function` 工具不受限制；文档的原则是「能用则用，无法计费/不可控的才禁用」。

所以一个靠 web_search、google_search 或 Claude web search 撑起来的搜索型 Agent 可以直接走中转；凡是要用托管代码沙箱或文件搜索的，得换成自定义 function。而且中转不做协议转换，各家的搜索工具要用各自原生的协议调：OpenAI 走 Responses、Claude 走 Messages、Gemini 走 generateContent。

## 落地前检查

1. 数搜索次数，不是数 prompt：Claude 用 `max_uses`，OpenAI 用 `max_tool_calls`，失败的、并行的搜索都会计。
2. 在意成本的话，Gemini 尽量让一个 prompt 只触发一条查询——模型每跑一条都单独计费。
3. 先对比免费额度：每月 17,500 次以内，Gemini 接地有 5,000 次免费，更省钱。
4. 设计之前先确认你的中转放不放行你要用的工具，别围着 `file_search` 或 `code_interpreter` 搭了半天。

## 参考来源

- OpenAI — Web search 指南：https://developers.openai.com/api/docs/guides/tools-web-search
- OpenAI — API 定价（built-in tools）：https://developers.openai.com/api/docs/pricing
- Anthropic — Web search tool：https://platform.claude.com/docs/en/agents-and-tools/tool-use/web-search-tool
- Google — Grounding with Google Search：https://ai.google.dev/gemini-api/docs/google-search
- Poixe — 工具调用限制：https://docs.poixe.com/cn/api-reference/introduction/differences/tools
- Poixe — 模型价格文档：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe — 价格快照（2026-12-18 核对）：https://poixe.com/pricing
