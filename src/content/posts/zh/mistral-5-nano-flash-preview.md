---
title: "Mistral 5 Nano 和 Flash 预览发布：95B、422B 开源权重，输入每百万 Token $0.105 和 $0.21"
pubDatetime: 2026-12-17T19:20:00Z
modDatetime: 2026-12-17T19:20:00Z
description: "Mistral 12 月 17 日发布 Mistral 5 家族预览版（外号 NemoChonks）：Nano 95.2B 总参 / 6.7B 激活，Flash 422.1B 总参 / 24.1B 激活，都是 100 万 Token 上下文、文本+图片输入、修改版 MIT 许可。规格、预览价和跑分表都在这里。"
tags: [mistral, open-weights, model-release, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/mistral-5-nano-flash-cover.png"
---

![Hugging Face: Mistral 5 Flash Preview 模型卡](../../../assets/images/blog/mistral-5-nano-flash-cover.png)

*Hugging Face 上的 `mistralai/NemoChonk-Flash-422B-A24B-Preview` 模型卡（2026-12-18 截图）。*

Mistral 12 月 17 日那篇公告的标题原样保留了个句号：「Mistral 5. Nano and Flash」。官方给这一家子起了个外号叫 **NemoChonks**（chonky，胖乎乎）：Nano 和 Flash 两个混合专家（MoE）开源权重模型，和 NVIDIA 的 Nemotron Coalition 合作做的。两个都是 **预览版**，都上了 Hugging Face，也都已经能从 Mistral 的 API 调。

主打的是省算力：Flash 想用 422B 的总参数追平 DeepSeek、GLM、Qwen 最新的开源模型，Nano 想跑在 1 张卡上。

## 规格（取自模型卡）

| | Mistral 5 Nano | Mistral 5 Flash |
|---|---|---|
| 总参数 | 95.2B（公告取整写 95B） | 422.1B（公告写 422B） |
| 激活参数 | 6.7B（公告写 7B） | 24.1B |
| 上下文窗口 | 1M Token | 1M Token |
| 输入 / 输出 | 文本 + 图片进，文本出 | 文本 + 图片进，文本出 |
| 推理力度 | Low / High / Max（默认 High） | Low / High / Max（默认 High） |
| 精度 | MXFP4 | 卡片未列 |
| 最低硬件 | 1x H100 或 1x H200（FP8） | 8x H100、4x H200、2x B200 或 2x B300 |
| 分词器 | n4-v6（约 262k 词表） | n4-v6（约 262k 词表） |
| 许可 | Mistral 5 Ecosystem Open-Weight License | 同上 |

Mistral 说这个许可是修改版 MIT；权重在 Hugging Face 上，仓库名 `mistralai/NemoChonk-Nano-95B-A7B-Preview` 和 `mistralai/NemoChonk-Flash-422B-A24B-Preview`，两个卡片都标了 49 种语言。Flash 的卡片还给了架构细节：92 个子层、512 个路由专家（top-10）加一个共享专家、shortcut MoE、从头训练的多 Token 预测（multi-token prediction），以及一个「GDP 线性注意力混合」结构；训练用 Muon 优化器、MXFP8 精度。官方建议采样参数 `temperature=1.0`、`top_p=1.0`、`min_p=0.005`，推理走 Mistral 维护的 vLLM 分支。

![Hugging Face: Mistral 5 Nano Preview 模型卡](../../../assets/images/blog/mistral-5-nano-flash-nano.png)

*Nano 的卡片（2026-12-18 截图）：95.2B 总参、6.7B 激活、1M 上下文，一张 H100 或 H200 就能跑。*

## 预览价

单位是美元 / 每百万 Token，来自 Mistral 公告：

| 模型 | 输入 | 缓存命中输入 | 输出 |
|---|---|---|---|
| Mistral 5 Flash | $0.21 | $0.025 | $0.60 |
| Mistral 5 Nano | $0.105 | $0.0125 | $0.30 |

Flash 跟 DeepSeek V4.1 Flash 基本一个价位（后者谷时输入 $0.15、输出 $0.60），输入贵一点点、输出一样，但总参数是 422B 对 552B。Nano 的 $0.105 / $0.30 直接比它便宜一半，前提是质量站得住。

## 跑分：和 DeepSeek 咬得很紧，网络安全那项领先

Mistral 公告里写 Flash 在 Artificial Analysis 的 Intelligence Index v5.0.2 上拿 **40.4**（Max 推理力度）。模型卡的对照表长这样：

| 指数（v5.0.2，Max 档） | Mistral 5 Flash | DeepSeek V4.1 Flash 1214 | GLM-5.3 | Amazon Ergo |
|---|---|---|---|---|
| Intelligence Index 总分 | 40.4 | 40.6 | 31.3 | 38.0 |
| Coding Agent Index v2.1 | 43.1 | 49.0 | 40.1 | — |
| Cyber Index v1（初步） | 65.0 | 56.8* | 36.4 | — |

\*Cyber Index 那列 Mistral 用的是 DeepSeek 1017 检查点，因为 1214 还没有 Cyber Index 分数。

翻成人话：通用智能指数基本打平，agentic 编程落后 DeepSeek，防守型安全指数领先得比较明显（CWE-Bench-AA 67.5、DeepsecBench-AA 45.2、CyberGym-E2E-AA 82.4）。公告还称在几项网络安全基准上拒答率达到 97.7%–100%，「不低于 Kimi K3.1 Pro 和 DeepSeek V4.1 Flash 1214」——这句是厂商自报，不是第三方结果。

## 现在能用吗

- **Mistral 自家平台**和 **OpenRouter** 是公告里点名的两条 API 路径；权重在 Hugging Face，同一个许可。
- **Poixe 还没上这两个模型。** 2026 年 12 月 18 日核对 `https://api.poixe.com/v1/models`（185 个模型）和价格页：没有 `mistral` 条目。想在 Poixe 上跑同价位的开源模型，今天可选 `deepseek-flash`（按 8.0 折折后输入 $0.24 / 输出 $0.96）或 `kimi-k3`（折后 $2.35 / $11.77，每百万 Token）。
- 官方原话是「这些都是预览版，还会继续改进」，所以模型 ID、价格、跑分都还有可能变。

## 参考来源

- Mistral — Mistral 5. Nano and Flash: https://mistral.ai/news/mistral-5/
- Hugging Face — `mistralai/NemoChonk-Flash-422B-A24B-Preview`: https://huggingface.co/mistralai/NemoChonk-Flash-422B-A24B-Preview
- Hugging Face — `mistralai/NemoChonk-Nano-95B-A7B-Preview`: https://huggingface.co/mistralai/NemoChonk-Nano-95B-A7B-Preview
- Poixe — 模型列表 https://api.poixe.com/v1/models 与价格页 https://poixe.com/pricing（2026-12-18 CST 核对）
- Poixe — 模型价格文档: https://docs.poixe.com/cn/docs/models-pricing/pricing
