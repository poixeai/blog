---
title: "Gemini 提示词缓存实测：4096 token 起步、95% 折扣，和时有时无的 cached_tokens（2026-12）"
pubDatetime: 2026-12-27T08:45:00Z
modDatetime: 2026-12-27T08:45:00Z
description: "Gemini 只做隐式缓存，门槛 4096 token，Gemini 4 命中部分打 95% 折扣。我们在 Poixe 上用同一个前缀测了 4 个 Gemini 模型、两种协议、门槛上下两个长度：不到 4096 token 完全不缓存、也不报错；超过之后命中会出现在 usage.prompt_tokens_details.cached_tokens 或 cachedContentTokenCount，但只覆盖约 59% 的前缀。附价格、省钱算术和 2027-01-12 的缓存写入涨价。"
tags: [gemini, prompt-caching, api-gateway, pricing]
draft: false
ogImage: "../../../assets/images/blog/gemini-prompt-caching-poixe-cover.png"
---

![Google AI Studio 文档「Context caching」页：隐式缓存，Gemini 4 命中部分便宜 95%](../../../assets/images/blog/gemini-prompt-caching-poixe-cover.png)

*Google 的 Context caching 文档页（aistudio.google.com/docs/caching，2026-12-27 截图）：隐式缓存在 Gemini 4 上打 95%、Gemini 3 打 90%，但输入要越过 4096 token 门槛；2027 年 1 月 12 日起，Gemini 4 的缓存写入按基础输入价的 1.25 倍计费。*

GPT 和 Claude 的缓存测试很好写，因为那两家几乎任何重复前缀都能缓存。Gemini 有三处不一样，会把常见的假设打破：Gemini 4 只有**隐式缓存**、有一个 **4096 token 的最低输入门槛**、而且命中数在两种协议里用**不同的字段名**上报。所以我把同一段前缀，按门槛上和门槛下两个长度，分别打到 Poixe 的 OpenAI 兼容接口和 Gemini 原生 `generateContent` 接口上。

## 怎么测的

- **时间**：2026-12-27 16:05–16:40 CST，一个 Poixe Key；接口是 `https://api.poixe.com/v1/chat/completions` 和 `https://api.poixe.com/v1beta/models/<id>:generateContent`（带 `x-goog-api-key`）。
- **门槛下**：一段 44 词的段落反复拼，system 块共 1,552 词，折合 1,673–1,710 个 prompt token。
- **门槛上**：同一段落继续拼到 4,656 词，折合 5,000–5,038 个 prompt token。
- **调用**：每个模型、每个接口各 3 次，间隔 4 秒，system 块完全相同，user 消息只有一句「Reply with the single word OK.」，`max_tokens: 16`。
- **模型**：`gemini-4-neon`、`gemini-4-hydrogen`、`gemini-helium`、`gemini-3.8-flash`。

## 不到 4096 token：完全不缓存，也不报错

| 模型 | prompt token | 命中上报 | 成功次数（耗时） |
| :--- | ---: | :--- | :--- |
| `gemini-3.8-flash` | 1,673 | 无 | 3/3：4.8 s、2.9 s、4.2 s |
| `gemini-4-neon` | 1,710 | 无 | 3/3：2.3 s、2.7 s、3.2 s |
| `gemini-4-hydrogen` | 1,710 | 无 | 1/3：50.8 s（另两次 55 s 超时） |
| `gemini-helium` | 1,710 | 无 | 1/3：17.1 s（另两次 55 s 超时） |

没有报错、也没有「低于门槛」的提示：OpenAI 格式的 `usage` 里干脆不出现 `prompt_tokens_details`，原生格式里不出现 `cachedContentTokenCount`。两种接口共 24 次约 1,700 token 的请求，没有一次报出缓存命中。这跟 Google 文档写的一致（Gemini 4 Neon/Carbon/Helium/Hydrogen 与 Gemini 3.8 / 3.6 Flash 的最低输入都是 4096 token），所以不是中转站的问题——但也意味着，一个 2,000 token 的系统提示词就算一天重发 200 次，那 95% 的折扣一分也拿不到。

## 超过 4096 token：命中会出现，但只覆盖约 59% 的前缀

价格都是每百万 token 的官方原价，Poixe 的 8 折（×0.8）在账单上对每一项都生效。Gemini 4 缓存输入是原价的 0.05 倍、Gemini 3.8 Flash 是 0.10 倍，网关价格表里也是这个数：`gemini-4-neon` $3.00 / 缓存 $0.15，`gemini-helium`、`gemini-4-hydrogen` $1.50 / $0.075，`gemini-3.8-flash` $0.75 / $0.075。

