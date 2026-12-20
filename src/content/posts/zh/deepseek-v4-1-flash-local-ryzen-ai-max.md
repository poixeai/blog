---
title: "一台 PC 跑 763B 的 DeepSeek V4.1 Flash：AMD 实测 32 tokens/s，本地跑还是调 API 划算？（2026）"
pubDatetime: 2026-12-20T08:00:00Z
modDatetime: 2026-12-20T08:00:00Z
description: "AMD 称 Ryzen AI Max+ PRO 495 配 192GB 统一内存能本地跑 DeepSeek V4.1 Flash 1214，32 tokens/s。需要 170GB+ 可寻址内存、135GB NVMe、IQ2_XXS 量化；算一笔和 API 8 折价的账。"
tags: [deepseek, local-llm, amd, ryzen-ai-max, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/deepseek-v4-1-flash-local-ryzen-ai-max-cover.jpg"
---

![AMD 博客架构图：DeepSeek V4.1 Flash 在 Ryzen AI Max PRO 400 上的 prompt 处理、Engram 查表、token 生成与 drafter（2026-12-18）](../../../assets/images/blog/deepseek-v4-1-flash-local-ryzen-ai-max-cover.jpg)

*AMD 12 月 18 日那篇博客的架构图：552B 主干 + 196B Engram 表 + 14B drafter，读时激活 8B、写时 16B。*

AMD 在 2026 年 12 月 18 日发了一篇开发者博客，内容看起来像新显卡的规格表，但讲的其实是一颗桌面级 APU。763B 参数的 DeepSeek V4.1 Flash 1214，在配 192GB 统一内存的 Ryzen AI Max+ PRO 495 上跑到 **32 tokens/s**。不用机房，也不用第二张显卡。

这是真里程碑，也是真·窄口径的结论。下面把配置、AMD 没说的部分，以及它和按 token 计费的 API 比到底谁便宜，一次说清。

## 763B 模型，拆开看

DeepSeek V4.1 Flash 1214 由 552B 的 MoE 主干、196B 的 Engram 表和 14B 的 drafter 组成。读的时候只激活 8B，写的时候 16B；Engram 表是确定性查表，所以可以放到 GPU 显存之外的高速 NVMe 上。

| 要求 / 结果 | AMD 的测试环境 |
|---|---|
| 芯片 | Ryzen AI Max+ PRO 495（16 核 32 线程，Radeon 8065S） |
| 内存 | 192GB 统一内存，BIOS 里 VGM 预留 4GB |
| GPU 可寻址内存需求 | 超过 170GB |
| 可用高速 NVMe | 135GB |
| 量化 | Unsloth UD-IQ2_XXS |
| 运行时 | Linux、hrx-loom 0.3.0、256K 上下文、投机解码 |
| 输出速度 | 32 tokens/s（3 次取平均后向下取整） |

AMD 说 Ryzen AI Max PRO 400 系列是「唯一有足够内存容量本地跑这个模型的 x86 平台」——192GB 统一内存池这一点确实成立。32 tok/s 来自一条 prompt（写两个 SQL，各配一行解释），AMD 自己标注为「初步结果，后续还会提升」。

## 这个漂亮数字背后的三个前提

**量化。** IQ2_XXS 大约是每个权重 2 bit，763B 的体积就是这么压进 170GB 的。AMD 没有公布它和全精度版本、或者和托管 API 的质量对比。写代码这件事，量化损失最快现形。

**上下文。** 测试跑的是 256K，不是模型原生的 1M。AMD 说实际能加载多长取决于模型文件和加载后剩下的内存。而 DeepSeek 官方 API 给的是 1M 上下文、最大 384K 输出。

**独占。** 32 tok/s 是开着投机解码、Engram 表放 NVMe 的单机单请求数字，别指望一个团队共用。

目前能直接加载它的工具：LM Studio（走 llama.cpp 运行时）、Unsloth Desktop（动态量化，带代码执行的 Agent 流程），以及 AMD 自己的开发者平台 Lemonade。

![AMD 12 月 18 日博客头图：暗色岩地上的两台 AMD 小主机](../../../assets/images/blog/deepseek-v4-1-flash-local-ryzen-ai-max-2.jpg)

*AMD 12 月 18 日发文：Ryzen AI Max PRO 400 系列对 DeepSeek V4.1 Flash 1214 提供 Day 0 支持。*

## 算笔账：一小时输出多少钱

32 tok/s，连续吐一小时是 115,200 tokens。同样一小时在 API 侧的花费（2026-12-20 快照）：

| 路径 | 输出价 / 百万 tokens | 32 tok/s 跑一小时 |
|---|---|---|
| DeepSeek 官方，高峰 | ¥8 | ¥0.92 |
| DeepSeek 官方，空闲 | ¥4 | ¥0.46 |
| Poixe AI（官方价 8 折）`deepseek-v4-flash` | $0.96 | $0.11 |
| 本地，Ryzen AI Max+ PRO 495 192GB | 硬件之外 $0 | $0 |

按重负载的一天算——200 万输入 tokens（缓存未命中）加 20 万输出——Poixe 大约 **$0.67**；DeepSeek 官方高峰价 ¥5.6，空闲 ¥2.8。只用一台笔记本的开发者根本吃不到这个量。

真正扎心的是回本周期。同样是 192GB 的 Ryzen AI Max+ PRO 495，Framework Desktop DIY 美国官价 **$6,799**（2026-09-30，2026-12-17 仍是 $6,799），欧洲 €7,659，都不含硬盘。除以每小时 $0.11 的输出成本，大约 **6.1 万小时**——连续不停生成七年——才只把输出这一项追上硬件钱。算上输入 token 和多人共用会短一些，但短不到几个月。

## 那到底谁该本地跑

- **合规和离线场景。** 内网、数据不能出楼、或者现场演示不保证有网。
- **不想被额度卡住。** 32 tok/s 的上限在机器身上，不在官方 API 的 2500 并发或月度额度上。
- **玩量化和本地 Agent。** Unsloth Desktop 能把「写代码—跑—改」的循环完全离线跑完。

如果目标只是让 Claude Code、Codex CLI 或后端服务用上更便宜的 token，API 中转仍然便宜一个数量级——而且这 763B 模型早就接好了。在 Poixe 上，`deepseek-v4-flash` 就是 V4.1-Flash-1214 的别名，8 折后 $0.24 输入 / $0.96 输出（每百万 tokens），base URL `https://api.poixe.com/v1`（2026-12-20 共 186 个模型，$5 起充；Anthropic 兼容 base 为不带 `/v1` 的 `https://api.poixe.com`）。

本地路线成立的前提是「token 必须跑在哪儿」。想省钱，现在还真不是时候。

## 参考来源

- AMD：[Run DeepSeek V4.1 Flash on AMD Ryzen AI Max PRO 400 Series Agentic PCs](https://www.amd.com/en/blogs/2026/run-deepseek-v4-1-flash-ryzen-ai-max-pro-400-agentic-pcs.html)（2026-12-18，抓取于 2026-12-20）
- DeepSeek：[模型 & 价格](https://api-docs.deepseek.com/zh-cn/quick_start/pricing)（2026-12-20 核对）、[V4.1-Flash-1214 发布说明](https://api-docs.deepseek.com/zh-cn/news/news261214)
- Framework：[Framework Desktop（Ryzen AI Max+ PRO 495）](https://frame.work/desktop)，美国 DIY 价 $6,799、欧洲 €7,659，价格记录见 [The Silicon Index](https://thesiliconindex.com/products/framework-desktop-diy-ryzen-ai-max-plus-pro-495-192gb)（2026-12-17）
- Poixe AI Blog：[DeepSeek-V4.1-Flash-1214 API 指南](https://poixeai.github.io/blog/posts/zh/deepseek-v4-1-flash-1214-api/)、[价格页](https://poixe.com/pricing)，价格数据来自 `backend.poixe.com/api/tool/price_v2`（2026-12-20）
