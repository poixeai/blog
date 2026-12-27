---
title: "不用神经网络也能赢 AlexNet：GPT-6.3 Astra 写的 237 行 Python 分类器，ImageNet Top-1 66.0%"
pubDatetime: 2026-12-27T06:40:00Z
modDatetime: 2026-12-27T06:40:00Z
description: "OpenAI 翁家翌让 GPT-6.3 Astra 从零写一个 ImageNet 分类器，全程不许用神经网络和梯度下降。结果 Top-1 66.0%，AlexNet 只有 56.5%，推理代码 237 行 Python，权重 62 MiB。本文拆开看它到底算了什么，哪里还输给 CNN，以及怎么自己重跑。"
tags: [ai-research, openai, gpt-6-3-astra, image-classification]
draft: false
ogImage: "../../../assets/images/blog/beating-neural-nets-with-code-cover.jpg"
---

![作者博客的封面插画：一个写着 code 的小人一拳打飞 AlexNet，一脚踹开 Deep RL](../../../assets/images/blog/beating-neural-nets-with-code-cover.jpg)

*配图来自作者的原文《Beating Neural Nets with Code》。来源：trinkle23897.github.io/beating-neural-nets*

半年没白等。OpenAI 研究工程师翁家翌（Jiayi Weng）6 个月前在《Learning Beyond Gradients》里写过一句「我想象不出一个 agent 不用神经网络，只写纯 Python 代码就解决 ImageNet」。12 月 24 日他发了续篇《Beating Neural Nets with Code》，开头第一句就是：「六个月后，6.3 Astra 写出来了。」

GPT-6.3 Astra（开 max 档）写的分类器，**在 ImageNet-1K 上 Top-1 拿到 66.0%，训练和推理全程没有神经网络，也没有梯度下降**。TorchVision 的 AlexNet 是 56.5%，ResNet-18 是 69.8%。代码、提示词和权重都放在 GitHub 仓库里了。

## 他到底让模型做了什么

两个全新的会话，一个用 GPT-6.2 Astra，一个用 GPT-6.3 Astra，要求从零开始在 ImageNet-1K 上刷高 Top-1，禁用神经网络、禁用预训练特征、连训练阶段也不许用梯度下降。算法自己选。两个会话不约而同选了一样的配方：**Fisher 向量提特征 + 岭回归做分类**。

巧的是，2012 年 ImageNet 比赛里仅次于 AlexNet 的 ISI 团队，用的就是 Fisher 向量，只是分类器不同。翁家翌的说法是：给亚军换个分类器，跟冠军重赛一场。

之后跑了两轮筛选，每轮四个全新会话，用 16,000 张开发集图片比 Top-1。第二轮胜出的版本在完整训练集上重训，官方验证集 66.0% Top-1、83.9% Top-5。

![原文里的 ImageNet-1K 对比表：AlexNet 56.5%，HL（6.2 Astra）59.3%，HL（6.3 Astra）66.0%，ResNet-18 69.8%](../../../assets/images/blog/beating-neural-nets-with-code-2.png)

*原文里的对比表。HL 是作者给这类「让模型写代码、再按效果改代码」的做法起的名字（Heuristic Learning）。截图于 2026-12-27。*

| ImageNet-1K | Top-1 | Top-5 | 权重（MiB） | H200 单图 p95（ms） |
| --- | --- | --- | --- | --- |
| AlexNet · TorchVision | 56.5% | 79.1% | 233.09 | 17.38 |
| HL（GPT-6.2 Astra） | 59.3% | 79.5% | 62.28 | 21.54 |
| HL（GPT-6.3 Astra） | **66.0%** | 83.9% | 62.18 | 20.77 |
| ResNet-18 · TorchVision | 69.8% | 89.1% | 44.66 | 20.98 |

## 237 行 Python 到底在算什么

推理代码 237 行 Python。要认一只波斯猫，它先把图片缩到 9 个尺度，算颜色和边缘方向，再拿图像块去跟训练集里学出来的 **992 个常见模式**比差异，一张图就变成一个 239,072 维的 Fisher 向量。

分类那步没有优化循环，直接解一个岭回归的闭式解，一次性得到 1,000 个类的权重。GPT-6.3 还自己加了一层复检：先取 Top-25 候选，再查每个候选在训练集里「最常一起高分」的 512 个类别，看这个分数组合更像真猫还是一次误报。（波斯猫的前四个邻居是安哥拉兔、博美、京巴、仓鼠，真正的猫到第五个才出现。）复检完再从 1,000 个类里挑 Top-5。

