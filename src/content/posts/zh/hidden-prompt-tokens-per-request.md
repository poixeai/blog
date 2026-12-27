---
title: "一个「hi」被算成 2 到 303 个输入 token：30 个模型实测的隐藏提示词开销（2026-12）"
pubDatetime: 2026-12-27T06:35:00Z
modDatetime: 2026-12-27T06:35:00Z
description: "2026-12-27 在 api.poixe.com 实测 30 个模型：同一句「hi」，Gemini 2.5/3.x 报 prompt_tokens=2，GPT-5.x 报 7，GPT-4o 报 8，DeepSeek V4 Flash 报 31，V4 Pro 报 84，gpt-5.6-terra 报 303。每个模型连测 4 次完全一致，但同一批 40 次调用里 terra 有 2 次跳到 303；gpt-6.3-astra 同一句提示上午还是 309，下午变成 13。"
tags: [api-tips, api-gateway, pricing, openai, testing, poixe]
draft: false
ogImage: "../../../assets/images/blog/hidden-prompt-tokens-per-request-cover.png"
---

![Poixe Docs「与官方接口的差异」页：Design principle: minimal invasiveness, no protocol conversion](../../../assets/images/blog/hidden-prompt-tokens-per-request-cover.png)

*图：docs.poixe.com → API Reference → 与官方接口的差异 → Introduction。文档写明 Poixe 只做原生转发、不做协议转换。2026-12-27 截图。*

你发了一句 `"hi"`。一个词，一个 token。API 返回的 `usage` 里写着 `prompt_tokens: 303`。

**2026 年 12 月 27 日 14:05–14:40（CST）**，我把这同一句消息发给 `api.poixe.com` 上的 30 个模型 ID（`max_completion_tokens: 16`，不带 system），逐个读 `usage.prompt_tokens`。这个数字基本和你的消息无关，它主要是上游在你文字之前加的那段系统提示词——而这段前缀的长度，各个模型差得非常离谱。

## 「hi」在各家报多少

| prompt_tokens | 模型 |
| :--- | :--- |
| 2 | gemini-2.5-flash-lite、gemini-2.5-flash、gemini-3.5-flash、gemini-3.8-flash、gemini-3.1-pro-preview |
| 7 | gpt-5、gpt-5.2、gpt-5.4-mini、gpt-5.5、gpt-5.6-sol、gpt-6-luna、gpt-6.2-sol、gpt-6.2-astra、gpt-6.3-astra、o3-mini |
| 8 | gpt-4o、gpt-4o-mini、gpt-4.1、gpt-4.1-mini、gpt-4.1-nano |
| 9 | qwen-plus、qwen-max、qwen3-8b |
| 31 | deepseek-v4-flash |
| 35 | gemini-4-neon、gemini-helium |
| 72 | gpt-oss-120b |
| 84 | deepseek-v4-pro |
| 303 | gpt-5.6-terra、gpt-6.1-sol |

2 和 8 之间有一部分是正常的 tokenizer 差异：OpenAI 系聊天模板会多几个结构 token，Google 端点基本只算消息内容。但剩下的不是。没有任何 tokenizer 会把「hi」这一个词变成 295 个额外 token——那是上游加的前缀，你没写过，也删不掉。

换一句 8 词提示（"Reply with the single word OK."）就能看出来：gpt-4o 14、gpt-5 13、gemini-2.5-flash 8、gemini-4-neon 41、deepseek-v4-pro 90、gpt-5.6-terra 309、gpt-6.3-astra 13。把消息本身那几个 token 减掉，每个模型的「地板」就出来了：GPT-5 多 6 个、gpt-4o 多 7 个、Gemini 4 多 34 个、DeepSeek V4 Pro 多 83 个、gpt-5.6-terra 多 302 个。

## 一天之内它都不稳定

每个模型连测 4 次，数字完全一致——看着像是固定属性。然后发生了两件事。

- **同一个 ID 两轮之间变了。** 今天上午 10:00 的另一轮探测（188 个 ID 的 max_tokens 上限测试）里，同一句 8 词提示在 `gpt-6.3-astra` 上连续三次都是 **309** 个输入 token；14:00 同一句、同一个 ID 变成 **13**。四小时里这个 ID 的隐藏前缀少了约 296 个 token。
- **同一批里还会跳。** 对一个 `gpt-5.6-terra` 连发 40 次，`prompt_tokens` 加起来是 872，正好等于 2 × 303 + 38 × 7：两次拿到 300 token 的前缀，三十八次没有。同样的 payload，间隔一秒。

这些调用返回的 `poixe-balancer-provider` 全是 `cli2api`。前缀由谁决定，藏在这个渠道后面，你在请求里控制不了。

![Poixe Docs OpenAI Chat Completions 响应结构：usage 里的 prompt_tokens「Input tokens consumed」](../../../assets/images/blog/hidden-prompt-tokens-per-request-2.png)

*图：docs.poixe.com → OpenAI Chat Completions → Response structure → `usage` 字段。文档只写 `prompt_tokens` 是「消耗的输入 token」，没说供应商可能加你没发的 token。2026-12-27 截图。*

