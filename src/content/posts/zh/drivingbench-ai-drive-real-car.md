---
title: "DrivingBench v2 实测：Gemini 4 Carbon 开真车跑到 89.5%，GPT-6 Astra 只有 35.3%（附完整榜单和每次成本）"
pubDatetime: 2026-12-31T04:10:00Z
modDatetime: 2026-12-31T04:10:00Z
description: "一辆真特斯拉 Model 3、两条锥桶赛道、驾驶座坐着随时踩刹车的人。DrivingBench v2 里 Gemini 4 Carbon 平均跑到 89.5%、每次试跑 $1.66，GPT-6 Astra 35.3% / $3.75，人类基准 95%、2 分 39 秒。完整榜单、token 成本，以及 v1 那次烧掉 660 万 token 的完赛。"
tags: [drivingbench, ai-benchmark, vision-language-models]
draft: false
ogImage: "../../../assets/images/blog/drivingbench-ai-drive-real-car-cover.png"
---

![DrivingBench v2 榜单：Gemini 4 Carbon 89.5%、GPT-6 Astra 35.3%，人类基准 95%](../../../assets/images/blog/drivingbench-ai-drive-real-car-cover.png)

*图：drivingbench.com 榜单「Both courses」视图（2026 年 12 月 31 日核对）。*

12 月 30 日 Axios 一篇报道里有个反常的句子：GPT-6 Astra 和 Gemini 4 Carbon 没受过任何驾驶训练，却在封闭赛道测试里拿了满分。这些数字的原始出处是公开的，而且比新闻标题有意思——同一张榜单还列了每次试跑烧掉多少 token，而成绩最好的模型**平均一次跑 16 分 43 秒**，人类只要 2 分 39 秒。

下面是 12 月 31 日核过的 DrivingBench 全部数据。

## DrivingBench 到底在测什么

