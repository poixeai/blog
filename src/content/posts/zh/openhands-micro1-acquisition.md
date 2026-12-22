---
title: "micro1 用 1 亿美元买下 OpenHands：9.6 万 star 的开源编程 Agent，拿免费额度换你的运行数据（2026 年 12 月）"
pubDatetime: 2026-12-22T04:20:00Z
modDatetime: 2026-12-22T04:20:00Z
description: "卖训练数据的 micro1 同意收购 OpenHands，交易含留任包超过 1 亿美元、以股票为主，媒体称这笔股票对 micro1 估值 80 亿美元。Graham Neubig 出任 VP of Research，Robert Brennan 负责把 OpenHands 和 Cortex 合并——而他们给出的第一个增长动作，是给「贡献 Agent 数据」的开发者发免费额度。"
tags: [openhands, micro1, acquisition, coding-agent, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/openhands-micro1-acquisition-cover.jpg"
---

![micro1 官方公告卡：micro1 acquires OpenHands](../../../assets/images/blog/openhands-micro1-acquisition-cover.jpg)

*micro1 的公告卡，2026 年 12 月 21 日。*

开源编程 Agent **OpenHands** 被 **micro1** 收购了。买方不是做开发工具的，而是卖「人类产出的训练数据」的公司。micro1 在 12 月 21 日的公告里写，交易含留任包价值**超过 1 亿美元**。

这个组合本身就是新闻点：一个编程 Agent 值九位数，是因为下一代模型最缺的训练数据不再是爬来的网页，而是 **Agent 真干活的记录**。

## 公告里写了什么

| 项目 | 内容 |
|---|---|
| 买方 | micro1（训练数据、Realm 平台、Cortex 评估） |
| 标的 | OpenHands（开源 Agent，MIT 协议） |
| 价格 | 超过 1 亿美元，含留任包 |
| 结构 | 以股票为主；Business Insider 称所发股票对 micro1 估值 80 亿美元 |
| 人员 | Robert Brennan（CEO）、Graham Neubig（联合创始人、CMU 教授）及约 25 名员工加入 |
| 职位 | Neubig 任 VP of Research；Brennan 负责把 OpenHands 与 Cortex 合并 |
| 规模 | 公告时 95,000+ GitHub star、6,000 万+ 下载 |

抢发这条消息的 Business Insider 补充：OpenHands 有 28 名全职员工，第三位联合创始人 Xingyao Wang 此前已离开；公司累计融资约 **2,340 万美元**（Madrona、富士通创投、Hugging Face 联合创始人 Thom Wolf 等）；而 micro1 在收购前就是 OpenHands **最大的客户之一**。SignalDesk 称 micro1 上一轮融资估值 40 亿美元——也就是说，它拿来付款的股票才是这单生意里升值的那部分。

到 12 月 22 日，仓库仍在 `OpenHands/OpenHands`（旧的 `All-Hands-AI` 组织会自动跳转），显示 96,061 star、12,931 fork，当天早上还发了 v1.58.0。没有任何归档迹象。

![2026 年 12 月 22 日的 OpenHands GitHub 仓库：96.1k star、12.9k fork、MIT 协议、v1.58.0](../../../assets/images/blog/openhands-micro1-acquisition-2.png)

*12 月 22 日的 OpenHands 仓库——还是 MIT，还在发版。*

## 一家数据公司为什么要买编程 Agent

micro1 的博文写得很直接：Agent 在生产环境里完成真实任务，才能看出「模型在受控环境之外的表现」，这类数据用来构建更真实的训练环境和评测。以前它得作为客户去买这个视角，现在它把工具本身买下来了。

面向企业的说法是个闭环：在客户自己的环境里跑 OpenHands，用 micro1 的 **Cortex** 打分，再把结果喂回去改进 Agent。公司把人类数据市场称为「每年 1 万亿美元」的机会。一个每天执行上千个多步任务的编程 Agent，是观察模型怎么失败的高效方式——而「失败」正是数据集中最贵的部分。

## 需要读两遍的那句：免费额度换「贡献数据」

公告结尾给现有用户开了个条件：

> "We're adding free product credits for developers who want to build with open source agents and contribute data that helps train the next generation of models."

Business Insider 的说法更具体：只要开发者**允许 micro1 把他们的编程交互交给 AI 模型开发商**用于训练，就可以免费或补贴价使用 OpenHands 编程产品。micro1 说细节「很快公布」，现有用户的产品体验不变。

这种交换并不新鲜（ChatGPT 的共享数据换免费额度、Gemini 免费层的条款都是同一形状），但编程场景更敏感：会话里有仓库名、报错堆栈、有时还有不小心粘进去的 Key。「用编程交互付费」的免费层，值得在点同意之前先看清遥测开关。

## 那该怎么办

如果你在不能外流的代码、或者客户 NDA 下的项目上用 OpenHands，三个习惯能挡掉大部分风险：

1. **搞清楚什么数据离开了本机。** 自托管的 OpenHands 只跟你配置的模型端点通信；端点用的是自己的 Key，交互记录就只在你和厂商之间。
2. **让模型流量走条款明确的通道。** 像 [Poixe AI](https://poixe.com/docs) 这样的中转，一个 Key 覆盖 186 个模型 ID（2026 年 12 月 22 日核对），要审计也只有一个地方；关键是端点是*你*选的，不是 Agent 厂商替你定的。
3. **拿免费额度前先读条款。** 这笔交易里的「免费额度」明确挂钩数据贡献；付费席位或自己的 API Key 才是没有附加条件的版本。

我们之前写过[OpenHands 自定义模型接入指南](https://poixeai.github.io/blog/posts/zh/openhands-custom-model/)，把本地 OpenHands 指到一个 OpenAI 兼容端点大约四行配置。如果 micro1 的免费额度想要你的日志，这四行就是替代方案。

## 参考来源

- [micro1 acquires OpenHands](https://www.micro1.ai/blog/micro1-acquires-openhands)，micro1 官方博客，2026-12-21
- [AI data lab Micro1 is buying the startup OpenHands for over $100 million](https://www.businessinsider.com/micro1-buys-coding-company-openhands-for-100-million-2026-12)，Business Insider，2026-12-21
- [Micro1 Acquires AI Agent Startup OpenHands for Over $100 Million](https://signaldesk.news/micro1-acquires-ai-agent-startup-openhands-for-100m)，SignalDesk
- [OpenHands/OpenHands](https://github.com/OpenHands/OpenHands)：star、fork、协议与 v1.58.0，2026-12-22 核对
- [OpenHands Raises $18.8M Series A](https://www.vcaonline.com/news/2025111804/openhands-raises-18-8m-series-a-to-bring-open-source-cloud-coding-agents-to-enterprises/)：此前融资背景
