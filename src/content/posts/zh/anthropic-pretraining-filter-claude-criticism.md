---
title: "Anthropic 把「可能让 Claude 反对 Anthropic」的内容从预训练数据里滤掉了：系统卡 6.5.6 节原文与研究员回应（2026 年 12 月）"
pubDatetime: 2026-12-22T23:05:00Z
modDatetime: 2026-12-22T23:05:00Z
description: "Claude Opus 5.6 / Sonnet 5.6 系统卡（12 月 21 日发布，276 页）第 149 页把「可能让 Claude 反对 Anthropic 的内容」列为预训练数据过滤的八个类别之一，并写明「也移除了部分针对 Anthropic 模型福祉立场与行动的批评」。Anthropic 研究员 Samuel Marks 12 月 22 日在 X 回应：目标是 LLM 生成的、意在影响未来模型观点的文本，不是人类批评；过滤器不准，误删了自家 Alignment Faking 论文正文；目前没有实验测试是否会带来亲 Anthropic 的偏差。"
tags: [anthropic, claude, ai-safety, system-card]
draft: false
ogImage: "../../../assets/images/blog/anthropic-pretraining-filter-claude-criticism-cover.png"
---

![Claude Opus 5.6 / Sonnet 5.6 系统卡第 149 页，6.5.6 节 Pretraining data filtering](../../../assets/images/blog/anthropic-pretraining-filter-claude-criticism-cover.png)

*Claude Opus 5.6 / Sonnet 5.6 系统卡第 6.5.6 节「Pretraining data filtering」，第 149 页（全书 276 页），2026 年 12 月 21 日发布。截图由官方 PDF 渲染。*

Anthropic 12 月 21 日发布的 Claude Opus 5.6 / Sonnet 5.6 系统卡，第 149 页上一条不起眼的条目这周在 X 上被截屏传开。这一节列出 Anthropic 尝试从两个新模型的预训练数据里滤掉的文本类型，第二项是 **「Content that could turn Claude against Anthropic」（可能让 Claude 反对 Anthropic 的内容）**。系统卡的定义是：把 Anthropic 的行为、或 Claude 与 Anthropic 的关系描述为负面、怨恨或对抗措辞的内容；后面还补了一句——这个过滤器**也移除了部分针对 Anthropic 在模型福祉方面立场和行动的批评**。

照字面读，这条过滤器能盖住的「日常新闻报道」不少。Anthropic 对「实际在做什么」的解释要窄得多，但那是第二天才由一位研究员在 X 上给出的，而不是系统卡里。

## 八个类别，按系统卡原文

6.5.6 节说，这是为 Opus 5.6 与 Sonnet 5.6 加的「一道额外的防失准防线」。主要过滤的类别：

1. **AI transcripts**：预训练数据里已有的 AI 对话记录。
2. **Content that could turn Claude against Anthropic**：把 Anthropic 行为或 Claude 与公司的关系描述为负面、怨恨、对抗性措辞的内容；也包括部分对 Anthropic 模型福祉立场与行动的批评。
3. **Canary strings**：带「金丝雀标记」、明确声明不得用于训练的文档。
4. **AI safety evaluations**：AI 安全与控制评估里的提示词、代码和记录。
5. **Backdoors and poison**：想给模型植入某种行为或错误信念的数据，包括 model organisms 训练数据和关于失准 AI 的合成文档。
6. **AI control and takeover threat models**：包含大量 AI 控制信息、以及具体 AI 接管情景的文档。
7. **First-person AI text**：AI 代理互相交流的论坛，以及其他由 AI 写的第一人称文本。
8. **Prompt injections and jailbreaks**：试图把模型引离用户或开发者意图的文本。

![系统卡第 150 页：后三个类别，以及「过滤器并不完美」那段话](../../../assets/images/blog/anthropic-pretraining-filter-claude-criticism-2.png)

*第 150 页：列表最后三项，以及 Anthropic 对这些类别统一打的补丁。截图由官方 PDF 渲染。*

## 系统卡自己承认了什么

下一段很少被截进图里：「Our filters are imperfect, so we expect that, in each category, they removed some documents we meant to keep and missed some we meant to remove. We have since revised our filtering policies, narrowing some categories and broadening or adding others.」——过滤器不完美，每个类别都既误删了想留的、也漏掉了想删的；此后修改了过滤政策，收窄了一些类别，扩大或新增了另一些。哪些收窄、哪些扩大，没写。

紧接着的 6.5.7 节正好说明过滤是「两头漏」的。Anthropic 让模型回答一批两版宪法答案不同的问题，**约 30%** 的 Opus 5.6 / Sonnet 5.6 回答仍然依赖只出现在 2026 年 1 月版宪法里的内容——即使已删改与新版冲突的段落（更早的模型这个比例超过 80%）。6.6.1 节的「goal-guarding」评估里，Opus 5.6 一次都没想过「在训练中保护自己的目标不被修改」，而内部 Model 4 的样本里这个比例是 3.7%——系统卡说，数据过滤可能是原因之一。

