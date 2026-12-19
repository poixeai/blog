---
title: "Gemini Helium 定价全解：单价还是 $1.50/$7.50，输出少 40%，每个任务到底省多少？"
pubDatetime: 2026-12-19T08:20:00Z
modDatetime: 2026-12-19T08:20:00Z
description: "Google 12 月 18 日发布 Gemini Helium，单价与 Gemini 4 Hydrogen 完全相同：输入 $1.50、输出 $7.50 / 百万 Token（思考算输出），缓存 $0.075。官方称默认档输出少 40%；但迁移有坑（thinking_budget 报 400、只支持隐式缓存、无 eu），独立测试在默认档反而多用了 39% 输出 Token。"
tags: [gemini, gemini-helium, api定价, google, thinking-levels]
draft: false
ogImage: "../../../assets/images/blog/gemini-helium-cost-cover.jpg"
---

![Gemini Helium 发布题图](../../../assets/images/blog/gemini-helium-cost-cover.jpg)

*Gemini Helium 于 2026 年 12 月 18 日发布，距上一代 Gemini 4 Hydrogen 上线才 36 天（题图来自 9to5Google 报道）。*

**2026 年 12 月 18 日**，Google 发布 **Gemini Helium**（`gemini-helium`），取代 11 月 12 日才上线的 Gemini 4 Hydrogen——上一代只活了 36 天。单价一分没动：**输入 $1.50 / 百万 Token，输出 $7.50 / 百万 Token（思考 Token 按输出计费），缓存命中 $0.075 / 百万 Token。**

那它便宜在哪？Google 的说法是：它少写字。

## 官方说了什么

- 默认思考档（**HIGH**）就能达到 Hydrogen 的最高智能分，同时**输出 Token 少 40% 以上**。
- 内部实时编码测试中，**MEDIUM** 档估算成本降 **20%–30%**；**XHIGH** 档编码轮次最多快 **2 倍**。
- 第三方 **Artificial Analysis Intelligence Index v5.1**：Helium XHIGH 档 **55 分**，Hydrogen **50 分**。
- 其余为 Google 自家测试数字：重复读文件 -54%、取消/回滚改动少 40%、SWE-sweep 9.1% vs 5.3%（mini-SWE harness）与 18.9% vs 13.5%（Antigravity CLI 并行子代理）、HLE-Diamond 64.7% vs 58.8%、Agents' Last Exam 74.3% vs 67.3%、GraphWalks 86.8% vs 58.5%、AutomationBench 52% vs 44%、AA-Briefcase 第 4（1,753 Elo，+190）。

![Google 的 Gemini Helium 基准测试图表](../../../assets/images/blog/gemini-helium-cost-2.jpg)

*Google 发布的 Helium 基准图（经 9to5Google，2026-12-18）。*

## 算一笔账：输出少 40%，到底省不省？

输出单价是输入的 5 倍，所以省多少取决于模型「写多少」——包括思考。一个假设算例：一次请求 2 万输入 + 8,000 输出（含思考），费用 = 20,000 × $1.50/1M + 8,000 × $7.50/1M = **$0.03 + $0.06 = $0.09**。输出若少 40%（降到 4,800），总价变 **$0.066**——降 27%，不是 40%，因为输入那半没变。按每天 1,000 次、跑 30 天算，就是 $2,700 降到 $1,980。

但如果你的活是「输入很长、输出很短」（分类、打标签、抽取），Helium 这套「少说话」几乎帮不上忙，账单大头在输入端。那里该用的是**隐式缓存**：4,096 Token 起、缓存命中打 95% 折扣，前提是把系统提示、代码上下文这类固定前缀放最前、别每次打乱。

## 迁移清单（来自 Google 官方文档）

| 变更 | 要做的事 |
|---|---|
| `thinking_budget` 被拒 | 返回 **HTTP 400**，改用 `thinking_level` |
| 五档思考 | `MINIMAL`（仅 API，Antigravity 无）、`LOW`、`MEDIUM`、`HIGH`（默认）、`XHIGH` |
| 缓存 | **只支持隐式缓存**（最低 4,096 Token，95% 读折扣）；不支持显式缓存 |
| 上下文 / 输出 | 合计 1,048,576 Token；单次最大输出 65,536，长解码可到 1M |
| SDK | 输出超 65,536 Token 需 `google-genai` **≥ 2.34.0** |
| 区域 | 只有 `global` 与 `us`，**不支持 `eu`**；EU 请用 `gemini-4-hydrogen` 或 `gemini-4-neon` |
| 采样 | `temperature` 等参数会被忽略 |
| 视频 | 默认 `AUTO`（短视频 `STATIC`，长视频 `AGENTIC`） |

独立实测还发现一处变化：处理 PDF 时，Helium 默认只发页面图像，不再自动带出文字层，需要显式请求 `content_layers` / `page_text`（后者会计费）。

## 反方实测：默认档反而多 39%

Google 的「少 40%」是拿 Helium 的默认档对比 **Hydrogen 的最高分档**。如果你现在的 Hydrogen 跑在默认档，这个对比不适用于你。

12 月 19 日，独立博客 TadadakCode 用 6 个可脚本判分的任务（cron 解析器、修 bug、邮件转 JSON、查日志、写 SQL、组合计数）在两个模型、`high`（默认）与 `low` 两档各跑一次，24 份答案全部正确。输出 Token：

| 档位 | Hydrogen | Helium | 差异 |
|---|---|---|---|
| high（默认） | 26,256 | 36,578 | Helium **多 39%**（6 题中 4 题更多） |
| low | 12,651 | 11,106 | Helium **少 12%** |

每个任务只跑一次，样本太小，不能当定论。但它说明了真正决定账单的是**思考档位**，不是模型名字。换模型时把档位一起调，再拿自己的流量按「每任务成本」重测。

## 一个时间窗口：Gemini 3.8 Flash 明年 1 月 1 日涨价

如果这两周在选便宜的主力模型：Gemini 3.8 Flash 目前是促销价 **$0.75 / $3.75**（每百万输入/输出 Token），到 **2026 年 12 月 31 日**截止；**2027 年 1 月 1 日**起涨到 **$1.50 / $7.50**，和 Helium 持平。攒着的批处理、离线评测，能提前跑就跑。

通过 OpenAI 兼容网关（例如 [Poixe AI](https://poixe.com/pricing)，一个 key 调 185 个模型、官网价 8 折）用 Gemini 的话，迁移前先看模型列表是否已上 Helium，切换后按每任务成本重测一遍。

## 参考来源

- Google Cloud, "Developer's guide to Gemini Helium"（2026-12-19 访问）：https://docs.cloud.google.com/gemini/platform/models/guides/gemini-helium
- 9to5Google, "Google announces 'Gemini Helium' to replace one-month-old Hydrogen"（2026-12-18）：https://9to5google.com/2026/12/18/gemini-helium/
- TadadakCode, "Gemini Helium vs Hydrogen: same price, 39% more tokens in my test"（2026-12-19）：https://tadadakcode.com/posts/gemini-helium-vs-hydrogen/
- Google AI Studio, Gemini 3.8 Flash 模型页与促销价（2026-12-19 核对）：https://ai.google.dev/gemini-api/docs/models/gemini-3.8-flash
