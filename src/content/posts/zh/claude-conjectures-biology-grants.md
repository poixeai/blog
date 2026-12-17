---
title: "Anthropic 发布 Claude Conjectures：数百个 Claude 找到的生物学线索，每个猜想 12 万美元 + 10 万美元额度"
pubDatetime: 2026-12-17T20:10:00Z
modDatetime: 2026-12-17T20:10:00Z
description: "2026-12-17 Anthropic 公开 Claude Conjectures：分子生物学团队用 Claude Agent 团队在公开基因组数据里找到上万个候选发现，精选数百个开放给科学家，并设最高 1 亿美元基金，每个入选项目 12 万美元现金加 10 万美元 Claude 额度。"
tags: [anthropic, claude, ai-for-science, news]
draft: false
ogImage: "../../../assets/images/blog/claude-conjectures-cover.jpg"
---

![Claude Conjectures：Anthropic 用 Claude 找到的生物学线索开放目录](../../../assets/images/blog/claude-conjectures-cover.jpg)

*Anthropic 于 2026-12-17 发布的 Claude Conjectures。*

过去两个月，Anthropic 的分子生物学团队带着一支支 Claude Agent 团队翻公开的基因组数据。12 月 17 日公布的结果是：上万个候选发现，从中精选出的数百条做成开放目录 **Claude Conjectures**，以及一个最高 **1 亿美元**的基金，给愿意去验证这些线索的科学家。同一天还贴出了一篇带首批实验室结果的技术论文。

## 什么才算一条「猜想」

Anthropic 对这个词的定义很谨慎：有强证据支持、但还没被实验证实——比通常说的「假说」更成熟，而且经过人类科学家打磨。目录里每一条都写清一个具体主张、支撑证据、为什么重要、以及建议做什么实验。有些会被证伪，有些可能学界早就知道；Anthropic 的科学家说，平常一年能碰上「一把」这么强的想法就算走运了。

## Agent 团队是怎么干活的

- 数千个 Claude Agent 在公开的基因组和蛋白质结构数据上跑，通常只给一句高层指令：找任何新颖、反常、前所未有、如果为真会改变生物学认知或带来新工具的线索。
- Agent 自己分工——有的协调，有的临时请来做专项——很多检索据说现在还在跑。
- 核心方法之一叫「基因组凝视」（genome gazing）：把最多 64,000 个字母的原始 DNA 喂给 Claude，不让它用专业软件，直接找模式。只看序列，现在的模型往往就能推断蛋白质结构，有时连功能都能猜出来。
- 线索要过一套关卡：别的 Agent 挑刺、对着公开文献带引用核对、尝试复现分析、给「如果为真有多重要」打分，然后发到科学团队盯着的论坛；人类科学家再追问、挑战推理，一条线索才会变成正式猜想。
- 顺手放出两个工具：团队自建、收录数十亿蛋白质及其周边 DNA 的 `mgdb` 数据库做成公开 connector 给 Claude 用；Claude 参与设计的开源蛋白质形状比对工具 `VIA-align`，精度追平慢工具、速度接近快工具。

## 目录里都有什么

覆盖细菌、古菌、病毒、真菌、植物、动物。举几个例子：

| 线索 | 为什么值得看 |
|---|---|
| 遗传密码一次读 8 个字母（还有 4 个、16 个） | 挑战生物学「三个字母一组」的基本规则 |
| 一个被忽略、但在人类大脑里活跃的基因 | 近年来很少见的发现 |
| 约 60 条「天然基因编辑器」线索 | 有些细菌可能自带类碱基编辑的 DNA 编辑方式 |
| 人类细胞里的一种 RNA 剪接形式 | 可能与某些病毒感染后的自身免疫病有关 |
| 一个全新的鲨鱼嗅觉受体基因家族 | 可能解释鲨鱼为什么嗅觉这么灵 |
| 蜂鸟可能缺少杀伤性 T 细胞 | 对陆生脊椎动物来说很反常 |
| 面包霉菌把「碎掉的巨型病毒基因组」代代相传 | 几百个 DNA 小环不靠病毒外壳也能传下去 |

## 已经被实验室初步验证的 4 条

Anthropic 说实验室已有初步证据支持 4 条猜想：一个新发现的 RNA 引导 DNA 切割酶家族，团队给它起名 FRIDGE；困扰科学家 50 年的某个细菌酶的可能作用；珊瑚里的一个 DNA 切割酶；以及可能是动物界首次被描述的「自剪接」蛋白质。证据都写在那篇同日发布的技术论文里。

## 基金：12 万美元现金 + 10 万美元 Claude 额度

- **金额**：每个入选项目先给 12 万美元现金（其中最多 2 万美元可用于间接费用），再加 10 万美元 Claude 额度（走 AI for Science 项目）。
- **谁能申**：须挂靠学术或非营利机构并获机构批准，同时要有 Claude Enterprise 或 Team 套餐（包括面向科学家的 Claude Team 套餐）的访问权限。
- **规则**：每条猜想只发一份；实验室可以多申；申请表就贴在目录里每条猜想旁边；没有固定截止日期，1 月第一周开始审。
- **后续**：6 个月内公开进展（论文、预印本或公开数据集）可以再申请追加经费；实验由实验室自己设计、自己做，结果归实验室。
- **另外两个口子**：重启 guest investigators 项目（8–12 周与 Anthropic 科学家一起做自己的课题）；以及 Life Sciences Verification Program，给通过审核的机构开放 Claude Mythos、Opus、Sonnet，并配生物学研究适用的安全防护。

## 该怎么看这件事

目录是起点不是结论：「猜想」这个词用得很准，实验还得由有相关专长的人来设计和完成，Anthropic 自己实验室只验证了 4 条。帖子里引用的外部生物学家态度积极但有分寸——斯坦福 Michael Fischbach 说「科学家现在多了一个能想出值得做的主意的伙伴」，约翰霍普金斯的 Stephen Fried 说有几条观察让他「要多看两遍」。如果这条「Agent 出想法 + 基金出钱」的流水线能跑通，瓶颈会从想点子转到验证点子上。

## 参考来源

- [Introducing Claude Conjectures — Anthropic](https://www.anthropic.com/conjectures)（2026-12-17）
- [Anthropic News](https://www.anthropic.com/news)
- [Anthropic Research](https://www.anthropic.com/research)
- [Poixe AI 价格页](https://poixe.com/pricing)
