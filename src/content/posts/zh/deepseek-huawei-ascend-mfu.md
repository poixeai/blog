---
title: "DeepSeek 的华为卡：算子张量利用率 98%+、团队 MFU 95%+，一位研究员的 2026 年终总结（2026 年 12 月）"
pubDatetime: 2026-12-29T16:25:00Z
modDatetime: 2026-12-29T16:25:00Z
description: "DeepSeek 算子工程师刘胜与 12 月 27 日的年终总结：华为平台 Attention 算子张量单元利用率 98%+，团队把华为卡上的算子优化到 95%+ MFU。配合 12 月 14 日官方更新日志「NVIDIA 与昇腾 950DT 联合训练 V4.1-Flash-1214」、五个公开基准和两个内部评测集的数字，以及官方还没披露的部分。"
tags: [deepseek, huawei, ascend, llm-api]
draft: false
ogImage: "../../../assets/images/blog/deepseek-huawei-ascend-mfu-cover.png"
---

![凤凰网科技报道 DeepSeek 研究员年终总结的页面](../../../assets/images/blog/deepseek-huawei-ascend-mfu-cover.png)

*凤凰网科技 2026 年 12 月 28 日的报道页，两处加粗分别是「华为卡算子优化到 95%+ MFU」和「张量单元利用率 98%+」。作者截图，2026-12-30。*

2026 年 12 月 14 日，DeepSeek 的 API 更新日志轻描淡写地写了一句：新模型是**在 NVIDIA 和昇腾 950DT 上联合训练的**。12 月 27 日晚，一位 DeepSeek 算子工程师发了年终总结，给这句话配上了数字：华为卡上团队做到 **95%+ MFU**，他自己写的华为平台 Attention 算子做到 **98%+ 张量单元利用率**。这篇把他说了什么、官方确认了什么、还没披露什么分开讲清楚。

## 年终总结里的数字

这篇年终总结叫《在这广袤的原野上，在这时代的浪潮中》，12 月 27 日晚发在个人微信公众号，作者是 **刘胜与**，北京大学 2021 级图灵班、北大超算队队长，2025 年 4 月加入 DeepSeek，做机器学习系统与算子设计优化。凤凰网科技、观察者网、澎湃新闻 12 月 28 日都做了报道。他今年 9 月 14 日那篇《我不得不把才华埋葬在昨天》微信公众号阅读 10 万+、上过知乎热榜第一，当时他是 DeepSeek V4.1 主 Attention 算子负责人。

| 总结里的说法 | 数字 | 时间 |
| :--- | :--- | :--- |
| 他写的华为平台 Attention 算子 张量单元利用率 | 98%+ | 2026 上半年 |
| 团队在华为卡算子上的 MFU（「今年公司来了很多华为卡」） | 95%+ | 2026 年内 |
| 夏天手工写算子带来的端到端提速 | 约 10% | 2026 夏天 |
| 当时写一个算子的周期 | 设计 1 天、编写 1 天、调试半天、优化 2–3 天 | 2026 夏天 |

这些数字没有出现在 DeepSeek 的官方公告里，出自一位工程师的个人文章；MFU 又和模型形状、batch、统计口径强相关。当「自述」看，别当审计过的成绩单。

## 官方那一半：12 月 14 日

DeepSeek 自己发出来的内容在 API 更新日志里，12 月 14 日那条原文是：

> "DeepSeek V4.1 Flash was jointly trained on NVIDIA and Ascend 950DT GPUs and has been updated to the latest version DeepSeek-V4.1-Flash-1214. The new model is now live across Web, App & API. The API calling method and pricing remain unchanged — simply use `deepseek-flash` to access the latest model."

![DeepSeek API Change Log 页面上 2026-12-14 那条 NVIDIA 与昇腾 950DT 联合训练的更新](../../../assets/images/blog/deepseek-huawei-ascend-mfu-2.png)

*DeepSeek 自己的 Change Log，2026-12-30 截图：12 月 14 日条目里点名 NVIDIA 和昇腾 950DT。*

同一条更新还列了 5 个公开基准和 2 个内部评测集。公开的对比 1017 版：

| 基准 | V4.1-Flash-1214 | 相对 1017 |
| :--- | ---: | :--- |
| Terminal Bench 4.1 | 61.1 | 38.9 → 61.1 |
| Terminal Bench Science 0.1 | 46.5 | 新增 |
| SWE-sweep | 13.1 | 新增 |
| OSWorld V2.1 | 83.3* | 74.9 → 83.3 |
| THU-ResearchMath | 65.7 | 私有测试集 |

