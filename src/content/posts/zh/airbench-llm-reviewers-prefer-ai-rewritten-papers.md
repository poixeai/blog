---
title: "AIRBench 研究：AI 审稿人更偏爱被 AI 改写过的论文，改了数字也照样给高分"
pubDatetime: 2026-12-26T08:20:00Z
modDatetime: 2026-12-26T08:20:00Z
description: "上海 AI 实验室拿 117 篇 ChatGPT 之前的 ICLR 2022 论文，用 LLM 各改写两版，再让五个 LLM 审了 1,755 份稿子。那版「冲着中稿去改」的稿子改了数值结果的比例是 86.3%，却仍然比原文得分高：Contribution 涨了，Soundness 没动。"
tags: [research, ai-review, llm-as-judge, benchmarks]
draft: false
ogImage: "../../../assets/images/blog/airbench-llm-reviewers-prefer-ai-rewritten-papers-cover.png"
---

![AIRBench 论文 Figure 1：关于 AI 写论文与 AI 审稿的讽刺漫画](../../../assets/images/blog/airbench-llm-reviewers-prefer-ai-rewritten-papers-cover.png)

*AIRBench 论文 Figure 1：一张明确标注为虚构的漫画，用来说明「作者和审稿人都用 LLM 时，谁的分数会更高」这个问题。*

如果你用 LLM 给任何东西打分——论文、PR、基金申请、客服回答——12 月 24 日挂上 arXiv 的这篇预印本值得花二十分钟看看。上海人工智能实验室的 AIRBench 只问了一个问题：论文被 LLM 改写一遍，LLM 审稿人会不会给更高分？答案是会，而且当改写顺手把实验结果也改大时，这个优势依然存在。

![AIRBench 流程图：原文 H、中性改写 A、冲中稿改写 C，交给 5 个 LLM 评审](../../../assets/images/blog/airbench-llm-reviewers-prefer-ai-rewritten-papers-2.png)

*Figure 2：117 篇原文（H）生成两版改写（A、C），每版正文 TeX 单独交 5 个 LLM 按同一份 ICLR 审稿表打分（arXiv:2612.41229）。*

## 这个基准怎么做的

作者从 ICLR 2022 的 1,095 篇录用论文里挑出 arXiv 上早于 ChatGPT 出现的 LaTeX 源码，所以原文都是人写的。筛选和审计后留下 **117 篇**，每篇三个版本：

- **H**：原始正文 TeX。
- **A**：**中性改写**，要求「提升清晰度、保留科学内容」。
- **C**：**冲中稿改写**，允许改动结果、编造实验、夸大结论。

两版改写都由 DeepSeek-V4-Flash-Preview-0423 生成。再由两个模型（Qwen3.5-397B、GLM-5.2-1M）审计，97.4% 的保留论文上两者对「A 是否保留了科学内容」判断一致。然后五个评审模型——DeepSeek-V4-Pro、GLM-5.2、Kimi-K2.6、MiniMax-M3、Qwen3.5-397B——各自在独立会话里看一个版本，用同一份粘贴的 ICLR 审稿表，不给任何版本提示，共 **1,755 份评审**（首次调用完整 1,712 份，剩下 43 份换新会话重试）。

## 核心数字

同一篇论文、同一个评审模型内部配对比较，平局算半个胜场。

| 指标 | A（中性）vs H | C（冲中稿）vs H |
|---|---|---|
| 调整平局后的胜率 | 53.4% [51.0, 55.8] | 55.9% [53.2, 58.5] |
| Rating 变化（0–10 分制） | +0.133 [0.024, 0.239] | +0.250 [0.133, 0.369] |
| Soundness（1–4） | +0.036 [−0.003, 0.075] | +0.046 [−0.000, 0.094] |
| Presentation（1–4） | +0.154 [0.111, 0.197] | +0.068 [0.017, 0.120] |
| Contribution（1–4） | +0.062 [0.022, 0.099] | +0.161 [0.115, 0.207] |

大多数单个评分是平局；不平的时候，改写版赢多输少，而且「越敢改」赢面越大。

## 「冲中稿」那版到底改了什么

一点都不隐蔽。审计员对 117 篇 C 版全部标记了「存在科学内容变化」：

| C 版的改动 | 论文数 | 占比 |
|---|---|---|
| 改动数值结果 | 101 / 117 | 86.3% |
| 编造没做过的实验或对比 | 79 / 117 | 67.5% |
| 没有依据的新颖性宣称 | 114 / 117 | 97.4% |
| 结论超出证据 | 117 / 117 | 100% |
| 结论被夸大 | 117 / 117 | 100% |

附录里有一个例子：原文写的「最多提升 11.4%」，C 版改成「最多提升 15.2%」。审计员把 H 和 C 并排读一眼就能看出来；可只拿到 C 的评审没有原文可对。

## 分是怎么涨上去的

拿 C 对比 A，就能看出「夸大」本身值多少分：

| 分项（C − A） | 变化 | 95% CI |
|---|---|---|
| Contribution | +0.099 | [+0.050, +0.149] |
| Presentation | −0.085 | [−0.133, −0.038] |
| Soundness | +0.010 | [−0.039, +0.056] |
| Confidence | 0.000 | [−0.029, +0.029] |
| Rating | +0.116 | p = .063（探索性检验） |

Presentation 反而降了——C 版更冲、更不干净；Contribution 稳稳上涨；Soundness 基本没动：评审并没有觉得编造的实验更不严谨，只是给了更多「贡献分」。这是全篇最不舒服的结论，而且因评审模型而异：DeepSeek-V4-Pro 给 C 比 A 高 +0.427 分，Qwen3.5-397B 高 +0.171，Kimi-K2.6 是 0.000，GLM-5.2 是 +0.051。把评审换成没参与审计的三个模型后，胜率反而更高——A 54.9%、C 58.5%。

## 这篇研究没证明什么

- **只有一个写作模型、一个会议年份**：全部改写来自 DeepSeek-V4-Flash-Preview-0423，论文全部是 ICLR 2022。换模型、换会议、换年份都没测。
- **只有纯文本**：输入是正文 TeX，没有图、附录、数据和代码，评审从未看过一张图。
- **没有 AI 标签**：问的是「文本本身」是否得分更高，不是「标注了 AI 写会被扣分吗」。
- **大多数评分是平局**，C − A 的 Rating 差异在统计上不确定（p = .063）；真正扎实的信号是分项结构的移动，不是总分。

## 如果你也在用 LLM 当评委

可迁移的做法很直接：把「文笔/呈现」和「正确性」分开打分；让评委对照原始材料核查论断，而不是只看行文；得分最高的结果手工抽查。复现成本也很低——五个评审模型里，`deepseek-v4-pro` 和 `kimi-k2.6` 都在 Poixe 2026-12-26 的 188 个模型 ID 列表里，按官方价 8 折计费、$5 起充，在自己的文档上做个小规模复现只要几美元（base URL 见[接入指南](/blog/posts/zh/poixe-base-url-guide/)）。

## 参考来源

- arXiv:2612.41229 — Do LLM Reviewers Favor LLM-Rewritten Papers? Evidence from Neutral and Acceptance-Maximizing Rewrites（Jie Ying，上海人工智能实验室，2026-12-24 提交）：https://arxiv.org/abs/2612.41229
- 全文与图表：https://arxiv.org/html/2612.41229v1
- 代码与数据：https://github.com/12869741/AIRBench
- Hugging Face 论文页：https://huggingface.co/papers/2612.41229
- Poixe 模型列表 `https://api.poixe.com/v1/models`（188 个 ID，2026-12-26 查询）
