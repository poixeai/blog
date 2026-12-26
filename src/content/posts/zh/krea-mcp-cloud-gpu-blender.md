---
title: "Krea MCP 上线：给 Claude 租一块装好 Blender 的云 GPU，T4 每小时 1.97 美元起（2026 年 12 月）"
pubDatetime: 2026-12-26T04:25:00Z
modDatetime: 2026-12-26T04:25:00Z
description: "2026 年 12 月 24 日 Krea 给自家的 MCP 服务 api.krea.ai/mcp 加了云 GPU 租赁：Claude Opus 5.6 或 ChatGPT 可以直接开机一台预装 Blender、能跑 Cycles 的机器，渲完自己看图再改。8 档 NVIDIA 显卡，1.97 到 9.19 美元一小时，按秒计费、单次最低 1 分钟，附与 Higgsfield GPU Harness 的对比。"
tags: [krea, mcp, cloud-gpu, blender]
draft: false
ogImage: "../../../assets/images/blog/krea-mcp-cloud-gpu-blender-cover.webp"
---

![雨夜湿石板站台边的一辆复古有轨电车，由 Claude 写 Blender 脚本在 NVIDIA A10 上渲染，出自 Krea MCP 的官方示例](../../../assets/images/blog/krea-mcp-cloud-gpu-blender-cover.webp)