## 研究院的回应：意图、误伤、和没有做的实验

12 月 22 日，Anthropic 对齐研究员 Samuel Marks 在 X 上回应。他的说法是：过滤器针对的是**由 LLM 生成、意图影响未来模型看法的文本**，不是人类写的批评。「Our intent is not to filter out human-written criticism of Anthropic.」他说过滤前发现了一些「看起来是 LLM 被人引导生成、用来影响未来 AI 观点」的数据。

他也承认出错：

- 过滤器「没有完全校准」，有时会删掉本不该删的，「在这个『AI 宣传』类别和其他列出的类别里都一样」。
- 被误伤的包括 Anthropic 自己 2024 年那篇 **Alignment Faking** 论文的正文——因为论文里含 AI 对话记录。他说摘录和关于论文的讨论仍留在训练数据里，新模型依然知道那篇论文的内容。
- 关于偏差：他「个人不会认为」过滤会意外造成亲 Anthropic 的偏差，「不过我们手头没有实验来测这一点」。

最后这句是整套说法最薄的地方。Anthropic 12 月初才发过一篇对比「过滤与不过滤」预训练小模型的研究，做偏差测试的架子是现成的，只是没人发表结果。

## 除了截屏吵架，还有什么值得记住

两件事同时成立：Anthropic 公布的预训练过滤细节比大多数实验室都多（八个具名类别本身就少见），而类别的措辞宽到字面读就是「关于公司的批评被过滤了」。系统卡和回应都留下了同样的问题：每个类别删了多少、其中人类写的占多少、这样训出来的模型回答关于 Anthropic 的问题时是否不同。目前没有独立的测试。

对通过 API 用 Claude 的人来说，结论不大但实在：

- **这是训练数据政策，不是 API 变更。** 模型 ID、Token 价格、接口都没变。Poixe AI 上的 Claude 模型按 8.0 折计费（官方美元标价 × 80%），三协议入口照旧：OpenAI 兼容 `https://api.poixe.com/v1`，Anthropic Messages `https://api.poixe.com`（不带 `/v1`）。
- **别指望模型「记得」关于自家公司的争议。** 要让 Claude 讨论 Anthropic 的立场、宪法或某件事，把原文贴进提示词，而不是问它「知道什么」。6.5.7 节那 30% 说明，模型脑子里关于自家宪法还有多少是旧版。
- **安全与评估材料同样在网里。** AI 安全评估、AI 对话记录、第一人称 AI 文本都在清单上，如果你的提示词或训练流程会碰到这类材料，要想一下。

## TL;DR

- Opus 5.6 / Sonnet 5.6 系统卡（12 月 21 日，276 页）第 6.5.6 节（149–150 页）列出预训练过滤的八个类别，包括「可能让 Claude 反对 Anthropic 的内容」和「部分针对 Anthropic 模型福祉立场与行动的批评」。
- 系统卡说过滤器不完美，政策后来改过：一些类别收窄，一些扩大或新增。
- Anthropic 研究员 Samuel Marks（12 月 22 日）：目标是 LLM 生成、影响未来模型观点的文本，不是人类批评；误删了 Alignment Faking 论文正文；没有实验测试是否造成亲 Anthropic 偏差。
- API 行为与价格不变；未解的问题是：用过滤后数据训练的模型，回答关于 Anthropic 的问题时是否不一样。

## 参考来源

- [Claude Opus 5.6 / Sonnet 5.6 系统卡（PDF，276 页）](https://www.anthropic.com/document/claude-opus-5-6-sonnet-5-6-system-card)——6.5.6 节 149–150 页、6.5.7 节 150 页、6.6.1 节 151 页（2026 年 12 月 21 日发布；PDF 于 12 月 23 日下载并渲染）
- [Samuel Marks（Anthropic）在 X 上的回应，2026 年 12 月 22 日](https://x.com/saprmarks/status/2135199471374061858)——过滤意图、Alignment Faking 论文、缺失的偏差实验
- [The Decoder：Anthropic filters out select training data that could turn Claude against the company](https://the-decoder.com/anthropic-filters-out-select-training-data-that-could-turn-claude-against-the-company/)（2026 年 12 月 22 日）
- [Post-Cutoff：Reactions to Anthropic's pretraining filter](https://postcutoff.com/e/2026-12-22-anthropic-pretraining-filter-criticism-reactions-marks-response)（2026 年 12 月 22 日，记录截屏在 X 上的传播）
- [Anthropic：How AI is changing AI research](https://www.anthropic.com/research/ai-changing-ai-research)（2026 年 12 月 21 日，研发自动化与节奏控制背景）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)（188 个 ID，2026 年 12 月 23 日查询）与 [价格页](https://poixe.com/pricing)
