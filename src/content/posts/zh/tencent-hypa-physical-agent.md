---
title: "腾讯混元 Hypa：让 Claude Code 和 Codex 去开机器人，5 个接口、成功率 34%→64.7%、单任务 $1.28→$0.52"
pubDatetime: 2026-12-29T08:12:00Z
modDatetime: 2026-12-29T08:12:00Z
description: "腾讯混元 12 月 28 日发布 Hypa（Hunyuan Physical Agent）：不造新的机器人大脑，直接复用 Claude Code、Codex 的脚手架，只加 /spec、/status、/observe、/act、/finish 五个机器人接口，再把 Hy4 后训练成 Hy4-Hypa。RoboDojo 与 RoboTwin 2.0 平均成功率从 34.0% 升到 64.7%，单任务成本从 $1.28 降到 $0.52——但全部是仿真，博客也没给代码仓库链接。"
tags: [ai-agents, robotics, tencent-hunyuan, claude-code, benchmark]
draft: false
ogImage: "../../../assets/images/blog/tencent-hypa-physical-agent-cover.png"
---

![Hypa 博客里的帕累托图：九个模型在 RoboDojo 与 RoboTwin 2.0 上的平均成功率对每任务 token 成本](../../../assets/images/blog/tencent-hypa-physical-agent-cover.png)

*腾讯混元 Hypa 技术博客图 1：横轴是每任务平均 token 成本（对数刻度），纵轴是 RoboDojo 与 RoboTwin 2.0 的平均成功率。图片来源：腾讯混元。*

12 月 28 日，腾讯混元 Hypa 团队发了篇技术博客 **Hypa（Hunyuan Physical Agent）**。核心想法挺朴素：机器人不需要一套新的"大脑"，把 Claude Code、Codex 已经跑顺的脚手架原样留着——循环、工具调用、上下文管理、出错恢复都不动——只在外面接 5 个机器人接口。团队顺便把 Hy4 后训练成 **Hy4-Hypa**，在两个双臂桌面操作基准上把平均成功率从 34.0% 拉到 64.7%，单任务成本从 $1.28 降到 $0.52。

![Hypa 技术博客页面头部：标题、摘要和 1 分钟介绍视频](../../../assets/images/blog/tencent-hypa-physical-agent-2.png)

*2026-12-29 的 Hypa 博客页：「Hypa: 拓展物理世界智能体」，下面是 60 秒概览视频。图片：腾讯混元。*

## 为什么敢直接拿编程 Agent 用

博客的逻辑是：Coding Agent 和 Computer-Use Agent（CUA）已经会推理、规划、调工具、做长程执行，这些正好是机器人要的；代码过去连的是自然语言和数字世界，现在也能连数字和物理世界。系统分成四层——**Model、Harness、Embodiment（机器人本体）、Physical Scene**，Harness 不动，新增的只有中间那层工具。

## 五个接口，不给任何特权信息

| 接口 | 返回什么 / 干什么 |
|---|---|
| `/spec` | 本体的静态描述，一整个 episode 内不变：几条臂、每条臂自由度、安装位姿、相机内外参、动作类型与单位和取值范围、状态列布局、时间与动作预算 |
| `/status` | 当前状态：末端位姿、关节角、夹爪开合，以及剩余时间和动作数 |
| `/observe` | 相机图像 + 内外参；深度图以毫米给绝对深度，可以把像素反投影成 3D 点 |
| `/act` | 批量执行同一动作类型的多行指令并返回结果；中途出错就停掉后面的指令，把错误交回给 Agent 自己恢复 |
| `/finish` | Agent 自己判断这一轮结束：成功、失败或放弃 |

两条约束很关键：模型能拿到机器人自己能观测到的一切，但**不能**拿到仿真器的特权信息——物体真值位姿、任务是否完成都不给。成没成得靠画面自己判断，这样同一套协议才能搬到别的机器人上。调用方式有两种：普通的 **Tool Mode**，和让模型写代码把几个接口串起来一次调完的 **Code Mode**（参考 Anthropic 的 Programmatic Tool Calling）。论文里的评测大多跑在 Code Mode，因为视觉上下文一轮轮带下去 token 太贵。

## 评测怎么做的

所有模型都用同一套五接口：**RoboDojo**（54 个任务 × 3 种布局 = 162 个场景，最多 400 轮）和 **RoboTwin 2.0 C2R**（50 个任务 × 2 个随机种子 = 100 个场景，最多 300 轮），512k 上下文、一次最多 50 张图、单场景 6 小时、pass@1 计分。GPT-6.3 Astra 用 Codex，Claude Fable 5.2 用 Claude Code，Gemini 4 Neon 用 AGY；其余模型在 Codex 和 Claude Code 上各测一遍，每个基准取更好的那次。

Hy4-Hypa 的训练数据是 30 万条通用 Agent 轨迹（Coding、办公任务、Computer Use）加 10 万条机器人轨迹（真机与 UMI 演示逆向重建 + 高质量 rollout），凡是和测试集撞了动作-资产对或场景的任务都剔掉了。

## 最常被引用的那组数字

