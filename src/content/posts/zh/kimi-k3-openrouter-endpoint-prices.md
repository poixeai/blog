---
title: "Kimi K3 API 价格：OpenRouter 上 28 个端点输入价从 $0.153 到 $4.50，只有 8 个和官方同价（2026-12-30）"
pubDatetime: 2026-12-30T14:20:00Z
modDatetime: 2026-12-30T14:20:00Z
description: "月之暗面 kimi-k3 官方价 $3 输入 / $15 输出每百万 token。2026-12-30 查 OpenRouter 的端点表，同一个模型有 28 个端点、17 家供应商，输入价 $0.153 到 $4.50、输出价 $7.50 到 $22.50；最便宜的输入是 4-bit 量化主机而且缓存几乎没有折扣，1M 输入 + 1M 输出最便宜的是 spot 端点 $9.00。附完整排序、Balanced 路由怎么挑、以及 Poixe 8 折落在第几名。"
tags: [api-pricing, kimi, kimi-k3, openrouter, moonshot]
draft: false
ogImage: "../../../assets/images/blog/kimi-k3-openrouter-endpoint-prices-cover.png"
---

![OpenRouter 上 MoonshotAI Kimi K3 的供应商表](../../../assets/images/blog/kimi-k3-openrouter-endpoint-prices-cover.png)

*OpenRouter 的 `moonshotai/kimi-k3` Providers 页，2026-12-30 截图：Balanced 路由、105 tok/s，下面按预估请求份额排序的端点表。*

搜「Kimi K3 API 价格」看到 **$0.192/百万输入 token**？这个数字是真的，但它只是 28 行里的一行。2026 年 12 月 30 日查 OpenRouter 的端点接口，`moonshotai/kimi-k3` 一共返回 **28 个端点、17 家供应商**：输入价 **$0.153 到 $4.50**（差 29 倍），输出价 **$7.50 到 $22.50**，按 1M 输入 + 1M 输出直接算账单从 **$9.00 到 $27.00**。只有 8 个端点和月之暗面官方同价。

## 官方价是多少

Kimi K3 是 Kimi API 平台上 1,048,576 上下文的那个模型。下面数字来自月之暗面的 Model Inference Pricing 页面（2026-12-30 查）：

| 项目 | 每百万 token |
|---|---|
| 输入 | $3.00 |
| 输出 | $15.00 |
| 缓存命中（Cached Input） | $0.30 |
| 缓存写入，5 分钟 TTL | $3.00 |
| 缓存写入，1 小时 TTL | $6.00 |
| Batch API（kimi-k3、kimi-k3.1-pro） | 标准价 60% |

![platform.kimi.ai 上的 Kimi K3 系列价格表](../../../assets/images/blog/kimi-k3-openrouter-endpoint-prices-2.png)

*月之暗面 Model Inference Pricing 页，2026-12-30。K3 表里还有 kimi-k3.1-pro $2/$10、kimi-k3.2-flash $0.30/$1.20，本文对比的是 $3/$15 这一行。*

所以「Kimi K3 多少钱」的官方答案是 1M 输入 + 1M 输出 **$18.00**，缓存读是输入价的十分之一。

## 28 个端点，按真实账单排序

按每个端点标价的 1M 输入 + 1M 输出排序。量化格式是 OpenRouter 端点返回的字段，「未标注」表示供应商没声明。

| 供应商 / 标签 | 量化 | 输入 | 缓存读 | 输出 | 1M 入 + 1M 出 |
|---|---|---|---|---|---|
| Fireworks `fireworks/spot` | 未标注 | $1.50 | $0.150 | $7.50 | **$9.00** |
| Wafer `wafer/us` | mxfp4 | $0.517 | $0.243 | $10.66 | $11.17 |
| Inferact vLLM `inferact-vllm/us` | 未标注 | $1.09 | $0.170 | $11.80 | $12.89 |
| Particle AI `particle-ai/mxfp4` | mxfp4 | $2.28 | $0.230 | $11.39 | $13.67 |
| DigitalOcean `digitalocean` | 未标注 | $2.55 | $0.255 | $12.95 | $15.50 |
| Wafer `wafer` | mxfp4 | $0.192 | $0.182 | $15.90 | $16.09 |
| Wafer `wafer/fast`（priority） | mxfp4 | **$0.153** | $0.152 | $16.00 | $16.15 |
| Sail Research `sail-research/fp4` | fp4 | $0.345 | $0.173 | $16.58 | $16.93 |
| InferenceNet `inference-net/fp4` | fp4 | $1.18 | $0.118 | $15.75 | $16.93 |
| KT `kt/nvfp4` | nvfp4 | $2.00 | $0.200 | $15.00 | $17.00 |
| DeepInfra `deepinfra/mxfp4` | mxfp4 | $2.85 | $0.285 | $14.25 | $17.10 |
| Moonshot AI `moonshotai` | 未标注 | $3.00 | $0.300 | $15.00 | $18.00 |

