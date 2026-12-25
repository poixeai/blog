---
title: "Google DeepMind 发布《Capabilities of Gemini 4 in Medicine》：Gemini 4 Neon 12 项医疗基准拿下 10 项，每任务 $0.92，成本只有 Claude Opus 5.5 的 1/2.6（2026）"
pubDatetime: 2026-12-25T02:20:00Z
modDatetime: 2026-12-25T02:20:00Z
description: "Google DeepMind 12 月 23 日上传的预印本（arXiv:2612.38225）用 12 套医疗基准、11,359 个任务，把四个 Gemini 4 模型和 Claude Opus 5.5、GPT-6 Astra 放在一起比。Neon 峰值 67.0% 每任务 $0.92，Opus 5.5 是 64.1% / $2.40；Helium 用 $0.39 追平 Opus 5.5 准确率。附 6 个合作方真实案例（Practo 找出 30 个埋入处方错误里的 23 个）与原文没强调的坑。"
tags: [gemini, google-deepmind, 基准测试, 医疗ai]
draft: false
ogImage: "../../../assets/images/blog/gemini-4-medicine-benchmarks-cover.png"
---

![论文 Figure 1：12 项医疗基准的峰值成绩与成本-准确率前沿](../../../assets/images/blog/gemini-4-medicine-benchmarks-cover.png)

*预印本 Figure 1：六个模型在 12 项临床基准上的峰值成绩，右图是每任务 API 成本（对数轴）。来源：Google DeepMind，arXiv:2612.38225（CC BY-NC-ND 4.0）。*

Google DeepMind 12 月 23 日上传了一份 90 多位作者的预印本《Capabilities of Gemini 4 in Medicine》（arXiv:2612.38225v1）。结论里最扎眼的不是准确率而是成本：四个 Gemini 4 模型在峰值推理档位拿下 12 项临床基准中的 10 项，而成绩最高的那个，每任务 API 花费大约只有 Claude Opus 5.5 的 1/2.6。

## 测了什么

这次不是纯问答排行榜：12 套基准、11,359 个任务，覆盖真实临床软件操作、长扫描病历、医学影像、音视频远程问诊、急诊病例和多轮患者扮演。六大家族、三个推理档位、不做任务微调，共 18 种配置：

| 峰值档位模型 | 12 项基准均值 | 每任务平均 API 成本 |
|---|---|---|
| Gemini 4 Neon（xhigh） | **67.0%** | $0.92 |
| Gemini 4 Helium（high，临时定价） | 65.1% | $0.39 |
| Gemini 4 Carbon（max） | 64.2% | $0.98 |
| Gemini 4 Hydrogen（high） | 61.5% | $0.25 |
| Claude Opus 5.5（max） | 64.1% | $2.40 |
| GPT-6 Astra（max） | 60.6% | $1.09 |

Gemini 4 拿下 12 项里的 10 项：Neon 七项、Carbon 两项、Helium 一项。GPT-6 Astra 只在 HealthBench Professional（64.8% 对 63.5%）和 AMIE Multimodal（94.7% 对 Carbon 的 94.2%）保住微弱领先。

## 真正的结论是成本曲线

论文的成本-准确率前沿有 8 个点，全部属于 Gemini 4——Hydrogen、Helium、Neon 合起来严格压过所有 Carbon、Opus 5.5 和 Astra 配置。三个数字最能说明问题：

- **Neon** 以 67.0% 拿到最高均值，每任务 $0.92，比 Opus 5.5 的 $2.40 便宜 2.6 倍。
- **Helium** 用 $0.39 追平 Opus 5.5 的准确率，成本差 6.1 倍——但用的是临时定价，论文自己标了。
- **低档 Neon** 用便宜 6.3 倍的成本追平峰值档的 GPT-6 Astra。

有一项调整会让标题没那么响：成本模型里 Gemini 4 用的是统一缓存命中率，外部模型用的是厂家日志。当作者把 agent 前缀缓存率拉齐到 96%、或拉齐到 Opus 5.5 实测的 85.7% 时，Neon 的优势从 2.6 倍缩到约 1.9 倍（相当于 Opus 5.5 成本的 53%–54%），Helium 缩到约 4.3 倍。前沿的形状没变。

## 6 个合作方案例，以及被查出来的失败

报告后半段是 6 个合作方的真实部署，跑完都做了审计：

