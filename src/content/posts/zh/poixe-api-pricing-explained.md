---
title: "Poixe API 价格怎么算：8 折之外还有缓存写入、272K 长上下文和 15 行成本脚本（2026 年 12 月）"
pubDatetime: 2026-12-26T16:14:00Z
modDatetime: 2026-12-26T16:14:00Z
description: "Poixe API 的报价是官方价 × 0.8，但真正扣费时：缓存写入比输入贵（1.25×）、GPT-6.x 超过 272K token 输入翻倍、Claude Haiku 5.5 超过 100K 翻 5 倍。公开的 price_v2 JSON 里有全部 188 个模型，这篇讲怎么读、为什么响应里的 usage.cost 不是你的账单，并附一个 15 行算价脚本。"
tags: [api-pricing, api-relay, cache, testing]
draft: false
ogImage: "../../../assets/images/blog/poixe-api-pricing-explained-cover.png"
---

![Poixe 文档：模型价格——先按官方价算、再打平台折扣、最后扣余额](../../../assets/images/blog/poixe-api-pricing-explained-cover.png)

*Poixe 文档的「模型价格」页（2026-12-27 截图）：先算官方费用，再打平台折扣，最后扣余额。*

「Poixe 上所有模型都是官方价 8 折」这句话对 188 个模型的输入、输出基础价来说没错，但只说了一半。一次 Claude Code 式的调用里，账单上最大的一行往往是**缓存写入**，它比新输入还贵；prompt 一长，GPT-6.x 的价格直接翻倍；接口返回的 `usage.cost` 也并不是你的折后账单。

12 月 27 日我拉了 Poixe 公开的价格数据，对照官方文档，并用 `https://api.poixe.com/v1/messages` 实际调了三个 Claude 模型，看响应里到底报了什么。

## 文档怎么说的

Poixe 的「模型价格」页写了三步计费：先按厂商官方价算出这次请求的官方费用，再在官方费用上乘平台折扣，最后从余额扣除折后金额。文档举的例子：官方用掉 $1，实际扣 $0.80。同一页还写明原来的「等级（Level）」体系已于 2026 年 12 月 8 日废除，统一成平台折扣；另外同一个模型名可能由多个上游通道提供，标准定价不同。

文档没逐条列出的，才是决定最终金额的那些行：缓存写入、长上下文加价、速度档位。

## 价格数据：1,389 条，default 路由 188 条

`GET https://backend.poixe.com/api/tool/price_v2` 不需要鉴权。2026-12-27 取回来是 394,829 字节：8 个厂商（chatgpt、claude、deepseek、doubao、gemini、grok、kimi、qwen）、23 个通道名、1,389 条模型记录。其中 `default` 路由有 **188 条**，跟当天 `GET /v1/models` 的 188 个 ID 对得上（chatgpt 75、claude 28、qwen 25、gemini 23、grok 17、doubao 12、kimi 5、deepseek 3）。

每个节点的结构是这样的：

```json
"gpt-6.3-astra": {
  "price_config": {"input":8,"cache":0.4,"cache_write":10,"cache_write_12h":20,"output":40},
  "level_config": {"2000":0.8},
  "billing": {"rows":[{"condition":"标准","components":[{"name":"输入","price":8}, ...]}, ...]}
}
```

188 条 default 记录的 `level_config` 全是 `{"2000": 0.8}`。`2000` 这个 key 是等级体系废除前的遗留字段，不是消费门槛，值才是当下的折扣倍数。两个坑：这份数据里还混着内部通道（有的写 0.6、有的写 1.0，几个备用通道干脆是 0——但 default 里没有一条是 0），所以别把 0 当成「免费模型」；模型名前加厂商前缀就会走那个通道的定价。

## 打完 0.8 折，每百万 token 多少钱

| 模型（default 路由） | 官方价 输入 / 缓存 / 输出 | ×0.8 后 |
|---|---|---|
| gpt-6.3-astra | 8 / 0.4 / 40 | 6.40 / 0.32 / 32.00 |
| gpt-6.2-sol | 2 / 0.1 / 10 | 1.60 / 0.08 / 8.00 |
| gpt-5.4-mini | 0.75 / 0.075 / 4.5 | 0.60 / 0.06 / 3.60 |
| claude-opus-5-6 | 4 / 0.2 / 20 | 3.20 / 0.16 / 16.00 |
| claude-sonnet-5-6 | 2 / 0.1 / 10 | 1.60 / 0.08 / 8.00 |
| claude-haiku-5-5 | 0.1 / 0.01 / 0.5 | 0.08 / 0.008 / 0.40 |
| gemini-helium | 1.5 / 0.075 / 7.5 | 1.20 / 0.06 / 6.00 |
| grok-4.7 | 2 / 0.5 / 6 | 1.60 / 0.40 / 4.80 |
| deepseek-v4-flash（高峰） | 0.2985 / 0.0060 / 1.194 | 0.2388 / 0.0048 / 0.9552 |

DeepSeek 的小数就是数据里的原值。它还有第二行：空闲时段（含周末）打五折——今天周日，走的就是那行。缓存价也乘 0.8，文档的缓存页写明了按厂商折后缓存价计费。

