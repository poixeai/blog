---
title: "OpenMOSS 开源 ETA-RL-27B：用 Codex、OpenCode 这些编程 Agent 开机器人的 27B 模型，未见过的模拟任务 76%（2026 年 12 月）"
pubDatetime: 2026-12-26T17:25:00Z
modDatetime: 2026-12-26T17:25:00Z
description: "OpenMOSS 12 月 26 日按 Apache 2.0 放出 ETA-RL-27B：Qwen3.8-27B 的可验证强化学习微调，通过 Clean MCP 由 pi、codex、kimi_code、opencode、deepseek_harness 驱动。100% 分布外的 VLABench 五条赛道 190/250，基座模型只有 23.89%。没有托管 API，BF16 权重约 55GB。"
tags: [open-weights, robotics, embodied-ai, mcp, huggingface]
draft: false
ogImage: "../../../assets/images/blog/eta-rl-27b-open-robot-agent-cover.png"
---

![Hugging Face 模型卡：OpenMOSS-Team/ETA-RL-27B](../../../assets/images/blog/eta-rl-27b-open-robot-agent-cover.png)

*Hugging Face 上的 ETA-RL-27B 模型卡：27B BF16、Apache 2.0、438 个任务的模拟测试。截图 2026-12-27。*

12 月里大多数机器人新闻的规格是：一份通稿 + 一个等位名单。OpenMOSS 在 **2026 年 12 月 26 日**放出来的东西是八个 Safetensors 分片。**ETA-RL-27B** 是一个 270 亿参数的多模态具身 Agent——Qwen3.8-27B 的微调版，用端到端可验证强化学习（RLVR）训练——以 Apache 2.0 许可、RL 第 436 步、未量化的 BF16 形式公开。

真正有意思的不是参数量，而是接口：这个模型被设计成**通过大家写代码时已经在用的那批 harness**来驱动——`pi`、`codex`、`kimi_code`、`opencode`、`deepseek_harness`——跟机器人环境之间走 **Clean MCP** 控制接口，另有可选的 `robot_sdk/` 对接真机。

## 这次到底放了什么

| 项目 | 内容 |
| :--- | :--- |
| 仓库 | Hugging Face 上的 `OpenMOSS-Team/ETA-RL-27B` |
| 创建时间（HF API） | 2026-12-26 05:41 UTC |
| 基座模型 | Qwen3.8-27B |
| 参数量 | 27,356,728,560（BF16，8 个分片） |
| 权重体积 | BF16 约 54.7 GB |
| 许可 | Apache 2.0 |
| 上下文 | 262,144 tokens |
| 骨架 | `Qwen3_5ForConditionalGeneration`，48 层 GDN 线性注意力 + 16 层全注意力 |
| 配套模型 | `ETA-RL-27B-DSpine`（投机解码用的草稿模型） |
| 下载 / 点赞 | 截至 2026-12-27 01:10 CST 为 7 / 5 |

输入是多视角 RGB 与 RGB-D 观测加上机器人本体的 proprioception，输出是工具调用。模型卡写的是：所有数字都在纯 BF16、确定性离线校验器、五种开源编程 harness 下测得，「主套件中零基础设施排除」。

翻译一下：这个 agent 循环不是私有的。一个 Codex 或 OpenCode 会话就是策略执行器，MCP 是线，机器人（或模拟器）是工具。

## 数字，以及该引用哪一组

Full-Bench，6 个基准、438 个任务、2,190 个 episode：

| 基准 | 划分 | Episode | 成功率 |
| :--- | :--- | ---: | ---: |
| LIBERO-Std（130 任务） | 域内 | 565 / 650 | 86.92% |
| LIBERO-Pro（160 任务） | OOD，4 种扰动 | 650 / 800 | 81.25% |
| LIBERO-Pro2（40 任务） | OOD | 172 / 200 | 86.00% |
| RoboSuite（11 任务） | 混合（6 见过 / 5 没见过） | 41 / 55 | 74.55% |
| RoboTwin 2.0（50 双臂任务） | 混合（33 见过 / 17 没见过） | 165 / 250 | 66.00% |
| RoboCasa（47 厨房任务） | 混合（34 见过 / 13 没见过） | 143 / 235 | 60.85% |
| **总计** | — | **1,736 / 2,190** | **79.27%** |

