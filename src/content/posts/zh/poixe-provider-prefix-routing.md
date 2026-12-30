---
title: "Poixe 指定模型厂商怎么用：provider 前缀、default 路由与 23 个厂商标签的价格（2026-12-30 实测）"
pubDatetime: 2026-12-30T10:20:00Z
modDatetime: 2026-12-30T10:20:00Z
description: "模型名是 [前缀/]base_model[:free]。加 provider 前缀就把请求钉到一个上游，上游不可用会直接失败。拉取 2026-12-30 的价格数据：8 个系列、23 个厂商标签、188 个模型，两个标签会改价（siliconflow 不打折、cli2api 按 0.6 倍率），以及钉厂商前后该查什么。"
tags: [api-tips, api-gateway, routing, pricing]
draft: false
ogImage: "../../../assets/images/blog/poixe-provider-prefix-routing-cover.png"
---

![Poixe 文档：指定模型厂商（路由）](../../../assets/images/blog/poixe-provider-prefix-routing-cover.png)

*Poixe 文档的「指定模型厂商（路由）」页，2026-12-30 截取。整页就讲一件事：模型名前缀。*

大多数人调 `gpt-6.3-astra` 时不会想是谁在回答。把同一个字符串写成 `openai/gpt-6.3-astra`，这条请求的性质就变了：它要求中转固定走某一个上游，上游不可用时直接失败，而不是自动换一家。文档只有一页讲这个前缀，但页尾那句「指定厂商可能导致价格不同」很容易让人停下来问：到底会不会变贵？

## 一个模型名的三段结构

模型命名文档给的结构是 `[前缀/]<base_model>[:free]`：

| 写法 | 含义 |
|---|---|
| `gpt-6.3-astra` | 默认路由，平台按当前负载挑一个可用上游 |
| `default/gpt-6.3-astra` | 文档明确说和「不写前缀」等价 |
| `openai/gpt-6.3-astra` | 钉在 `openai` 上游，不兜底 |
| `:free` 后缀 | 文档里为免费模型保留的后缀。2026-12-30 的 `/v1/models` 返回 188 个 ID，里面一条带 `:free` 的都没有，所以别指望从模型列表读出免费标记 |

文档对失败态也写得很直白：指定厂商后，如果该厂商当前不可用，或者这个模型不支持你用的协议，「请求会失败」。默认路由用「多厂商均衡分发」换容量和可用性，代价是「不同供应商的响应细节可能略有差异」。

## 2026-12-30 实际有哪些厂商标签

公开价格接口 `backend.poixe.com/api/tool/price_v2` 是「系列 → 厂商标签 → 模型」三层。当天拉下来有 8 个系列（chatgpt、claude、deepseek、doubao、gemini、grok、kimi、qwen）、23 个厂商标签、188 个模型名 —— 和同一天 `/v1/models` 返回的 188 个 ID 完全对上。抽几个看：

| 模型 | 可指定的厂商标签（不含 default） | 官方价 输入/缓存/输出（$/1M） | 8 折后 |
|---|---|---|---|
| gpt-6.3-astra | 11 个：azure、openai、openrouter、cerebras、fireworks、groq、nebius、novita、together、chutes、cli2api | 8 / 0.4 / 40 | 6.40 / 0.32 / 32.00 |
| claude-sonnet-5-6 | 6 个：anthropic、aws-bedrock、aws-claude、azure、openrouter、cli2api | 2 / 0.1 / 10 | 1.60 / 0.08 / 8.00 |
| gemini-4-carbon | 3 个：google、vertex、openrouter | 4 / 0.2 / 20 | 3.20 / 0.16 / 16.00 |
| deepseek-v4-pro | 5 个：deepseek、aliyun、siliconflow、volcengine、chutes | 1.343 / 0.045 / 4.03 | 1.07 / 0.04 / 3.22 |
| kimi-k3 | 4 个：moonshot、aliyun、siliconflow、chutes | 2.94 / 0.29 / 14.71 | 2.35 / 0.23 / 11.77 |
| qwen3-8b | 3 个：aliyun、siliconflow、chutes | 0.08 / 0 / 0.27 | 0.064 / 0 / 0.216 |