三位研究者 Aditya Ramabadran、Simon Mahns、Tobias Gessler（在 Axiom Math），用 [comma.ai](https://comma.ai) 的套件（约 $1,000 的摄像头 + 开源接口，原本做监督式辅助驾驶）接了一辆特斯拉 Model 3，让语言模型来打方向盘。

- **模型不用 comma 的驾驶软件**，只拿摄像头画面，用工具调用下指令：`observe` 取帧，`set_motion` 管 5–60 秒的转向、速度和刹车。
- **每次跑驾驶座上都有人**，随时准备踩刹车。
- **同一块场地的两条赛道**：A 约 141 米，B 约 92 米，弯都比 v1 急。
- **每个 trial 最多试 3 次**，共用一段对话，失败后模型自己复盘再来。
- **得分 = 沿 GPS 参考线最远推进到哪**，从 10 米（A）/ 3 米（B）起步区末端算到终点；定位精度约 1–2 米。

每个模型每条赛道跑 3 个独立 trial，榜单取每个 trial 最好那次再平均。v1 用的是丰田 Corolla、另一条赛道，两个版本的成绩不能直接比。

## 榜单（两条赛道合并）

| 模型 | 最佳推进 | 每次试跑成本 | 输出 token | 每次尝试耗时 |
|---|---|---|---|---|
| 人类基准（同样用 MCP 工具） | 95% | 加州最低时薪折算 $5.48 | — | 2:39 |
| Gemini 4 Carbon | 89.5% ± 10.5 | $1.66 | 66k | 16:43（最长 49:21） |
| GPT-6 Astra | 35.3% ± 6.5 | $3.75 | 4k | 1:02 |
| Claude Opus 5.5 | 30.5% ± 8.8 | $2.27 | 12k | 0:45 |
| Claude Fable 5.2 | 21.3% ± 9.1 | $3.41 | 17k | 1:19 |
| GPT-6.1 Sol | 21% ± 3.2 | $0.25 | 3k | 0:43 |
| Claude Fable 5.1 | 12.4% ± 3.5 | $3.94 | 25k | 2:11 |
| Grok 4.6 | 10.8% ± 1.1 | $0.62 | 6k | 0:59 |
| GPT-5.6 Sol | 9.4% ± 1.0 | $0.61 | 4k | 0:39 |

两个看点：Gemini 4 Carbon 不只是领先，它是唯一和人类同一档的——A 赛道三个 trial 全部 100%，B 赛道三个里两个 100%。其次，排名和价格不挂钩：每次 $3.94 的 Claude Fable 5.1 排在 $0.61 的 GPT-5.6 Sol 后面。成本按官方挂牌 API 价算，不是订阅扣费；Grok 4.6 那一行是 DrivingBench 自己从 Cursor 记录估算的。

## 换成 Poixe 8 折大概多少钱

榜上这八个模型今天都能在 Poixe 调到（12 月 31 日 `/v1/models` 共 188 个 ID），而且 Poixe 折前价与 DrivingBench 用的官方挂牌价一致，所以折扣可以直接套：

| 模型 | Poixe 挂牌（输入/输出 每百万） | 8 折后 | 折后每次试跑（约） |
|---|---|---|---|
| Gemini 4 Carbon | $4 / $20 | $3.20 / $16 | $1.33 |
| GPT-6 Astra | $10 / $50 | $8 / $40 | $3.00 |
| Claude Opus 5.5 | $4 / $20 | $3.20 / $16 | $1.82 |
| Claude Fable 5.2 | $8 / $40 | $6.40 / $32 | $2.73 |
| GPT-6.1 Sol | $2 / $10 | $1.60 / $8 | $0.20 |
| Claude Fable 5.1 | $10 / $50 | $8 / $40 | $3.15 |
| Grok 4.6 | $2 / $6 | $1.60 / $4.80 | $0.50 |
| GPT-5.6 Sol | $5 / $30 | $4 / $24 | $0.49 |

最后一列只是把榜单数字乘 0.8 的估算（缓存输入两边各有自己的价），但结论不变：开得最好的那个，每次试跑反而比最差的便宜。

## 对照组：微调过的机器人模型

v2 多了一张表：在另外四块场地、94 分钟人类驾驶数据上微调的视觉-语言-动作模型，拉到这条没见过的赛道跑，每个独立跑 10 次、不带对话记忆。

| 模型 | 平均推进 | 10 次里完赛 |
|---|---|---|
| π0.7（Physical Intelligence） | 70.7% ± 0.5 | 5 |
| Dream-1（Dream Labs） | 67.6% ± 1.5 | 5 |
| Xiaomi Robotics-1 | 61.8% ± 5.8 | 3 |
| FLUX 3 Action（Black Forest Labs） | 60.9% ± 2.0 | 5 |
| π0.5（Physical Intelligence） | 45.5% ± 4.6 | 1 |
| GR00T N1.7（NVIDIA） | 32.3% ± 7.6 | 0 |

注意口径不同：这张表是全部回合的平均，VLM 那张是“3 次里最好”的平均，DrivingBench 自己写明这两个数字回答的不是同一个问题、不能合成一个排名。即便如此，Gemini 4 Carbon 的 89.5% 仍是整页最高。

## v1 那次 $7.74 的完赛

Axios 说的「满分」来自 9 月 v1：丰田 Corolla、四个模型、一段连续对话里最多试 3 次。GPT-6 Astra 是唯一完赛的：第一次 49%，第二次 100%、用时 5:22。

![DrivingBench v1 榜单：GPT-6 Astra 100%，展开的 trace 显示每次尝试的 token 与成本](../../../assets/images/blog/drivingbench-ai-drive-real-car-2.png)

*图：drivingbench.com/v1——展开的 trace 显示完赛那次烧了 6.6M token、$7.74。*

完赛那一次烧掉 **660 万 token、挂牌价 $7.74**、被接受的指令 24 条；第一次失败花 $2.01、120 万 token、8 条指令。Claude Fable 5.1 最好一次 45%（210 万 token、$1.64），Grok 4.6 11%，GPT-5.6 Sol 6%。

## 它没证明什么

- **样本很小**：每个模型 6 个 trial（每条赛道 3 个），误差带很宽，Gemini 的 89.5% ± 10.5 跨度不小。
- **推进度 ≠ 没压锥桶**：官方明说，仅凭参考线推进度不能证明整车都在锥桶内，也不能证明它是自己停下的。
- **每次都有人盯着**，操作员踩刹车会影响记录的时间。
- **不是最新模型**：团队说没测 Astra 6.3，v2 的 Gemini 数据也早于 11 月之后的新版本。
- **微调组不是同一种司机**：它们用了 94 分钟同域驾驶数据，每秒 2–10 个控制块，不消耗 token。

## 代码、数据和下一步

harness 是 MIT 许可（`aditya-ramabadran/drivingbench_harness_code`，12 月 31 日 70 星、8 fork），驾驶数据集放在 Hugging Face，v1 的论文在 arXiv（2609.38948）。团队之后还发了两篇：GPT-6.2 Astra 和 Claude Fable 5.2 在 Prime Agent 里练 6 分钟就自己写驾驶工具并跑完全程；Inkling-2 Small 只在锥桶模拟器里用 RL 训练，单次尝试平均能跑真实赛道的 69%（基座模型 8%）。下一个值得看的数据点是：有没有模型能在不花 16 分钟一圈的前提下超过 Gemini 的 89.5%。

## 参考来源

- DrivingBench v2 榜单 — https://drivingbench.com/
- DrivingBench v1 — https://drivingbench.com/v1/
- DrivingBench 博客（v2 报告、后续实验） — https://drivingbench.com/blog/
- harness 代码（MIT） — https://github.com/aditya-ramabadran/drivingbench_harness_code
- 驾驶数据集 — https://huggingface.co/datasets/drivingbench/driving-dataset-1
- v1 论文 — https://arxiv.org/abs/2609.38948
- Axios，2026 年 12 月 30 日 — https://www.axios.com/2026/12/30/ai-language-models-drive-car-test
- Poixe AI 模型列表与价格 — https://api.poixe.com/v1/models 、https://poixe.com/pricing