真正和这篇故事有关的是两个内部评测集：**Internal-RSI-Infra-Bench**（分布式并行与通信、强化学习基础设施、Agent Harness 开发、容错存储、大规模集群故障与性能排查）和 **Internal-Ascend-Kernel-Bench**——专门考模型能不能为**昇腾 950DT** 写对、写快底层算子。据 IT 之家、澎湃转述，昇腾算子题解决率从 V4 Pro 的 **6.7%** 到 V4.1-Flash-1017 的 **50.0%**，再到 V4.1-Flash-1214 的 **65.3%**；RSI Infra 基准通过率 **48.1%**，加速比提升到 **3.57 倍**。同样要注明：这是 DeepSeek 内部评测集，没有公开题库和复现脚本；英伟达卡与昇腾卡的使用比例、训练时长、成本，官方都没披露。

## 「大睡理论」那一段

文章后半段讲的是：模型会写算子之后，算子工程师怎么办。刘胜与的说法是，2026 上半年他还在手工写算子，下半年 AI 先从外围活干起，然后渗透进最核心的算子设计与编写环节。他现在的工作是教 DeepSeek 的模型写算子——看执行轨迹、做训练数据、打磨技能、给反馈——并且清楚这可能在几个月后让自己的岗位失去意义。

这也是今年国内 AI 圈「大睡理论」的背景：养好身体，等更强的模型出来，眼下的难题自然解决。他的回答是：对自己这种做算子库维护、教 AI 写算子的人，「大睡」等于慢性自杀，因为这部分工作本身就是递归循环的一环——「如果现在不做，那届时的模型就不会到来」。他预计 2027 年 AI 会继续重塑一个又一个行业、随具身智能进入物理世界，递归自我改进（RSI）的飞轮不会停，「27 年年底的 AI 会强大到我们难以想象」。至于为什么留在 DeepSeek，他的说法是希望模型能力的提升能切实转化为普通人生活质量的进步。

## 对 API 用户意味着什么

账面上：**暂时什么都不变**。12 月 14 日 DeepSeek 明确说调用方式和价格没变，接口名还是 `deepseek-flash`，旧的 `deepseek-v4-flash` 名字也继续路由到 1214 版。Poixe 上 `deepseek-v4-flash` 的标价是每百万 Token 输入 $0.2985 / 输出 $1.194（缓存 $0.00597），8.0 折后 **$0.2388 / $0.9552**（缓存 $0.00478），2026-12-30 用 `price_v2` 核过。对比一下：DeepSeek 自家错峰价是 $0.15 / $0.60，各条路的差价见 [DeepSeek V4.1 Flash API 价格](/blog/posts/zh/deepseek-v4-1-flash-api-price/)。

更长远的解读：如果昇腾真的进了量产模型的训练闭环，DeepSeek 的迭代节奏对出口管制的依赖就比一年前小了。这是供给端的故事，不是降价承诺——权重在 Hugging Face 上 MIT 开源，1M 上下文、384K 最大输出，价格从 12 月 14 日至今没动过。

## 还没公开的部分

- 英伟达卡和昇腾卡的比例、集群规模、训练时长、成本：官方一项都没说。
- 95%+ MFU 是整个算子库还是挑出来的算子：文章没写。
- 两个内部基准的独立复现：题库和脚本没公开。
- 为这几个 MFU 数字所做的 7 月到 12 月的算子优化，会不会体现在下一代模型的价格或延迟上：未知。

## 参考来源

- [凤凰网科技：DeepSeek研究员再发文：今年来了很多华为卡……（2026-12-28）](https://i.ifeng.com/c/8zERpGhcLhN)
- [观察者网 / China on China：DeepSeek Researcher: Many Huawei Chips Arrived This Year（2026-12-28）](https://chinaonchina.com/article/deepseek-researcher-many-huawei-chips-arrived-this-year-big-sleep-is-like)
- [澎湃新闻：DeepSeek V4.1更新，通过英伟达和昇腾950DT联合训练（2026-12-14）](https://thepaper.cn/newsDetail_forward_34697704)
- [IT之家：DeepSeek 携手华为开发评测集，昇腾效率暴涨 3.57 倍（2026-12-15）](https://ithome.com/1/041/933.htm)
- [DeepSeek API Change Log，2026-12-14 条目](https://api-docs.deepseek.com/updates/)，2026-12-30 读
- [Hugging Face：deepseek-ai/DeepSeek-V4.1-Flash-1214](https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1214)（MIT 许可、1M 上下文）
- `https://api.poixe.com/v1/models` 与 `https://backend.poixe.com/api/tool/price_v2`，2026-12-30 读
