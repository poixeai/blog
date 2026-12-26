---
title: "$36.71 复刻 Pangram：Berkeley 教授把开源 AI 文本检测器 Wizard Boxer 放上 GitHub，笔记本就能跑"
pubDatetime: 2026-12-26T01:16:00Z
modDatetime: 2026-12-26T01:16:00Z
description: "用 36.71 美元的开放权重 API 调用，照着 Pangram 论文重做了一遍 AI 文本检测器。这篇讲清它公布的每个数字、两条在本机跑起来的命令，以及它现在还不行的地方。"
tags: [ai-detection, open-source, personal-project, berts]
draft: false
ogImage: "../../../assets/images/blog/wizard-boxer-open-source-ai-detector-cover.png"
---

![Wizard Boxer 的 GitHub 仓库页，2026-12-26 截图](../../../assets/images/blog/wizard-boxer-open-source-ai-detector-cover.png)

*2026-12-26 截的 `benjamin-recht/wizard-boxer` 仓库页：133 star、17 fork、MIT 许可、4 个正式版本。*

UC Berkeley 教授 Ben Recht（写 arg min 博客的那位）在 2026 年 12 月 10 日干了件有点不客气的事：先把业界头部 AI 文本检测器的工作原理讲明白，然后直接放出一个能用的复刻版。这个项目叫 [Wizard Boxer](https://github.com/benjamin-recht/wizard-boxer)，训练数据只花了 **36.71 美元**的 API 调用费，而且能在笔记本上跑。

被复刻的 Pangram 是这场「AI 检测之争」的中心，它是按订阅卖的：个人版 **$20/月**（每月 30 万字），专业版 **$65/月**，API 按 Pangram 4.2 计费 **$0.05 / 100 词**——也就是每 1000 词 0.5 美元。Recht 在文章里一句话点题：「Pangram 一个月收 65 美元，我做出来的花费是它的一半。」

![Ben Recht 发布 Wizard Boxer 的 arg min 博客文章，2026-12-10](../../../assets/images/blog/wizard-boxer-open-source-ai-detector-2.png)

*发布文章《The Five Boxing Wizards Jump Quickly》（arg min，2026-12-10）。标题是个全字母句（pangram），算个双关梗。*

## 他到底做了什么

Wizard Boxer 复刻的是 Pangram 论文里的流水线，步骤朴素到有点无聊：

1. **收集 2022 年 11 月之前的人类文字**——那时候 ChatGPT 还不存在，标签可信。仓库的 `01_build_pool.py` 从 12 个域名抓了 721,917 篇文档，再加 15,000 封 Enron 邮件，一共 **736,917 篇**。
2. **为每篇人类样本生成一个 AI「孪生文本」**（synthetic mirrors），用的是 Together AI 上托管的开放权重模型，训练数据里没有任何闭源模型。总花费 **$36.71**，其中最后一轮 hard-negative mining 只花了 0.16 美元。
3. **训练二分类器**——一个 `ModernBERT-base` 微调模型（约 1.5 亿参数），另外「为了好玩」还训了一个 39 MiB 的词袋逻辑回归模型。
4. **Hard-negative mining**——拿分类器去扫更多人类文本，把误判的捡回来加进训练集，再重训。Pangram 论文里叫 Algorithm 1，全部玄机就这么点。

v0.3.1 最终训练集是 **69,265 对样本**。完整数据划分和 AI 镜像文本都放上了 Hugging Face（`brecht18/wizard-boxer-data`），也就是说下面这些数字是可以复现的，不只是「作者自述」。

## 数字，以及数字自带的脚注

以下取自仓库 README（v0.3.1，在 105,322 篇留出集和 Pangram 公开的 `editlens_iclr` 基准上评测）：

| 检测器 | 留出集误报率 | `editlens_iclr` F1 | 2026 年闭源模型召回 |
|---|---|---|---|
| Pangram 4.1（官方宣传数字） | 0.009% | — | 99.6% |
| 神经网络，50% 阈值 | 0.110% | 99.30% | 96%–99% |
| 神经网络，默认（`fpr_0.001`） | 0.070% | 99.10% | 96%–99% |
| 神经网络，严格（`fpr_0.0001`） | 0.0095%（10 / 105,322） | 97.70% | 92%–96% |
| 词袋模型，50% 阈值 | 0.324% | 96.71% | 89%–96% |
| 词袋模型，严格 | 0.016% | 85.24% | 67%–75% |

这张表最妙的是第四行：在严格阈值下 Wizard Boxer 报 **0.0095% 误报率**，和 Pangram 宣传的 0.009% 是同一量级——而整个训练数据只花了 36.71 美元。README 也很老实地说，Pangram 的数字没有在它这个留出集上重测过，「他们收太贵了，测不起」。

## 怎么在自己电脑上跑

打分需要的东西都在 `standalone/` 目录，权重会自动下载（带 SHA-256 校验，缓存在 `~/.cache/wizard-boxer/`，不需要 Git LFS，也不用登录）：

```bash
cd standalone
uv run predict.py --file essay.txt

# 严格 ~0.01% 误报率，长文章同时看每个窗口的分数
uv run predict.py --file paper.txt --operating-point fpr_0.0001 --show-windows

# 从剪贴板或管道读
pbpaste | uv run predict.py

# 39 MiB 的 CPU 模型，不需要装 PyTorch
uv run predict.py --model bow --file essay.txt
```

许可分两块：代码和词袋权重是 **MIT**，ModernBERT-base 微调权重继承基座的 Apache-2.0（署名在 `NOTICE` 里）。2026-12-26 查仓库是 **133 star、17 fork、7 个未关 issue**。

## 它还不行的地方

把人家的文章指给这个模型之前，先看他本人写的四条：

- **不如 Pangram。**「Wizard Boxer 现在和 Pangram 一样好吗？不好。但它是免费的。」
- **AI 改写的文本是弱点。** 在 EditLens 的 `ai_edited` 子集（人写完后被模型润色过）上，50% 阈值召回 47.7%，严格阈值只有 31.3%；而全 AI 生成的文本召回在 99% 以上。
- **0.110% 误报率 = 大约每 900 篇人类文本误伤 1 篇。** 用在录取、判卷这种场合是灾难级的。请用严格阈值，并且把结果当信号，不要当判决书。
- **只支持英文。** 训练集里没有非英文数据，他说愿意加，但现在确实没有。

仓库历史里还有个教训值得一说。v0.2.0 在自己留出集上分数很好看，但遇到真实的 NBER 经济学工作论文就崩了——有人开 issue #2，拿它和 Pangram 在 53,367 个窗口上对比，结论是神经网络检测器「依然漏掉了大多数 Pangram 标成 AI 的窗口」。原因是模型学到了捷径：引用、表格、PDF 换行看起来像人写的。v0.3.0 用 PDF/空白归一化、PDF 风格数据增强，外加 5,000 条引用密集的学术镜像（多花 4.05 美元）修好了，NBER 压力测试召回从 28.6% 提到 94.5%，v0.3.1 到 97.3%。

## 除了便宜，这件事还意味着什么

文本检测是大学在花钱买的一项服务，而一次误判可能毁掉一个人的学位或职业生涯。有一个 MIT 许可、数据公开的实现，讨论就能落在训练集和误报率上，而不是某个厂商的神秘配方上。Recht 的原话是：「大学不该跟收费离谱的私营公司签荒唐合同。」

想继续改进的话，流水线就是十个短 Python 脚本加一个远程 GPU 的 Makefile。他也很直白：把闭源模型的样例加进训练集能提升召回，代价是本地跑不动了。

## 流水线的其他环节还是要花钱

真实审核流程里，检测只是其中一次模型调用，前面后面还有摘要、打标签、起草反馈、翻译通知信——这些都是普通的文字推理。Poixe AI 的 OpenAI 兼容入口 `https://api.poixe.com/v1` 在 2026-12-26 返回了 **188 个模型 ID**，按官方价 **8.0 折**计费，**$5** 起充。不过要说清楚：这个任务上，在你自己 CPU 上跑一个 1.5 亿参数的小模型，本来就更便宜。

## 参考来源

- GitHub 仓库：https://github.com/benjamin-recht/wizard-boxer （README、v0.1.0–v0.3.1 发布记录、issue #2）
- 仓库统计经 API 查询（133 star、17 fork、MIT、创建于 2026-12-07），查询日期 2026-12-26
- Ben Recht《The Five Boxing Wizards Jump Quickly》，arg min，2026-12-10：https://www.argmin.net/p/the-five-boxing-wizards-jump-quickly
- 数据集：https://huggingface.co/datasets/brecht18/wizard-boxer-data
- Pangram 定价页，2026-12-26 查询：https://www.pangram.com/pricing
- Pangram 论文（arXiv 2402.14873）：https://arxiv.org/abs/2402.14873
- Poixe AI 模型与价格：https://api.poixe.com/v1/models · https://poixe.com/pricing
