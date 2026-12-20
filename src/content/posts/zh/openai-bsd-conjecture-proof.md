---
title: "OpenAI 声称证明 BSD 秩猜想：893 页手稿 + Lean 形式化，外部还没人验过"
pubDatetime: 2026-12-20T02:40:00Z
modDatetime: 2026-12-20T02:40:00Z
description: "OpenAI 的 math 仓库 12 月 19 日新增四篇手稿，声称证明了千禧七难题之一 BSD 猜想里的 rank 等式。主文 893 页，Lean 形式化覆盖主定理、Sha 有限性与椭圆曲线 Riemann 假设；但还没有同行评审，也没有外部数学家公开验过。"
tags: [ai-research, 数学, openai, lean, 新闻]
draft: false
ogImage: "../../../assets/images/blog/openai-bsd-conjecture-cover.png"
---

![OpenAI 的 BSD 秩猜想手稿首页](../../../assets/images/blog/openai-bsd-conjecture-cover.png)

*family 386 主文第 1 页：摘要与 Theorem 1.1。截自 openai/math 仓库里的 PDF。*

2026 年 12 月 19 日，OpenAI 的公开仓库 [openai/math](https://github.com/openai/math) 新增了四篇关于 Birch and Swinnerton-Dyer 猜想（BSD）的手稿——这是 Clay 研究所七个百万美元千禧题之一。主文的 Theorem 1.1 写的是：对 ℚ 上每条椭圆曲线 E，E(ℚ) 的 rank 等于 L(E,s) 在 s = 1 处的零点阶数。

Sam Altman 第二天一早就在 X 上贴了论文链接。仓库现在有 21.5k star。

## BSD 猜想在说什么

拿一条有理数域上的椭圆曲线，比如 y² = x³ − 2x。它上面的有理点构成一个有限生成群，rank r 就是独立有理点的个数。另一头，数出这条曲线在每个素数 p 下的解数，拼出 L 函数 L(E,s)，看它在 s = 1 处的零点阶数。Birch 和 Swinnerton-Dyer 猜的就是这两个数相等。

Clay 研究所的官方问题陈述由 Andrew Wiles 撰写，写法是 L(C,s) = c(s−1)^r + 高阶项，c ≠ 0，r = rank(C(Q))。同一页的 Remark 1 给出了精细化版本：用 Tate–Shafarevich 群、regulator、周期和 Tamagawa 数把首项系数 c 也算出来。

## 这次发了什么

| 手稿 | 页数 | 声称的结果 |
| --- | --- | --- |
| On the Birch and Swinnerton-Dyer Conjecture for elliptic curves over ℚ | 893 | 每条 E/ℚ 都满足 rank E(ℚ) = ord<sub>s=1</sub> L(E,s) |
| Finiteness of Tate–Shafarevich groups of abelian varieties over number fields | 602 | 数域上 abelian variety 的 Sha 有限 |
| The Riemann hypothesis for elliptic curves over ℚ and their symmetric powers | 985 | 这类曲线及其对称幂的 Riemann 假设 |
| The Tate conjecture for divisors in positive characteristic | 79 | 正特征下 divisor 的 Tate 猜想 |

四篇合计 2,559 页。`history.md` 把这一批记为 2026 年 12 月 19 日、family 386。合并提交 `8213450` 在 12 月 20 日 00:37 UTC 落下，PR #10 于 01:19 UTC 合并，动了 23,659 个文件；23,624 个新文件里有 23,600 个是 Lean 源文件。

## Lean 形式化覆盖了什么

OpenAI 给 family 386 写的形式化说明（`lean/docs/386.md`）列了这些内容：

- 对 ℚ 上每条椭圆曲线，rank 等式成立；
- 数域上 abelian variety 的 Sha 有限，ℚ 上椭圆曲线另有单独一条定理；
- ℚ 上椭圆曲线的 Riemann 假设，作为 rank 论证的一部分给出；
- 全局函数域上的完整 BSD 公式，包括首项系数的预测值；
- 有限域上维数不超过 2 的光滑射影概形的 divisor Tate 猜想。

不在形式化范围里的：向高对称幂的推广，以及任意维的 Tate 猜想。文档一共列了 6 个 Comparator statement。

论文里有一句边界值得原样引：「We do not determine c<sub>r<sub>alg</sub></sub> in general.」精细化版本的首项系数公式一般情形下没有定下来；10 月 7 日那篇旧文只覆盖了 corank 为 0 和 1 的情况。

## 还没被验证的部分

- 没有同行评审；发稿时也没有外部数学家公开评价过这份声明。
- PR 作者在描述里写：「I did not run Lean or Comparator locally.」他只做了归一化空白后对比 6 个 Comparator 声明的定理头。
- 该合并提交在 GitHub 上的 check-runs 数是 0；仓库唯一的 Actions 工作流是「Lock pull requests」。
- 仓库 README 说这些手稿来自「an unnamed internal OpenAI model」，平均每个结果花 3 小时 ChatGPT Pro thinking compute，前后共出了约 4,000 个题目，约 42% 的 top-line 结果已形式化；README 称它们是「raw research data, rather than polished academic papers」，并提醒「some of the unformalized results could have issues」。
- 这个提醒有前例：2026 年 10 月 7 日，仓库因一个符号错误撤回了三篇手稿。
- 作为对照：MIT 的 Andrew Sutherland 之前独立验过 OpenAI 的 Beal 猜想 Lean 证明（925 个模块全部通过）和 family 384 的 ERH 形式化（1,081 个模块、199,784 行）。BSD 这次还没有对应的外部验证页。

![openai/math 仓库页面](../../../assets/images/blog/openai-bsd-conjecture-2.png)

*PR #10 合并后的 openai/math，2026 年 12 月 20 日：最新提交加入了 12 月 19 日的手稿和 Lean 形式化。*

Clay 官网目前仍把这道题标为 Unsolved——仓库更新不等于奖金状态变化。想自己核对，可以先看 `history.md` 的这一批条目、`lean/docs/386.md` 的形式化范围，以及它链接的 Comparator 声明。

## 参考来源

- [合并提交 8213450 · openai/math](https://github.com/openai/math/commit/82134501e62799757b9ca899d24403885c3dd1bf)
- [openai/math history.md · 2026-12-19，family 386](https://github.com/openai/math/blob/82134501e62799757b9ca899d24403885c3dd1bf/history.md)
- [主文 PDF（893 页）](https://github.com/openai/math/blob/82134501e62799757b9ca899d24403885c3dd1bf/preprints/The-rank-conjecture-of-Birch-and-Swinnerton-Dyer-for-elliptic-curves-over-Q-December-19-2026/paper.pdf)
- [Lean 形式化范围 · lean/docs/386.md](https://github.com/openai/math/blob/82134501e62799757b9ca899d24403885c3dd1bf/lean/docs/386.md)
- [openai/math README](https://github.com/openai/math/blob/main/README.md)
- [Clay Mathematics Institute · Birch and Swinnerton-Dyer Conjecture](https://claymath.org/millennium/birch-and-swinnerton-dyer-conjecture/)
- [Andrew Sutherland（MIT）· family 384 ERH 验证](https://math.mit.edu/~drew/erh/)
- [上一期：AI 证明 Beal 猜想，MIT 的 Lean 检查全部通过](https://poixeai.github.io/blog/posts/zh/openai-beal-conjecture-proof/)
