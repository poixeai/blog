---
title: "AI 证明了 Beal 猜想？MIT 的 Lean 检查全部通过，但和论文不是同一个证明"
pubDatetime: 2026-12-17T13:10:00Z
modDatetime: 2026-12-17T13:10:00Z
description: "OpenAI 的 math 仓库挂出一篇 45 页论文，声称证明了悬赏 100 万美元的 Beal 猜想——等指数时它就是费马大定理。MIT 的 Andrew Sutherland 检查了随附的 Lean 证明，925 个模块全部通过；但 OpenAI 自己写明，Lean 证明与论文里的证明不是同一条路。"
tags: [ai-research, 数学, openai, lean, 新闻]
draft: false
ogImage: "../../../assets/images/blog/openai-beal-conjecture-cover.png"
---

![Andrew Sutherland 的 Beal 猜想 Lean 验证页面](../../../assets/images/blog/openai-beal-conjecture-cover.png)

*Sutherland 的验证页，2026 年 12 月 15 日 15:21 UTC 更新：所有检查已完成，全部通过。*

12 月 14 日，OpenAI 在公开仓库 [openai/math](https://github.com/openai/math) 里放了一篇手稿，标题是《Beal's conjecture and primes of order three》。定理 1.1 声称证明了 Beal 猜想——一个 1993 年提出、挂着 100 万美元悬赏的问题。指数相等时它退化成费马大定理，所以一份证明等于同时解决两个。

第二天下午，MIT 的一位数学家就把可以机器验证的那部分跑完了：全部通过。但机器验证的那份证明，和论文里写的证明不是同一个，这个区别才是整件事的重点。

## Beal 猜想说了什么

取三个正整数 A、B、C 和三个都大于 2 的指数 x、y、z。如果

**A^x + B^y = C^z**

那么 A、B、C 一定有一个公共质因数。就这一句话。它由银行家、业余数学家 Andrew Beal 在 1993 年提出，奖金由美国数学会（AMS）管理。令 x = y = z，就是费马大定理（Wiles 1994 年证明）。Beal 的版本允许三个指数各不相同，结构松得多，因此也难得多。

## OpenAI 挂出了什么

仓库 README 的措辞相当直白：

> "This repository contains mathematical manuscripts and supporting proof artifacts produced by an unnamed internal OpenAI model… In our view, these manuscripts are best understood as a form of raw research data, rather than polished academic papers."

（本仓库包含由 OpenAI 内部一个未具名模型产出的数学手稿与证明附件……在我们看来，这些手稿更像是原始研究数据，而不是打磨过的学术论文。）

Beal 这篇的 README 还多说了两句：论文同时解出了正整数范围内的 Nagell–Ljunggren 方程和有理数上的带符号 Catalan 方程，并附了一个 Lean 指南，把 Beal 命题和费马大定理的陈述与证明串起来，另有一份复现论文里有限搜索的计算附件。

![openai/math 仓库 README](../../../assets/images/blog/openai-beal-conjecture-2.png)

*openai/math 的 README：由一个未具名的 OpenAI 内部模型产出，目前 752 篇手稿、380 个家族。*

这个仓库不止一个结果。截至本周，它列出 **752 篇手稿、380 个家族**，约 42% 的顶层结果已有 Lean 形式化，GitHub 上 2.14 万 star——大概是目前数学圈被盯得最紧的仓库之一。

## 通过的那项检查

MIT 的 Andrew Sutherland 放出了一个[验证页面](https://math.mit.edu/~drew/beal)，锁定在 commit `d8a83e95`，12 月 15 日 15:21 UTC 更新，状态一栏写着 "All checks have finished"，结论是 "all pass"。

| 检查项 | 结果 |
|---|---|
| Lean 模块 | 925 个模块、176,218 行，只依赖 Mathlib |
| 机器 | 192 核 AWS（AMD EPYC 9R45），断网沙箱 |
| 工具链 | Lean v4.34.1，Mathlib `d13f23b7` |
| 内核 | Lean 自带 `leanchecker` 与 `lean4lean` 都接受了全部 925 个模块 |
| 公理 | 只有 `propext`、`Classical.choice`、`Quot.sound` |
| 命题一致 | 与 Google DeepMind 的 Formal Conjectures 版本一致 |

费马大定理由 Beal 命题在一个短模块里推出，所以两条定理共用同一套公理、同一次检查。Sutherland 在页面里注明，这些检查是用 Claude Code 跑的。内核逐模块回放通过很关键：没写完的形式化证明通常会靠多出来的公理或者一个 `sorry` 占位蒙混过去，这里两样都没有。

## 缺口：Lean 证明不是论文里的证明

OpenAI 自己的范围说明写得很直接："The Lean proof of Beal's conjecture differs from the proof in the first paper."（Beal 猜想的 Lean 证明与第一篇论文中的证明不同。）Sutherland 的页面从另一侧说了同一件事：形式化的命题是否就是论文所称的命题，"is a separate question, not settled by these checks"。

所以现在的状态是：

- **论文**：一篇 AI 写的 45 页论证，没有外部数学家公开审阅过，也未经过同行评审。
- **形式化产物**：猜想陈述的一份机器验证证明，被多个内核独立重放并通过。
- **奖金**：没发，也远没到发的时候。AMS 的规则要求先在有同行评审的刊物发表，并且被广泛接受至少两年，评委会才会考虑。

至于署名，OpenAI 在 README 里提前表态："We defer to the math community completely on matters of credit, precedence, and concurrent work."

## 为什么还是值得关注

机器验证的证明和预印本是完全不同量级的声明。如果 Lean 里的命题确实是那个猜想，那么这 176,218 行里就躺着一份完整、已验证的证明——哪怕人类能读的那条路线还没人读完。数学界以前没有在这个尺度上处理过这种局面：形式证明和解释性证明可以分开，形式化的那份对了，论文那份可能错，也可能只是不一样。

对关注 AI 研究的人来说，实际建议是去看验证页，而不是看标题。「AI 证明了百万美元难题」说的是论文；「925 个 Lean 模块通过独立内核检查」说的是一个文件——今天能核实的只有后者。

## 参考来源

- [openai/math 仓库](https://github.com/openai/math) 与 [README](https://github.com/openai/math/blob/main/README.md)
- [Beal's conjecture and primes of order three 手稿 README](https://github.com/openai/math/blob/main/preprints/Beals-conjecture-and-primes-of-order-three-December-14-2026/README.md)
- [Andrew Sutherland（MIT）：Beal 猜想与费马大定理验证状态](https://math.mit.edu/~drew/beal)
- [OpenAI 范围说明（family 385）](https://github.com/openai/math/blob/main/lean/docs/385.md)
- [The Parameter：OpenAI 的 Beal 猜想证明通过独立 Lean 检查](https://theparameter.ai/a/openai-beal-conjecture-lean-check)
- [AMS Beal 奖规则](https://www.ams.org/programs/prizes-awards/ams-prizes/beal)