对「强化学习到底买不买得到泛化」这个问题，真正该看的是跨基准那张表：VLABench 官方五条赛道，模型卡说 100% 分布外。基座模型（第 0 步）59 / 247 = **23.89%**；ETA-RL-27B（第 436 步）190 / 250 = **76.00%**。

![OpenETA 项目页 demo 帧：把鲜向日葵插进细长的深蓝色花瓶](../../../assets/images/blog/eta-rl-27b-open-robot-agent-2.jpg)

*模型卡链接的 OpenETA 项目页上的一帧 demo：左上任务文本、4,166 tokens、双视角加一个检测框。图片：openmoss.ai/OpenETA。*

## 几个不太舒服的注脚

- **全部是模拟。** 模型卡明确说这些结果「不保证在真机或量化导出上等价」，并承认长时序、接触密集、公差敏感的抓取操作依然困难。真机数字没有公开。
- **提示词格式值 11 个百分点。** 438 个任务的同种子消融：去掉工作区校验器判定后是 79.73%（+0.46 个百分点），但退回上游基准原始提示词、不带判定时，整套掉到 68.24%。如果 harness 拼提示词的方式不同，分数会变。
- **别看错 checkpoint。** OpenETA 项目页目前头版是另一个模型 **ETAO-27B**，有它自己的数字（LIBERO 88.5%、真机 Franka 零样本 29/30）。那不是上面 ETA-RL-27B 卡上的数字。
- **没有托管 API。** Hugging Face 上没有任何推理提供方，模型页直接写没部署。想跑就得自己下约 55GB 权重；一个未量化的 27B 视觉语言模型属于多卡作业，不是笔记本能拉的。

## 真想试的话怎么走

1. `hf download OpenMOSS-Team/ETA-RL-27B`，把八个分片和 `chat_template.jinja`、`processor_config.json` 放一起——模型卡强调必须用自带的模板格式化提示词。
2. 想要投机解码就再加上 DSpine 草稿模型。
3. 把上面五种 harness 之一指过去，接上 Clean MCP server；仓库里的 `robot_sdk/` 是真机路径，基准用的则是模拟器路径。
4. 一切先在半仿真里验证，再碰真机，并且要有独立的硬件限位和人工监督——这是模型卡自己的原话。

对用中转的人补一句：`api.poixe.com/v1/models` 在 2026-12-27 01:00 CST 是 188 个 ID，里面没有任何机器人或具身模型。这一类 checkpoint 住在你自己卡上，不在 API Key 后面——网关世界目前还是文本、视觉和图像生成。（如果你真的自建了一个 OpenAI 兼容服务，之前为切 base URL 写的代码仍然可以用。）

## 参考来源

- [Hugging Face — OpenMOSS-Team/ETA-RL-27B](https://huggingface.co/OpenMOSS-Team/ETA-RL-27B)（模型卡，2026-12-27 读取）
- [Hugging Face API — 模型元数据](https://huggingface.co/api/models/OpenMOSS-Team/ETA-RL-27B)（createdAt、safetensors 参数、下载量）
- [Hugging Face — OpenMOSS-Team/ETA-RL-27B-DSpine](https://huggingface.co/OpenMOSS-Team/ETA-RL-27B-DSpine)
- [OpenETA 项目页](https://openmoss.ai/OpenETA/) — demo 与技术报告链接
- [OpenETA 技术报告（PDF）](https://openmoss.ai/OpenETA/static/pdfs/openeta-technical-report.pdf)
- `https://api.poixe.com/v1/models` — 2026-12-27 01:00 CST 为 188 个模型 ID
