---
title: "推理强度 API 对照 2026：Claude effort、OpenAI reasoning_effort、Gemini thinking_level 怎么设、怎么计费、哪些值直接 400"
pubDatetime: 2026-12-17T21:20:00Z
modDatetime: 2026-12-17T21:20:00Z
description: "Claude 用 output_config.effort、OpenAI 用 reasoning.effort、Gemini 用 thinking_level，三家的档位、默认值、报错边界，以及思考 Token 按输出计费时在 Poixe AI 上一次调用实际多少钱（8 折）。"
tags: [reasoning, api-guide, claude, openai, gemini]
draft: false
ogImage: "../../../assets/images/blog/reasoning-effort-api-cover.png"
---

![OpenAI 推理指南：reasoning.effort 六档说明与各模型不支持的取值](../../../assets/images/blog/reasoning-effort-api-cover.png)

*OpenAI 的 Reasoning models 文档（2026-12-18 核对）：`reasoning.effort` 的取值随模型而异，GPT-6 Astra、GPT-6.2、GPT-6.1 Sol 传 `none` 直接返回 HTTP 400。*

现在每家都给了「让模型想多久」的旋钮：叫法不同，含义一样，计费方式一样（都算输出 Token），而且每家都有一串「传了会 400」的取值。下面按 2026-12-18 三家官方文档原样对照，再算一下这些思考 Token 走 Poixe AI 8 折后到底花多少钱。

## 一个旋钮，三个名字

| | Claude | OpenAI | Gemini |
|---|---|---|---|
| 参数位置 | `output_config.effort` | Responses 用 `reasoning.effort`，Chat Completions 用 `reasoning_effort` | `generation_config.thinking_level` |
| 档位 | `low` `medium` `high` `xhigh` `max` | `none` `minimal` `low` `medium` `high` `xhigh` `max`（随模型） | `minimal` `low` `medium` `high` `xhigh`（随模型） |
| 默认值 | 多数模型 `high`；Opus 5.5 / Haiku 5.5 是 `medium` | 随模型；`gpt-5.5`、`gpt-6.1-sol`、GPT-5.6 与 GPT-6 Sol/Luna 默认 `medium` | 默认开启；Gemini 4 Neon/Hydrogen 是 `high`，Gemini 4 Carbon 与 3.8 Flash 是 `medium` |
| 怎么计费 | 算输出 Token，且计入 `max_tokens` | 算输出 Token（`usage.output_tokens_details.reasoning_tokens`） | 算输出 Token（`usage.total_thought_tokens`） |

## Claude：effort 已经取代了思考预算

Anthropic 文档写得很直接：**只要模型支持自适应思考，effort 就是控制思考深度的推荐方式**。写法：

```python
resp = client.messages.create(
    model="claude-opus-5-5",
    max_tokens=16000,
    messages=[{"role": "user", "content": "..."}],
    output_config={"effort": "medium"},
)
```

三个容易踩的点：

- **effort 作用于所有输出 Token**，不只是 thinking 块——正文、工具调用参数、思考都算。调低之后工具调用也会变少、变短。
- **默认值按模型定**：Opus 5.5 和 Haiku 5.5 默认 `medium`，其它支持 effort 的模型默认 `high`。显式写默认值和不写完全等价。Anthropic 对 Opus 5.5、4.7/4.8 的建议是编程与 Agent 任务从 `xhigh` 起步；换模型后要重新跑一遍 effort 扫描，因为每代的标定不一样。
- **它是行为信号，不是硬预算**。`low` 下遇到真正难的题，Claude 照样会思考，只是比 `high` 想得少。

