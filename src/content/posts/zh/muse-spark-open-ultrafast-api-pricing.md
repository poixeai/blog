---
title: "Muse Spark Open API 价格：Fireworks 超快档 2.5 倍价换 3-6 倍输出速度，值不值（2026-12）"
pubDatetime: 2026-12-30T18:20:00Z
modDatetime: 2026-12-30T18:20:00Z
description: "12 月 30 日 Fireworks 价格表新增 Muse Spark Open Ultra-fast（Preview）一行：输入 $3.125 / 缓存 $0.375 / 输出 $10.625 每百万 Token，正好是标准档 2.5 倍，换来官方说法「目标 3-6 倍生成速度，Agent 编码最高 8 倍」。整张价格表、model ID、一笔实算账单，以及 Preview 档没有的东西。"
tags: [meta, api-pricing, fireworks, open-weights, llm-api]
draft: false
ogImage: "../../../assets/images/blog/muse-spark-open-ultrafast-api-pricing-cover.png"
---

![Fireworks serverless 价格表里的 Muse Spark Open 与 Muse Spark Open Ultra-fast (Preview) 两行](../../../assets/images/blog/muse-spark-open-ultrafast-api-pricing-cover.png)

*Fireworks serverless 价格页截图（2026-12-31）。每格依次是输入 / 缓存输入 / 输出，单位美元每百万 Token；Ultra-fast 行没有 Priority 和 Spot 价。*

Meta 10 月开源的 **Muse Spark Open**，12 月 30 日在 Fireworks 上多了一个速度档：**Muse Spark Open Ultra-fast（Preview）**，**输入 $3.125 / 缓存输入 $0.375 / 输出 $10.625 每百万 Token**。这正好是标准档（$1.25 / $0.15 / $4.25）的 **2.5 倍**，换来的官方措辞是「目标 3-6 倍生成速度，Agent 编码任务最高 8 倍」（aims for，不是保证）。

价格页是公开的，真正值得看的是这个倍数到底买到了什么、没买到什么。

## 整张 Muse Spark Open 价格表

Fireworks serverless，每百万 Token，2026-12-31 查：

| 模式 | 输入 | 缓存输入 | 输出 | 相对标准档 |
|---|---|---|---|---|
| Spot | $0.625 | $0.075 | $2.125 | 标准档的 50% |
| **标准 Standard** | **$1.25** | **$0.15** | **$4.25** | 基准 |
| Priority | $1.875 | $0.225 | $6.375 | 1.5 倍 |
| **Ultra-fast（Preview）** | **$3.125** | **$0.375** | **$10.625** | 2.5 倍 |

表里没写明的两点：

- **Ultra-fast 只有标准条款。** 它的 Priority、Spot 两格都是横线，没有「便宜的快档」。
- **Spot 只要标准档一半。** 官方定位是「不急着要结果」的评测、数据生成、后台任务，最佳努力；所以对能排队的活来说，Ultra-fast 是 Spot 的 **5 倍价**，不是 2.5 倍。

## Ultra-fast 改的只是服务方式

Fireworks 的 serverless 模式文档写得很直白：Ultra-fast 不是另一个模型，"the quality of the model remains the same"，只是换了个 model ID：

```
accounts/fireworks/routers/muse-spark-open-ultrafast   # 超快档（Preview）
accounts/fireworks/models/muse-spark-open              # 标准档
```

同一页还列着另外四个 Ultra-fast 预览（DeepSeek V4.1 Flash 1017/1214、GLM 5.3 Flash、Kimi K3.1 Pro），并提醒 Preview 模型「在积极开发中、可能很快变化、有单独的速率限制」。价格页没有给出具体的 tokens/s 数字，也没有对「aims」给出任何延迟或可用性承诺。

## 这个模型本身

Muse Spark Open 由 Meta Superintelligence Labs 在 **2026 年 10 月 15 日**发布，许可为 **Muse Model License**（对多数开发者免费，商业条款有限制）。结合 Fireworks 模型页与 Meta 官方博客：

| 规格 | Muse Spark Open |
|---|---|
| 参数 | 总 816B，每 Token 约 42B 激活（MoE，256 选 8） |
| 上下文 | 1,048,576 Token（1M） |
| 输入 | Fireworks 页写文本+图片；Meta 博客列文本、图片、视频、音频 |
| 注意力 | 每层全注意力配 3 层 2,048 窗口滑动注意力 |
| 权重体积 | BF16 约 1.6 TB；NVFP4 约 530-537 GB |
| 许可 | Muse Model License |

