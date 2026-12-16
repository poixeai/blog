---
title: "DeepSeek-V4.1-Flash-1214 发布：改了什么、API 价格与调用方式（2026）"
pubDatetime: 2026-12-16T23:05:00Z
modDatetime: 2026-12-16T23:05:00Z
description: "DeepSeek 12 月 14 日更新 V4.1-Flash-1214，API 模型名仍是 deepseek-flash。整理了官方基准、1M 上下文、闲时/高峰价格表，以及直连和在 Poixe 上 8 折调用的写法。"
tags: [deepseek, model-release, api-gateway, llm-api]
draft: false
ogImage: "../../../assets/images/blog/deepseek-v4-1-flash-1214-cover.png"
---

![DeepSeek-V4.1-Flash-1214 官方基准表](../../../assets/images/blog/deepseek-v4-1-flash-1214-cover.png)

*DeepSeek 官方给出的 V4.1-Flash-1214 基准对比表。来源：DeepSeek API Docs，2026-12-14。*

DeepSeek 在 2026 年 12 月 14 日更新了 **DeepSeek-V4.1-Flash-1214**，Web、App 和 API 同步上线。官方公告的主题是「更多自主，更少折腾」：这版重点补代理（agent）能力，靠并行工具调用缩短端到端任务时间。更要紧的是，**API 调用方式没变**，模型名还是 `deepseek-flash`，现有代码不用改。

换个角度说：如果你已经在用 DeepSeek 的 API，这次更新是静默升级。下面把改了什么、每百万 token 多少钱、怎么调，一次说清楚。

## V4.1-Flash-1214 改了什么

| 项目 | 本版情况 |
|---|---|
| Agent 能力 | 并行工具调用，在输出长度相近时明显缩短端到端耗时 |
| Computer Use | 长程屏幕读取与后台操作，需要配合代理框架 |
| 上下文 | 输入 1M token，输出最高 384K |
| 思考模式 | 支持非思考与思考两种，默认思考 |
| 多模态 | 支持视觉（仅 Flash；V4-Pro 不支持） |
| 协议 | OpenAI Chat Completions、OpenAI Responses、Anthropic Messages |
| 官方 API 并发上限 | 2,500（Flash） |

公告里另外强调了长程 Computer Use、从视频重建复杂动态 3D 场景，以及两个内部基准——分布式并行/通信、RL 基建、内核开发这些服务于「递归自我改进」的能力。开源权重照例放在 [Hugging Face](https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1214) 和 ModelScope。

看基准表前先注意一行脚注：DeepSeek 写明 V4.1-Flash-1214 的编程代理分数是**用 Claude Code 的 harness 跑出来的**，OSWorld 用的是官方离线子集（82 个不联网任务）。Harness 对 agent 分数影响很大，跨实验室的横向对比别太当真。

![性能与任务耗时帕累托曲线](../../../assets/images/blog/deepseek-v4-1-flash-1214-2.png)

*性能–耗时帕累托图：V4.1-Flash-1214（星标）对比 V4.1-Flash-1017（三角），左为 DeepSWE v1.1，右为 Terminal-Bench 4.1。来源：DeepSeek API Docs。*

官方表格里 1214 对比 10 月 1017 版本的主要数字：

| 基准 | V4.1-Flash-1214 | V4.1-Flash-1017 |
|---|---|---|
| Terminal-Bench 4.1 | 61.1 | 39.2 |
| SWE-sweep | 13.1 | 4.9 |
| OSWorld V2.1（离线子集） | 83.3 | 74.9 |
| THU-ResearchMath | 65.7 | 42.7 |

同一张表里还列了 MiniMax M4、K3.1 Pro、GPT 6.2 Sol 和 Claude Opus 5.5。DeepSeek 自己的说法比较克制：「综合表现可媲美数倍体量的开源模型，但与头部闭源模型仍有差距」。表格里 OSWorld 最高仍是 Claude Opus 5.5（87.2），研究数学最高是 GPT 6.2 Sol（86.2）。

## 价格：官方闲时/高峰两档

DeepSeek 官方价目表把输入、输出分成**闲时**和**高峰**两档。高峰是 UTC 周一至周五的 01:00–04:00 与 06:00–10:00（中国法定节假日除外），其余时间都是闲时，闲时正好半价。

| 每百万 token（DeepSeek 官方 API） | 闲时 | 高峰 |
|---|---|---|
| 输入，缓存命中 | $0.003 | $0.006 |
| 输入，缓存未命中 | $0.15 | $0.30 |
| 输出 | $0.60 | $1.20 |

按一次典型编码会话算一笔：1M 缓存未命中输入 + 200K 输出，闲时是 $0.15 + $0.12 = **$0.27**，高峰是 $0.30 + $0.24 = **$0.54**。

在 Poixe AI 上规则不同：先按官方单价算出官方费用，再统一打 **8 折**（[计费文档](https://docs.poixe.com/cn/docs/models-pricing/pricing)）。同样按闲时价算，8 折后输入变成 $0.12 / 1M，输出 $0.48 / 1M；上面那笔示例会话就是 **$0.216**（高峰 $0.432）。`deepseek-flash` 已在 Poixe 的 `/v1/models` 里（2026-12-17 实测 186 个模型，$5 起充）。不过 Poixe 文档只写了「官方费用 × 折扣」，没有说明闲时/高峰价差怎么落到账单上，第一次用建议对一下账单明细。

## 怎么调用

直连 DeepSeek，模型名用 `deepseek-flash`：

```bash
curl https://api.deepseek.com/chat/completions \
  -H "Authorization: Bearer $DEEPSEEK_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"deepseek-flash","messages":[{"role":"user","content":"hi"}]}'
```

旧名字 `deepseek-v4-flash` 和 `deepseek-v4-flash-vision-exp` 仍然接受，实际都由 V4.1-Flash-1214 提供服务，按 Flash 的价格计费。

走 Poixe 的话，OpenAI 兼容客户端填 `https://api.poixe.com/v1`，模型名不变；Anthropic 客户端填 `https://api.poixe.com`，**不带** `/v1`：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"deepseek-flash","messages":[{"role":"user","content":"hi"}]}'
```

由于 DeepSeek 官方同时支持 Responses API 和 Anthropic API 格式，`deepseek-flash` 理论上也能接进 Codex CLI 和 Claude Code。但 Codex 只发 Responses 请求，换到代理循环里之前，先在网关侧确认这个模型的 Responses 端点确实可用。

## 参考来源

- DeepSeek API Docs — DeepSeek-V4.1-Flash-1214 发布公告（2026-12-14）：https://api-docs.deepseek.com/news/news261214/
- DeepSeek API Docs — Models & Pricing（模型名、1M 上下文、384K 输出、闲时/高峰价、并发上限）：https://api-docs.deepseek.com/quick_start/pricing
- DeepSeek-V4.1-Flash-1214 权重：https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1214
- Poixe 文档 — 计费逻辑与 8 折：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe 模型列表（186 个，含 `deepseek-flash`），2026-12-17 实测：https://api.poixe.com/v1/models
- Poixe 价格页：https://poixe.com/pricing