老的手动预算基本退场了。Claude 4.7 及以后（含 Opus 5.5、Sonnet 5.5、Haiku 5.5）传 `thinking: {"type": "enabled", "budget_tokens": N}` 直接 400，要改成 `thinking: {"type": "adaptive"}` 加 `output_config.effort`。反过来也不行：Opus 4.5 等只支持扩展思考的老模型传 `type: "adaptive"` 会 400，那边 `budget_tokens` 仍然不能少于 1,024、必须小于 `max_tokens`。另外两点：给 Opus 5.5 传 `thinking: {"type": "disabled"}` 在任何 effort 档位都是 400；Sonnet 5.5 在 `low`/`medium`/`high` 下可以用 `{"type": "between_tools"}`，但在 `xhigh`/`max` 下 400。

想看思考到底花了多少，读 `usage.output_tokens_details.thinking_tokens`，流式响应里这个字段只出现在最后的 `message_delta`。还有个省钱的细节：在一段依赖提示词缓存的会话里不要把顶层 effort 改来改去，改一次会让缓存前缀失效；Anthropic 的「按消息设 effort」（在 `messages` 里插一条 `system` 消息）才能保住缓存。

![Claude Effort 文档：五档 effort 与各模型支持情况](../../../assets/images/blog/reasoning-effort-api-2.png)

*Claude Effort 文档（2026-12-18 核对）：五档取值，支持 `max` 的模型不一定支持 `xhigh`。*

## OpenAI：reasoning.effort 哪些值会 400

OpenAI 文档把坑写明了：取值**随模型而异**，不支持的不会自动降档，而是直接失败。`gpt-6.3-astra` 接受 `low`、`medium`、`high`、`xhigh`、`max`；GPT-6 Astra 不支持 `none`，传了返回 HTTP 400；`gpt-6.1-sol` 连 `minimal` 都不支持，且默认 `medium`；GPT-6.2 Astra 和 Sol 都拒绝 `none`。字段在 Responses 里是 `reasoning.effort`，在 Chat Completions 里是 `reasoning_effort`——但 Chat Completions 对 GPT-6 Astra 和 GPT-6.1 Sol 不支持函数调用，要工具就上 Responses。

思考还占上下文。官方建议实验阶段至少给「推理 + 输出」预留 **25,000 Token**，`max_output_tokens` 要能同时装下两者，否则回答会被截断。推理 Token 占窗口、按输出 Token 计费，看 `usage.output_tokens_details.reasoning_tokens`。在支持的 GPT-5.6 和 GPT-6 上还有个独立开关 `reasoning.mode: "pro"`，做更多模型工作、按同一 Token 单价计费——GPT-6.3 Astra 不支持 `pro`。

两个实用细节：`reasoning.summary: "auto"` 能拿到可读的推理摘要（原始推理 Token 永远不暴露）；想在会话中途改 effort 又不破坏提示词缓存，是在 input 里插一条 `configuration_update`，而不是改请求级的字段。

## Gemini：thinking_level 默认就开着

Gemini 默认开启动态思考，用 `thinking_level` 控深度。默认值差异很大：`gemini-4-neon`、`gemini-4-hydrogen` 默认 `high`，也是仅有的两个支持 `xhigh` 的型号；`gemini-4-carbon`、`gemini-3.8-flash` 默认 `medium`；`gemini-3.5-flash-lite` 默认 `minimal`；`gemini-2.5-flash-lite` 是关闭。`minimal` 在 Gemini 4 和 `gemini-3.8-flash` 上不支持，传了是请求错误，不会回退。

Google 自己的提醒也很实在：`xhigh` 会增加延迟与 Token 消耗，在纯文本或 JSON 抽取这类简单任务上可能想太多、把 `max_output_tokens` 用光。做法是用较大的 `max_output_tokens` 把各档都跑一遍评测，再选满足质量的最低档。Gemini 4 在 `background=False` 时默认同步输出上限是 65,536 Token（非流式 `gemini-4-carbon` 是 32,768），要更长得把 `max_output_tokens` 提过这个值并开 `background=True` 或做客户端续写。思考 Token 在输出 Token 之外另计，读 `total_thought_tokens`。

## 这些思考在 Poixe AI 上要多少钱

