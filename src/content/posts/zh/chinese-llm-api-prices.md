---
title: "国产大模型 API 价格对比 2026：DeepSeek、Kimi、Qwen、豆包，8 折后每百万 token 多少钱"
pubDatetime: 2026-12-28T22:16:00Z
modDatetime: 2026-12-28T22:16:00Z
description: "把 DeepSeek、Kimi、Qwen、豆包四家共 18 个模型放在同一张表里：2026-12-29 快照、平台 8 折后的输入/缓存/输出单价、一个真实任务的成本，以及缓存价和峰谷价这两个容易踩的坑。"
tags: [pricing, deepseek, qwen, doubao]
draft: false
ogImage: "../../../assets/images/blog/chinese-llm-api-prices-cover.png"
---

![Poixe AI 价格页筛选到 DeepSeek：deepseek-flash、deepseek-v4-flash、deepseek-v4-pro，每行都有 8.0 折徽标](../../../assets/images/blog/chinese-llm-api-prices-cover.png)

*价格页筛选到 DeepSeek 的截图，2026-12-28 抓取。灰色带删除线的原价是厂商官方价，绿色是平台折后价。*

国产模型的单价是唯一还能按「几毛钱一百万 token」算账的地方：DeepSeek 的价格还是零头级别，Kimi 有一条专门调过的代码线，Qwen 的价格阶梯长得离谱，豆包最便宜那档几乎是白送。四家现在都能挂在同一个 OpenAI 兼容端点上，所以终于可以放在一张表里比较了。

下面这张表是 **2026 年 12 月 29 日**的快照，数据来自 Poixe AI 的公开价格接口 `backend.poixe.com/api/tool/price_v2` 和它的价格页，已经算上平台统一的 **8.0 折**——付 80%，也就是打八折。所有数字单位都是美元 / 每百万 token。

## 折扣怎么算的

按 Poixe 文档的说法，扣费分三步：先按厂商官方 token 单价算出官方费用，再乘以平台统一折扣，最后从余额里扣折后金额。文档给的例子是官方价 $1/1M tokens、平台 8 折：请求消耗 100 万 token，官方费用 $1，实际只扣 $0.8。

![Poixe AI 文档页：计费逻辑三步，以及 $1 打 8 折只扣 $0.8 的示例](../../../assets/images/blog/chinese-llm-api-prices-2.png)

*文档页写得很清楚：先算官方价，再打折扣，最后扣余额。2026-12-28 截图。*

两个补充。早年那套「等级越高折扣越多」的 Level 体系已经在 2026 年 12 月 8 日废除，现在每一行都是同一个 8.0 折徽标。文档还提到充值会锁定你充值时的折扣——也就是说你按什么价充进去，下次充值之前就按这个价扣。

`/v1/models` 在 2026-12-29 返回 **188 个模型 ID**，其中 DeepSeek 3 个、Kimi 5 个、Qwen 22 个、豆包 12 个。

## 每百万 token 单价（已打 8 折）

| 模型 ID | 输入 | 缓存命中 | 输出 |
| :--- | ---: | ---: | ---: |
| deepseek-flash | $0.2388 | $0.0048 | $0.9552 |
| deepseek-v4-pro | $1.0746 | $0.0358 | $3.2239 |
| kimi-k2.5 | $0.4720 | $0.0800 | $2.4720 |
| kimi-k2.6 | $0.7680 | $0.1280 | $3.1760 |
| kimi-k2.7-code | $0.7680 | $0.1520 | $3.1760 |
| kimi-k2.7-code-highspeed | $1.5280 | $0.3040 | $6.3520 |
| kimi-k3 | $2.3520 | $0.2320 | $11.7680 |
| qwen3-coder-480b-a35b-instruct | $0.6560 | — | $2.6240 |
| qwen3-235b-a22b | $0.2160 | — | $0.8800 |
| qwen-max | $0.2640 | — | $1.0560 |
| qwen-plus | $0.0880 | — | $0.2160 |
| qwen3-30b-a3b | $0.0800 | — | $0.3280 |
| qwen-long | $0.0544 | — | $0.2160 |
| qwen-turbo | $0.0320 | — | $0.0640 |
| doubao-seed-1-6-250615 | $0.0880 | — | $0.8800 |
| doubao-seed-1-6-thinking-250615 | $0.0880 | — | $0.8800 |
| doubao-seed-1-6-flash-250615 | $0.0160 | — | $0.1600 |
| doubao-1-5-pro-32k-250115 | $0.0880 | — | $0.2240 |

