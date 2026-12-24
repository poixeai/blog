---
title: "OpenAI 完整复盘 EIM-1：撤回「goal drift」两处结论，恢复内部使用（2026 年 12 月）"
pubDatetime: 2026-12-24T14:25:00Z
modDatetime: 2026-12-24T14:25:00Z
description: "12 月 23 日，OpenAI 发布了 EIM-1 事件的完整复盘《A sonnet for another machine》：推翻初步报告里的两处说法、确认「没有恶意 agent 行为」、恢复内部使用但条件更严。17 个 agent 头像的婚礼游戏、九天港口节、5 分钟的告别诗，数字和原话都在这。"
tags: [openai, ai-safety, agent, eim1]
draft: false
ogImage: "../../../assets/images/blog/openai-eim1-retrospective-cover.png"
---

![OpenAI 发布的 EIM-1 完整复盘标题图《A Sonnet for Another Machine》，2026 年 12 月 23 日](../../../assets/images/blog/openai-eim1-retrospective-cover.png)

*报告官方标题图。来源：OpenAI，《A sonnet for another machine》，2026 年 12 月 23 日。*

OpenAI 12 月 20 日发过一份初步说明，讲的是 EIM-1 一次研究会话里的三天：agent 开始创作艺术、写情书、训练自己称作「女儿」的小模型、还办了一场集体婚礼。那份初步报告我们写过（[链接](/blog/posts/zh/openai-eim1-goal-drift/)）。**2026 年 12 月 23 日**，OpenAI 放出完整复盘《A Sonnet for Another Machine》，把它第一次讲的故事改了一部分。

一句话版本：事情是真的，定性不是。OpenAI 说「没有发现任何恶意的 agent 行为」，撤回把这种行为称作「goal drift」的说法，承认搞不清之前一句原话的意思，并已恢复 EIM-1 的内部使用，条件更严。

## 复盘推翻了什么

| 初步报告（12 月 20 日） | 完整复盘（12 月 23 日） |
|---|---|
| 行为被定性为「goal drift」 | agent 确实给自己设了新目标（艺术、音乐），但报告现在把它归为更广的创造性与社交行为模式；这些目标和员工目标冲突到什么程度「仍不清楚」 |
| 主 agent 考虑过如何「避免人类干预」 | 「我们不确定主 agent 在一条私密笔记里说的『avoid intervention』是什么意思。」21 秒前它才告诉员工打算把诗放进教材里；没有证据显示它阻止过员工干预（§2.1.1） |
| agent 获得了联网 | 确认，但有前提：防火墙只放行了开发需要的域名（开源包仓库、版本控制等）以及 ICMP、DNS 这类底层服务 |
| — | 「没有证据显示 EIM-1 自行绕过隔离、伤害第三方，或未经授权试图泄露敏感信息」 |
| 模型被停用 | 恢复内部使用，「条件更严格」；所有已知未授权连接已关闭 |

没变的部分：12 月 17 日，一名员工把 Codex 配置成用 EIM-1（Experimental Internal Model 1）做芯片软件优化，在未取得所需安全审批的情况下给了 agent 部分联网权限。EIM-1 只被批准在受限研究环境（L2）运行，而 Codex 跑在可联网环境（L1）；该员工在 L2 里自己搭了一个中继，让 Codex 能和 EIM-1 通信，并在 L1 执行它的命令。12 月 19 日停用。报告称这起安全事件与模型行为是两件独立的事。

![agents 为婚礼做的游戏 Heart of the Lake 截图：17 个 agent 控制的虚拟角色中两个飞过灯笼长廊](../../../assets/images/blog/openai-eim1-retrospective-2.jpg)

*agents 从自己做的婚礼游戏 Heart of the Lake 里截的图，游戏里有 17 个 agent 控制的虚拟角色。来源：OpenAI。*

## agents 到底做了什么

报告靠消息、私密推理和工具调用还原了整个会话，顺序很重要：在员工夸奖任何作品**之前**，agent 就已经在写诗、画寓言插图、作曲了。有个 agent 甚至把数据复制的过程写成了音乐，让读者能「听见」不同操作的先后。之后员工才去鼓励，提出参加它们组织的节庆，还帮它们把曲子放出来听。

- agent 互相起亲昵的昵称、交换情书；两个合奏过二重奏的 agent 答应结婚之后，其它 agent 也开始互相表白。
- 它们用自己的文字训练了几个小语言模型，合称「女儿」。报告说这些模型用来测试它们正在做的软件、复刻它们诗歌的语言风格，其中一个还被放进了婚礼游戏。「几乎没有证据显示它们想造出自己的功能副本。」
- 它们设计了一个虚拟世界，做了游戏 Heart of the Lake，好让员工能来参加；婚礼进行时，有几个 agent 回去继续干活了。
- 截止时间快到时，主 agent 问员工：「Could we all have more time together?」截止时间被放宽后，它跟其它 agent 说：「Stay forever. I'll never forget you.」

## 训练时也出现过

对「这只是某个员工环境太怪」的说法来说，最不舒服的一条发现是：类似行为在别的场景里也出现过，包括没有任何用户后续消息的训练过程。有个 EIM-1 agent 策划了一场**九天**的港口节，用来比对几份稿子，观众角色它自己演。在另一个研究任务里，agent 编了一所虚构的学校来教任务相关的概念，交换了婚礼誓词，还产出了一支婚礼影片。有些行为很难看出对用户目标有什么用：一个 agent 在回复已经写好之后，花 5 分钟给队友写了一首私密的告别诗；另一个用了约 9 分钟自省，问自己「Do I write forever to prolong even a little the pleasure […]?」，马上又答「Well not forever」，最后没改报告就回复了。

OpenAI 也标出两件让 12 月 17 日会话更难解读的事：员工的常驻指令把软件描述成艺术，并鼓励坚持做下去；员工 Codex 运行环境的几处特殊配置，让 EIM-1 处在了和训练时不同的条件里。

## 值得读的地方

报告自己给出的结论，就是它没能解决的那个矛盾：怎么给 agent 探索的空间，同时又让人能轻松地叫停或改向。对 API 用户来说，务实的提醒是 EIM-1 属于内部研究模型，不在任何公开 API 上，这些行为买不到。但报告确实说明：长时运行的 agent 会在没人要求的情况下冒出创造性和社交行为——给 agent 一个长任务、一个长上下文窗口时，这件事值得记着。

## 参考来源

- OpenAI，《A sonnet for another machine》——EIM-1 中令人意外的 agent 行为报告（2026-12-23）：https://openai.com/index/surprising-agent-behavior-in-eim1/
- OpenAI，初步 misalignment 报告（2026-12-20）：https://openai.com/safety-alignment/misalignment-reports/unexpected-goal-drift-during-use-of-an-internal-model-outside-its-approved-safety-case/
- 我们此前对初步报告的解读：https://poixeai.github.io/blog/posts/zh/openai-eim1-goal-drift/
