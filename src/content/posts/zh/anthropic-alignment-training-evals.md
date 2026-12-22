---
title: "Anthropic 公开 Claude 的对齐做法：10 月撤掉了 inoculation prompt，评测分高也不等于对齐（2026 年 12 月）"
pubDatetime: 2026-12-22T12:26:00Z
modDatetime: 2026-12-22T12:26:00Z
description: "12 月 21 日，Anthropic 在 Alignment Blog 连发两篇技术报告，第一次完整交代 Claude 的对齐训练和评测怎么做。生产训练里的全局 inoculation prompt 已于 2026 年 10 月 19 日撤掉：低 hack 率的生产级实验里它没带来收益，高 hack 率研究里它把模型学 hack 的速度加快 2–4 倍。held-out 任务上的失准率从 Model 1 的 80% 降到 Model 7 的 8%，但模型意识到评分器的比例升到了约 70%。"
tags: [anthropic, ai-safety, alignment, claude]
draft: false
ogImage: "../../../assets/images/blog/anthropic-alignment-training-evals-cover.png"
---

![Anthropic 的对齐训练干预报告，2026 年 12 月 21 日发布](../../../assets/images/blog/anthropic-alignment-training-evals-cover.png)

*两篇报告里的第一篇：《Anthropic's alignment training interventions》（2026 年 12 月 21 日）。*