Hugging Face 仓库 `meta-models/Muse-Spark-Open-816B-A42B` 是 gated 的，2026-12-31 查近 30 天下载 **8,795**、点赞 **790**——最小可用部署是一台 4 卡 Blackwell 节点，这显然不是笔记本模型。

## 别处什么价

OpenRouter 模型 API（2026-12-31）列 `meta/muse-spark-open`：**输入 $1.25 / 缓存读 $0.15 / 输出 $4.25**，上下文 1,048,576 —— 和 Fireworks 标准档一模一样，因为底下就是同一个 serverless 端点。

Poixe AI 的 `/v1/models` 在 2026-12-31 是 188 个 ID，里面没有 muse、也没有 spark 号段的模型（`meta-muse-*` 是 Meta 面向消费者的 app 模型，不是 Spark Open 权重）。所以想用 Muse Spark Open，目前走 Fireworks 或 OpenRouter；想在同一张账单上比价，Poixe 上 `gpt-6.2-sol` 和 `claude-sonnet-5-6` 官方价都是 $2 / $10，输入比 Ultra-fast 便宜，输出也只比 $10.625 略低。

![Fireworks 的 Muse Spark Open 模型页：816B 总参 / 42B 激活，Ready，创建于 10 月 14 日](../../../assets/images/blog/muse-spark-open-ultrafast-api-pricing-2.png)

*Fireworks 模型页截图（2026-12-31）：816B 总参 / 42B 激活，256 个专家里选 8 个，serverless 为美区容量但不收美区溢价。*

## 一笔活到底多少钱

按 2026-12-31 价格算两个例子。第一个是缓存偏重：1M 输入（50% 命中缓存）+ 200K 输出。

| 模式 | 账单 | 相对标准档 |
|---|---|---|
| Spot | $0.775 | -50% |
| 标准 | $1.550 | — |
| Priority | $2.325 | +50% |
| Ultra-fast | **$3.875** | **+150%** |

第二个是批量活：5M 全新输入 + 500K 输出，Spot **$4.19**、标准 **$8.38**、Ultra-fast **$20.94**。

结论很简单：只有当你的墙上时钟比 2.5 倍 Token 账单更值钱时，Ultra-fast 才划算。人在等回答的交互式编码 Agent 可能是；CI、评测、批量生成，Spot 直接半价更划算。

## 几个坑

- **Preview 档。** 没有 Priority、没有 Spot、单独限流、条款随时可能变，建议把这个 ID 藏在配置开关后面。
- **按 Token 收费，不按秒收费。** 2.5 倍溢价每个 Token 都要付，你的提示是不是真的快得起来要自己测。
- **「目标 3-6 倍」是目标。** 8 倍对应的是 Agent 编码场景；短对话加大段预填充时，加速主要落在 decode 阶段。
- **自建不是省钱出口。** Meta 部署文档写 NVFP4 约 537 GB、建议 4 卡 Blackwell 节点，BF16 是 1.6 TB。
- **硬件侧还在提速。** PyTorch 工程博客 12 月 30 日称，TLX kernel 在 8 卡 AMD MI350X 上把 MXFP4 权重的每输出 Token 时间比原版 SGLang 1.0.0 降低 19-61%。这类优化要是进了托管服务，今天这个 Ultra-fast 价格未必是明天的价格。

## 参考来源

- Fireworks AI，Serverless pricing（2026-12-31 查）：https://docs.fireworks.ai/serverless/pricing
- Fireworks AI，Serverless modes（Ultra-fast 定义与 model ID 表，2026-12-31 查）：https://docs.fireworks.ai/serverless/serverless-modes
- Fireworks AI，Muse Spark Open 模型页（2026-12-31 查）：https://fireworks.ai/models/fireworks/muse-spark-open
- Meta，"Build with Muse Spark Open"（2026 年 10 月）：https://developer.meta.com/ai/resources/blog/build-with-muse-spark-open
- Meta，Muse Spark Open 部署文档（BF16/NVFP4 体积）：https://dev.meta.ai/docs/muse-spark-open
- Hugging Face，`meta-models/Muse-Spark-Open-816B-A42B`（下载/点赞经 HF API，2026-12-31）：https://huggingface.co/meta-models/Muse-Spark-Open-816B-A42B
- OpenRouter models API，`meta/muse-spark-open` 价格与上下文（2026-12-31 查）：https://openrouter.ai/api/v1/models
- PyTorch 博客，"Faster Muse Spark Open decoding on AMD MI350X with TLX kernels"（2026-12-30）：https://pytorch.org/blog/faster-muse-spark-open-decoding-on-amd-mi350x-with-tlx-kernels
- Poixe AI `/v1/models`（188 个 ID，2026-12-31）与价格页：https://api.poixe.com/v1/models · https://poixe.com/pricing