- **斯坦福**：全蛋白组孟德尔随机化审计，修好了 20,614 个下溢 p 值、漏掉的 310 个蛋白子集、6,570 个变异等位基因连接错位，并复现了 29 个基准估计（R² = 0.994）。
- **Gamow Labs / NICUnet / Northwell**：在一个未确诊新生儿全基因组病例里，模型推翻了原先报出的 1.72 Mb 17q12 缺失（深度比 1.094，缺失应接近 0.50），并定位到一个新的 LHX1 移码变异，被团队判断为可能致病；审计同时发现叙述中的数字与日期错误。
- **Broad Institute**：前瞻性三药黑色素瘤筛选中，72 小时 ATP 信号被压到对照的 43.26%，但模型高估了效果（预测 22.6%）。
- **Abridge**：病历与文献综合里发现抗凝状态记录不一致、单篇病历内部自相矛盾，同时漏掉了锂盐「暂停-恢复」方案里的恢复步骤。
- **Practo**：门诊随访计划中，模型在 30 个埋入的处方错误里找出 **23 个**，Gemini 3.1 Pro 是 15 个，而 token 用量少了 63%。
- **约翰斯·霍普金斯**：个性化心血管预防指导消息经临床医生审核，被认为可执行、安全、符合指南。

## 数字没告诉你的部分

![arXiv 上 2612.38225 的页面，2026-12-23 提交](../../../assets/images/blog/gemini-4-medicine-benchmarks-2.png)

*arXiv 页面（2612.38225v1，2026-12-23 提交）：90 多位作者，来自 DeepMind、Google Research、Google for Health 和多家合作医院。*

引用这条前沿曲线之前，先看小字。

- **对 Opus 5.5 的优势不显著。** Neon 在 12 项里赢了 11 项，但总体差距不显著（p = 0.10），因为 AMIE Multimodal 上的一次大败把收益抵消了。只在 7 项独立外部基准上看，Neon 全胜（p = 0.016）。
- **评分器版本不同。** Helium 到得晚，有四套基准用的是 12 月更新版评分器；在 Hydrogen 上，新评分器严了 0.43–0.93 个百分点。论文因此说「偏向 Helium 的比较是保守的」。
- **降档的表现不一样。** Carbon 在低档位仍坚持用工具、准确率掉得很少；其它 Gemini 4 和 Opus 5.5 会提前停止探索，成本降了，agent 任务准确率也跟着掉。
- **严格完成率仍然低。** DAYJOB: Healthcare 的 pass@1 最高只有 23.3%（Neon）。子步骤分数高，不等于事情做完了。
- **还不能上病人。** 作者声明：这些是研究用基础模型，不代表消费级 Gemini 产品的表现，也「不证明可以直接用于患者诊疗」。
- **没经过同行评审。** 预印本；6 个案例里有 3 个跑的是现已弃用的 Gemini 4 Argon；MedGemma 占了全部任务的 74.7%，所以主指标用的是 12 项基准的等权平均。

## 这些模型在 Poixe 上的价格

Poixe 上四个 Gemini 4 变体和两个对标模型都有，按官方价 ×0.8 计费（2026-12-25 快照，`GET https://api.poixe.com/v1/models`）：

| Poixe 模型 ID | 官方价（输入 / 缓存 / 输出，每百万） | 8 折后 |
|---|---|---|
| `gemini-4-neon` | $3 / $0.15 / $15 | $2.40 / $0.12 / $12.00 |
| `gemini-4-carbon` | $4 / $0.20 / $20 | $3.20 / $0.16 / $16.00 |
| `gemini-4-hydrogen` | $1.5 / $0.075 / $7.5 | $1.20 / $0.06 / $6.00 |
| `gemini-helium` | $1.5 / $0.075 / $7.5 | $1.20 / $0.06 / $6.00 |
| `claude-opus-5-5` | $4 / $0.20 / $20 | $3.20 / $0.16 / $16.00 |
| `gpt-6-astra` | $10 / $1 / $50 | $8.00 / $0.80 / $40.00 |

把论文的每任务估算也乘 0.8，排序基本不变：Neon 约 $0.74、Helium $0.31、Opus 5.5 $1.92、Astra $0.87。这只是按论文 token 结构算的算术，不是新测量——缓存命中率和重试都会让它浮动。OpenAI 兼容接口用 `https://api.poixe.com/v1`，Anthropic Messages 用 `https://api.poixe.com`。

## 参考来源

- [Capabilities of Gemini 4 in Medicine（arXiv:2612.38225v1）](https://arxiv.org/abs/2612.38225) — 2026-12-23 提交；本文用到 Table 2、Table B.1/B.2、Figure 1 与第 3–4 节
- [PDF 全文](https://arxiv.org/pdf/2612.38225v1) — Figure 1 由第 3 页渲染
- [Poixe 文档 — 模型价格](https://docs.poixe.com/cn/docs/models-pricing/pricing) 与价格接口 `gemini/default/*`，2026-12-25 查（官方价 ×0.8）
- 2026-12-25 实测：`GET https://api.poixe.com/v1/models` 确认存在 `gemini-4-neon`、`gemini-4-carbon`、`gemini-4-hydrogen`、`gemini-helium`、`claude-opus-5-5`、`gpt-6-astra`
- 相关：[Gemini 4 Neon API 价格](https://poixeai.github.io/blog/posts/zh/gemini-4-neon-api-pricing/) · [Claude Opus 5.6 API 价格](https://poixeai.github.io/blog/posts/zh/claude-opus-5-6-api-pricing/)
