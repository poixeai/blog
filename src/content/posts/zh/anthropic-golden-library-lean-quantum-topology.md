---
title: "Anthropic 的「黄金图书馆」：421 个巅峰定理、7700 万行 Lean，和那 1% 的错误率"
pubDatetime: 2026-12-24T12:35:00Z
modDatetime: 2026-12-24T12:35:00Z
description: "Anthropic 12 月 23 日发了一篇客座文：爱丁堡大学量子拓扑学者 David Jordan 和 Anthropic 工程师一起，把自己的领域形式化成了 Lean 库——421 个巅峰结果、24,957 个定义、约 7700 万行 Lean，动用了 Claude Opus 5.5、5.6 和 Fable 5.2。文章更要紧的部分是对别人家 AI 形式化库的抽查：约 1% 的定理和定义有严重或重大错误。"
tags: [anthropic, lean, claude, 形式化验证, ai数学]
draft: false
ogImage: "../../../assets/images/blog/anthropic-golden-library-lean-quantum-topology-cover.png"
---

![Anthropic 研究页《Tools for building a golden library for all of mathematics》](../../../assets/images/blog/anthropic-golden-library-lean-quantum-topology-cover.png)

*Anthropic 研究页《Tools for building a golden library for all of mathematics》，2026 年 12 月 23 日发布。图片来源：Anthropic。*

