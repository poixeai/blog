---
title: "OpenAI Voyager 与 GPT-Ada 解读：未公开模型从零写出 RISC-V 处理器核，现在能用的是 GPT-6.3 Astra"
pubDatetime: 2026-12-21T14:25:00Z
modDatetime: 2026-12-21T14:25:00Z
description: "OpenAI 于 2026 年 12 月 21 日推出 Voyager 计划，首个模型 GPT-Ada 不向公众开放：64 位乱序 RISC-V 核平均达参考核 5.0 倍吞吐、两天用安全 Rust 写出 37.5 万行 JS 引擎、GPU 账单从 1 亿美元压到 2800 万。哪些数字经得起核对、哪些只属 Voyager 候选模型，以及今天真正能调用的 GPT-6.3 Astra 在 Poixe 上的价格。"
tags: [openai, gpt-ada, voyager, gpt-6-3-astra, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/openai-voyager-gpt-ada-cover.jpg"
---

![OpenAI Voyager 发布图](../../../assets/images/blog/openai-voyager-gpt-ada-cover.jpg)

*OpenAI Voyager 发布页主图。图源：OpenAI。*

**2026 年 12 月 21 日**，OpenAI 推出 **Voyager**：一个只向少数公司和研究机构开放的计划，给的是还没公开发布的前沿模型。第一个进名单的模型叫 **GPT-Ada**（取名自 Ada Lovelace）。ChatGPT 订阅用户用不到，没有公开定价，也没有 API 文档。OpenAI 这次公开的是一长串工程结果——值得细看，因为里面的对比基线并不统一。

## Voyager 和 GPT-Ada 分别是什么

Voyager 延续 OpenAI 的「迭代部署」思路：先让合作方在真实问题上用上新能力，OpenAI 一边观察一边把部分能力下放到公开模型。OpenAI 说获批客户可以在 Codex、OpenAI API 和合作平台上使用 GPT-Ada。为了说明它能干什么，官方放出了自家用例和五家已试用伙伴的反馈：AMD、Epic Games、Shopify、Higgsfield、Diode Computers。

## OpenAI 公布的数字

| 测试内容 | GPT-Ada 的结果 | 基线与测法 |
|---|---|---|
| 按文字规格从零写 64 位乱序 RISC-V 处理器核（RV64GC） | 最高推理档位下，90% 的设计同时通过三项条件（所有留出负载都快过参考核、面积不超限、指令集执行正确），通过设计的估算吞吐平均是参考核的 **5.0 倍** | 同一套 OpenAI 内部评测里，GPT-6.3 Astra 是 2.1 倍，GPT-6.2 Astra 是 1.6 倍 |
| GDPx 芯片设计基准（SemiAnalysis） | **37.1** | Claude Fable 5.2 得 15.6，但 OpenAI 注明 Claude 用的是 Max reasoning 模式，GPT-Ada 与 GPT-6.3 Astra 用的是 Persistent 模式 |
| 为 Kimi K3.1-Pro 在 GB300 NVL72 与 MI355X 上优化 GPU kernel | Agent 写出的代码可把 **1 亿美元硬件账单压到最低 2800 万美元**（同等流量） | 由 SemiAnalysis 验证；具体降幅取决于目标生成速度 |
| jillclimb：100% 安全 Rust 写的 JavaScript 引擎 | 同时在跑约 70 个 Agent，两天累计 3,000 Agent 小时，**37.5 万行以上**非空代码与测试，工程师选定测试通过率 >98% | 工程师给引擎写的提示词只有 88 条、2,130 个词；仓库已开源：github.com/openai/jillclimb |
| 两周做两个游戏（CRITTERZ Island、Bite Size Town） | 约 600 个可破坏物体建模；美术通常要一周的单个角色资产，**4 小时**做完 | 用 Codex + GPT-Ada，Unreal Engine 5.9；两个游戏都是研究预览版 |

发布文里还有两个数字署的是「Voyager 候选模型」而不是 GPT-Ada 本人：马自达 CX-5 的模拟风阻降低 **9.3%**；在 824 道 ForecastBench 问题（取自模型知识截止之后的九轮）上，预测误差比预测市场和社区共识低 **14.5%**。这两个只能算 Voyager 计划口径，别当 GPT-Ada 的成绩。同一篇还提到，一组 GPT-Ada Agent 让 GPT-6.3 Astra 在 Codex 里的吞吐在延迟相当的情况下提升了 30% 以上。

![一个角色资产从概念图到带骨骼的 3D 模型的六个阶段](../../../assets/images/blog/openai-voyager-gpt-ada-2.jpg)

*OpenAI 游戏开发那篇里，一个角色从概念图一路做到带骨骼的 3D 模型；Bite Size Town 里约 600 个可破坏物体由 GPT-Ada 制作。图源：OpenAI。*

## 这些说法到哪里为止

上面几乎全部是 OpenAI 自己测自己的模型，例外只有 SemiAnalysis 核对的两项，以及 AMD、Epic Games、Shopify、Diode 的伙伴证词。RISC-V 和 jillclimb 的结果还没有第三方复现；除了安全摘要，官方没给这个模型的定价、开放时间或系统卡细节。安全方面：按 OpenAI 的 Preparedness Framework，GPT-Ada 的网络安全达到 **Critical** 门槛，生物、化学与 AI 自我改进达到 **High** 门槛——与 GPT-6.3 Astra 同一档。

发布当天还有一条更硬的新闻。Axios 报道，OpenAI 和 Anthropic 都在向潜在合作方兜售未公开前沿模型的付费访问权，部分谈判涉及九位数金额，一些公司觉得这种推销带有胁迫意味——担心对手花钱买到先手，自己不买就落了下风。OpenAI 对 Axios 回应称「让 AI 广泛可及的承诺没有变」，部分 Voyager 能力之后会下放到公开模型。至少现在，你能买到的能力上限仍然是 GPT-6.3 Astra。

## 今天真正能调的：Poixe 上的 GPT-6.3 Astra

GPT-Ada 不在任何公开模型表里，Poixe 也没有。GPT-6.3 Astra 在，且延续官方价结构、再打 8 折。以下是 **2026-12-21** 当天 `/v1/models` 与 `price_v2` 的快照（当天共 186 个模型 ID，最低 $5 起充）：

| Poixe 模型 ID | 官方价，输入 / 输出（每百万 Token） | 8 折后 | 缓存读取（每百万） |
|---|---|---|---|
| `gpt-6.3-astra` | $8 / $40 | **$6.40 / $32.00** | $0.32 |
| `gpt-6.2-astra` | $8 / $40 | $6.40 / $32.00 | $0.32 |
| `gpt-6-astra` | $10 / $50 | $8.00 / $40.00 | $0.80 |

上下文超过 272k Token 时官方价翻倍，Fast 模式是 2 倍。一个 OpenAI 兼容端点就能调：

```bash
curl -s https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"gpt-6.3-astra","messages":[{"role":"user","content":"用两句话解释乱序执行 CPU 核做了什么。"}]}'
```

如果哪天 GPT-Ada 或 Voyager 派生能力真的进公开 API，它会先出现在 `/v1/models` 列表里，再出现在公告里——盯那份列表就够了。

## 参考来源

- OpenAI — Introducing OpenAI Voyager（2026-12-21）：https://openai.com/index/voyager/
- OpenAI — The next generation of game development（2026-12-21）：https://openai.com/index/next-generation-game-development/
- OpenAI — jillclimb 仓库（Apache-2.0，Rust）：https://github.com/openai/jillclimb
- Axios — OpenAI, Anthropic float multi-million dollar deals for unreleased frontier AI（2026-12-21）：https://www.axios.com/2026/12/21/scoop-openai-anthropic-deals-unreleased-models
- The Next Web — OpenAI opens its unreleased GPT-Ada model to select partners via Voyager：https://thenextweb.com/news/openai-voyager-gpt-ada-unreleased-model-partners-axios
- Poixe AI — 2026-12-21 查询的模型列表与价格快照：https://api.poixe.com/v1/models 、https://backend.poixe.com/api/tool/price_v2 、https://poixe.com/pricing
- Poixe 文档 — 模型命名与 API 参考：https://docs.poixe.com/cn/api-reference/introduction/model-naming
