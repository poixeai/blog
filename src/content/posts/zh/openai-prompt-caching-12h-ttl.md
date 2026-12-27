---
title: "OpenAI 提示缓存 2026 新规：1,024 token 门槛、30 分钟和 12 小时 TTL，中转实测 2,477 个 token 命中 2,474"
pubDatetime: 2026-12-27T19:40:00Z
modDatetime: 2026-12-27T19:40:00Z
description: "GPT-5.6 及之后的 OpenAI 提示缓存规则变了：最少 1,024 个可见输入 token 才缓存，30 分钟写入 1.25 倍、Responses API 里可选 12 小时写入 2.5 倍，读取 0.1 倍（Astra / Sol 系列 0.05 倍），支持用 prompt_cache_options 手动打缓存断点。附 Poixe 8 折后的每个模型价格表，以及实测：2,477 个 token 命中 2,474，prompt_cache_options 八次里两次被 400 拒。"
tags: [openai, prompt-caching, 提示缓存, 价格, 实测]
draft: false
ogImage: "../../../assets/images/blog/openai-prompt-caching-12h-ttl-cover.png"
---

![OpenAI Developers 文档「Prompt caching」页头卡片](../../../assets/images/blog/openai-prompt-caching-12h-ttl-cover.png)

*OpenAI 的 Prompt caching 文档页，现在写着 12 小时 TTL。截图自 developers.openai.com，2026-12-28。*

提示缓存算是 API 里最划算的折扣，现在又多了一个旋钮。OpenAI 的 Prompt caching 文档把 **GPT-5.6 及之后** 和更早的模型分开写了，新增的 `prompt_cache_options.ttl` 可以要求 **12 小时** 缓存，而不只是默认的 30 分钟——写入价翻倍。

一句话版本：GPT-5.6 及之后要先有 **至少 1,024 个可见输入 token** 才会开始缓存；写入按未缓存输入价的 **1.25 倍**（30 分钟）或 **2.5 倍**（12 小时）计费；读取是 **0.1 倍**，其中 GPT-6.3 Astra、GPT-6.2 Astra、GPT-6.2 Sol、GPT-6.1 Sol、GPT-6.1 Terra 是 **0.05 倍**。

![OpenAI 文档「Summary of model differences」表格：最少 1,024 个可见输入 token、读取 0.1 倍（Astra / Sol 系列 0.05 倍）、写入 30 分钟 1.25 倍与 Responses API 12 小时 2.5 倍、保留值 30m / 12h 对比 24h](../../../assets/images/blog/openai-prompt-caching-12h-ttl-2.png)

*规则一览：1,024 token 门槛、读取价、写入价、保留时长。截图自 developers.openai.com，2026-12-28。*

## GPT-5.6 及之后的规则

| 设置 | `"30m"`（默认） | `"12h"` |
|---|---|---|
| 最短保留 | 30 分钟 | 12 小时 |
| 缓存写入价 | 未缓存输入的 1.25 倍 | 未缓存输入的 2.5 倍 |
| 缓存读取价 | 0.1 倍（Astra / Sol 系 0.05 倍） | 相同 |
| 哪里设置 | `prompt_cache_options.ttl` | 仅 Responses API |
| 单请求最多写入 | 4 处 | 4 处 |

两种模式：**隐式**（OpenAI 自己挑断点，通常是最后一条可用消息的末尾）和 **显式**（`prompt_cache_options.mode: "explicit"`，再用 `prompt_cache_breakpoint: {"mode": "explicit"}` 标具体内容块）。显式模式下不打断点就等于不写缓存——这就是「别为一直在变的尾巴付写入费」的正确做法。

老模型只保留旧写法：隐式缓存，想要延长保留就用 `prompt_cache_retention: "24h"`，支持的名单里包括 `gpt-5.5`、`gpt-5.4`、`gpt-5.2`、`gpt-5.1`、`gpt-4.1`。

文档里两个容易踩的点：

- **顶层 `instructions` 不能缓存**。GPT-6.2 之后，它被追加在 `input` 后面，每次请求都按未缓存输入价收费。想让它可缓存，就把可复用内容放进 `input` 开头第一条 `developer` 消息里。
- **缓存只存在单台机器上**。并发超过大约 15 RPM，路由可能把你送到没有你前缀的机器。`prompt_cache_key` 可以把请求分好组、尽量落到一起。

## 算一遍账

按 0.1 倍读取、30 分钟写入：

- 写一次、读一次：**1.35 倍** 输入成本，不用缓存处理两遍是 2 倍。
- 十个请求，一次写入九次全读：**2.15 倍**，不用缓存是 10 倍。

12 小时那一档只有在两次使用间隔超过 30 分钟时才划算。本来 30 分钟后要重写一次的前缀，花 2.5 倍写、留存更久，等于把这一项成本翻倍。文档的口径很直白：对话和 agent 步骤用 `"30m"`，跨长时间间隔重复用的稳定参考资料才用 `"12h"`。

## Poixe AI 上多少钱（8 折后，2026-12-28 核对）

每百万 token，已按 Poixe 的档位折扣打折，数字取自它的价格接口：