## 1000 次小请求要多少钱

按价格页 8 折，用实测的 `prompt_tokens` / `completion_tokens` 算：

| 模型 | prompt_tokens | completion（推理） | 每 1000 次「hi」估算 |
| :--- | ---: | ---: | ---: |
| gemini-2.5-flash-lite | 2 | 10 | $0.003 |
| qwen-plus | 9 | 12 | $0.003 |
| gpt-4.1-nano | 8 | 9 | $0.004 |
| gpt-4o-mini | 8 | 9 | $0.005 |
| gpt-6-luna | 7 | 13 | $0.006 |
| gpt-oss-120b | 72 | 16（14） | $0.016 |
| gemini-2.5-flash | 2 | 9 | $0.018 |
| deepseek-v4-flash | 31 | 43（18） | $0.048 |
| gpt-4o | 8 | 10 | $0.096 |
| gemini-3.5-flash | 2 | 13 | $0.096 |
| gpt-5 | 7 | 16（16） | $0.135 |
| gemini-helium | 35 | 17 | $0.144 |
| deepseek-v4-pro | 84 | 57（47） | $0.274 |
| gemini-4-neon | 35 | 16 | $0.276 |
| gpt-6.3-astra | 7 | 13 | $0.461 |
| gpt-6.1-sol | 303 | 13 | $0.589 |
| gpt-5.6-terra | 303 | 13 | $0.610 |

最后一行才是重点：同一个 ID，在那批 40 次调用里走 7-token 版本时是**每 1000 次 $0.11**，走 303-token 版本时是 **$0.61**；同样的流量，5.6 倍差距。表里最便宜的（$0.003）和 303 token 的 gpt-5.6-terra（$0.610）之间差约 180 倍。

表里还藏着两笔。**推理 token 按输出计费**：gpt-5 和 o3-mini 为一句「hi」把 16 个 completion token 全用在思考上，qwen3-8b 17/17，deepseek-v4-pro 47/57，deepseek-v4-flash 18/43。**前缀每次都收**：一个一次一条、给 50 万条数据打标签的分类器，要把这个地板付 50 万遍。

美元那一列是算术，不是账单：token 来自响应，价格来自公开价格页 × 0.8。这些千次几分钱的量我没有跟 `/dashboard/billing/usage` 对账——账号级计数器的小数位在这个量级上噪声太大，对不出来。

## 加前缀的不是中转

Poixe 文档把自己的设计叫「最小侵入性」：网关只做转发、鉴权、调度、计费和日志，不把一种协议转成另一种，上游调用走服务商原生协议。这和实测对得上。`cli2api` 渠道上那 300 个 token 的前缀，就是那个上游端点每次请求都会带上的东西——很可能是背后那个后端自带的 agent 式系统提示或工具前言。

所以解决办法不是一个 header 或参数。你删不掉它，中转也删不掉——除非破坏文档承诺的原生协议。

## 上量之前先自己测一遍

1. **先探针。** 发一个单字符消息，读 `usage.prompt_tokens`。按模型、按渠道各测一次，别只看价目表——隐藏前缀不在任何价格页上。
2. **小活合并。** 地板是按请求重复的；50 条短分类放进一条消息，比 50 次各付 303 token 便宜得多。
3. **按地板算价。** 批量生成标题、打标签这类活，成本是每次 `(隐藏前缀 + 你的 token) × 输入价`。按上面的数字，gpt-5.6-terra 的空请求成本是 gemini-2.5-flash-lite 的 180 倍——而这活大多数时候用不着挑模型。
4. **给跳变留余量。** 今天报 7 个 token 的 ID，明天一小时内可能有几次报 303；上午 309 的 ID 下午可能变 13。留预算、每次请求记 `prompt_tokens`、中位数变了就告警。
5. **把思考算进去。** 推理模型对一句「hi」也能产出 16 个思考 token，别默认「hi 不要钱」。

免费 `:free` 模型按 token 不花钱（限的是每分钟和每天次数），拿它跑管道做冒烟测试最省钱，还能把 `prompt_tokens` 日志留在原地。

## 参考来源

- Poixe Docs，OpenAI Chat Completions → 响应结构（`usage` 字段）：https://docs.poixe.com/cn/api-reference/text-api/openai-completions/overview
- Poixe Docs，Poixe 接口与各官方接口的兼容性与差异说明（最小侵入性、不做协议转换）：https://docs.poixe.com/cn/api-reference/introduction/differences/overview
- Poixe 价格页（8 折估算用的标价）：https://poixe.com/pricing
- 实测：30 个模型 ID × `POST /v1/chat/completions`，消息「hi」，`max_completion_tokens: 16`，2026-12-27 14:05–14:40 CST；每模型 4 次复测；对 `gpt-5.6-terra` 连发 40 次、对 `gpt-6.3-astra` 连发 100 次；记录响应头 `poixe-balancer-provider`、`poixe-processed-model`
- Poixe 模型列表：https://api.poixe.com/v1/models（188 个 ID，2026-12-27）
