---
title: "英伟达开源 nano-code2video：用代码搭可编辑的 Blender 3D 电影，40 秒拉力赛花了 4518 美元（515 个 Agent、33 小时）"
pubDatetime: 2026-12-25T22:20:00Z
modDatetime: 2026-12-25T22:20:00Z
description: "NVlabs/nanolize 加入 nano-code2video：一个 skill 加多 Agent 编排，让 Agent 写 Blender 代码而不是生成像素。40 秒拉力赛示例：515 个 Agent 会话、62.8 亿 tokens、模型费 $4,518.60、731.30 GPU 小时，附 7 部片子成本表和运行条件。"
tags: [nvidia, blender, open-source, coding-agents, cost-per-task]
draft: false
ogImage: "../../../assets/images/blog/nvidia-nano-code2video-cover.jpg"
---

![GPT-6.3 Astra + nano-code2video 与 GPT-Ada 的拉力赛场景对比：左边网格，右边最终渲染](../../../assets/images/blog/nvidia-nano-code2video-cover.jpg)

*拉力赛对比页：上为 GPT-6.3 Astra + nano-code2video，下为 GPT-Ada，左边是网格，右边是最终渲染。图：nanolize.github.io/nanolize-rally。*

12 月 24 日，英伟达 NVlabs 把 `nano-code2video` 合进了自家的 [nanolize 仓库](https://github.com/NVlabs/nanolize)（Apache 2.0）。思路和视频生成模型正好反着来：不采样像素，而是让编程 Agent 写 Blender Python 代码，把场景几何搭出来、把镜头动画写出来、把声音对上，再渲染成片。你最后留下的是一个 `.blend` 场景和一份代码，不是一段只能靠提示词再抽一次的片子。

招牌示例是一段 40 秒的第一人称拉力赛《Rally in the Rain》：车从底盘开始建模，有轮胎物理，挡风玻璃上的泥水会被刮掉。按团队公布的数字，这条片子用了 **515 个 Agent 会话、33 小时、62.8 亿 tokens，模型费 $4,518.60**，另外在 Slurm 集群上渲染了 **731.30 GPU 小时**。

## 仓库里到底是两个东西

- **Nano Code2Video skill**：让单个 Agent 写代码搭 3D 场景、做镜头运动、同步声音。拷进 Agent 的 skills 目录就能用，不需要常驻进程：`mkdir -p ~/.claude/skills/nano-code2video && cp -R nano-code2video/skill/. ~/.claude/skills/nano-code2video/`。README 也给了 Codex（`~/.codex/skills/`）、Gemini/Antigravity 和 Cursor 的对应路径。
- **nano-code2video harness**：研究预览版，编排多个 Agent 在 Linux Slurm 集群上搭场景、比对镜头、审片和渲染。完整示例需要一台带 4 张 CUDA 显卡的节点、Blender 4.5 LTS、FFmpeg 和 bubblewrap，还要登录 Codex CLI 和 Claude Code。先跑一个用替身 Agent 的 CPU 冒烟测试，不花模型钱；「The Marble」小样例输出 960×540 的 4 秒短片。

![NVlabs/nanolize 的 GitHub 预览卡：Start nano. Stay nano.，15 位贡献者、3k star、219 fork](../../../assets/images/blog/nvidia-nano-code2video-2.png)

*NVlabs/nanolize 仓库卡片（2026-12-26 抓取；当天用 GitHub API 查是 3,008 star、219 fork）。图：GitHub。*

## 一部片子要花多少钱

README 公布了 7 部片子的制作数据。「Agent」统计有 usage 记录的会话数，「模型费」按历史费率算、**不含 GPU 费用**，「GPU 小时」是分配到的算力时长，包含渲染之间的空等。

| 片子 | 时长 | Agent 会话 | Tokens（百万） | 模型费 | GPU 小时 |
|---|---|---|---|---|---|
| Apollo 11 | 232s | 14,271 | 23,381 | $14,660.39 | 500.43 |
| Rally in the Rain | 40s | 515 | 6,281 | $4,518.60 | 731.30 |
| Space Elevator | 28s | 1,103 | 1,833 | $1,211.43 | 39.44 |
| Nano Interstellar | 30s | 761 | 1,039 | $703.72 | 25.40 |
| The Last Bowl | 30s | 364 | 1,088 | $691.30 | 41.18 |
| Relay Station | 15s | 172 | 598 | $376.60 | 22.81 |
| The Watchmaker | 15s | 181 | 548 | $358.44 | 25.08 |

两列一除就看出来了：这几条片子的混合成本在 **每百万 token $0.63～$0.72**，钱全花在 token 上，不是花在 Blender 上。折算到成片每秒，便宜的 15～30 秒短片是每秒 $23～$25，而拉力赛这条是**每秒 $113**——它只有 Apollo 11 约六分之一长，GPU 小时（731.30）却比 Apollo 11（500.43）还多。

## 那条拉力赛是怎么做出来的

团队没有用拿不到手的前沿模型，而是把 harness 接到公开可用的 GPT-6.3 Astra 上。他们声称成片和 OpenAI 用 GPT-Ada 演示的拉力赛场景一个水平——GPT-Ada 目前只开放给 Voyager 合作伙伴，没有公开发布。演示里还提到 480Hz 轮胎物理采样、雨转晴切换，这些是团队自己的说法，不是第三方测的结果。

仓库的另一半是「nano」式代码纪律：`nano-coding` 这个 skill 想让 Agent 一次把代码写精简，而不是事后砍。README 说在 23 组对照（不用 vs 用 nano-code2video）里，平均代码少 **51.4%**、会话 token 少 **68.7%**、成本低 **53.2%**。这是团队自己的对比集，百分比当厂商数据看。

## 为什么是写代码而不是生成像素

视频模型给你一段成片，想换天气就得重新生成。这里 Agent 写一份场景文件、渲染、看帧、审片、改完再渲染。结果可以丢进 Blender 打开，挪镜头、换材质再渲一遍；物理效果取决于代码和 Blender 的仿真能做到什么。也正因为迭代循环是代码评审而不是采样，成本才用「Agent 会话数」而不是只按 GPU 秒来算。

## 想试的话要准备什么

只想要 skill 的话，成本就是你那个编程 Agent 跑一个场景的 token。要跑多 Agent harness，再加一个带 4 卡节点的 Slurm 集群，并按上面那张表的量级准备预算——README 特别提醒：它打印出来的 `supply` 命令会申请显卡节点并开启付费模型会话。

既然账单全是 token 驱动的，换模型就会改账。在 [Poixe AI](https://poixe.com/pricing) 上同一类 token 密集循环按官方标价再打 8.0 折（比如 `deepseek-v4-flash` 标价约每百万输入/输出 token $0.30/$1.19，折后约 $0.24/$0.96）。但这改的是算术，不是跑分：$4,518.60 那个数字是 GPT-6.3 Astra 跑出来的，换便宜模型出来的场景会不一样。

## 参考来源

- [NVlabs/nanolize GitHub 仓库 — README、制作成本表、成本说明、Quick Start](https://github.com/NVlabs/nanolize)
- [Rally in the Rain 对比页](https://nanolize.github.io/nanolize-rally/)
- [The Decoder：Nvidia's open-source nano-code2video agent turns code into editable 3D scenes](https://the-decoder.com/nvidias-open-source-nano-code2video-agent-turns-code-into-editable-3d-scenes/)
- [Poixe AI 价格页（官方价 8.0 折）](https://poixe.com/pricing)