| 模型 | 输入 | 缓存读 | 30m 写入 | 12h 写入 | 输出 |
|---|---|---|---|---|---|
| gpt-5.6-luna | $0.16 | $0.016 | $0.20 | $0.40 | $0.96 |
| gpt-6.1-terra | $0.80 | $0.04 | $1.00 | $2.00 | $4.00 |
| gpt-6.2-sol | $1.60 | $0.08 | $2.00 | $4.00 | $8.00 |
| gpt-5.6-terra | $1.60 | $0.16 | $2.00 | $4.00 | $9.60 |
| gpt-5.6 | $4.00 | $0.40 | $5.00 | — | $24.00 |
| gpt-6.2-astra | $6.40 | $0.32 | $8.00 | $16.00 | $32.00 |

有个不对称值得点出来：价目表给 `gpt-5.6-luna`、`gpt-5.6-terra`、`gpt-5.6-sol` 以及 6.1、6.2、6.3 系列都列了 12 小时写入价，**唯独基础版 `gpt-5.6` 只有 `cache_write`**。文档说 12 小时适用于 GPT-5.6 及之后，所以价目表比文档更保守。用哪个模型就查哪个。

## 实测：缓存确实命中，12h 开关半通

用 Poixe 的 Responses 端点，模型 `gpt-5.6-luna`、`gpt-5.6-terra`、`gpt-6.2-sol`：

| 测法 | 结果 |
|---|---|
| 908 token 的 developer 前缀，重复发 | `cached_tokens: 0`，低于 1,024 门槛，什么都没缓存 |
| 2,477 token 前缀，第二次请求 | `cached_tokens: 2,474`（99.9%），两次都报写入 0 |
| `prompt_cache_options: {"ttl": "12h"}` 共 8 次 | 6 次 200，**2 次 400** `prompt_cache_options is not supported on this model` |
| 被接受的 12h 请求 | `cache_write_tokens_details.ttl_12h_tokens` 一直是 **0**，无法证明真的写了 12 小时缓存 |
| 在 `/v1/chat/completions` 上传 `prompt_cache_options` | 200，收下了，而文档说 `ttl` 只在 Responses API |

那个 400 不是笔误：同一份请求体，前一次 400，紧接着重试就 200。成功的调用响应头带 `poixe-balancer-provider: cli2api`，失败的没有 provider 头，说明在到上游之前就被拒了。这里的路由是按请求走的，所以只有部分通道支持的参数会时好时坏——这该写重试，不是改配置。

`ttl_12h_tokens: 0` 不能当作「中转把它丢了」的铁证（普通 30 分钟命中的写入计数也是 0，而读取计数明显是准的），但它意味着你没法从响应里确认 12 小时真的生效。要验证就自己测：发一条 1,200 token 的前缀，等 40 分钟，再用不带 `prompt_cache_options` 的请求发一次，命中了就说明它撑过了默认窗口。

## 实际怎么用

- **先数 token 再谈优化。** GPT-5.6+ 上 800 token 的系统提示词永远不缓存，得把它顶到 1,024 个可见 token 以上，隐藏的 system 内容不算数。
- **前缀逐字节不变。** 同样的工具定义、同样的顺序、同样的指令。`prompt_cache_key` 对老模型的路由有帮助；5.6+ 上把可复用指令放进 `developer` 消息。
- **尾巴会变就用显式模式。** 在稳定上下文的末尾打断点，之后的变动内容按普通输入价算，不收写入费。
- **别默认付 2.5 倍买 12 小时。** 先量自己两次复用的间隔，聊天和 agent 循环都是 30 分钟量级的活。

Poixe 这把 key 在 `https://api.poixe.com/v1/models` 上仍是 188 个模型 ID，$5 起充，约 106 个带每日额度的免费模型，缓存输入也是同样的 8 折。

## 参考来源

- [OpenAI — Prompt caching](https://developers.openai.com/api/docs/guides/prompt-caching)（GPT-5.6+ 最少 1,024 可见 token、写入 1.25 倍 / 2.5 倍、读取 0.1 倍与 0.05 倍、显式断点、`prompt_cache_options.ttl`、`prompt_cache_retention`、缓存位置与 15 RPM 路由说明；2026-12-28 核对）
- 实测：`POST https://api.poixe.com/v1/responses` 与 `/v1/chat/completions`，2026-12-28 03:05–03:30 CST，`gpt-5.6-luna`、`gpt-5.6-terra`、`gpt-6.2-sol`，908 与 2,477 token 前缀，8 次 `ttl: "12h"`
- [Poixe AI 价格接口](https://backend.poixe.com/api/tool/price_v2) 与 [价格页](https://poixe.com/pricing)（`price_config` × 0.8：`gpt-6.2-astra` 8/0.4/10/20/40，`gpt-5.6` 5/0.5/6.25/—/30；2026-12-28 核对）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [免费模型](https://poixe.com/products/free)（188 个 ID、约 106 个免费、$5 起充；2026-12-28 核对）
- 站内相关：[中转提示缓存命中实测](/blog/posts/zh/prompt-cache-hit-test-relay/)、[Poixe 上的 Gemini 提示缓存](/blog/posts/zh/gemini-prompt-caching-poixe/)、[协议层 token 开销](/blog/posts/zh/protocol-token-overhead-relay/)