| 指标 | Hy4 | Hy4-Hypa |
|---|---|---|
| 平均成功率（RoboDojo + RoboTwin 2.0） | 34.0% | **64.7%** |
| 单场景平均 token | 14.03M | **4.76M**（−66%） |
| 单任务平均成本 | $1.28 | **$0.52**（−59%） |
| 中位交互轮数（32 个两者用 Codex 都过的 RoboDojo 场景） | 66 | **18** |
| 这些场景的中位耗时 | 23.7 分钟 | **11.9 分钟** |
| RoboCasa365 零样本（50 个原子任务 + 50 个复合任务） | 23% | **46%** |

博客自己的归因是环境与数据 Scaling：**AutoRoboTask** 管线用两条路造任务——分类体系驱动的正向合成（Organize → Compose → Scale）和从操作演示逆推重建仿真环境（Imitate → Reconstruct → Explore），统一封装成 Harbor 格式，入库前还要过物理可行性、目标语义一致性、判分可靠性三道自动校验。

## 一张图看清：成功率与每任务成本

封面图就是图 1，老实说 Hy4-Hypa 是"最便宜"的那个点，不是最强的那个：

| 模型 | 平均成功率 | 每任务成本 |
|---|---|---|
| Hy4-Hypa | 64.7% | $0.52 |
| DeepSeek V4.1 Flash 1214 | 58.4% | $0.61 |
| Hy4 | 34.0% | $1.28 |
| Qwen4-Max | 32.3% | $1.86 |
| Kimi K3.1 Pro | 42.9% | $3.19 |
| Gemini 4 Neon | 78.9% | $3.41 |
| GPT-6.3 Astra | 82.4% | $6.76 |
| GLM-5.4 | 42.6% | $8.98 |
| Claude Fable 5.2 | 88.4% | $66.87 |

这个成本是评测时的 token 花费。按 Poixe 官方价 8 折算同样的 token 组合，Claude Fable 5.2 大约 $53.50 一个任务、GPT-6.3 Astra $5.41、Gemini 4 Neon $2.73、DeepSeek V4.1 Flash 1214 $0.49——只是同一批轨迹便宜了 20%，排名不会变。

## 消融实验里更有用的部分

- 只去掉深度图，最多掉 25%；去掉**相机标定**才要命：标定和深度都没了，Kimi、Hy4、Hy4 Flash 掉 48.1%–86.8%。GPT-6.2 Astra 成功率稳，但中位耗时从 14.9 分钟涨到 30.2 分钟。
- 额外送 3D 几何工具（点云、拟合、三角化）结果在 −10.4% 到 +7.9% 之间，没白赚，Hy4 Flash 还因此多了调用出错。
- 去掉腕部相机，GPT-6.2 Astra 和 Kimi 掉不到 2%，Hy4 反而涨 5.3%；Hy4 Flash 就靠它判断有没有做完。
- 藏掉本体描述，Astra 和 Kimi 基本没感觉，Hy4 系列掉约 30%，请求次数也多约 30%。

把标定、深度、代码执行环境一步步拿掉，Hy4-Hypa 对 DeepSeek V4.1 Flash 的领先从 5.5 个百分点扩大到 16.1 个百分点，有 31 个场景只有 Hy4-Hypa 做出来了。GPT-6.3 Astra 三种设置都还在 90% 以上，但轮数从 80.6 涨到 107.1、122.6，耗时从 35.0 分钟涨到 56.4、70.3 分钟。

## 几个得说清楚的坑

- **全是仿真。** 数字来自 RoboDojo、RoboTwin 2.0 和 RoboCasa365，真机验证官方说"下一步"。
- **没给仓库。** 博客说希望"向社区开源一套统一、干净、无特权信息的极简 RUA 运行框架"，但页面没挂代码、权重和许可证（12-29 查）。
- **自测，没有第三方复现**；而且大部分评测走 Code Mode，严格说是"写代码 + 调接口"，不是纯工具调用。
- 架构图里列了 AIRBOT Dual、FrankaDroid、R1Pro、Franka Panda 几个平台，但博客没说成绩是在哪些臂上跑出来的。

Hy4 和 Hy4-Hypa 不在 Poixe 的模型表里（12-29 查 188 个 ID），所以现在调不到。不过它用的那套 harness 你可以直接用：Claude Code 接 Anthropic 兼容入口 `https://api.poixe.com`（不带 `/v1`），Codex 接 `https://api.poixe.com/v1`，官方价 8 折、$5 起充。

## 参考来源

- 腾讯混元《Hypa: 拓展物理世界智能体》，2026-12-28：https://hy.tencent.com/research/hypa （英文版：https://hy.tencent.ai/research/hypa?langVersion=en）
- Poixe 模型表 `https://api.poixe.com/v1/models`（188 个 ID）与价格表 `https://backend.poixe.com/api/tool/price_v2`，均于 2026-12-29 读取
- Poixe 价格与充值说明：https://poixe.com/pricing 、https://docs.poixe.com/en
- MLQ.ai 的报道（指出技术博客没有给出仓库链接）：https://mlq.ai/news/tencents-hypa-runs-robots-through-claude-code-and-codex-agent-tools/
