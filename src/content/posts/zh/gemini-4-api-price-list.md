---
title: "Gemini 4 API 价格一览：Carbon、Neon、Hydrogen、Helium 每百万 Token 多少钱（2026 年 12 月）"
pubDatetime: 2026-12-29T15:20:00Z
modDatetime: 2026-12-29T15:20:00Z
description: "2026 年 12 月 29 日核对的 Gemini 4 API 价格：gemini-4-carbon $4/$20、gemini-4-neon $3/$15、gemini-4-hydrogen 与 gemini-helium $1.50/$7.50（官方价），Poixe AI 上 8.0 折后分别为 $3.20/$16、$2.40/$12、$1.20/$6。附 1 月 1 日 Flash 涨价、1 月 12 日缓存写入新规和思考 Token 计费坑。"
tags: [gemini, google, api-pricing, llm-api]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-api-price-list-cover.png"
---

![Poixe 价格页筛选 gemini-4 后的三行模型与 8.0 折价格](../../../assets/images/blog/gemini-4-api-price-list-cover.png)

*Poixe 价格页筛到 `gemini-4`：原价划掉、旁边是 8.0 折后的价格。作者截图，2026-12-29。*

「Gemini 4」不是一个模型，也没有 `gemini-4-pro` 这个 ID。谷歌这一代用的是元素名——Carbon、Neon、Helium、Hydrogen——而 API 里只有前三个带 `gemini-4-` 前缀。如果你在搜 Gemini 4 的价格表，这篇就是：截至 **2026 年 12 月 29 日**，Poixe AI 上架的每一个 Gemini 4 模型 ID、官方价、Poixe 价，以及三条会改变实际单价的计费规则。

## 价格表

