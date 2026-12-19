---
title: "OpenAI 模型 28 小时写出 Kimi K3 芯片内核：Etched 硬件跑到 97% 性能上限（2026 年 12 月）"
pubDatetime: 2026-12-19T06:20:00Z
modDatetime: 2026-12-19T06:20:00Z
description: "OpenAI 与芯片公司 Etched 公布早期结果：模型只看硬件文档，就从零写出 Kimi-K3 Gated MLA 内核并在 28 小时内优化到 97% roofline；还把 Kimi K3、DeepSeek-V3.1 的已有内核提速 14%–116%。数字、原理与尚未验证的部分都在这里。"
tags: [openai, etched, inference, ai-chips]
draft: false
ogImage: "../../../assets/images/blog/etched-kernel-cover.png"
---

![From better models to faster inference with Etched 官方封面](../../../assets/images/blog/etched-kernel-cover.png)

*OpenAI 公告《From better models to faster inference with Etched》官方封面（2026-12-18）。*

2026 年 12 月 18 日，OpenAI 和 AI 芯片创业公司 **Etched** 公布了一组合作早期结果：把 Etched 的编程模型和芯片架构文档交给 OpenAI 的模型——这套架构不在模型的训练数据里——模型就能给它写推理软件。最抓眼球的一条：从零写出的 Kimi-K3 Gated MLA 内核，**28 小时优化到 97% 的 roofline**。

如果你通过 API 用过 Kimi K3 或 DeepSeek，这篇讲的是模型下面那一层：决定你的 Token 到底多快吐出来的软件。

## OpenAI 与 Etched 公布的数字

| 工作项 | 起点 | 结果 | 耗时 |
|---|---|---|---|
| Kimi-K3 Gated MLA 内核 | 只有硬件文档，从零写 | 达到估算 roofline 的 97%，余弦相似度 >0.999 | 28 小时 |
| Kimi-K3 2.8T prefill | 已由资深内核工程师和 AI agent 调优过的代码 | 单芯片吞吐 +14.21%，余弦相似度 >0.999 | 30 小时 |
| DeepSeek-V3.1 671B decode | 已有实现 | +27%（1 并发）、+49%（16 并发）、+116%（256 并发） | 未写 |
| Kimi KDA decode 内核 | 工程师调优基线 | 8 并发下再快 21.25% | 未写 |

decode 几项的 KL 散度都在 0.015 及以下，说明输出分布和原版很接近。

## 内核和 roofline 是什么

Kimi K3 这样的模型是一长串数学运算，每个运算在芯片上是一个小程序，叫**内核（kernel）**。快内核和慢内核算出的结果一样，快的更早跑完，同一块芯片就能服务更多请求。

给一颗新芯片写好内核，历来是慢工出细活：每颗芯片对内存、计算单元都有自己的规矩，工程师得先把它学明白，写第一行代码才有意义。**Roofline** 是给定负载在这颗芯片上的性能上限估算，由算力和内存带宽决定；达到它的 97%，意思是软件已经接近硬件理论上能跑到的水平。

## 模型是怎么做的

按 OpenAI 的说法，模型从 Etched 的文档出发，用**硬件上实测的反馈**来判断哪些改动有效——写一版、跑一遍、量一量、再改。OpenAI 把这组结果定位为模型能泛化到训练数据之外的算力平台：原本要团队做几周甚至几个月的内核工程，现在按小时、按天算。

prefill 那一行有个值得留意的细节：起点已经是「资深内核工程师和 AI agent 共同调优过」的代码，所以 14.21% 是在强基线上再提的，不是和粗糙版本比。

## 哪些还没被验证

- **所有数字都来自 OpenAI 自己**，没有第三方复现；公告只给相对提升和 roofline 百分比，没给绝对吞吐（每秒多少 Token）。
- **OpenAI 自己称之为「早期结果」**。Etched 的第一代系统还在走向量产，这不是生产部署。
- **评测面很窄**：一个注意力内核、一个 2.8T 模型、一个 671B 模型，加几个并发点。换别的内核和模型是否成立，公开信息里没有答案。

## 为什么值得关注

每颗新 AI 加速卡上市前都要配一整套内核软件，模型才跑得快。如果模型能一天写出像样的第一版、再自己调优，芯片厂从流片到可用的周期会缩短——而推理成本（API 账单的大头）也就更有下降空间。

这也是一种不太一样的模型能力实测：不是做选择题，而是给一块从没见过的硬件写出能跑、能被数值校验的代码。

Etched 的硬件今天还租不到 API，但公告里的模型是现成的。Kimi K3 在 Poixe AI 上按官方价 8 折计费，2026-12-19 查询为输入 $2.35 / 输出 $11.77（每百万 Token）；Poixe 一个 `https://api.poixe.com/v1` 接口共 185 个模型（约 106 个免费），$5 起充。公告里点名的 DeepSeek-V3.1 不在 Poixe 列表中，现在上架的是 V4 系列。

## 参考来源

- [OpenAI — From better models to faster inference with Etched](https://openai.com/index/faster-inference-with-etched/)
- [Etched 在 X 上转发合作结果](https://x.com/Etched/status/2134054038295675020)
- [Poixe AI 模型列表接口](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)
- [Poixe AI 文档](https://docs.poixe.com)
