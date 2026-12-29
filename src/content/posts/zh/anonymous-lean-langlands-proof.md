---
title: "匿名 GitHub 账号上传 1816 万行 Lean，声称证明 GLₙ 的 Langlands 互反律与大黎曼猜想"
pubDatetime: 2026-12-29T14:30:00Z
modDatetime: 2026-12-29T14:30:00Z
description: "2026 年 12 月 29 日，一个没有任何其他活动的 GitHub 账号发布 constantterm/gln：129,496 个 Lean 文件、18,164,373 行，声称证明数域上 GLₙ 的 Langlands 互反律与大黎曼猜想。MIT 的 Andrew Sutherland 独立核验页显示 8 项检查 4 项通过、2 项在跑、2 项因文件过大无结论；没有论文，作者匿名。"
tags: [数学, lean, ai研究, 新闻]
draft: false
ogImage: "../../../assets/images/blog/anonymous-lean-langlands-cover.png"
---

![GitHub 上的 constantterm/gln 仓库](../../../assets/images/blog/anonymous-lean-langlands-cover.png)

*2026 年 12 月 29 日的 github.com/constantterm/gln：2 次提交、Lean 100%，写稿时 267 star、31 fork。*

2026 年 12 月 29 日，一个叫 **constantterm**、此前没有任何公开活动的 GitHub 账号，发布了仓库 [gln](https://github.com/constantterm/gln)。里面是 **129,496 个 Lean 文件、18,164,373 行**，2 次提交，Apache-2.0 许可，README 只有三行，署名「anonymous」，落款日期 `12/25/66–12/25/26`。README 说，`Challenge.lean` 里有「数域上 GL_n 的 Langlands 互反律、Ramanujan、Selberg 等，λ = 1/4 的 Maass 形式的代数性，大黎曼、动机的 Riemann 与自守性、阿贝尔簇的 Fontaine–Mazur」等的证明。

没有论文，没有证明思路，没有作者名，也没说这堆代码是不是哪个模型写的。

## 目前验到哪一步

MIT 的 Andrew V. Sutherland 给这个库做了独立核验页 [math.mit.edu/~drew/gln](https://math.mit.edu/~drew/gln/)，最后更新于 2026-12-29 06:34 UTC，一共 8 项检查：

| 检查 | 结果 | 说明 |
| --- | --- | --- |
| challenge export | 通过 | exit 0，12-28 19:19 UTC |
| con-leche --compare | 通过 | exit 0，12-28 19:29 UTC |
| nanoda | 通过 | exit 0，12-28 21:01 UTC |
| con-leche | 通过 | exit 0，12-28 19:29 UTC |
| comparator | 运行中 | 12-28 19:22 UTC 启动 |
| Lean paranoid | 运行中 | 12-28 19:22 UTC 启动 |
| con-ron --compare | 无结论 | 导出文件太大 |
| con-ron | 无结论 | 导出文件太大 |

06:18 UTC 时，comparator 的 Lean 内核占用 105 GB、paranoid 内核占用 131 GB，都在稳定运行；核验机是全新的 1.5 TB AWS 实例，当时还剩 1,154 GB 内存。Sutherland 的流程是：在一台断网的机器上构建并导出，再在一台从没见过源码的全新机器上检查导出文件。

con-ron 不是拒绝，是装不下：这份导出 **99.7 GB、1,714,615,667 行**，con-ron 报 `arena: expr constructor at capacity`。拿导出文件的前缀试跑，它接受了前 1,071,000,000 行（61.3 GB），覆盖 2,314,919 条声明里的 1,598,150 条，约 69%；要验完得把导出拆小，目前还没拆。

![Sutherland 为 constantterm/gln 做的核验页](../../../assets/images/blog/anonymous-lean-langlands-2.png)

*12 月 29 日 06:34 UTC 的核验页：4 项通过，2 项在跑，2 项无结论。*

## 这份库声称了什么

Sutherland 页面列出了作者 `comparator.json` 里 `Results` 命名空间的 29 条定理。整个 challenge 一共 **3,858 条定理**：这 29 条，加上定义所依赖的 3,829 条辅助定理。所有陈述在 Mathlib 之上的定义都写在 `Challenge.lean` 里，共 **37,779 行**。允许的公理只有三条：`propext`、`Classical.choice`、`Quot.sound`。

| 定理 | Challenge.lean 行号 | 陈述 |
| --- | --- | --- |
| `Results.grandRiemann` | 37,736 | `riemann_hypothesis_standard_and_pairs` 与 `riemann_hypothesis_automorphic_and_sato_tate` 的合取 |
| `Results.section_conjecture_theorem` | 37,699 | 62 条子句的合取 |
| `Results.riemann_hypothesis_automorphic_and_sato_tate` | 37,664 | 16 条子句的合取 |
| `Results.functoriality_all_representations` | 37,658 | 12 条子句的合取 |
| `Results.ramanujan_selberg` | 37,630 | 6 条子句的合取 |
| `Results.p_curvature_theorem` | 37,725 | 12 条子句的合取 |

`Results.grandRiemann` 本身是同一文件里另外两条陈述的合取。其余 29 条里还有 `hasse_weil_smooth_proper`、`weight_monodromy_theorem`、`weights_zero_one_iff_abelian_varieties`，以及 `galois_to_automorphic` 和 `automorphic_to_galois` 两个方向。

## 检查没有覆盖的部分

Sutherland 把边界写得很清楚：检查的是作者挑战文件里的陈述，「这些陈述是否就是名字听起来的意思，是另一个问题，这些检查不回答」。那 37,779 行定义就是这个问题所在，目前没人通读过。

还有一个时间线细节：Sutherland 的构建机在 12-28 18:58 UTC 关机、核验机 18:59 UTC 建好，而仓库的公开创建时间是 12-29 06:10 UTC——他在公开之前就拿到了这份库。

这 1800 多万行，也正好落在一整年巨型 Lean 库的末尾：

| 发布 | 规模 | 声称 | 状态 |
| --- | --- | --- | --- |
| Levent Alpöge，2026-11-20 | 175,187 个文件 / 17,374,215 行 | 黎曼猜想与 Dirichlet L 函数的 GRH | 11-21 Lean FRO 与 Mathlib Initiative 认证通过 |
| OpenAI math 仓库，2026-12-19 | 新增约 23,600 个 Lean 文件 | BSD 秩猜想，主文 893 页 | 外部尚未核验 |
| 匿名 constantterm/gln，2026-12-29 | 129,496 个文件 / 18,164,373 行 | GLₙ 的 Langlands 互反律、大黎曼猜想 | 8 项检查 4 项通过，2 项在跑 |

第一行有署名、有论文，而且证明是和 Anthropic 的 Claude 一起找到的；第三行这些都没有。据 [Post-Cutoff 的记录](https://postcutoff.com/e/2026-12-29-anonymous-lean-langlands-reciprocity-gln-grand-riemann-hypothesis)，Peter Scholze 在 Lean 论坛贴出链接时写的是「Things are proved now」，Kevin Buzzard 指出结果只覆盖 GLₙ。

已经有 AI 写的解读跟上来了。Joseph Shunia 在 [Hexagon](https://hexagonmath.org/2612.11294v1) 贴了 35 页的说明文（2612.11294），页面标注「Primarily AI-generated text · Human understanding: no parts」；其来源声明写的是：Google 的 Gemini Neon 从 Lean 源码做了初步重构，OpenAI 的 Codex 帮忙追依赖、写稿。还有一篇（2612.11276）用这批定理推出数域上椭圆曲线的模性。两篇都不算独立核验。

## 自己怎么查

Sutherland 的页面给出了 `Results-solution.ndjson.zst` 导出（压缩后 12.2 GB）、各项 sha256、`Challenge.lean` 和 `comparator.json` 的哈希，以及具体命令；页脚注明检查是用 Claude Code 跑的。只想读结论而不想重跑的话，从 `Challenge.lean` 入手，再看 29 条 `Results.*` 以及它们依赖的定义。

## 参考来源

- [Andrew Sutherland（MIT）· Langlands 互反律 GLn Lean 证明的验证文件](https://math.mit.edu/~drew/gln/)
- [GitHub · constantterm/gln](https://github.com/constantterm/gln)
- [GitHub · constantterm/gln README](https://github.com/constantterm/gln/blob/main/README.md)
- [Lean FRO 与 Mathlib Initiative · 2026-11-21 黎曼猜想形式化验证联合声明](https://leanprover-community.github.io/blog/posts/riemann-hypothesis/)
- [Andrew Sutherland · RH Lean 证明验证文件](https://math.mit.edu/~drew/grh)
- [Hexagon 2612.11294 · 匿名的大黎曼猜想证明](https://hexagonmath.org/2612.11294v1)
- [Hexagon 2612.11276 · 从匿名 GLₙ 定理到数域上椭圆曲线的模性](https://hexagonmath.org/2612.11276v1)
- [Post-Cutoff · 无名者声称抵达数学最重要的目标之一](https://postcutoff.com/e/2026-12-29-anonymous-lean-langlands-reciprocity-gln-grand-riemann-hypothesis)
- [上一期：OpenAI 声称证明 BSD 秩猜想](https://poixeai.github.io/blog/posts/zh/openai-bsd-conjecture-proof/)