官方价取自 12 月 29 日读的[谷歌 Gemini Developer API 定价页](https://ai.google.dev/gemini-api/docs/pricing)（付费档，每百万 Token 美元）。Poixe 价是同一官价乘平台 8.0 折，同日用 Poixe 的价格接口（`price_v2`）核对过。

| 模型 ID | 谷歌 输入 / 输出 | 谷歌 缓存输入 | Poixe 输入 / 输出 | Poixe 缓存输入 |
| :--- | ---: | ---: | ---: | ---: |
| `gemini-4-carbon` | $4.00 / $20.00 | $0.20 | $3.20 / $16.00 | $0.16 |
| `gemini-4-neon` | $3.00 / $15.00 | $0.15 | $2.40 / $12.00 | $0.12 |
| `gemini-4-hydrogen` | $1.50 / $7.50 | $0.075 | $1.20 / $6.00 | $0.06 |
| `gemini-helium` | $1.50 / $7.50 | $0.075 | $1.20 / $6.00 | $0.06 |
| `gemini-3.8-flash` | $0.75 / $3.75（至 12/31） | $0.075 | $0.60 / $3.00 | $0.06 |
| `gemini-3.7-flash` | $0.75 / $3.75 | $0.075 | $0.60 / $3.00 | $0.06 |
| `gemini-3.6-flash` | $0.75 / $3.75（至 12/31） | $0.075 | $1.20 / $6.00 | $0.12 |

表里两处容易踩：`gemini-helium` **不带 `4-` 前缀**，虽然它和 Gemini 4 一起排在谷歌文档里，ID 直接复制别猜；Poixe 的 `gemini-3.6-flash` 挂的已经是涨价后的 $1.50/$7.50，而谷歌那边 12 月 31 日前还是 $0.75/$3.75——1 月 1 日之前走谷歌官方，3.6 Flash 比 Poixe 便宜一半。

## 四个模型分别是干什么的

![谷歌定价页上的 Gemini Carbon：输入 $4.00、输出 $20.00，仅隐式缓存，没有免费档](../../../assets/images/blog/gemini-4-api-price-list-2.png)

*谷歌自家 Gemini Carbon 条目，就是表格里 $4/$20 那一列的出处。作者截图，2026-12-29。*

| 模型 | 谷歌官方描述 | 谷歌免费档 |
| :--- | :--- | :--- |
| Gemini Carbon | 能力最强的推理模型：复杂软件工程、深度数学与科研、自主多步 Agent，长解码到 1M Token | 无 |
| Gemini Neon | 前沿智能、端到端完成快：软件工程、知识工作、科研，统一 1M 上下文 | 无 |
| Gemini Helium | 高频负载、并行子 Agent、日常复杂任务，五档思考强度，默认处理视频 | 有（免费） |
| Gemini Hydrogen | 日常编程与 Agent 工作流，统一 1M 上下文、长解码到 1M Token | 有（免费） |

这一代退场的名字是 Argon，已由 Carbon 取代（详见[Gemini 4 Argon 为什么退役](/blog/posts/zh/gemini-4-argon-deprecated-carbon/)）。网上有教程让你填 `gemini-4-pro`，那是错的——旗舰就 Carbon 和 Neon 两个。

## 一个月实际花多少钱

同一个负载套四个模型：每月 3000 万输入 Token，其中 10% 命中缓存（2700 万新读 + 300 万缓存读），800 万输出 Token：

| 模型 | 官方价 | Poixe（8.0 折） |
| :--- | ---: | ---: |
| `gemini-4-carbon` | $280.00 | $214.88 |
| `gemini-4-neon` | $210.00 | $161.16 |
| `gemini-4-hydrogen` / `gemini-helium` | $105.00 | $80.58 |
| `gemini-3.7-flash` / `gemini-3.8-flash` | $52.50 | $40.38 |
| `gemini-3.8-flash`（1 月 1 日起） | $105.00 | $80.76 |
| `gemini-3.6-flash`（Poixe 今天） | $105.00 | $80.76 |

## 三个计费坑

**1. 思考 Token 按输出计费。** 谷歌定价页写明：模型处理的每一个 Token 都计费，包括思考 Token；开启搜索接地时，内部工具的系统指令和函数声明也计费。Carbon 一次「只回 300 字」的请求，账单上可能是几千个输出 Token。另外 Carbon 和 Neon 完全没有免费档。

**2. 只有隐式缓存，1 月 12 日改规则。** Carbon、Neon、Helium、Hydrogen 只支持隐式缓存，明确写着不支持显式缓存。页面挂了一条警告：2027 年 1 月 12 日起，所有 Gemini 4 模型缓存写入按 **基础输入价 1.25 倍** 计费，95% 命中折扣（0.05 倍）的默认最低 TTL 5 分钟，可提前关闭缓存写入。Gemini 走中转的缓存命中实测见[Poixe 上的 Gemini 提示缓存](/blog/posts/zh/gemini-prompt-caching-poixe/)。

**3. Flash 在 2027 年 1 月 1 日翻倍。** `gemini-3.8-flash` 和 `gemini-3.6-flash` 从 $0.75/$3.75 涨到 **$1.50/$7.50**，缓存从 $0.075 到 $0.15，缓存存储从每百万 Token 每小时 $0.50 到 $1.00。上面那个负载正好 2 倍（Poixe 上 $40.38 → $80.76）。1 月的预算如果按今天的 Flash 价算，现在就得改。

和价格无关但要知道：打开 Google Search 接地每月有 5,000 次免费检索（Gemini 3 及以后共用），之后每 1,000 次 $14，且 Carbon、Neon、3.8 Flash 的免费档用不了。

## 在 Poixe 上怎么调这些 ID

截至 2026 年 12 月 29 日，Poixe 的 `/v1/models` 有 188 个模型 ID，`gemini-4-carbon`、`gemini-4-neon`、`gemini-4-hydrogen`、`gemini-helium` 都在其中。OpenAI 兼容入口：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gemini-4-neon","messages":[{"role":"user","content":"Reply with OK"}]}'
```

同一把 Key 也能走 Gemini 原生协议：`POST https://api.poixe.com/v1beta/models/gemini-4-neon:generateContent`，头带 `x-goog-api-key`。$5 起充，8 折在扣费前算，顺序见 [Poixe 计费文档](https://docs.poixe.com/en/docs/models-pricing/pricing)；协议细节见 [Poixe base URL 指南](/blog/posts/zh/poixe-base-url-guide/)。

说句实话：谷歌自己的 API 里，Helium 和 Hydrogen 在免费档是**完全免费**的（代价是谷歌可用这些内容改进产品），付费档也没有起充门槛。Poixe 的优势是付费模型打 8 折、一把 Key 覆盖 188 个模型、不用开 Google Cloud 账单——而不是把 Helium 卖得比零还便宜。

## 参考来源

- [Gemini Developer API pricing](https://ai.google.dev/gemini-api/docs/pricing)，2026-12-29 读取（Carbon、Neon、Helium、Hydrogen、3.8 Flash、3.6 Flash 各表及 1 月 12 日缓存写入警告）
- [Poixe AI 价格页](https://poixe.com/pricing) 与 `https://backend.poixe.com/api/tool/price_v2`，2026-12-29
- `https://api.poixe.com/v1/models` —— 188 个 ID，2026-12-29
- [Poixe 文档：计费方式](https://docs.poixe.com/cn/docs/models-pricing/pricing)
- [Poixe 文档：Google Gemini Content 协议](https://docs.poixe.com/cn/api-reference/text-api/google-gemini-content/overview)
