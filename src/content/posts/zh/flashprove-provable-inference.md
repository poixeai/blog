---
title: "FlashProve 更新：零知识证明 AI 推理提速 30 倍，能证明「是哪台模型答的」吗？"
pubDatetime: 2026-12-19T00:30:00Z
modDatetime: 2026-12-19T00:30:00Z
description: "Anthropic 12 月 17 日更新 FlashProve：单张 H100 上证明吞吐最高 3,680 tokens/秒（上一版 110），新增模型架构隐藏、护栏证明、bf16 权重和浏览器验证器。它证明了什么、没证明什么，一次讲清。"
tags: [anthropic, flashprove, 零知识证明, 可证明推理, api网关]
draft: false
ogImage: "../../../assets/images/blog/flashprove-cover.jpg"
---

![Anthropic FlashProve 研究博客头图](../../../assets/images/blog/flashprove-cover.jpg)

*Anthropic 12 月 17 日研究博客的头图。*

调用一个 API，你只能读到回复的文本，读不到这句话到底是哪个模型算的。路由服务可以把旗舰模型悄悄换成便宜的，被入侵的服务器也可以篡改 token 流，而回复看上去往往没问题。**2026 年 12 月 17 日**，Anthropic 更新了开源的 [FlashProve](https://www.anthropic.com/research/progress-on-flashprove)——一个做**可证明推理（provable inference）** 的研究原型：服务方先承诺一个模型，再给每条回复附上一份零知识证明，证明它和承诺的模型一致，同时不暴露权重。

这个原型 11 月首次发布，这次更新主要解决两件事：证明要够便宜，以及要对闭源模型够保密。

## 这次更新了什么

| 项目 | 2026 年 11 月版 | 2026 年 12 月 17 日版 |
|---|---|---|
| 证明速度（Llama 4 Maverick，1k 请求，单卡） | 110 tokens/秒，4-bit 权重 | 3,680 tokens/秒，10-bit（开架构隐藏 2,900） |
| 相对 vLLM prefill 的开销 | 慢 94–170 倍 | 慢 3–5 倍（开架构隐藏 4–7 倍） |
| 验证 | 21 秒，证明 19 MB | 单核 CPU 0.3–0.6 秒，证明约 23 MB |
| 上下文 | 约 1k token | 短上下文 8k；长上下文最高 256k |
| 模型架构 | 默认公开 | 可隐藏（用 FlashCard DSL 定义一类架构） |
| 安全护栏 | 不能证明 | 可证明某个护栏在请求和回复上运行过 |
| 权重格式 | 4-bit 整数 | 10/12-bit 整数 + bf16 概念验证 |
| 验证器 | Lean 验证器 + C++ | 形式化证明的 Lean 验证器 + Rust 验证器（可编成 WASM） |

官方说证明吞吐比上一版最高提升 **30 倍**。但这个数字有前提：真实流量更贵。合成负载下，fast 变体的聊天场景约为 vLLM 服务时间的 6–16 倍，长 agent 会话为 **160–190 倍**——因为请求要补齐，且每一轮对话历史都要重新证明。

## 它是怎么工作的

![FlashProve 流程图：推理服务器、零知识重计算、客户端验证](../../../assets/images/blog/flashprove-2.png)

*重计算服务器用承诺的模型对提示词和回复重跑一遍，再证明回复跟重算结果差得有多远（图：Anthropic，2026）。*

1. **承诺**：服务方公开一个承诺，把它绑定到一组特定权重（新版里还会绑定一份护栏规格）。
2. **服务**：推理服务器照常输出，不用改，vLLM 继续逐 token 生成。
3. **证明**：单独的重计算服务器把提示词和整条回复做一次 prefill 重跑（比 decode 快得多），输出一份 zkSNARK。
4. **验证**：客户端验证证明——1k 请求单核 CPU 0.3–0.6 秒，或者用 Rust 验证器编译的 WebAssembly 在浏览器里跑。

## 它证明了什么，没证明什么

这是大多数报道跳过的部分。FlashProve 证明的是：这条回复**足够接近**承诺模型的输出，形式上是一个叫 DiFR 的偏差分数的上界。它不是逐 token 精确匹配——只有分数为 0 才精确；证明本身也说不出模型名字，权重承诺需要可信第三方背书。

实际含义：

- **一份证明不够**。可信度来自大量 token 和多组提示上的多份证明。官方说 30 条以上回复的一组结果只能算**证据**，不算证明。
- **量化服务器可能混过去**。测试中，同一个模型的 4-bit 版本在英文文本上大多能通过 10-bit 承诺的检验；完全不同的模型几乎过不了。
- **没通过不等于作弊**。在模型不熟的语言上，老实服务器也可能过不了。
- **范围限制**。它只证明 prefill 计算；GPU 证明器和隐藏性只做了测试、未做形式化证明；没有独立安全审计；Rust 验证器被证明只接受 Lean 验证器接受的输入。另外官方写明，协议和实现「主要由 Claude 在人类指导下设计编写」。

新版新增的架构隐藏，用一门叫 **FlashCard** 的 DSL 描述一类架构（官方例子是一个含 2^108 个成员、包括 Llama 4 Maverick 和 NVIDIA Nemotron 3 Super 的类别），服务方承诺其中一个模型，证明不泄露选了哪个，代价是吞吐降约 21%。护栏证明只能证明线性探针或 LLM 类护栏跑过，不能证明它有效。

## 为什么大家关心：偷换模型的投诉确实存在

官方给的用途是：检测被入侵的服务器、限制通过回复外泄的数据量、让服务方证明自己在跑某个特定模型。文中引用了模型替换的安全公告和限制「重计算外泄」的论文。

还有一个很本土的原因：12 月中旬，中英文开发者社区争论了好几天 Codex / OpenAI 是不是在偷偷把请求路由到小模型——一堆 GitHub issue（比如 `openai/codex` #69123，2026 年 12 月 18 日开）和论坛帖。这些属于未经官方确认的投诉；OpenAI 和 Anthropic 都没有把 FlashProve 说成是在回应它们。但需求很好理解：付了旗舰价，「到底哪个模型在回答」不该只靠信任。

## 现在能用吗？

不能，Anthropic 自己说得很清楚。FlashProve 2（v0.20.0）是 Apache 2.0「带例外」许可，README 明确写 **not maintained、不接受贡献**；怎么发布承诺、哪些请求要证明、谁跑证明器、客户端什么时候验证，这些部署决策都还空着。仓库里有一个玩具级验证器，本地一分钟左右能编好跑起来。

在服务商采用类似机制之前，通过 API 中转买模型的实用检查还是那几件朴素的事：看服务商返回的 model ID、拿关键输出跟官方参考 App 对一下、用固定提示集跑自己的小评测、优先用公开模型列表的服务商。用 [Poixe AI](https://poixe.com/pricing) 这类网关也一样（一个 OpenAI 兼容 key 调 185 个模型，`https://api.poixe.com/v1`，按官网价的 8 折，$5 起充）——目前那里并不提供 FlashProve 证明，你仍然是在信任服务商加上自己的抽查。

## 参考来源

- Anthropic, "Progress on FlashProve: New features and improved efficiency"（2026-12-17）：https://www.anthropic.com/research/progress-on-flashprove
- Anthropic, "Progress on provable inference for large language models"（2026-11-02）：https://www.anthropic.com/research/provable-inference
- GitHub `anthropics/FlashProve` — FlashProve 2 / v0.20.0，Apache 2.0：https://github.com/anthropics/FlashProve
- OpenAI Codex issue #69123（用户投诉，2026-12-18）：https://github.com/openai/codex/issues/69123
- Poixe AI 价格与模型列表（2026-12-19 核对）：https://poixe.com/pricing 、https://api.poixe.com/v1/models
