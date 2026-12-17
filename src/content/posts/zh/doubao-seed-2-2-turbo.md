---
title: "豆包 Doubao-Seed-2.2-turbo 发布：1M 上下文、新增音频输入，价格还是 ¥3/¥15（2026）"
pubDatetime: 2026-12-17T08:20:00Z
modDatetime: 2026-12-17T08:20:00Z
description: "字节在火山方舟上线 Doubao-Seed-2.2-turbo（doubao-seed-2-2-turbo-261215）：输入 ¥3.00 / 输出 ¥15.00 每百万 tokens 不变，上下文从 256K 拉到 1,024K，新增音频输入 ¥45/M，缓存命中降到 ¥0.15，并带来首款 Coze 系列模型 coze-2-2-turbo-261215。附官方价格表、与 2.1-pro/2.1-turbo 对比和算账。"
tags: [doubao, bytedance, model-release, pricing]
draft: false
ogImage: "../../../assets/images/blog/doubao-seed-2-2-turbo-cover.png"
---

![火山方舟模型价格页中的 Doubao-Seed-2.2-turbo 一行](../../../assets/images/blog/doubao-seed-2-2-turbo-cover.png)

*截图：火山方舟「模型价格」页（2026-12-17 抓取）。在线推理（常规）表格第二行就是 Doubao-Seed-2.2-turbo，旁边是 Coze-2.2-turbo。*

字节这周在火山方舟上线了 **Doubao-Seed-2.2-turbo**，模型 ID 是 `doubao-seed-2-2-turbo-261215`，同时发布的还有 Coze 系列的第一款模型 `coze-2-2-turbo-261215`。这次真正值得看的不是降价——基础单价和 2.1-turbo 一模一样——而是 **1M 上下文和音频输入进了同一个 ¥3/¥15 的价位，缓存命中价还砍了一大截**。

## 这次到底发了什么