## 指定厂商会不会更贵：两个例外

![poixe.com/pricing 的 ChatGPT 标签页：每行都有 8.0 折徽章、划掉的原价和折后价](../../../assets/images/blog/poixe-provider-prefix-routing-2.png)

*2026-12-30 的公开价格页：原价划掉，旁边是 8.0 折徽章和折后价。*

把整份价格表按模型对齐后，同一个模型在每个有报价的标签上是同一个官方价 —— `groq/gpt-oss-120b` 和 `default/gpt-oss-120b` 都是 0.15 输入 / 0.60 输出。折后倍率绝大多数是 0.8，两处例外：

- `siliconflow` 标签下的 qwen-long、qwen-max、qwen-plus 这几行倍率是 **1.0**，也就是不打折。如果你把请求钉到 `siliconflow/qwen-max`，比走默认路由贵 25%。
- `cli2api` 标签的倍率是 **0.6**，涉及 103 条 GPT/Claude 模型条目，看着比 8 折便宜一半。我们没测过普通 API Key 能不能直接调 `cli2api/<模型>`，文档也没介绍这两个标签 —— 把它当成路由标签，别当成优惠码。

## 钉厂商真正改变的是什么

价格反而是最小的一块。会变的有：

- **响应结构。** 价格文档说指定厂商后「按该厂商的标准定价与返回格式」计费和响应；Gemini 4 走 Google 原生接口和走 OpenAI 兼容接口，返回的壳并不一样。
- **是哪个上游在答。** 2026-12-27 实测 `gemini-3.8-flash` 时，原生 Gemini 端点的响应头 `poixe-balancer-provider` 是 `vertex`，OpenAI 兼容端点是 `google`。同一个模型，不同上游，响应头里能看到。
- **失败时的处境。** 钉住的请求不会改道，钉住的厂商挂了就是硬报错。文档「接入须知」还提到，每条请求日志都记录「实际厂商、Token 明细和总花费」，事后可以核对。
- **缓存落在谁家。** 这里的提示词缓存走亲和性路由，谁持有你的缓存前缀，钉与不钉可能不一样。

## 什么时候该钉

怀疑行为差异时钉：同一段 prompt 一边能过 schema 一边过不了、输出格式不一样、延迟突然变高想定位到具体上游。生产流量建议不钉 —— 多厂商池化本来就是为了吃掉某一家抽风，钉死等于把这层保险拆了。

钉之前做一次检查：确认这个标签下确实有该模型，顺便看一眼倍率。价格接口不需要鉴权，一个 GET 就够：

```python
import json, urllib.request
feed = json.load(urllib.request.urlopen("https://backend.poixe.com/api/tool/price_v2"))
for label, models in feed["claude"].items():
    if "claude-sonnet-5-6" in models:
        e = models["claude-sonnet-5-6"]
        print(label, e["price_config"], e["level_config"])
```

另外记住一点：旧的「等级（Level）」折扣体系已于 2026 年 12 月 8 日废除，文档说充值会锁定当时的折扣，下次充值可能按统一折扣调整 —— 今天看到的 0.8，只对你当前这笔余额生效。

## 参考来源

- Poixe 文档：[指定模型厂商（路由）](https://docs.poixe.com/cn/docs/models-pricing/provider-routing)、[模型命名](https://docs.poixe.com/cn/api-reference/introduction/model-naming)（2026-12-30 取）
- Poixe 文档：[模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing)（计费三步、多厂商定价说明、2026-12-08 等级体系变更）
- Poixe 文档：[接入须知](https://docs.poixe.com/cn/docs/get-started/prerequisites)（请求日志字段）
- `GET https://backend.poixe.com/api/tool/price_v2`、`GET https://api.poixe.com/v1/models`（均 2026-12-30 拉取）
- Poixe 文档：[提示词缓存（缓存亲和性路由）](https://docs.poixe.com/cn/api-reference/introduction/prompt-caching)