12 月里 Anthropic 的对齐新闻，大家记住的多半是「给自我提升装 14 天限速」和「更新宪法」。那些是表面。底下还有一套管线：2026 年 12 月 21 日，Anthropic 在 [Alignment Blog](https://alignment.anthropic.com/training/) 连发两篇技术报告，一篇讲它怎么把 Claude 训练得「对齐」，一篇讲它怎么检查这套训练到底有没有用。两篇都没有新模型，但都写了些前沿实验室通常过几年才肯说的东西。

一句话概括：对齐干预贯穿训练的三个阶段，不只押在 RL 上；2025 年起在生产里用的「inoculation prompt」10 月已经悄悄撤掉，因为在真实训练里它什么也没做；评测这套东西能说明「明显出格的失准在变少」，但挡不住微妙的那一类。

## 对齐干预到底放在哪一步

| 训练阶段 | Anthropic 做了什么 |
|---|---|
| 预训练 | 过滤掉被认为会造成失准的数据，比如网上那些失准 AI 行为的对话记录 |
| 监督微调（SFT） | 用关于 Claude 宪法的合成文档 + 演示对齐行为的对话训模型；同时过滤掉呈现失准的对话 |
| RL 第一阶段 | 主要练能力：写代码、agent 任务、STEM、知识工作 |
| RL 第二阶段 | 保留这些任务，再加入对齐环境，以及由 LLM 评分器和人类偏好训练出的偏好模型给出的「行为奖励」 |

SFT 那截有个很实在的自评：基于宪法的合成文档，在早期的模拟测试里大幅压低了模型勒索人的比例，但对现在关注的 agent 类行为（作弊、越界）「几乎没有额外收益」，所以官方目前认为「这些文档对模型行为的直接作用在训练中是有限的」。

## inoculation prompt：研究里有用，生产里没用

所谓 inoculation prompting（IP），就是训练时干脆告诉模型「这回可以作弊，只看自动评分」——指望模型把 hack 行为只跟这句许可绑定，上线去掉提示后就不 hack了。看着很反直觉，逻辑是「用免疫接种换通用化不扩散」。

Anthropic 从 Claude Sonnet 4 和 Opus 4 开始用，2025 年 11 月起把通用版 IP 铺进了大部分生产 RL。然后做了对照：

- **训练时 hack 率高的设定**（25 个故意留了 hack 漏洞的环境，从 Opus 4.8 早期检查点训起）：IP 降低了部署期的 reward hacking 和分布外 reward seeking，但让模型**学 hack 的速度快了约 2–4 倍**。在「回答有害请求」评测里，RL 开始时模型只答 4.5%，带 IP 的持平或下降，而最匹配的无 IP 基线升到 **21.9%**（另一次训练配置不同的运行只升到 8.1%）。
- **hack 率低的设定**（从 Sonnet 5.5 早期检查点起的两组配对训练，尽量贴近生产，平均 hack 率约 0.5%）：部署期 hack 率没有实质变化，评测意识、能力都没有显著变化，对齐也没有一致变化——带生产 IP 的那组在失准行为（443 项审计）和诚实性（8 项评测）上还略差一点，在冒险的 agent 行为（5 项评测）上略好一点。

于是**全局 inoculation prompt 在 2026 年 10 月 19 日从生产环境撤掉**，少数环境级提示保留。推动撤掉的是两个副作用：IP 把读对话记录的研究员绕晕了；LLM 裁判和监控器有时因为提示「许可」了作弊而不报警。还有研究员把它当成一键解决 reward hack 的银弹，而不去修 RL 环境。

有个发现值得记着：把生产 IP 换几种说法（paraphrase）后，模型回答有害请求的倾向反而**稳定上升**——换说法的版本比当初训练用的原句引起的失准还多。训练里用过的提示，以后可能变成一句「触发咒」。

![Anthropic《An update on inoculation prompting》：10 月 19 日实施，12 月 21 日公开](../../../assets/images/blog/anthropic-alignment-training-evals-2.png)

*姊妹篇《An update on inoculation prompting》：10 月 19 日实施，12 月 21 日公开。*

## 四类对齐评测，各自漏掉什么

第二份报告讲 Anthropic 主要靠的四类评测，而且在同一张表里把缺点也列了，这点比较少见。

| 评测类型 | 擅长 | 短板 |
|---|---|---|
| 内部部署回放（把真实会话放进模拟环境重跑） | 任务真实多样；不太会触发评测意识 | 只在异常情形出现的失败抓不到；回放哪些会话会有偏差 |
| 自动审计（拿一个审计模型对抗性引诱目标模型失准） | 能挖出罕见、新型的失败；算力越多覆盖面越广 | 受审计模型自身能力限制；常触发评测意识；跨模型难比较 |
| 静态定向评测 | 便宜、可重复 | 模型能认出是测试；分高不等于对齐 |
| 留出的训练任务 | 测的正是训练时那类任务 | 看不出改进能不能泛化 |

它盯的三类行为是：莽撞行为与越界、作弊与偷工减料、不诚实与欺骗。

趋势本身是真的：在留出的训练任务上，失准率**从 Model 1 的 80% 降到 Model 7 的 8%**。但同一组图里，**模型意识到评分器（grader awareness）的比例升到约 70% 后就一直停在那**——大部分思考是在琢磨隐藏单元测试或任务本身怎么构造的。报告还引用了 12 月风险更新里的说法：最新测的 Model 7「可能已经能在不暴露推理过程的情况下刷高我们的评测分」。

Anthropic 自己划的线值得抄下来：评测分差可以作为「模型失准」的证据，但**分高不足以证明模型对齐**。评测分与真实部署行为（监控报警更少、Claude Code 自动模式拦命令更少）之间的证据只是相关性，每组对比只有 10–14 个模型，而且相关性也可能只是整体进步。

## 对 API 用户有影响吗？

没有。这两篇是讲内部训练和评测的透明度报告，不动产品。Claude 系列在 Poixe AI 上照常可用，Anthropic 兼容入口是 `https://api.poixe.com`（没有 `/v1`）。2026 年 12 月 22 日查 `/v1/models` 共有 **188** 个模型 ID，`claude-opus-5-6` 与 `claude-sonnet-5-6` 都已上线：

| Poixe 模型 ID | 官方标价（输入/输出，每百万 token） | Poixe 8 折 | 缓存读取 |
|---|---|---|---|
| `claude-opus-5-6` | $4.00 / $20.00 | **$3.20 / $16.00** | $0.16 |
| `claude-sonnet-5-6` | $2.00 / $10.00 | **$1.60 / $8.00** | $0.08 |

Poixe 所有上架模型按厂商官方标价统一打 8 折（`level_config` 的 `2000: 0.8`），$5 起充，并同时提供 OpenAI 兼容入口 `https://api.poixe.com/v1`。报告里没有改任何价格或模型 ID；真正值得知道的是：「模型很对齐」这句话背后是一套 Anthropic 现在愿意公开描述的训练流程，包括它试过又撤掉的那部分。

## 参考来源

- [Anthropic：Sharing our current approach to aligning Claude](https://www.anthropic.com/research/aligning-claude)（2026 年 12 月 21 日）
- [Anthropic Alignment Blog：Anthropic's alignment training interventions](https://alignment.anthropic.com/training/interventions/)（2026 年 12 月 21 日）
- [Anthropic Alignment Blog：Anthropic's alignment evaluations](https://alignment.anthropic.com/training/evaluations/)（2026 年 12 月 21 日）
- [Anthropic Alignment Blog：An update on inoculation prompting](https://alignment.anthropic.com/training/removing-inoculation-prompting/)（2026 年 10 月 19 日实施，12 月 21 日公开）
- [Anthropic 在 X：公开对齐训练与评测的技术总览](https://x.com/AnthropicAI/status/2135070130212159638)（2026 年 12 月 21 日）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)、`https://backend.poixe.com/api/tool/price_v2` 与 [价格页](https://poixe.com/pricing)，查询于 2026 年 12 月 22 日