火山方舟 [模型发布公告](https://www.volcengine.com/docs/82379/1159178) 的 2026 年 12 月部分（页面更新于 2026-12-16）里，这一批有：

| 模型 ID | 类型 | 是什么 |
|---|---|---|
| `doubao-seed-2-2-turbo-261215` | 深度思考模型 | Seed 系列新一代，通用 Agent、办公与知识工作、多模态理解全面升级 |
| `coze-2-2-turbo-261215` | 深度思考模型 | Coze 系列首款，面向企业生产场景，重点增强 Coding 与 Agent |
| `doubao-seed-evolving` | 更新 | 新增音频输入，文本、图像、视频、音频统一理解 |
| `doubao-seed-world-1-0-preview-261215` | 世界模型 | 邀测 |
| `deepseek-v4-1-flash-261214` | 第三方 | DeepSeek 12 月 14 日版本，另有同权重的 `economy` 低价版 |

官方对 2.2-turbo 的描述集中在 Agent 场景：稳定的任务规划与工具调用，能端到端做信息调研、数据分析、长文档交付，并在推理效率和单位任务成本上做了优化。公告里没有放第三方 benchmark 分数。对开发者来说真正多出来的东西是 **1,024K 输入档位**和**音频输入**这一计费项。

## Doubao-Seed-2.2-turbo 每百万 tokens 价格

单位：人民币 / 百万 tokens，火山方舟在线推理（常规），2026-12-17 查自 [官方模型价格页](https://www.volcengine.com/docs/82379/1544106)：

| 模型 | 输入（非音频） | 输入（音频） | 缓存命中（非音频） | 缓存命中（音频） | 输出 |
|---|---|---|---|---|---|
| Doubao-Seed-2.2-turbo | ¥3.00 | ¥45.00 | ¥0.15 | ¥2.25 | ¥15.00 |
| Coze-2.2-turbo | ¥3.00 | ¥45.00 | ¥0.15 | ¥2.25 | ¥15.00 |
| Doubao-Seed-2.1-pro | ¥6.00 | — | ¥1.20 | — | ¥30.00 |
| Doubao-Seed-2.1-turbo | ¥3.00 | — | ¥0.60 | — | ¥15.00 |
| Doubao-Seed-2.1-lite | ¥0.80 | ¥12.00 | ¥0.16 | ¥2.40 | ¥2.70 |

表格里看不出来的几条：

- **缓存存储单独计费**：这几个模型都是 ¥0.017 / 百万 tokens / 小时。
- **低优推理（批量）半价**：输入 ¥1.50、音频输入 ¥22.50、输出 ¥7.50，缓存命中仍为 ¥0.15 / ¥2.25。
- **上下文档位写的是 `[0, 1024]`K**，2.1-turbo 是 `[0, 256]`K。这是 256K 到 1M 输入、且平铺计价的区别。

## 和 2.1-pro、2.1-turbo 比变了什么

对比 **2.1-pro**：文本输入、输出都砍半（¥6/¥30 → ¥3/¥15），非音频缓存命中从 ¥1.20 降到 ¥0.15，缓存输入便宜了 87.5%。对比 **2.1-turbo**：标价没变，但上下文从 256K 变成 1,024K，缓存命中从 ¥0.60 降到 ¥0.15（便宜 75%）。两个 2.1 模型都没有音频输入档，所以音频是新增能力，不是折扣。

按在线推理常规价算两笔账：

| 请求 | 算法 | 费用 |
|---|---|---|
| 100 万新输入 + 20 万输出 | ¥3.00 + 0.2 × ¥15.00 | ¥6.00 |
| 1000 万输入（90% 缓存命中）+ 50 万输出 | 100 万 × ¥3.00 + 900 万 × ¥0.15 + 50 万 × ¥15.00 | ¥11.85 |

第二行才是字节定价真正瞄准的场景：长而重复的 prompt——一个代码库、一份文档、带工具的系统提示——绝大部分 token 都是缓存读取。

## 在哪里调，以及中转上有没有

2.2-turbo 通过火山方舟调用（OpenAI 兼容接口，人民币计费）。目前还没被普遍镜像：2026-12-17 查 `GET https://api.poixe.com/v1/models`（共 186 个模型），里面 12 个豆包条目全部属于 `doubao-1-5`/`doubao-1.5` 和 `doubao-seed-1-6` 两代，**没有 `doubao-seed-2-2-turbo-261215`**。同一份列表里倒是有 DeepSeek 12 月 14 日的版本，叫 `deepseek-flash`。

所以今天就要用 2.2-turbo，得开火山方舟的号。如果你想要的是一份美元余额、一个 Key 同时调 Claude、GPT、Kimi、DeepSeek 和已经镜像的豆包模型，那就是中转——接口怎么拼看 [Poixe AI Base URL 指南](https://poixeai.github.io/blog/posts/zh/poixe-base-url-guide/)，为什么各平台模型 ID 不一样看[模型命名文档](https://docs.poixe.com/cn/api-reference/introduction/model-naming)。有没有上架，自己一条命令就能确认：

```bash
curl -sS https://api.poixe.com/v1/models | grep -o '"id":"doubao[^"]*"'
```

不管用不用豆包，这次发布有一点值得抄走：**价格不动、缓存更便宜、上下文翻四倍**，对 Agent 类负载比单纯降价更实在。如果你的 prompt 大部分是缓存前缀，该拿来算账的是 ¥0.15 那一行，不是 ¥3。

## 参考来源

- 火山方舟 — 模型发布公告，2026 年 12 月（更新于 2026-12-16）：https://www.volcengine.com/docs/82379/1159178
- 火山方舟 — 模型价格（2026-12-17 核对）：https://www.volcengine.com/docs/82379/1544106
- Poixe AI — 模型列表，186 个模型（2026-12-17）：https://api.poixe.com/v1/models
- Poixe AI 文档 — Base URL 与接口：https://docs.poixe.com/cn/api-reference/introduction/base-url

*以上单价为人民币 / 百万 tokens，不含税，于 2026-12-17 读取；中转上架情况为当日 `/v1/models` 的快照。*