*Krea 官方示例「Night tram」。Krea 说这个页面上的每一张图都是在 NVIDIA A10 上用 Blender 渲出来的。图片来源：[krea.ai/features/gpus](https://www.krea.ai/features/gpus)。*

你让前沿模型写一段 Blender 场景脚本，它写得挺好，然后停住——因为它既没有 Blender，也没有显卡。**2026 年 12 月 24 日**，Krea 把这个缺口补上了：它托管在 `api.krea.ai/mcp` 的 MCP 服务器新增了可租的云 GPU，Agent 可以自己挑机器、开机、在上面跑 shell 命令、渲染、暂停、停止计费。

## Agent 拿到的是什么东西

Krea 的说法是"给 Agent 配一块属于自己的云 GPU"。挂上这个服务器之后，Agent 多了一组 GPU 工具：列机型与价格、创建机器、在 `/workspace` 里跑 Bash、暂停、恢复、删除。机器不是裸的，开机就带 Blender（含 Cycles）、Unreal Engine 5.9（Krea 自己维护的 fork）、ArtCraft、FFmpeg 以及 PyTorch / diffusers 的 Python 环境。跑起来是个循环：把场景写成 Blender 脚本 → 渲一张小样 → 自己看 → 说出最糟的问题 → 改 → 再来一遍。场景还能导出 `.glb`，进 Unity、Unreal、Godot、three.js。

MCP 服务器本身不是新的——Krea 早就用 `api.krea.ai/mcp` 提供图像、视频、3D、音频生成（Krea 3、Veo 3.1 这些）。新增的是 GPU 这一段。

## 八档显卡，按秒计费

| 显卡 | 显存 | vCPU / 内存 | 起步价 |
|---|---|---|---|
| NVIDIA T4 | 16 GiB | 4 / 16 GiB | $1.97/小时 |
| NVIDIA L4 | 24 GiB | 4 / 16 GiB | $2.24/小时 |
| NVIDIA A10 | 24 GiB | 4 / 16 GiB | $2.56/小时 |
| NVIDIA L40S | 48 GiB | 8 / 32 GiB | $5.14/小时 |
| NVIDIA A100 40GB | 40 GiB | 8 / 32 GiB | $5.40/小时 |
| NVIDIA A100 80GB | 80 GiB | 8 / 64 GiB | $7.08/小时 |
| NVIDIA RTX PRO 6000 | 96 GiB | 8 / 64 GiB | $8.00/小时 |
| NVIDIA H100 | 80 GiB | 8 / 64 GiB | $9.19/小时 |

表格下面有四条规则，都来自 Krea 官网 FAQ：

- **开机期间按秒计费，每次启动最低 1 分钟。** 暂停的机器不计费，闲置时也会自动暂停。
- **从工作区扣 compute units。** 上面标的是"起步价"，实际汇率看你的 Krea 套餐。
- **开机器前由你设消费上限。** Krea 自己的示例提示词就要求 Agent 先报每小时多少 compute units、等你同意再开机。
- **单张图很便宜。** 官网写 A10 上 27 秒渲完一张，"1 美元大约能渲 50 张"——像封面这种级别，一张两美分上下。

![Krea GPU 功能页上的一张 3D 城市街景渲染图，画面上叠着多个彩色鼠标指针](../../../assets/images/blog/krea-mcp-cloud-gpu-blender-2.webp)

*同一页上的城市街景渲染；画面里的彩色指针是这个页面自己的多 Agent 演示叠层。图片来源：[krea.ai/features/gpus](https://www.krea.ai/features/gpus)。*

## 怎么连

Krea 文档里 MCP 服务器是 Streamable HTTP，地址 `https://api.krea.ai/mcp`，支持 OAuth 或 Bearer API token。在 Claude Code 里就一行：

```bash
claude mcp add --transport http krea-ai https://api.krea.ai/mcp
```

Codex 用户在 Settings → MCP servers 里加一个 Streamable HTTP 服务器；Cursor 用户往 `mcp.json` 里塞 `"krea-ai": { "url": "https://api.krea.ai/mcp" }`。OAuth 授权那一步会出工作区选择器，你选了哪个工作区就扣哪个工作区的 compute units——工作室账号别不小心扣到个人号上。用 OAuth 不用 API key；用 API token 会话则扣工作区单独的 API 余额，但 Agent 相关工具仍然走 compute units。

顺带说一句，如果你是用自己的中转 key 跑 Claude Code 而不是订阅：这个连接器和模型供应商无关。把 Claude Code 指向 Poixe 的 `claude-opus-5-6`（平台 8 折后 $3.20 / $16 每百万 token），照样能挂同一个 Krea MCP 服务器去开 GPU。

## Krea 和 Higgsfield GPU Harness 对比

Krea 不是第一家的。Higgsfield 在 **2026 年 11 月 23 日** 就上了 GPU Harness：Claude / ChatGPT 连接器在 `mcp.higgsfield.ai/mcp`，聊天里打 `/gpu` 就能租机器。两家的价格路数不一样：

| | Krea MCP | Higgsfield GPU Harness |
|---|---|---|
| 档位 | 8 档（T4 → H100） | 6 档（L40S → B300），单机最多 8 张 |
| 入门价 | $1.97/小时（T4 16 GiB） | 71 credits/小时 ≈ $3.49（L40S 48 GiB） |
| 顶配价 | $9.19/小时（H100 80 GiB） | 197 credits/小时 ≈ $9.69（B300 288 GiB） |
| 计费 | 按秒，单次最低 1 分钟 | 按秒，无最低消费 |
| 闲置 | 自动暂停，暂停不计费 | 默认闲置 10 分钟自动停机 |
| 预装 | Blender、Unreal Engine 5.9、ArtCraft | Blender Studio、ArtCraft、Desktop（UE / Houdini / Nuke / Resolve）、Compute |
| 入口 | `api.krea.ai/mcp` + 预设提示词 | `mcp.higgsfield.ai/mcp` + 13 个斜杠命令预设 |

便宜这一端 Krea 赢（16 GiB 的 T4 不到 2 美元一小时），小场景渲染也够用；显存和多卡 Higgsfield 赢（净显存 288 GiB 的 B300），而且没有最低消费，几十秒就结束的短活更划算。

## 没人提的那个坑

这套流程里最贵的其实不是 GPU。Agent 每看一次小样都是一次视觉调用，每改一轮都是一整个工具往返——Krea 自己的预设提示词还建议至少来五轮"看图、说最糟的问题、修"。一张两美分的渲染图，背后可能跟着五毛钱的对话。消费上限管的是 GPU，不管 token；如果 Claude Code 走的是按量计费的 API，账单落在这边。

还有一行授权要读清楚：Krea 的 Unreal Engine 5.9 是独立维护的 fork，导出包含 Unreal 代码或内容的东西要受 Epic 的 EULA 版税条款约束。Blender、FFmpeg、PyTorch 没有这个限制。如果你只是想要一个 3D 模型，Krea 现成的 `generate_3d` 工具根本不用开 GPU。

## 参考来源

- [Krea — Render 3D worlds with Claude Opus 5.6（GPU 页面，价格与 FAQ）](https://www.krea.ai/features/gpus) — 2026 年 12 月 26 日读取
- [Krea 文档 — Model Context Protocol (MCP) server](https://www.krea.ai/docs/developers/mcp) — 服务器地址、鉴权、Claude Code / Codex / Cursor 配置、工具列表
- [Higgsfield — GPU Harness: Cloud GPUs, Supported Apps and Pricing](https://higgsfield.ai/blog/higgsfield-gpu-harness) — 2026 年 11 月 23 日发布，价格核对于 11 月 24 日
- [Server News Hub — Krea MCP Gives Claude and ChatGPT a Cloud GPU With Blender Installed](https://servernewshub.com/krea-mcp-cloud-gpu-blender-december-2026) — 12 月 25 日对 12 月 24 日发布会的报道
- [Poixe AI — Claude Opus 5.6 价格与模型 ID](https://poixe.com/pricing)
