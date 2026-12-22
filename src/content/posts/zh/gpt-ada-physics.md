---
title: "GPT-Ada 帮物理学家写出两篇预印本：M 理论的加速膨胀模型，和标准模型的实时格点（2026 年 12 月）"
pubDatetime: 2026-12-22T02:12:00Z
modDatetime: 2026-12-22T02:12:00Z
description: "OpenAI 12 月 21 日发文称，Voyager 计划里的受限模型 GPT-Ada 帮物理学家产出两篇预印本：M 理论里 Λ/M₄²≃7×10⁻³⁵ 的亚稳 de Sitter 模型（arXiv:2612.30255，111 页），以及手征格点规范理论的哈密顿量表述。它们说了什么、哪些还没同行评审、你能用的替代模型是谁。"
tags: [openai, gpt-ada, voyager, science, research]
draft: false
ogImage: "../../../assets/images/blog/gpt-ada-physics-cover.jpg"
---

![OpenAI 配图：GPT-Ada helps physicists make progress on decades-old problems](../../../assets/images/blog/gpt-ada-physics-cover.jpg)

*OpenAI 12 月 21 日那篇文章的封面图。图片来源：OpenAI。*

**2026 年 12 月 21 日**，OpenAI 发了一篇科学类文章，说邀请制的 **Voyager** 计划里的第一个模型 **GPT-Ada** 帮物理学家产出了两篇预印本：一篇是 M 理论里的 de Sitter 模型，另一篇是时间保持连续的手征格点规范理论表述。两篇都还没经过同行评审，GPT-Ada 本身也没有公开 API 和定价。

## 第一篇：目前最简单的 M 理论 de Sitter 模型

[arXiv:2612.30255](https://arxiv.org/abs/2612.30255)《A Frontier de Sitter model in M theory》，作者 G. Bruno De Luca、Eva Silverstein、Gonzalo Torroba，**2026 年 12 月 18 日**提交，111 页，数值代码和 Lean 验证放在 [github.com/gbdl/ds-frontier](https://github.com/gbdl/ds-frontier)。

背景：1998 年天文学家发现宇宙在加速膨胀，此后近三十年，物理学家一直想在 M 理论里找到一个稳定的加速膨胀解——额外维度缩得很小、三个常见维度越胀越快。这篇论文把已有的零件拼起来：OM5 平面的负张力几乎抵消掉负曲率扭曲环面的正能量和局域电荷所需的通量，再由额外通量、负 Casimir 能量和 E8 壁磁能收尾。在标准有效场论量级估计下，作者报告了一个**大半径处的亚稳 de Sitter 极小值，Λ/M₄² ≃ 7×10⁻³⁵**，并在 Kaluza–Klein 方向上把 Hessian 稳定性边界做到 0.12/ℓ₁₁。

摘要里对 AI 的角色写得很清楚：模型是 "developed with a frontier OpenAI model"，AI 把多个研究组的贡献 "put together cleanly in a novel way"；同一个摘要还提到用 "the mathematically rigorous AI model" 引导了简化稳定性分析的推理。作者也表示给了手算估计来核对结果。

![arXiv 上 A Frontier de Sitter model in M theory 的摘要页](../../../assets/images/blog/gpt-ada-physics-2.png)

*arXiv 摘要页：2026 年 12 月 18 日提交，111 页，附代码链接。2026-12-22 截图。*

## 第二篇：时间保持连续的格点

第二篇作者是加州大学圣塔芭芭拉分校的 Nathaniel Craig：《A Hamiltonian formulation of chiral lattice gauge theories》（PDF 挂在 OpenAI 的 CDN 上）。把标准模型放到格点上一直很难：弱力对左旋和右旋粒子区别对待，而最简单的格点规则会多出不需要的伙伴粒子。格点有两种做法——四维时空一起网格化（OpenAI 比喻成“照片”），或者只把空间网格化、时间保持连续（比喻成“电影”）。2026 年 11 月 Craig 和 GPT-6 Astra 做的是“照片”；这次的新预印本做的是“电影”，被描述为原理验证：精心设计的相互作用能在低能下把不需要的伙伴挡在计算之外。

## 哪些已核实，哪些还没

- **状态**：两篇都只是 arXiv 或 OpenAI 网站上的预印本，没有期刊正式发表，也还没有第三方复现。
- **是谁在下结论**：文章是 OpenAI 自己发的，工作由它组织、论文托管在它的站点上，两篇都附了 AI 使用披露。把它当公司自述看。
- **适用范围**：de Sitter 的结论按摘要原文是 "under the stated assumptions on local source matching and M-theory EFT power counting" 成立，是一个更简单的模型，不是我们宇宙的模型。
- **能不能用**：GPT-Ada 只对 Voyager 合作方开放，OpenAI 说获批客户可以在 Codex 和 API 里用它，没有公开价格。

## 今天用公开 API 能做什么

公开的旗舰模型比受限版落后一两周，但一个 Key 就能调。Poixe AI（`https://api.poixe.com/v1`）2026-12-22 的单价，官方价 8 折，每百万 token：

| 模型 | 官方 输入 / 输出 | Poixe 输入 / 输出 |
|---|---|---|
| gpt-6.3-astra | $8 / $40 | $6.40 / $32.00 |
| gpt-6.2-sol | $2 / $10 | $1.60 / $8.00 |
| claude-opus-5-5 | $4 / $20 | $3.20 / $16.00 |
| gemini-helium | $1.50 / $7.50 | $1.20 / $6.00 |

当天模型列表 186 个 ID，$5 起充。

## 参考来源

- [OpenAI：GPT-Ada helps physicists make progress on decades-old problems（2026-12-21）](https://openai.com/index/gpt-ada-physics)
- [arXiv:2612.30255 — A Frontier de Sitter model in M theory（2026-12-18 提交）](https://arxiv.org/abs/2612.30255)
- [arXiv:2612.30255 的代码仓库](https://github.com/gbdl/ds-frontier)
- [Nathaniel Craig：A Hamiltonian formulation of chiral lattice gauge theories（PDF）](https://cdn.openai.com/pdf/e30847dd-30ae-4b10-94c2-d0797c97be47/hamiltonian-formulation-of-chiral-lattice-gauge-theories.pdf)
- [OpenAI：A step toward defining the Standard Model on a lattice（2026 年 11 月）](https://openai.com/index/step-toward-defining-the-standard-model/)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)（2026-12-22 查询）