![Poixe 文档：缓存命中差异——缓存按上游账号生效，所以会把请求固定到同一通道](../../../assets/images/blog/poixe-api-pricing-explained-2.png)

*Poixe 文档的「缓存命中差异」页（2026-12-27 截图）：prompt cache 按上游账号生效，中转会把你的请求固定在同一通道；命中时按厂商折后缓存价计费。*

## 让账单变高的几行

- **缓存写入比输入贵。** Claude：5 分钟缓存写入是输入的 1.25 倍（Sonnet 5.6 为 2.5），1 小时是 2 倍（4）。GPT-6.3 Astra：30 分钟写入 10（1.25 倍），12 小时写入 20（2.5 倍）；GPT-6.2 Sol 是 2.5 和 5。
- **长上下文跳档。** GPT-6.x 超过 272,000 token：输入 8→16、输出 40→60，叠加 Fast（×2）就是 32 和 120。Grok-4.7 超过 200K：2→4、6→12。Claude Haiku 5.5 超过 100,000 token：整体 5 倍（0.1→0.5、0.5→2.5）。
- **速度档位再乘倍数。** gpt-5.4-mini 有 Fast ×2、Flex ×0.5；gpt-6.2-sol 有 Fast ×2、Ultrafast ×3；gpt-6.3-astra 有 Fast ×2。

## 一次 Claude Code 调用，逐行拆开

假设 `claude-sonnet-5-6`：新输入 1,000 token，缓存读取 20,000 token，写进 5 分钟缓存 4,000 token，输出 700 token。

| 项目 | 官方价 | 占比 |
|---|---|---|
| 新输入（1,000 × $2/M） | $0.0020 | 9.5% |
| 缓存读取（20,000 × $0.1/M） | $0.0020 | 9.5% |
| 缓存写入 5m（4,000 × $2.5/M） | $0.0100 | **47.6%** |
| 输出（700 × $10/M） | $0.0070 | 33.3% |
| **合计** | **$0.0210** | ×0.8 后 **$0.0168** |

同样 25,000 token 完全不用缓存，官方价是 $0.0570，折后 $0.0456——贵 2.7 倍。从缓存里读回 20,000 token，只花写进去的五分之一。缓存能不能命中还取决于 Poixe 的亲和性路由，文档说仍有可能 miss。

## 响应里的 usage.cost 不是你的账单

2026-12-27 实测，`max_tokens: 20`，提示词「Reply with one word: yes」：

| 模型 | 输入 | 输出 | `usage.cost` | 按官方价算 |
|---|---|---|---|---|
| claude-sonnet-5-6 | 17 | 4 | 7.4e-05 | 17×$2 + 4×$10 = 7.4e-05 |
| claude-haiku-5-5 | 17 | 5 | 4.2e-06 | 17×$0.1 + 5×$0.5 = 4.2e-06 |
| claude-opus-5-6 | 17 | 5 | 1.68e-04 | 17×$4 + 5×$20 = 1.68e-04 |

三个模型返回的 cost 都正好等于官方价；如果已经打过折，应该是 5.92e-05、3.36e-06 和 1.34e-04。Chat Completions 和 Responses 的响应里则完全没有 cost 字段。所以把 `usage.cost` 当成上游官方成本：乘 0.8 估算，再去账单页对账。

## 15 行算价脚本

2026-12-27 在 Node 26 下实测通过（要代理的话设 `HTTPS_PROXY` 和 `NODE_USE_ENV_PROXY=1`）：

```js
// node cost.mjs claude-sonnet-5-6 1000 20000 4000 700
const [model, fresh, read, write, out] = process.argv.slice(2).map((v, i) => (i ? Number(v) : v));
const data = await (await fetch('https://backend.poixe.com/api/tool/price_v2')).json();
const node = Object.values(data).map((v) => v.default?.[model]).find(Boolean);
if (!node) throw new Error('unknown model: ' + model);
const k = Object.values(node.level_config)[0]; // 0.8
const c = node.billing.rows[0].components;
const p = (key) => (c.find((x) => x.name.includes(key)) || {}).price || 0;
const usd = ((fresh * p('输入') + read * p('缓存读取') + write * p('缓存写入') + out * p('输出')) / 1e6) * k;
console.log(model, '$' + usd.toFixed(6), '(level x' + k + ')');
```

运行 `node cost.mjs claude-sonnet-5-6 1000 20000 4000 700`，输出 `claude-sonnet-5-6 $0.016800 (level x0.8)`。脚本读的是第一条计费行（标准档、5m/30m 缓存写入）；请求用了 Fast 或超过长上下文阈值时，把 `rows[0]` 换成对应那一行即可。

## 参考来源

- Poixe 文档 · 模型价格：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe 文档 · 缓存命中差异：https://docs.poixe.com/en/api-reference/introduction/differences/cache
- 价格数据：https://backend.poixe.com/api/tool/price_v2（2026-12-27 获取，394,829 字节）
- 模型列表：https://api.poixe.com/v1/models（2026-12-27 共 188 个 ID）
- 价格页：https://poixe.com/pricing
