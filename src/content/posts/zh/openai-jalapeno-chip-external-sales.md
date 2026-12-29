---
title: "OpenAI 准备把自研推理芯片 Jalapeño 卖给别的公司：13.4 PFLOP/s、216GiB HBM4、700W"
pubDatetime: 2026-12-29T09:45:00Z
modDatetime: 2026-12-29T09:45:00Z
description: "FT 2026-12-28 报道称，OpenAI 在 2027 年 IPO 前考虑把与 Broadcom 合研的推理芯片 Jalapeño 卖给外部客户。已经公开的部分（Hot Chips 规格、首份 InferenceX 成绩）、还没公开的部分（价格、买家、时间表），以及它到底能不能让 API 变便宜。"
tags: [openai, chips, broadcom, inference, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/openai-jalapeno-chip-external-sales-cover.png"
---

![OpenAI 在 Hot Chips 2026 第 32 页的 Jalapeño 规格：mxfp4 下 13.4 PFLOP/s、15.4 TB/s 与 216GiB 内存、700W，右侧封装图里能看到 6 颗 HBM4](../../../assets/images/blog/openai-jalapeno-chip-external-sales-cover.png)

*OpenAI 在 Hot Chips 2026（2026-08-25）展示的 Jalapeño 规格页：mxfp4×mxfp4 13.4 PFLOP/s、216GiB HBM4 / 15.4 TB/s、700W，2048 颗组成 27 EFLOP/s 系统。图片来源：OpenAI，Hot Chips 2026。*

2026 年 12 月 28 日，Financial Times 援引知情人士报道：OpenAI 正在考虑把与 Broadcom 一起做的推理芯片 **Jalapeño** 卖给 OpenAI 以外的公司。没有官方公告，没有价格，没有买家名单，没有出货时间，OpenAI 拒绝置评。到 12 月 29 日为止，整件事就是这样——最好把"报道"和"已经公开的事实"分开看。

## FT 报了什么，没报什么

报道把对外卖芯片放在"2027 年 IPO 前的几条新收入线"里，称 OpenAI 目标 2027 年上半年上市。后续报道对信息缺口说得很直白：36Kr 说对外销售收入、单价、会卖哪一代芯片、买家是谁，全都没有公开数据；Broadcom CEO Hock Tan 提到过的微软是部署伙伴，不是外部买家。至少目前没有人公开表示已经签约。

被反复引用来解释动机的两个数字，都是第三方算出来的、不是 OpenAI 披露的：上季度现金消耗约 **135 亿美元**，2027 年有约 **440 亿美元**的收入缺口（ZeroHedge 按 Chip Dispatch 引用的口径）。Broadcom 那边不那么虚：季度 AI 收入 **223 亿美元**、同比 +245%，并把 FY2027 的 AI 半导体指引上调到 1250 亿美元。

## 已经公开的部分

OpenAI 在 **2026-06-24** 发布 Jalapeño，叫它第一颗"Intelligence Processor"。当时的说法是：从零围绕 LLM 推理设计，从设计到量产准备只用了 **9 个月**（其中 OpenAI 自己的模型参与了加速），并且这是与 Broadcom 多代平台的第一代，计划 2026 年底开始部署。工程样品当时已经在目标频率和功耗下跑 **GPT-5.3-Codex-Spark**。

规格是 **2026-08-25** Hot Chips 上给的：

| Jalapeño | 单颗 ASIC | 2048 颗系统 |
|---|---:|---:|
| 矩阵算力（mxfp4 × mxfp4） | 13.4 PFLOP/s | 27 EFLOP/s |
| 内存 | 216 GiB HBM4，6 层堆叠 | 432 TiB |
| 内存带宽 | 15.4 TB/s | 32 PB/s |
| 功耗（额定） | 700 W | — |
| 扩展网络 | 本地 128 颗 @ 600 GB/s | 全局 2048 颗 @ 200 GB/s |

OpenAI 标称 700W，但说在公布的负载上实测持续功耗 **不高于 550W**——这个数字很重要，因为下面那份成绩单是按额定 TDP 折算的。

![吞吐/千瓦曲线：Jalapeño STP 对比 GB300 MTP，跑 DeepSeek R1 MXFP4，横轴分别是解码速度与端到端延迟](../../../assets/images/blog/openai-jalapeno-chip-external-sales-2.png)

*OpenAI 在 Hot Chips 上用 DeepSeek R1 比较 Jalapeño STP 与 GB300 MTP 的吞吐/千瓦前沿，700W 对 1400W 额定功耗。这是 OpenAI 自己跑的成绩。图片来源：OpenAI，Hot Chips 2026。*

## 这些数字是谁跑的

OpenAI 的"首份成绩"帖（8 月 25 日）是自家测试：跑在 SemiAnalysis 的公开基准 **InferenceX** 上，按各家的额定封装 TDP 归一化，对比对象是 1.4kW 级的 GB300。在 GPT-OSS 120B、DeepSeek R1、Kimi K2.5 1T 三个模型上，OpenAI 报告峰值吞吐下 **每瓦工作量高 1.5–1.9 倍**、**端到端延迟低 1.7–3.6 倍**。具体到 DeepSeek R1：混合吞吐 19,641 对 11,781 tokens/s/kW，端到端延迟 1.65 秒对 5.99 秒；Hot Chips 的"要点"页还给了交互性 2.1–4.1 倍、在上一代最佳 TBT 下每瓦性能 8.6–104.3 倍。

注意性质：厂商自测、厂商选的工况、三个公开模型、功耗分母用额定 TDP。目前没有独立的规模化复测；而一个 OpenAI 之外的买家，买到的其实是"为 OpenAI 自己的流量结构调优过"的架构。

## 为什么 economics 比芯片本身更重要

API 的价格最终来自推理成本。如果 OpenAI 用自家芯片做到 **1.5–1.9 倍的每瓦工作量**，它每服务一个 token 的成本就会降；如果这颗芯片对外卖，它就从"成本中心"变成 NVIDIA 在服务器市场上的对手。这是逻辑。但要看到时间表：Broadcom 的原型机 2026 年底才完成，OpenAI 与 Broadcom 的部署框架是 **到 2029 年 10GW**（2027 年约 **1.3GW**，2028 年超过 **5GW**），而 Chip Dispatch 报道全面量产要等到 **2028 年上半年**。对外销售无论长什么样，都是 2027–2028 年的事，而且自家容量优先。

## 对你今天的 API 账单意味着什么

12 月 29 日什么都没变：OpenAI 官方价没动，Jalapeño 也不是能下单的商品。真正该记进日历的日期在别处——2027-01-14 gpt-4o / gpt-4.1 下线，2027-03-01 gpt-6.2-astra 与 6.2-sol 的 Ultrafast 价格从 3 倍涨到 6 倍。

Poixe AI 当前快照（2026-12-29，已打 8.0 折）：**gpt-6.3-astra 输入 $6.40 / 输出 $32.00**、**gpt-6.2-sol $1.60 / $8.00**、**gpt-6-luna $0.08 / $0.40**（每百万 token），站内共 188 个模型 ID、$5 起充。上游推理变便宜，才会让这些数字往下走；卖芯片不是降价，别按它做预算。

## 参考来源

- OpenAI《OpenAI and Broadcom unveil LLM-optimized inference chip》，2026-06-24：https://openai.com/index/openai-broadcom-jalapeno-inference-chip/
- OpenAI《Jalapeño's first results show industry-leading speed and efficiency in AI inference》，2026-08-25：https://openai.com/index/jalapeno-first-results/
- OpenAI Hot Chips 2026 幻灯片（规格、吞吐/千瓦前沿、要点页），2026-08-25：https://hc2026.hotchips.org/assets/program/conference/day2/OpenAI%20Jalapeno%20-%20V2%20Final%20-%20HotChips%20_26.pdf
- Chip Dispatch《OpenAI plans to sell Jalapeño inference chips to third parties》，2026-12-29：https://chipdispatch.com/articles/openai-plans-to-sell-jalapeno-inference-chips-to-third-parties
- Daily AI Brief《FT: OpenAI plans to sell its custom inference chips to other companies》，2026-12-28：https://dailyaibrief.com/news/openai-plans-sell-custom-chips-third-parties-ft-abXLjylk
- OpenAI API 定价页与弃用页，2026-12-29 读取：https://developers.openai.com/api/docs/pricing 、https://developers.openai.com/api/docs/deprecations
- Poixe AI 价格接口与模型列表，2026-12-29 读取：`https://backend.poixe.com/api/tool/price_v2`、`https://api.poixe.com/v1/models`
