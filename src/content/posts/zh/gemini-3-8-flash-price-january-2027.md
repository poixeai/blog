---
title: "Gemini 3.8 Flash 价格 1 月 1 日翻倍：输入 $0.75 变 $1.50，Poixe 现在多少钱（2026）"
pubDatetime: 2026-12-28T02:10:00Z
modDatetime: 2026-12-28T02:10:00Z
description: "Google 的 Gemini 3.8 Flash 和 3.6 Flash 将于 2027 年 1 月 1 日涨价：输入 $0.75→$1.50、输出 $3.75→$7.50，缓存读取和存储都翻倍。涨前涨后各花多少钱、有哪些替代，以及 12 月 28 日查到的 Poixe AI 八折价（gemini-3.8-flash $0.60/$3.00，gemini-3.6-flash 已是 $1.20/$6.00）。"
tags: [gemini, gemini-3-8-flash, api-pricing, google, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/gemini-3-8-flash-price-january-2027-cover.png"
---

![Google AI Studio 价格页：Gemini 3.8 Flash 标准价，2026 年 12 月 31 日前 $0.75，2027 年 1 月 1 日起 $1.50](../../../assets/images/blog/gemini-3-8-flash-price-january-2027-cover.png)

*Google AI Studio 的 Gemini 3.8 Flash 价格表，2026 年 12 月 28 日截取：优惠价到 12 月 31 日为止。*

如果你在调 `gemini-3.8-flash` 或 `gemini-3.6-flash`，给 12 月 31 日设个提醒。Google 价格页写得明白：两个 Flash 模型在 **2026 年 12 月 31 日**之前是尝鲜价，**2027 年 1 月 1 日**起全部翻倍。离现在只剩四天——这篇把涨什么、真实工作量涨多少钱、以及中转站 Poixe AI 今天挂的是什么价一次说清。

## 2027 年 1 月 1 日到底涨什么

Google 价格页（12 月 28 日核对）在 **Gemini 3.8 Flash** 和 **Gemini 3.6 Flash** 两栏下挂的是同一组带日期的价格：

| 项目（标准版、付费层，每百万 token） | 2026-12-31 前 | 2027-01-01 起 |
|---|---|---|
| 输入 | $0.75 | **$1.50** |
| 输出（含思考 token） | $3.75 | **$7.50** |
| 上下文缓存读取 | $0.075 | **$0.15** |
| 上下文缓存存储（每百万 token / 小时） | $0.50 | **$1.00** |
| 免费层 | 免费 | 免费（不变） |

![Google AI Studio 价格页 Gemini 3.6 Flash 一栏：同样是 $0.75→$1.50、$3.75→$7.50，2027 年 1 月 1 日生效](../../../assets/images/blog/gemini-3-8-flash-price-january-2027-2.png)

*同一页面的 Gemini 3.6 Flash 一栏（12 月 28 日截图）：日期和数字一模一样。3.6 Flash 现在被标为上一代 Flash。*

Batch、Flex、Priority 几个标签页也按同一日期翻倍（Google Cloud 价格页对 3.8 Flash、3.7 Flash、3.6 Flash 都写了 12 月 31 日前 $0.75/$3.75、1 月 1 日起 $1.50/$7.50）。所以别指望切 Batch 或 Flex 躲过涨价：1 月 1 日之后的 Batch 价，正好等于现在的标准价。

## Poixe AI 现在挂什么价（12 月 28 日快照）

Poixe AI 按官方价 **8 折**计费，**$5 起充**，OpenAI 兼容入口是 `https://api.poixe.com/v1`，Anthropic Messages 入口是 `https://api.poixe.com`（不带 `/v1`）。它公开的价格表（`https://backend.poixe.com/api/tool/price_v2`，2026-12-28 10:00 CST 查询）目前是：

| Poixe 上的模型 ID | 表价（输入 / 缓存 / 输出） | Poixe 8 折 | 若跟随 1 月 1 日新价 |
|---|---|---|---|
| `gemini-3.8-flash` | $0.75 / $0.075 / $3.75 | **$0.60 / $0.06 / $3.00** | $1.20 / $0.12 / $6.00 |
| `gemini-3.6-flash` | $1.50 / $0.15 / $7.50 | **$1.20 / $0.12 / $6.00** | 已经是新价档 |
| `gemini-4-hydrogen` | $1.50 / $0.075 / $7.50 | **$1.20 / $0.06 / $6.00** | 不变 |
| `gemini-3.5-flash-lite` | $0.30 / $0.03 / $2.50 | **$0.24 / $0.024 / $2.00** | 不变 |

单位是美元 / 百万 token；表里 Gemini 各项的 `level_config` 都是 `0.8`，这就是「8 折」那一列的来历。

注意一个不对称：`gemini-3.6-flash` 已经挂上了涨价后的官方价（折前 $1.50/$7.50），而 `gemini-3.8-flash` 还是即将到期的 $0.75/$3.75。说明 Poixe 是按模型逐个同步价格的——别指望 1 月 1 日零点一到 3.8 Flash 就自动换，但更别按旧价做预算。

## 真实工作量涨多少钱

用 Google 官方价算两个例子：

| 每月用量 | 现在 | 2027 年 1 月 1 日起 |
|---|---|---|
| 100 万输入 + 20 万输出 | $1.50 | **$3.00** |
| 1000 万输入（90% 命中缓存）+ 30 万输出 | $2.55 | **$5.10** |

两种情况都是正好翻倍，因为缓存读取和输出一起翻了。按今天 Poixe 的 8 折快照，第一种负载在 `gemini-3.8-flash` 上是 **$1.20**；如果新表价继续乘 0.8，就是 $2.40。缓存重的第二种是 **$2.04**，之后 $4.08。

## 三个把账单压平的办法

- **用 Gemini 4 Hydrogen 替 Flash。** Google 给 Hydrogen 的标价就是 $1.50 输入 / $7.50 输出——和涨价后的 Flash 正好持平——但缓存读取只要 $0.075，是 Flash 新价的一半。Poixe 上对应 $1.20 / $0.06 / $6.00。一个坑：从 **2027 年 1 月 12 日**起，Google 对所有 Gemini 4 模型的缓存写入按输入价的 1.25 倍收费，默认 5 分钟 TTL；Gemini 4 没有显式缓存存储那一项，只有隐式缓存。
- **简单的那 80% 交给 Gemini 3.5 Flash-Lite。** 标价 $0.30 / $2.50（Poixe $0.24 / $2.00），只有四分之一价，而且不受 1 月 1 日调整影响。分类、抽取、短摘要走它，难调用 Flash。
- **能等一小时的走 Batch / Flex。** 它们永远是标准价的一半，所以 1 月 2 日提的批处理任务，价格和今天走标准版差不多。

## 动手改配置前怎么核对

代码不用改，模型 ID 还是 `gemini-3.8-flash` 和 `gemini-3.6-flash`。先看网关上有哪些模型：

```bash
curl -s https://api.poixe.com/v1/models | grep -o '"id":"gemini-3\.[678]-flash"'
```

12 月 28 日这个接口共返回 188 个模型 ID，两个 Flash 都在。最小调用和以前一样：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gemini-3.8-flash","messages":[{"role":"user","content":"ping"}],"max_tokens":16}'
```

用官方 key 或 Vertex 部署的，翻倍同样适用；用中转站的，直接问对方 1 月 1 日用哪份表价。最该避免的事，是在预算表里把「每百万输入 $0.75」写死，然后 1 月看账单才发现不对。

## 参考来源

- [Gemini Developer API pricing（Google AI Studio）](https://aistudio.google.com/docs/pricing)——Gemini 3.8 Flash 与 3.6 Flash 带日期的价格行，2026-12-28 截取
- [Gemini Enterprise Agent Platform pricing（Google Cloud）](https://cloud.google.com/gemini-enterprise-agent-platform/generative-ai/pricing)——12 月 31 日前 $0.75/$3.75、1 月 1 日起 $1.50/$7.50（3.8 Flash、3.7 Flash、3.6 Flash）
- [Gemini 4 caching and pricing changes](https://aistudio.google.com/docs/caching)——2027-01-12 起缓存写入 1.25 倍，默认 5 分钟 TTL
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与价格表 `https://backend.poixe.com/api/tool/price_v2`，均于 2026-12-28 查询；[Poixe 价格页](https://poixe.com/pricing)、[免费模型](https://poixe.com/products/free)