「—」表示价格接口里没有单列缓存命中价：Qwen 和豆包这些行 `cache` 字段是 0，也就是说缓存命中没有公开的折扣价，别默认它便宜。想还原官方标价就除以 0.8：deepseek-flash 折前是 $0.2985/$1.194，和 DeepSeek 官方峰时价 $0.3 输入 / $1.2 输出对得上，缓存价 $0.006 也和官方公布的缓存命中价一致——说明这个 8 折是老老实实按百分比算的。

## 一个任务大概多少钱

取一个「帮我审一遍这个模块」的典型任务：输入 100 万 token（全部未命中缓存），输出 20 万 token。

| 模型 ID | 成本 |
| :--- | ---: |
| doubao-seed-1-6-flash-250615 | $0.048 |
| qwen-turbo | $0.045 |
| doubao-seed-1-6-250615 | $0.264 |
| qwen3-235b-a22b | $0.392 |
| deepseek-flash | $0.430 |
| kimi-k2.5 | $0.966 |
| qwen3-coder-480b-a35b-instruct | $1.181 |
| kimi-k2.7-code | $1.403 |
| deepseek-v4-pro | $1.719 |
| kimi-k3 | $4.706 |

现在把 90% 的输入换成缓存命中。deepseek-flash 从 $0.430 掉到 **$0.219**；kimi-k2.7-code 从 $1.403 掉到 $0.849。缓存命中价是这张表里最大的杠杆，而 DeepSeek 在这一项上遥遥领先：每百万缓存 token $0.0048，Kimi 最便宜的也要 $0.0800，差了 16 倍。

## 三个容易踩的坑

**DeepSeek 的峰谷折扣不跟着中转走。** DeepSeek 官方文档列的是两个价：峰时和谷时，谷时是峰时的一半，峰时定义为 UTC 周一到周五 01:00–04:00 与 06:00–10:00（中国法定节假日除外）。Poixe 每个模型只挂一个价，而且这个价等于 DeepSeek 的峰时价。如果你的活本来就能排到谷时段批量跑，走官方直连还能再省一半；如果你是在北京时间白天交互式写代码，那中转这个单一价就是你实际要付的。

**模型 ID 在底下悄悄换过。** DeepSeek 的定价页写明 `deepseek-v4-flash` 和 `deepseek-v4-flash-vision-exp` 已经是退役旧名，现在由 **DeepSeek-V4.1-Flash-1214** 接管、仍按 Flash 计价。旧名照样能用，所以你不会有任何报错——但你上个月对着某个名字跑的评测，不代表今天这个名字背后的模型。

**中转目录不等于厂商目录。** 这张表里没有 GLM，这个快照里也没有 `kimi-k3.2-flash`——Kimi 最新的 Flash ID 是 12 月 28 日在 Kimi 自家平台上线的，当时还没出现在这个网关的 `/v1/models` 里。答应团队迁移之前，先查一遍 ID 列表。

## 怎么调

端点是 OpenAI 兼容的，一套配置就能覆盖四家：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"deepseek-flash","messages":[{"role":"user","content":"hi"}]}'
```

起充 **$5**，按美元结算，同一个余额也能拿去调 Claude 和 Gemini 的模型 ID——想在一个 agent 里混用几家也不用分开充值。

## 参考来源

- [Poixe AI 价格页](https://poixe.com/pricing) 与公开价格接口 `backend.poixe.com/api/tool/price_v2`，快照 2026-12-29
- [Poixe AI 文档：模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing)
- [DeepSeek API 文档：Models & Pricing](https://api-docs.deepseek.com/quick_start/pricing)
- [Poixe AI 模型目录](https://api.poixe.com/v1/models)，2026-12-29 共 188 个 ID