| 模型 / 接口 | 第 1 次 | 第 2 次 | 第 3 次 |
| :--- | :--- | :--- | :--- |
| `gemini-4-neon`，Chat Completions | 60 s 超时 | 5,038 token，无命中 | 5,038 token，**命中 2,969** |
| `gemini-3.8-flash`，Chat Completions | 60 s 超时 | 5,001 token，无命中 | 5,001 token，无命中 |
| `gemini-helium`，Chat Completions | 5,038 token，无命中 | 无命中 | 无命中 |
| `gemini-4-neon`，原生接口 | 5,038 token，无命中 | 无命中 | 无命中 |
| `gemini-3.8-flash`，原生接口 | 5,000 token，**命中 2,960** | **命中 2,965** | **命中 2,965** |

有两个细节值得记住。一是字段名：OpenAI 格式把命中写在 `usage.prompt_tokens_details.cached_tokens`，原生格式写在 `usageMetadata.cachedContentTokenCount`（还多一个 `cacheTokensDetails` 数组）——客户端只读一个字段的话，会以为缓存从来没生效。二是命中不是整个前缀：5,000–5,038 token 里命中 2,960–2,969，约 59%，两个模型都是这个比例。Google 文档称隐式缓存是「尽力而为」，条目会被容量和路由踢掉、不保证整段命中，所以一段重复文本的前缀大概只能吃到六成。

![Poixe 文档「提示词缓存（缓存亲和性路由）」：缓存绑定在渠道上，不能跨渠道共享](../../../assets/images/blog/gemini-prompt-caching-poixe-2.png)

*Poixe 的缓存亲和性路由页：用户 + 模型 → 渠道的绑定 5 分钟强制失效、最多 100 次请求、渠道一报错就解除（docs.poixe.com，2026-12-27 截图）。*

同一个前缀，两种接口的命中还不一致：`gemini-3.8-flash` 在 Chat Completions 上两次都没报命中，换原生接口三次全中；`gemini-4-neon` 反过来。Poixe 的[缓存亲和性文档](https://docs.poixe.com/cn/api-reference/introduction/prompt-caching)解释了原因：缓存绑在单个上游账号上，亲和绑定（5 分钟 TTL、最多 100 次、渠道报错即解除）只是尽力优化。测试时在不同接口之间切换，就可能落到另一个渠道上。

## 真实能省多少

用 `gemini-4-neon`，同一个 5,038 token 前缀连发 20 次，每次输出 16 token，第 2 次起每次命中 2,969 token：

| | 只算输入，原价 | 8 折后 | 省 |
| :--- | ---: | ---: | ---: |
| 完全无缓存 | $0.302 | $0.242 | — |
| 每次命中 2,969 token | $0.142 | $0.113 | −53% |

同样算 `gemini-helium`（输入 $1.50/M、缓存 $0.075/M）：不缓存一次 $0.0075，缓存后 $0.0033，也是约 −56%。省 53% 而不是 95%，原因就是只命中了一部分：前缀里 59% 拿到缓存价，其余仍按新输入计费。

## 时间点和几个坑

- **2027 年 1 月 12 日**：Gemini 4 所有模型的缓存**写入**改为按基础输入价的 1.25 倍计费，换来的是 95% 读取折扣的默认 5 分钟 TTL。Google 说可以提前关掉缓存写入——关掉之后，就没有折扣可读了。
- **低于门槛等于零**。4096 token 不是建议值，我们 1,700 token 的前缀在两个方向都没命中。系统提示词短的话，缓存根本不是一个可用的省钱杠杆。
- **Gemini 4 只支持隐式缓存**，老 Gemini 上那种显式 `cachedContent` 对象拿不到，客户端没法把缓存钉住或延长。
- **TTL 是尽力的**：内存里最长 24 小时，Gemini 4 可能把被踢掉的前缀写进加密 SSD 再存 12 小时。两次请求隔得太久，命中就没了。
- **账单粒度看不出来**。响应里的字段是唯一逐次确认，记得读出来记进日志。

## 实操清单

1. 把稳定内容（系统指令、参考文档、工具 schema）放最前面，总输入先做到 4096 token 以上，再谈折扣。
2. 读 `prompt_tokens_details.cached_tokens`（Chat Completions）和 `cachedContentTokenCount`（原生接口），把命中率记下来；重复文本前缀大概只能拿到 60%。
3. 一个业务固定一个接口、一个模型；亲和绑定只有 5 分钟、100 次。
4. 2027-01-12 之后重新算账：Gemini 4 的缓存写入要加 1.25 倍。

## 参考来源

- Google AI Studio：[Context caching](https://aistudio.google.com/docs/caching)（隐式缓存、4096 token 门槛、95% / 90% 折扣、2027-01-12 缓存写入变更），2026-12-27 查阅。
- Poixe 文档：[缓存命中差异](https://docs.poixe.com/cn/api-reference/introduction/differences/cache)、[提示词缓存（缓存亲和性路由）](https://docs.poixe.com/cn/api-reference/introduction/prompt-caching)。
- Poixe 价格数据：`https://backend.poixe.com/api/tool/price_v2`（各模型原价与缓存价，`level_config` 为 0.8），2026-12-27 抓取。
- 实测数据：2026-12-27 16:05–16:40 CST 对 `api.poixe.com` 的 39 次请求，token 数与缓存字段取自每次响应。