Poixe AI 按官方 Token 单价算官方费用再打平台折扣（标准线路 8 折），推理/思考 Token 落在输出那一列——所以这个旋钮就是费用旋钮。按一次请求 10K 输入 + 30K 思考 + 2K 可见输出算，单价取 2026-12-18 平台价格接口：

| 模型 | 官方 输入/输出 每百万 | Poixe 8 折（含 30K 思考） | 同样请求关掉思考 | 思考多花的钱 |
|---|---|---|---|---|
| claude-opus-5-5 | $4 / $20 | $0.5440 | $0.0640 | $0.4800 |
| claude-sonnet-5-5 | $2 / $10 | $0.2720 | $0.0320 | $0.2400 |
| claude-haiku-5-5 | $0.10 / $0.50 | $0.0136 | $0.0016 | $0.0120 |
| gpt-6.3-astra | $8 / $40 | $1.0880 | $0.1280 | $0.9600 |
| gemini-4-neon | $3 / $15 | $0.4080 | $0.0480 | $0.3600 |
| gemini-4-hydrogen | $1.50 / $7.50 | $0.2040 | $0.0240 | $0.1800 |
| gemini-3.8-flash | $0.75 / $3.75 | $0.1020 | $0.0120 | $0.0900 |

把批量任务从 `high` 降到 `low`，或者从 Opus 换到 Haiku，账单差的是数量级——比换哪家中转影响大得多。（表中价格为平台价格接口与官方目录价推算，调用前以 [poixe.com/pricing](https://poixe.com/pricing) 为准。）

## Poixe 上两个和思考相关的坑

**加密推理内容会被过滤。** Poixe 文档写明：在 Responses 协议下，它会把请求里的 `include: ["reasoning.encrypted_content"]` 移除，并删掉历史 items 里的 `type: "reasoning"` 项和所有 `encrypted_content` 字段，原因是聚合网关会用多 Key/多组织调度，上一轮发凭证的组织和下一轮接请求的组织未必一致。好处是避开了必炸的 `invalid_encrypted_content` 400；文档也坦白说，无状态多轮少了「推理续写增强」，某些 Agent 任务可能出现多轮一致性下降、计划反复。文档列出的兼容差异里没有 `reasoning.effort` 本身。

**长时间思考会撞 120 秒 CDN 超时。** Poixe 的 Base URL 文档写明 `https://api.poixe.com/` 有 Cloudflare 的 120 秒强制超时，并把「长连接、深度思考、超过 120 秒」明确指向副接口：`https://api-eu-central-1-dc8.poixe.com` 与 `https://api-eu-central-1-dc15.poixe.com`（裸机直连、无 CDN，理论上限约 600 秒；各自单点，需在客户端做互备）。备用域名 `de-fsn-std.api-px.com`、`nl-ams-cn.api-px.com` 功能一致。

Claude 走 Anthropic Messages 协议时 Base 是 `https://api.poixe.com`（不带 `/v1`）；OpenAI 与 Gemini 用 `https://api.poixe.com/v1`。发请求前想先数 Token，可以看我们的 [Token 计数接口对照](https://poixeai.github.io/blog/posts/zh/token-counting-api-claude-openai-gemini/)。

## 参考来源

- https://platform.claude.com/docs/en/build-with-claude/effort（2026-12-18 核对）
- https://platform.claude.com/docs/en/build-with-claude/extended-thinking（2026-12-18 核对）
- https://developers.openai.com/api/docs/guides/reasoning（2026-12-18 核对）
- https://ai.google.dev/gemini-api/docs/thinking（2026-12-18 核对）
- https://docs.poixe.com/cn/api-reference/introduction/base-url
- https://docs.poixe.com/cn/api-reference/introduction/differences/reasoning-encrypted_content
- https://docs.poixe.com/cn/docs/models-pricing/pricing
- https://backend.poixe.com/api/tool/price_v2（价格，2026-12-18）
- https://poixe.com/pricing