## 但换成别的视觉任务，它就输了

作者拿同一套 Fisher + 岭回归，跟从零训练的 CNN 比了四个视觉任务，全输：

| 任务 | 指标 | Fisher + 岭回归 | CNN |
| --- | --- | --- | --- |
| Fashion-MNIST | 准确率 | 93.61% | 94.77% |
| Omniglot（20 类单样本） | 准确率 | 90.00% | 93.25% |
| CamVid（没见过的视频） | mIoU | 45.1 | 55.2 |
| NYU Depth V2 | RMSE（米，越低越好） | 0.83 | 0.71 |

对照实验更有意思。GPT-6.3 Astra 还顺手给 EnvPool 里 **104 个 Atari 游戏和 11 个 MuJoCo 任务**写了启发式策略。跟作者自己 6 个月前的旧启发式比（57 个 Atari 游戏），新版是 53 胜 2 平 2 负；Montezuma's Revenge 从当年的 400 分平均打到 389,348 分。但跟正经神经网络比就不是这样了：对照 57 个游戏上 Agent57 的均值，代码策略是 **19 胜 1 平 37 负**。MuJoCo 上按 11 个任务的平均回报算，对每个任务最强的网络是 **7 胜 1 平 3 负**。

## 围棋那段：2,000 行 C++，对 Pachi 500 赢 75%

先让 GPT-6.3 Astra 自己下 19×19 围棋对 Pachi 500：32 盘赢 6 盘。再让它从零写一个棋手：保留 MCTS 和自对弈，去掉神经网络，约 **2,000 行 C++**，学出来的东西存成一个 **34.9 MiB** 的文件。它自己跟自己下了 36,000 盘，选出来的版本对 Pachi 500 打了 **384/512 胜（75.0%）**，对 GNU Go 10 是 279/512（54.5%），对 1 visit 的 KataGo S65M 是 64/512（12.5%）。

同一笔 token 花在「选点」上是直接下棋约 920 Elo，花在「改棋手代码」上写出来的程序约 1,290 Elo（作者用三个引擎做表现分估算）。

## 冷静看几句

- **这是个人博客，不是论文。** 没有同行评审，也没有第三方复现。原文自己标注了观点只代表个人、不代表雇主。
- **作者说几乎没怎么调。**「我没花多少时间调细节。我觉得这套还能好很多。」
- **机器学习还在。** Fisher 向量、k-means 字典、岭回归都是经典方法，变的是设计流水线和写代码的换成了语言模型。
- **表格的列要看清楚。** Atari 三列的预处理和开局条件都不一样，「赢过自己的旧启发式」不等于「赢过神经网络」。

## 想自己重跑

仓库里有提示词、每个任务的复现步骤、ImageNet 策略的 checkpoint 和校验脚本（`python3 beyond-imagenet/verify.py` 只依赖 NumPy）。权重不大：分类器 62 MiB，围棋棋手 34.9 MiB。截至 2026-12-27 仓库 26 star。

如果要重跑的是「生成」那一侧，文里这两个模型在 OpenAI 兼容端点下就能找到：Poixe 的 `/v1/models` 里有 `gpt-6.3-astra` 和 `gpt-6.2-astra` 这两个 ID（2026-12-27 查共 188 个模型 ID）。两者官方标价都是 **输入 $8 / 输出 $40 per 1M tokens**（缓存输入 $0.40），平台按官方价乘统一平台折扣计费，按 8 折算下来是 $6.40 / $32.00。同一个 key 在 `https://api.poixe.com/v1` 能调目录里的其他模型。

## 参考来源

- [Beating Neural Nets with Code — 翁家翌原文](https://trinkle23897.github.io/beating-neural-nets/)（2026-12-24 发布）
- [Learning Beyond Gradients — 半年前的前一篇](https://trinkle23897.github.io/learning-beyond-gradients/#en)
- [GitHub：Trinkle23897/beating-neural-nets](https://github.com/Trinkle23897/beating-neural-nets)（star 数 26，2026-12-27 经 GitHub API 查询）
- [EnvPool PR #462 — 104 个 Atari 启发式策略](https://github.com/sail-sg/envpool/pull/462)、[PR #461 — 11 个 MuJoCo 任务](https://github.com/sail-sg/envpool/pull/461)
- [Poixe 模型列表](https://api.poixe.com/v1/models)、[Poixe 价格说明](https://docs.poixe.com/cn/docs/models-pricing/pricing.md)（价格于 2026-12-27 查价格接口与文档）