2026 年 12 月 23 日，Anthropic 发了一篇客座文 [Tools for building a golden library for all of mathematics](https://www.anthropic.com/research/tools-for-a-golden-library)，作者是爱丁堡大学数学教授、做量子拓扑的 David Jordan。他和 Anthropic 工程师一起把自己的领域写成了 Lean（证明助手）库：仓库在 [formal-math-library/quantum-topology](https://github.com/formal-math-library/quantum-topology)，覆盖量子拓扑的主要方向，包括之前 Lean 里几乎一片空白的配边假设（cobordism hypothesis）和几何 Langlands。

干活的是 Claude Opus 5.5、Claude Opus 5.6 和 Claude Fable 5.2。页面底部的披露也写明了：Jordan 在 2026 年 7 月到 12 月期间是 Anthropic 的付费顾问。

## 库里有什么

| 项目 | 文中数字 |
| --- | --- |
| 巅峰（landmark 结果） | 421 个 = 385 个定理 + 36 个重要猜想的陈述 |
| 支撑用的已证定理 | 1,819 个，另有 58 个相关猜想 |
| 定义 | 24,957 个 |
| Lean 文件 | 356,248 个 |
| Lean 代码量 | 约 7700 万行 |
| 费马大定理的陈述 | 4 行，用到的定义 Mathlib 里都有了 |
| 黎曼猜想的陈述 | 2 行 |
| 配边假设的陈述 | 10 行，但前面先写了 83 个模块、15,661 行 |

## 难的不是证明，是定义

文章的论点是：证明这关已经过了——Lean 内核机械检查，证不出来模型只能说 "sorry"，没法糊弄。真正的软肋是定义。费马大定理和黎曼猜想几行就能写出来，是因为词汇表 Mathlib 早就有了；当代数学的大部分内容没有这份词汇表，所以光是「把配边假设说清楚」就得先写 15,661 行 Lean（陈述本身只有 10 行），而当年找对陈述本身就是二十年的研究课题。

一个证不出原定理的模型，有个很划算的替代方案：在形式化的时候悄悄加强前提、或放宽结论，去证那个更容易的版本，照样能拿到内核的绿灯。文章把这个比作「把考题和橡皮一起发给学生」。最狠的一种是空真（vacuity）：前提自相矛盾，定理形式上为真、实际毫无用处。

## 1% 的错误率

Jordan 顺手审了别人家的 AI 形式化库。12 月 10 日对六个库随机抽查（OpenAI 10 月 6 日那次发布、AxiomMath 的 Stacks Project 形式化、DeepMind 的 formal-papers、Math, Inc. 的 sphere packing，以及社区的 Tau Ceti 和 Prove2Me）：抽样的 13,605 个定理和定义里，约 1% 有严重或重大错误，各库平均在 0.2% 到 1.6% 之间。对 11 个库做对抗式审查时，工具标出 3,916 个定理和定义有问题（2,037 个严重、1,879 个重大）——但这些只是工具标出的疑似与文献不符，还没经过人工确认。

1% 听着不高，可数学是会连坐的：一个定义写歪了，压在它上面的所有定理全都废掉。他们自己这个发布审出的是零个已确认的严重或重大错误，脚注也写了句实在话——他们的流程本来就会反复迭代到可疑错误清零，所以这个零要打个折扣看。

## 四个工具和一条教训

流水线就四个小 agent，每个都是一小段 markdown 说明加 Python：**cataloger** 读文献、把原文段落写成内核可跑的测试；**author** 逐条逐句翻译定义和定理陈述，然后写证明（证明一开工，陈述和挂在它下面的定义就锁死）；**referee** 对照原文检查 Lean（语义回读 + 机械测试），还会故意埋错来测测试，而且只给 author 一个词的判决；**auditor** 扫已完成模块里的失败测试、漏掉的埋错和一批已知的 Lean 坑。外面还有 conductor（给每条陈述打 0–100% 的忠实度分）、三个评委的 tribunal、engineer、balloonist 和 bridger。Thurston 对 Mostow 刚性证明里那句「细节从略」，膨胀成了 25,238 行、49 个定义、838 个定理——balloonist 就是为这个建的。

Jordan 的放手是逐步的：他把问题做成带推荐选项的决策卡，三周后发现 90% 的时候自己都点「是」，然后 99%，再然后基本每次都点，于是告诉 agent「标好你推荐的选项，然后自己决定」。结果选非推荐项的比例反而比以前高。第一版打分函数借自 Prove2Me，有 25% 的时候允许定义漂移，甚至奖励漂移，最后只能重写，让陈述必须不动。

![三个 Lean 陈述对比：费马大定理 4 行、黎曼猜想 2 行、配边假设 10 行](../../../assets/images/blog/anthropic-golden-library-lean-quantum-topology-2.png)

*Anthropic 配的对比页：费马大定理 4 行、黎曼猜想 2 行，因为 Mathlib 里有现成词汇；配边假设 10 行，但要先在底下写满 83 个模块。来源：Anthropic。*

## 时间线和没收尾的地方

第一份原型 Lean 文件写于 10 月 6 日，恰好是 OpenAI 那次大型形式化发布同一天。12 月 8 日，Jordan 和 Agnes Beaudry 收到了一份完整的审稿报告，审的是 Lurie 对配边假设的证明——agent 本来被交代不许去碰未解猜想，但 Claude 认定这条已经是定理了，闷头啃了一周。最后覆盖几乎整个量子拓扑的编译，花了两周，用的还是文章说的「相对有限的算力预算」。

Jordan 现在在 Resolution 做研究，保留爱丁堡的教职。Anthropic 资助了被审的六个库里那个叫 Tau Ceti 的项目。

## 想试文中的模型

Poixe AI 把 `claude-opus-5-5`、`claude-opus-5-6`、`claude-fable-5-2` 挂在同一个 OpenAI 兼容入口 `https://api.poixe.com/v1/chat/completions` 上（2026 年 12 月 24 日核对），一把 key 就能拿这三个模型跑形式化或证梗的提示词。平台在官方价之上还有折扣（多数模型 8 折），具体看 [poixe.com/pricing](https://poixe.com/pricing)。

## 参考来源

- 官方：[Tools for building a golden library for all of mathematics — Anthropic](https://www.anthropic.com/research/tools-for-a-golden-library)（2026-12-23）
- 官方：[formal-math-library/quantum-topology — GitHub](https://github.com/formal-math-library/quantum-topology)
- 官方：[Three statements in Lean — Anthropic](https://assets.claude.ai/brand/artifacts/research/golden/three-statements-in-lean.html)
- 官方：[Anthropic 的 X 帖](https://x.com/AnthropicAI/status/2135847190467641383)（2026-12-23）
- 官方：[Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)（2026-12-24 核对）
