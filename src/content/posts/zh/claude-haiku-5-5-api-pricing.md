---
title: "Claude Haiku 5.5 API 价格：每百万 $0.10/$0.50，但 prompt 过 10 万 Token 就贵 5 倍（2026 年 12 月）"
pubDatetime: 2026-12-22T07:40:00Z
modDatetime: 2026-12-22T07:40:00Z
description: "Claude Haiku 5.5（claude-haiku-5-5）API 定价：prompt ≤10 万 Token 时输入 $0.10 / 输出 $0.50 每百万，比 Haiku 4.5 便宜 10 倍；但单次请求超过 10 万 Token（含缓存读取）整条请求按 $0.50/$2.50 计费，贵 5 倍。附完整价目表、新分词器多算约 30% Token 的坑、从 4.5 迁移会遇到的 400 报错，以及 Poixe AI 8 折后 $0.08/$0.40 的价格。"
tags: [claude, claude-haiku-5-5, api-pricing, anthropic, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-haiku-5-5-api-pricing-cover.jpg"
---

![Anthropic 官方 Claude Haiku 5.5 发布卡片](../../../assets/images/blog/claude-haiku-5-5-api-pricing-cover.jpg)

*Anthropic 官方 Claude Haiku 5.5 发布卡片（anthropic.com/claude-haiku-5-5）。*

搜「Claude Haiku 5.5 API 价格」的话，先说结论：prompt 不超过 10 万 Token 时，**输入 $0.10 / 输出 $0.50 每百万 Token**；单次请求一旦超过 10 万 Token，**整条请求**按 **$0.50 / $2.50** 计费，直接贵 5 倍。模型 ID 是 `claude-haiku-5-5`，2026 年 10 月 7 日上线，最早也要到 2027 年 10 月 7 日才退役。

这个 10 万的门槛就是 Haiku 5.5 定价的全部戏肉——它能让你的账单昨天还便宜 10 倍，今天突然贵 5 倍。

## Claude Haiku 5.5 官方价目表（2026-12-22 核对）

数字来自 Claude Haiku 5.5 模型页和 Claude Platform 价格页，2026-12-22 读取。

| 计费项 | prompt ≤ 10 万 Token | prompt > 10 万 Token |
|---|---|---|
| 输入 | **$0.10** | **$0.50** |
| 输出（含思考 Token） | **$0.50** | **$2.50** |
| 5 分钟缓存写入 | $0.125 | $0.625 |
| 1 小时缓存写入 | $0.20 | $1.00 |
| 缓存读取 | $0.01 | $0.05 |
| Batch API（5 折） | $0.05 / $0.25 | $0.25 / $1.25 |

横向比一下：Haiku 4.5 是 $1 / $5，Sonnet 5.6 是 $2 / $10，Opus 5.6 是 $4 / $20。短 prompt 下 Haiku 5.5 比 Haiku 4.5 **便宜 10 倍**；Anthropic 官方口径是「平均运行成本低约 75%」，因为真实业务里总有请求会飘过 10 万那条线。

## 10 万 Token 的坑：文档里两句话

比价目表更要紧的是这两条：

- **门槛算的是这条请求里的所有输入 Token**，连缓存读取和缓存写入都算进去；判断按「单次请求」而不是按整个会话。哪怕你的 prompt 大部分命中了缓存，只要总长过线，整条请求也按高价结算；已经结过账的历史请求不受影响。
- **过线后整条请求贵 5 倍**，不是超出的那部分贵。10.1 万 Token 的请求比 9.9 万的贵 5 倍，虽然只长了 2%。

所以「用 Haiku 跑长上下文」是个陷阱。它有 100 万 Token 的窗口，但经济区间只有前 10 万（大约 7.5 万英文单词）——分类、抽取、路由、摘要很舒服，整仓库的 agent 长会话就有点勉强了。

## 第二笔隐性成本：新分词器多算约 30% Token

模型页写得很明白：Haiku 5.5 用的是 Claude 4.7 及之后那套新分词器，**同样的文本，算出来的 Token 数比 Haiku 4.5 多约 30%**。这一刀会吃掉一部分「便宜 10 倍」的宣传。同样的文本、同样的输出长度：

| | 计费 Token | 官方价（prompt ≤10 万） | Poixe 8 折后 |
|---|---|---|---|
| Haiku 4.5，100 万文本 Token 输入 / 20 万输出 | 1.0M / 0.2M | $2.00 | $1.60 |
| Haiku 5.5，同样的文本 | 约 1.3M / 0.26M | **$0.26** | **$0.21** |

同样内容还是便宜约 7.7 倍，但不是 10 倍。给团队承诺省钱比例之前，拿真实样本重新分一次 Token。

## Poixe AI 上的价格

Poixe AI 所有上架模型按厂商官方美元价 **× 0.8** 扣费（`level_config` 里的 `2000: 0.8`），$5 起充。2026-12-22 查 `GET https://api.poixe.com/v1/models`，`claude-haiku-5-5` 在列表里，价格表配置是 `input: 0.1, cache: 0.01, output: 0.5`：

| Poixe 模型 ID | 官方价（入 / 出） | Poixe 8 折 | 缓存读取 |
|---|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.50 | **$0.08 / $0.40** | $0.008 |
| `claude-haiku-4-5` | $1 / $5 | $0.80 / $4.00 | $0.08 |
| `claude-sonnet-5-6` | $2 / $10 | $1.60 / $8.00 | $0.16 |
| `claude-opus-5-6` | $4 / $20 | $3.20 / $16.00 | $0.16 |

有一点建议自己核对账单：Poixe 价格表里 `claude-haiku-5-5` **只有一档**输入/输出价（也就是 ≤10 万那档），没有单独的长 prompt 行。上游厂商是按 prompt 长度分档计费的，所以经中转超过 10 万 Token 的请求到底按 $0.08/$0.40 还是按高档结算，最好拿一张真实账单确认后再把长上下文流水线搭上去。

![Claude Platform 文档里 Claude Haiku 5.5 模型页：模型 ID、100 万上下文和 $0.10/$0.50 起价](../../../assets/images/blog/claude-haiku-5-5-api-pricing-2.png)

*Claude Platform 文档的 Claude Haiku 5.5 模型页，2026-12-22 截取：`claude-haiku-5-5`、100 万上下文、最大输出 128K、「From $0.10」输入价。*

## 这个价钱买到什么

官方发布页的跑分：GDPval-AA v2.1 得 **1620**（Haiku 4.5 是 735，GPT-6 Luna 1437，Sonnet 5.5 1840）；OSWorld 2.1 电脑操作 **72.4%** 对 15.7%；Humanity's Last Exam 无工具 45.9% 对 10.2%；Terminal-Bench 4.0 是 39.2% 对 0.0%。规格：100 万 Token 上下文、最大输出 128K（Batch API 配合 `output-300k-2026-03-24` beta 头可到 30 万）、自适应思考配 `effort` 参数（默认 `medium`）、知识截止 2026 年 6 月。

## 从 Haiku 4.5 迁移：会收到 400 的地方

Anthropic 更新日志说得很直接：给 Haiku 4.5 写的代码可能会挂。在 Haiku 5.5 上以下写法会返回 **400**：

- 手动 extended thinking（`budget_tokens`）——现在是自适应思考，用 `effort` 控制深度
- 采样参数 `temperature`、`top_p`、`top_k`——别传
- assistant 消息 prefill
- 工具 `computer_20250124`——Claude API 和 Google Cloud 换成 `computer_toolset_20260801`，Amazon Bedrock 用 `computer_20251124`

另外两个细节：最小可缓存 prompt 是 **512 Token**（一般模型是 4096）；用 `inference_geo` 指定只在美国推理，所有 Token 类别加 **1.1 倍**，连超过 10 万的高档价也一起加。思考块只有在产出它的账号（或关联账号）里才能用。

## 在 Claude Code 里用 Haiku 5.5（以及什么时候别用）

Haiku 5.5 在 Claude Code 里可选。走 Poixe 时 Anthropic 兼容入口**不带 `/v1`**：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model claude-haiku-5-5
```

把它当子 agent 和杂活模型用：摘要、压缩、分类、路由、小改。Claude Code 的长会话很快就会冲过 10 万 Token，一过线这条请求就贵 5 倍——主循环还是交给 Sonnet 5.6 或 Opus 5.6。

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-haiku-5-5","messages":[{"role":"user","content":"把这条工单分类：银行卡被拒"}]}'
```

## 参考来源

- [Anthropic 发布公告：Introducing Claude Haiku 5.5](https://www.anthropic.com/claude-haiku-5-5)
- [Claude Haiku 5.5 更新日志（价格、破坏性变更）](https://claude.com/changelog/claude-haiku-5-5)
- [Claude Haiku 5.5 模型页：模型 ID、规格、分档价格、分词器说明](https://platform.claude.com/docs/en/models/haiku-5-5/overview)
- [Claude Platform 定价页：模型价、长上下文分档、Batch 与缓存](https://platform.claude.com/docs/en/about-claude/pricing)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 `https://backend.poixe.com/api/tool/price_v2`（均为 2026-12-22 查询）、[Poixe 定价](https://poixe.com/pricing)