剩下 16 个端点最高到 $4.50 输入 / $22.50 输出（顶格是 Parasail `fast`、Fireworks `us` 和 Fireworks `fast`）；正好 $3.00 / $15.00 的一共 8 个：Moonshot AI、Together、Fireworks、Parasail、Modal、BaseTen、River、Amazon Bedrock `us-east-2`。

## 为什么最便宜的标价不是最便宜的账单

**便宜输入那几行都是 4-bit 主机。** mxfp4、fp4、nvfp4 都是 4-bit 格式，集中在表格上半段。唯一不是 4-bit 的便宜行是 Fireworks 的 `spot` 端点——输入输出都最低（合计 $9.00），但它是 spot 计费的 SKU，拿它跑长时间 agent 任务之前，最好先跟官方端点做一次 A/B。量化托管不一定更差，但你比较的已经不是同一个东西了。

**缓存读会把排序打乱。** 月之暗面缓存命中 $0.30 对输入 $3.00，是 10%。Wafer 那个 $0.192 的输入行缓存读要 $0.182，是输入价的 95%——一个靠 prompt 缓存的重负载工作流，看着有 15 倍输入折扣，最后一算反而比 $3.00 端点（缓存 10%）更贵。如果你的 agent 每一轮都把长 system prompt 加仓库上下文重发一遍，就按缓存读价格排，别按输入价排。

**输出上限各不相同。** 多数端点 `max_completion_tokens` 是 943,718，Amazon Bedrock 只有 128,000，Alibaba 900,000，BaseTen 262,144。OpenRouter 只会路由到能承载你请求的 `max_tokens` 的供应商，所以把值设很大，可选池会悄悄收窄到贵的那一端。

## Balanced 路由不是「哪个最便宜就给谁」

OpenRouter 默认路由叫 Balanced，文档写得很清楚：它不是只比标价，而是综合实际有效价格（按真实缓存命中率和输入输出配比折算）、吞吐、首 token 时间、限流频率、可靠性，以及 tool call 是否规范。今天截的这张页面上，Particle AI（$2.28 / $11.39）拿了 17.6% 的请求，月之暗面自己的端点只有约 0.2%。

想让价格优先，就设 `provider.sort = "price"`（页面上对应 `Floor`）；`latency`、`throughput` 是另外两档，还有两个快捷写法 `:floor`、`:nitro`。`provider.only` 和 `provider.order` 可以钉死某家供应商。另外，只要某家的 prompt 缓存还热，后续轮次会继续留在同一家——想中途强制换家之前值得想一下。

## Poixe AI 落在什么位置

Poixe AI 上架了 `kimi-k3`，标价 **$2.94 输入 / $14.71 输出**每百万 token，按平台统一的 **8 折** 结算，实价 **$2.352 输入 / $0.232 缓存命中 / $11.768 输出**，1M 输入 + 1M 输出合计 **$14.12**：

- 比月之暗面官方 $18.00 **便宜 21.6%**，同一个模型 ID，一把 key 同时支持 OpenAI Chat Completions、OpenAI Responses 和 Anthropic Messages 三种协议。
- 放进上面 28 个端点里排**第 5 便宜**，前面是 Fireworks 的 spot SKU 和三个 4-bit 主机，后面是 DigitalOcean。
- 有一个维度比不了：Poixe 只有一个端点，不能按供应商、按量化格式、按 spot 挑。你如果就想要 Wafer 的 4-bit 价，或者要把供应商钉在欧盟，那正是 OpenRouter 路由开关的活。

Poixe 的 `/v1/models` 在 2026-12-30 返回 188 个 ID，充值 $5 起。

## 下单前

1. 自己拉一次 `/api/v1/models/moonshotai/kimi-k3/endpoints` 并记下日期——一周之内各家端点价格就能变动这么大。
2. 工作流吃 prompt 缓存就看缓存读价，输出多就看输出价。
3. 把线上流量切到某个 4-bit 端点之前，先拿你自己的评测跑一遍。

## 参考来源

- OpenRouter，[`/api/v1/models/moonshotai/kimi-k3/endpoints`](https://openrouter.ai/api/v1/models/moonshotai/kimi-k3/endpoints) 与 [Kimi K3 providers 页](https://openrouter.ai/moonshotai/kimi-k3/providers)（2026-12-30 拉取；28 个端点、17 家供应商、量化标注、缓存与上下文字段）
- OpenRouter 文档，[Provider Routing](https://openrouter.ai/docs/features/provider-routing)（2026-12-30 查；默认路由的输入项、`sort` 取值、`:floor` / `:nitro`、缓存粘性）
- 月之暗面，[Model Inference Pricing](https://platform.kimi.ai/docs/pricing/chat)（2026-12-30 查；kimi-k3 $3/$15、缓存输入 $0.30、5m/1h 缓存写入、Batch 60%）
- Poixe AI，[`/v1/models`](https://api.poixe.com/v1/models)、[pricing](https://poixe.com/pricing) 与价格表 `backend.poixe.com/api/tool/price_v2`（2026-12-30 拉取；`kimi-k3` 标价 $2.94/$14.71、8.0 折、188 个 ID、$5 起充）
