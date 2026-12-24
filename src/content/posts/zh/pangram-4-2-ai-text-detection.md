---
title: "Pangram 4.2 官方数据读解：GPT-6.3 Astra 检出率 97.8%，AI 法律意见书还有 23% 漏检（2026 年 12 月）"
pubDatetime: 2026-12-25T04:15:00Z
modDatetime: 2026-12-25T04:15:00Z
description: "Pangram 4.2（12 月 23 日模型卡）只是重训不是换架构，数据全是厂商自测：GPT-6.3 Astra 漏检从 7.1% 降到 2.2%，12 个前沿模型平均检出 98.23%，人类语料误报为 0%；但留出的 AI 法律意见书漏检 23%。全文表格、能力边界、以及模型卡没写的争议。"
tags: [ai-detection, benchmarks, model-card, ai-models]
draft: false
ogImage: "../../../assets/images/blog/pangram-4-2-ai-text-detection-cover.png"
---

![Pangram 4.2 模型卡（2026 年 12 月 23 日）更新日志：7.1% 降到 2.2%、48% 降到 0.3%](../../../assets/images/blog/pangram-4-2-ai-text-detection-cover.png)

*截图：pangram.com/research/model-card/pangram-4-2，2026-12-25 抓取。*

Pangram Labs 在 2026 年 12 月 23 日发了 Pangram 4.2 的模型卡：一个日期徽章、五位署名作者、三条更新日志。这份卡值得逐行看，因为它的亮眼数字既是真的，也比标题里听起来窄得多——架构没换、评测是自家的，而且检测器真正吃瘪的那个场景（23% 漏检）就写在卡上。

## 到底改了什么

架构、输出、解码方式都不变，官方说法是「对之前模型的重训」。相对 4.1 的改动是修 bug，外加「用最新前沿模型的生成内容大幅扩充了合成训练集」。三点声称的改进：

- **前沿模型**：在「最具挑战性的 AI 基准」上，GPT-6.3 Astra 的漏检率从 4.1 的 7.1% 降到 4.2 的 2.2%。
- **难写的文体**：在一组长篇 AI 生成的创意写作上，漏检从 48% 降到 0.3%；同时 11 个人类写作领域的合并误报率从 0.014% 降到 0.009%。
- **预处理**：修掉一个 bug——某些罕见 unicode 字符会让 AI 分数轻微抖动，偶尔导致混合文本里的片段标签翻转。

## 头条数字，以及这些数字的定义

![Pangram 4.2 评测部分：方法论段落与 Headline Accuracy 表](../../../assets/images/blog/pangram-4-2-ai-text-detection-2.png)

*截图：pangram.com/research/model-card/pangram-4-2 评测章节，2026-12-25 抓取。*

这里的「误报」定义很严：一篇完全由人写的文本，只要模型预测不是 100% 人类，就算误报。所以任何一点 AI 概率都会算成假警报。漏检反之。

| 类别 | 基准 | 样本量 | Pangram 4.2 |
|---|---|---|---|
| 误报率 FPR | FineWeb 英文 | 1,000,000 | 0.0107% |
| 误报率 FPR | FineWeb2 多语言（104 种语言） | 996,273 | 0.007% |
| 漏检率 FNR | 12 个前沿模型 | 126,846 | 1.77% |

1.77% 只是平均，分模型的表才是信息量所在（126,846 条合成文档，prompt 从 LMSYS-Chat-1M 采样，生成时开 extra high reasoning）：

| 厂商 | 模型 | 样本数 | 检出率 |
|---|---|---|---|
| Anthropic | Claude Opus 5.6 | 11,598 | 99.2% |
| Anthropic | Claude Fable 5.2 | 11,497 | 99.1% |
| Moonshot AI | Kimi K3.1 Pro | 10,627 | 98.9% |
| DeepSeek | DeepSeek V4.1 Flash | 9,897 | 98.8% |
| Mistral AI | Mistral Large 4 | 10,217 | 98.8% |
| Google | Gemini 4 Hydrogen | 11,098 | 98.3% |
| Google | Gemini 4 Neon | 10,888 | 97.9% |
| OpenAI | GPT-6.3 Astra | 10,624 | 97.8% |
| OpenAI | GPT-6.2 Sol | 10,328 | 97.7% |
| OpenAI | GPT-6.2 Astra | 10,069 | 97.5% |
| OpenAI | GPT-6.1 Terra | 9,134 | 97.4% |
| Google | Gemini 4 Carbon | 10,869 | 97.1% |

人类语料上误报全是 0：5,795 篇 2022 年前 ESL 作文（SAMuLCAT）、5,593 篇 ICNALE WE、2,850 篇 CELL、829 篇 MICUSP、91 篇 TOEFL 作文，以及 7,968 篇 UChicago 人类对照组文档。

## 所有人都跳过的那 23%

