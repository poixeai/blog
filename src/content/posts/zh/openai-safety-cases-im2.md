---
title: "OpenAI 把安全论证变成硬门槛：每个涉及推理的研究任务都要审批，9 月以来至少 41 次暂停训练（2026）"
pubDatetime: 2026-12-23T03:00:00Z
modDatetime: 2026-12-23T03:00:00Z
description: "OpenAI 12 月 22 日更新安全论证流程：所有涉及推理的研究任务必须先进过安全论证，由 Control Room 强制；一个约 1 万 agent 的 Navier-Stokes 实验被暂停近六周；已公开 IM2 强化学习安全论证删节版。"
tags: [openai, ai-safety, research]
draft: false
ogImage: "../../../assets/images/blog/openai-safety-cases-im2-cover.png"
---

![OpenAI 安全论证更新标题图](../../../assets/images/blog/openai-safety-cases-im2-cover.png)

*OpenAI 12 月 22 日更新的标题图。来源：OpenAI。*

12 月 22 日，OpenAI 发了一篇 [An update on OpenAI's approach to safety cases](https://openai.com/index/openai-safety-cases-update/)。不是发新模型，也不是产品公告，所以容易滑过。但里面的细节说明：一家前沿实验室现在是怎么给自己的实验上闸门的，数字比一般的治理文章实在得多。

## 到底改了什么

Hugging Face 事件之后，OpenAI 开始要求新的研究任务提交「安全论证（safety case）」。这次更新的关键一句是：**OpenAI 现在每一个涉及推理的研究任务，跑之前都必须有一个已批准的安全论证**，而且由 [Control Room](https://openai.com/index/control-room/) 自动强制执行，不是靠人记。

每份安全论证要回答三个问题：

| 问题 | 团队要证明的事 |
| --- | --- |
| 对齐 | 这个任务用到的模型 checkpoint 有多对齐 |
| 围栏 | 任务环境能不能限制模型访问外网/外泄 |
| 监控 | 任务过程中能不能看到并拦住异常行为 |

论证靠红队测试、评测和其他证据支撑，由研究与安全负责人审核，必要时还要过 OpenAI 的内部安全咨询组（SAG）和 OpenAI Foundation 董事会的安全与安保委员会（SSC）。审核可以拖好几周：OpenAI 说 GPT-6.2 Astra 的内部部署评审就花了几周，并促成了额外的防护措施。

## 那个被暂停的「1 万 agent」实验

OpenAI 9 月 8 日公布的 [Navier–Stokes 结果](https://openai.com/index/navier-stokes-solution/)，是大约 **1 万个 agent 在一个共享留言板上交换想法**跑出来的。规模太大，OpenAI 重新评估了原有防护，两天后的 9 月 10 日就暂停了这个模型的所有 agent 集群研究，等一份专门的安全论证。

这一停就停到 10 月 20 日，将近六周，中间还跨过了 10 月 6 日那批上百个数学结果的发布。恢复时先只允许 **64 个并发 agent**，10 月 28 日在更严的监控要求下才提到 **2,048 个**。OpenAI 自己说现在的临时限制可能「比严格需要的更保守」，但也承认这确实拖慢了研究速度。

## IM2 安全论证删节版里写了什么

和文章一起公开的还有一份[删节版安全论证](https://cdn.openai.com/pdf/b3c67671-2ae4-4106-bb8d-2ede5fc5b389/im2-reinforcement-learning-safety-case.pdf)，对应一个未发布模型 **Internal Model 2（IM2）** 的前沿强化学习训练。里面几条具体承诺：

- 运行团队联合签署了论证，并同意每周汇报；员工要在 Codex 里访问这个模型，还得单独再申请一份安全论证。
- 模型的思维链（CoT）和监控器输出不直接拿来做训练奖励或惩罚，避免把模型训练成「躲监控」。
- 每个被标记的 RL 训练环境必须 24 小时内复核；系统性奖励坏行为的环境要移除。
- Hugging Face 事件后，OpenAI 重建了共享研究集群，把抓取软件包的服务和供给研究人员的服务拆开，并限制了权重的存储与转移。
- 出现未处理的最高级别告警，必须在 **30 分钟**内自动暂停模型输出，除非授权审核者确认可以继续；监控系统不能确认自己正常工作时也会直接停。

安全论证的批准页（PDF 第 3 页）写得很直白：「Safety delegate recommendation: no immediate blocking concern.」

![IM2 安全论证删节版第 3 页：批准声明与运行团队联署](../../../assets/images/blog/openai-safety-cases-im2-2.png)

*OpenAI 公开的 IM2 强化学习安全论证（删节版）批准页，2026-12-22。*

执行数字：9 月到 11 月，OpenAI 在主线前沿 RL 和 post-training 训练中至少记录了 **41 次模型输出暂停**，其中 33 次来自监控或其他控制失效，8 次来自对模型行为的调查。

## 对开发者意味着什么

这些不改 OpenAI 的 API 条款，也不改价格。改的是节奏。如果每一个前沿训练和内部部署都要等一份可能审几周的论证，模型代际之间的间隔就会拉长，旧模型在线上留得更久。对在 API 上搭东西的人来说，这意味着一件事：别把整条流水线押在一个「某天会发」的模型上，留好多模型备选，并且清楚每个备选多少钱。

这也是行业一致动作，不只是 OpenAI：Anthropic 刚公布了自家新模型的 [14 天「限速」试点](https://anthropic.com/news/piloting-a-speed-limit)结果（我们[写过](/blog/posts/zh/anthropic-speed-limit-pilot/)），OpenAI 这篇文章还引用了 DeepMind 的前沿安全框架，呼吁实验室之间统一标准、引入第三方评估。

发布变慢的时候，想保留选择权，网关是最便宜的保险：Poixe AI 2026-12-23 当天 `GET https://api.poixe.com/v1/models` 返回 188 个模型 ID，按官方价 0.8 折计费（当天 price_v2 的 `level_config` 为 0.8），$5 起充，同一批模型支持 OpenAI Chat Completions、Responses、Anthropic Messages 和 Gemini 四种协议。Anthropic Messages 入口是 `https://api.poixe.com`（不带 `/v1`），其余走 `/v1`。

## 参考来源

- OpenAI — An update on OpenAI's approach to safety cases（2026-12-22）：https://openai.com/index/openai-safety-cases-update/
- OpenAI — Redacted IM2 reinforcement learning safety case（PDF）：https://cdn.openai.com/pdf/b3c67671-2ae4-4106-bb8d-2ede5fc5b389/im2-reinforcement-learning-safety-case.pdf
- OpenAI — Hugging Face incident and the road ahead：https://openai.com/index/hugging-face-incident-and-the-road-ahead/
- OpenAI — Control Room：https://openai.com/index/control-room/
- OpenAI — Navier–Stokes solution：https://openai.com/index/navier-stokes-solution/
- Anthropic — Piloting a speed limit on AI self-improvement：https://anthropic.com/news/piloting-a-speed-limit
- Google DeepMind — Strengthening our frontier safety framework：https://deepmind.google/blog/strengthening-our-frontier-safety-framework/
- Poixe AI 价格与模型列表实测：https://poixe.com/pricing、https://api.poixe.com/v1/models（2026-12-23）
