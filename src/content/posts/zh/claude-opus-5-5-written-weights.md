---
title: "Claude Opus 5.5 手写了 19,936 个权重：不训练，Maze-Hard 全对，花了 19 美元"
pubDatetime: 2026-12-28T06:30:00Z
modDatetime: 2026-12-28T06:30:00Z
description: "MBZUAI 的 Looped Weight-Space Programming 论文让 Claude Opus 5.5 在 Claude Code 里逐个设定一个小型循环 transformer 的全部权重：39 分钟、按官方价折算约 19 美元，1,000 个 Maze-Hard 测试迷宫全对。同一个架构用梯度下降训练，结果是 0%。这篇讲清它到底算了什么、循环为什么是关键，以及这个结论的边界在哪。"
tags: [claude-opus-5-5, ai-research, interpretability, transformer, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-opus-5-5-written-weights-cover.png"
---

![论文项目页自带的对比图：让 Claude Opus 5.5 直接解迷宫只有 26%，让它写 transformer 是 100%](../../../assets/images/blog/claude-opus-5-5-written-weights-cover.png)

*论文项目页的原图。左边：Claude Opus 5.5 在文本里找最短路，解出 26% 的 Maze-Hard 测试迷宫；右边：Claude 手写 19,936 个权重的 transformer，100%。*

这篇论文里被转得最多的数字是 **0%**。Maze-Hard 是一批 30×30 的迷宫，最短路径超过 110 步。Claude Opus 5.5 在 Claude Code 里**不跑任何梯度更新**，把一个小 transformer 的每个权重逐个写出来，1,000 个测试迷宫**全部解对**；而把同一个架构的权重清零、用同一批 1,000 个迷宫正常训练，测试集解出 **0%**。整个写权重的过程 **39 分钟**，按 Claude API 官方价折算约 **19 美元**。

论文是 MBZUAI Oryx 组的 *Looped Weight-Space Programming: LLM-Written Transformers for Long Algorithmic Reasoning*（Abdelrahman Elsayed、Ahmed Heakl、Abdelrahman Shaker、Fahad Khan、Salman Khan；项目页作者栏最后一行写着「Claude Opus 5.5* — 同等贡献」）。arXiv:2612.41432 于 2026 年 12 月 24 日上线，权重、代码和两个浏览器 demo 都在 [github.com/mbzuai-oryx/LoopedWSP](https://github.com/mbzuai-oryx/LoopedWSP)。

## 「写权重」具体是怎么写的

Claude 在一个 Claude Code 会话里干活，规则卡得很死：不许梯度更新，每个张量都靠闭式公式赋值为准，开发集最多评估 20 次，测试集最后只跑一次。它先决定一个迷宫格子上那 35 个数字各代表什么（墙 / 起点 / 终点、行、列、到终点的距离、下一步指向哪个邻居、是否在路径上，剩下的是草稿空间），再把每个权重设成让**单块前向一次 = 最短路搜索推进一步**。四个注意力头各管一个方向，每个头只读一个邻居。

然后是循环。30×30 的迷宫跑 1,800 圈，60×60 跑 7,200 圈，100×100 跑 20,000 圈。迷宫变大只会多跑几圈，不会多出权重。

![手写 transformer 的结构：900 个格子 token，每格 35 个数字，单块 4 个注意力头 + 86 个神经元的 MLP 循环 1,800 圈，再线性读出](../../../assets/images/blog/claude-opus-5-5-written-weights-2.png)

*项目页的结构示意图：900 个格子 token、每格 35 个数字、单块（4 个注意力头 + 86 个神经元的 MLP）循环 1,800 圈，最后线性读出。*

| Maze-Hard（30×30）上的模型 | 权重数 | 测试迷宫解对率 | 训练 |
|---|---|---|---|
| Claude 写的 transformer | 19,936 | **100%** | 无 |
| Claude 写的极小版（1K 上限） | 928 | 100% | 无 |
| LDT | 1.8M | 99.8% | 梯度下降 |
| EBR | 1.8M | 93.5% | 1,160 PFLOPs |
| TRM | 5–7M | 91.6% | 梯度下降 |
| HRM | 27M | 81.7% | 梯度下降 |
| 普通 transformer 编码器（TRM 规模） | 6.4M | 46% | 单张 H200 8 小时 |
| **同一架构 + 梯度下降** | 19.9K–2.8M | **0%** | 8 小时×多种设置、课程学习、额外损失 |
| Claude Opus 5.5 直接读文本 | — | 26% | 无 |
| GPT-6.2 Sol 直接读文本 | — | 94% | 无 |
| GPT-6.1 Sol 直接读文本 | — | 12% | 无 |

把权重上限压到 1,000，新开一个会话写出来的版本只有 **928 个权重**，照样 100%，比 LDT 少约 1,900 倍。1K、5K、10K、20K、40K 五档上限，五次都是 100%。

## 那个 0%，以及作者自己加的限定

梯度下降不是「差一点」。把 Claude 写的架构重置成随机权重再训练：6 次原样跑；加 RMSNorm 后 8 小时×多种设置（循环翻倍、每圈 2 或 4 个块、宽度放大到 16 倍即 280 万权重）；从 10×10 到 30×30 的课程学习；类别均衡损失；甚至每一圈都监督距离和指针状态——185 个 checkpoint，没有一次解出哪怕一个测试迷宫。它只学会了把迷宫抄回来（这样本来就有 87.4% 的格子是对的，因为平均 8 个格子里才 1 个在路径上），然后就不动了。

作者对这条结论的限定写得很清楚：这些训练只用了约 5 PFLOPs，比最强基线少 230–2,000 倍算力，所以它说明的是**在测试过的设置下梯度下降没找到这组权重，不代表这组权重学不出来**。这句话值得单独拎出来，因为到处传播的版本只剩「GD 拿 0%」。

## 循环才是关键

块只负责执行一个确定性步骤，输入变大只改变循环次数。Claude 写迷宫权重时只在 30×30 训练集和自己生成的、最大 45×45 的迷宫上验证过；论文随后用同一组权重跑了 50 个 60×60、40 个 100×100 的迷宫，全部解对。附录的论证把适用范围摆到了 10^40 个格子以内的任意迷宫。多跑几圈也不会崩：路径走完之后每个格子已经装着最终结果，再循环也不变——而训练出来的循环模型 DeepThinking 在 13×13 上是 86% 见顶、跑到第 82 圈掉到 1% 以下。

## 不止迷宫

一共九个基准，一个基准一个手写 transformer，在 18 个 Claude Code 会话里写完（Maze-Hard、Sudoku-Extreme、BBH、BBEH、CLRS-Text、PlanBench、SATLIB，加上后面的泛化任务）。论文表格里每一行都是 100%。每个会话按官方价折算 **1.19–37.06 美元**，中位数约 **4 美元**。

几个有意思的：

- **汉诺塔**：1 到 20 盘零失误，Claude 写的时候只验到 6 盘；20 盘那道题它循环 200 万次以上。
- **Checker Jumping**：做到每边 40 个棋子（Apple 那篇论文最大是 15），Claude 只验到 3，4 到 40 全部用最少步数解出。
- **国际象棋**：一圈 = alpha-beta 搜索一步。带一张 65,536 条已搜索局面的表，网络约 4.7 亿权重，其中只有 160,878 个非零。对 Stockfish 17.1 的固定档位（2,000–3,190 Elo）测，约 1.5 秒一步时评到 **2,970**，0.25 秒一步是 2,825。

成本口径也值得抄下来：直接在文本里解迷宫，每解一个要花 0.14–0.34 美元；写出来的 transformer 之后免费跑，大约解 55–134 个迷宫就把写权重的钱摊平了。至于那 19 美元，是按 token 数乘以 Opus 5.5 官方价（输入每百万 4 美元、输出 20 美元、缓存读 0.20 美元、缓存写 5 美元）算出来的「等价价目表金额」——实验实际跑在 Claude 订阅上，且成本大头是缓存读，这也是换到 8 折网关后账会变的原因。

## 这个结论的边界在哪

- **它编译的是 Claude 本来就会的流程**：BFS、Sudoku 回溯、汉诺塔。这里没有发现新算法，作者自己也把结果定位成「给优化方法和可解释性方法准备的已知解」。
- **权重是按任务给的。** 九个基准九个 transformer，不是一个通用小模型。
- **硬上限真实存在。** Sudoku 那个只能存 24 张棋盘、循环 40,000 圈，超出后它会交回一张填满但数字错的盘面，而不是报错。汉诺塔那个要 64 位算术，最多 20 盘。GraphWalks 和 BIG-Bench 那两个只认得它被造出来时的那种 prompt 格式。
- **写的人也会错。** SAT 任务里，Claude 自己读文本的答案有 10 个赋值不满足公式，50 个不可满足的公式里漏了 9 个，那些题中位数输出了 88,309 个 token。
- **「LLM 解不了迷宫」不是这篇的结论。** GPT-6.2 Sol 直接读文本能拿 94%。差距在于能不能稳定执行一百多步的确定性流程，不是迷宫能力本身。

真正留得住的部分是可解释性：数值的含义是 Claude 先定好、再把权重设成那样的，所以有三个前沿模型（Claude Opus 5.5、GPT-6.2 Sol、Gemini 4 Carbon）在不知道任务的情况下，只读权重就把整套算法还原了出来；去掉任意一个注意力头，距离波在访问到本该访问的 8.2–8.6% 格子后就卡住，解对率 0%。这种测试在梯度下降训练的模型上很难做。

## 想自己复现的话

复现材料都是公开的：项目页有在浏览器里跑真实权重的迷宫 demo，仓库里有权重和当时给 Claude 的 build prompt。想试「写」的那一侧又不想走 Anthropic 控制台的话，`claude-opus-5-5` 也在 Poixe AI 2026 年 12 月 28 日列出的 **188 个模型 ID** 里，按 **8 折**计费：每百万输入 3.20 美元、输出 16 美元、缓存读 0.16 美元、缓存写 4 美元（官方价 4 / 20 / 0.20 / 5）。按这个价，同样 token 用量下 $19 的迷宫权重成本约 **15 美元**。Base URL `https://api.poixe.com/v1`，5 美元起充。

## 参考来源

- 项目页（论文、图、浏览器 demo）：https://mbzuai-oryx.github.io/LoopedWSP/
- arXiv:2612.41432（2026 年 12 月 24 日提交）：https://arxiv.org/abs/2612.41432
- 代码、权重与 build prompt：https://github.com/mbzuai-oryx/LoopedWSP
- Poixe AI 模型列表与价格表，2026 年 12 月 28 日查询：https://api.poixe.com/v1/models 、 https://backend.poixe.com/api/tool/price_v2
- 定价与文档：https://poixe.com/pricing 、 https://docs.poixe.com