「Domain Recall」下面有三行：2026 年末前沿模型创意写作 8,395 篇，漏检 0.3%；Essays & Fiction Frontier Suite 6,000 篇，0.2%；**留出的 AI 法律意见书 2,395 篇，漏检 23%**。另外一个窟窿：在 Jabarian & Imas 数据集的 stealthgpt 分片上，2.7% 的 AI 文本能混过去。

所以对 Pangram 4.2 诚实的总结是「散文很强，密集专业文本一般」，这话是它自己的表格说的。拿检测分数去判合同、备忘录、医疗摘要，信号强度比判一篇博客弱得多。

## 它明确不评的东西

模型卡把不适合的内容写清楚了：代码、标记语言或 Markdown；AI/机器翻译；AI 转录稿；文档前后置部分（目录、扉页、索引、参考文献）；图表文字（坐标轴标签、表格数据）；没有句末标点的规范化文本；数学记号；高度格式化的文本（诗、菜谱之类）。它要求 50 词以上的完整句子，优先给原始文本或 .docx，PDF 因为解析会引入伪影、结果要再核一遍。官方原话：「FP/FN 结果永远应该二次确认」。

## 输出是一张文档地图，不是一个判决

Pangram 4.2 返回一段段不重叠、长度可变的片段，每段在 token 层面标成 Human、AI-Assisted 或 AI-Generated，带 `ai_assistance_score`（= P(AI 生成) + 0.5 × P(AI 辅助)）、校准置信度、`start_index`/`end_index` 偏移，还有 `humanizer_score` 和 `is_humanized`（判断是否被「人味化」工具改写）。文档层面给 `fraction_human`/`fraction_ai_assisted`/`fraction_ai`，再加一个短分类：人类字符 ≥90% 判 Human，AI 生成字符 ≥80% 判 AI，其余 Mixed。

## 模型卡里没写的争议

SiliconANGLE 的报道补了另一面：一篇 2025 年 ACL Anthology 的论文发现，早期 Pangram 模型在检出上与人类专家相当，但误报率约 2%（大约 1/50），而当时公司宣传的是万分之一。华尔街日报的 James Taranto 在三位作者被标成 AI 后称之为「诽谤机器」（其中两位后来说他们确实用 AI 做过润色）。滑铁卢大学 9 月停用了 Turnitin；MIT 的立场是检测器根本不管用，学校应该改政策而不是抓人。Pangram 自己的伦理段落也承认「模型有非零错误率，这些错误可能造成伤害」。

顺带一个规模参考（同样来自那篇报道）：NBER 统计显示，AI 生成写作在 2023 年前还没出现在 STEM 博士论文里，2026 年已经波及约 29% 的美国 STEM 博士论文。这种事只会比误报率下降更快。

## 想自己跑一遍的话

Pangram 基准里的 12 个模型，有 9 个在 Poixe AI 上架，按官方价 8 折计费，做个小语料对照不贵（每百万 token）：

| 模型 ID | 8 折输入 | 8 折输出 |
|---|---|---|
| gpt-6.1-terra | $0.80 | $4.00 |
| gpt-6.2-sol | $1.60 | $8.00 |
| gpt-6.2-astra | $6.40 | $32.00 |
| gpt-6.3-astra | $6.40 | $32.00 |
| gemini-4-hydrogen | $1.20 | $6.00 |
| gemini-4-neon | $2.40 | $12.00 |
| gemini-4-carbon | $3.20 | $16.00 |
| claude-opus-5-6 | $3.20 | $16.00 |
| claude-fable-5-2 | $6.40 | $32.00 |

没上架的三个是 Mistral Large 4、Kimi K3.1 Pro、DeepSeek V4.1 Flash——平台上最接近的 ID 是 `kimi-k3` 和 `deepseek-v4-flash`，不是同一版本。2026-12-25 实测 `GET https://api.poixe.com/v1/models` 共 188 个 ID；用 `POST https://api.poixe.com/v1/chat/completions`、`model: "gpt-6.3-astra"` 生成一段，再丢给检测器打分，就能自己验一次。

## 参考来源

- Pangram 4.2 模型卡（更新日志、Headline Accuracy、分模型检出表、Domain Recall、适用范围、输出字段、伦理声明）：https://www.pangram.com/research/model-card/pangram-4-2（2026-12-25 访问）
- SiliconANGLE："AI-generated text detector Pangram releases improved system to catch newest frontier models"，2026-12-24：https://siliconangle.com/2026/12/24/ai-generated-text-detector-pangram-releases-improved-system（ACL Anthology 2025 论文、Taranto、滑铁卢大学、MIT、NBER 数据）
- Poixe AI `GET https://api.poixe.com/v1/models` → 188 个 ID；价格来自 https://backend.poixe.com/api/tool/price_v2，`level_config` 0.8 为实际折扣（2026-12-25）
- Poixe AI 文档，价格：https://docs.poixe.com/cn/docs/models-pricing/pricing.md（2026-12-25 访问）
