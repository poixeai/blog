---
title: "Decision model API 怎么用：OpenRouter 上 47 个只输出概率的模型，Jev 每百万 $0.021（2026）"
pubDatetime: 2026-12-27T23:15:00Z
modDatetime: 2026-12-27T23:15:00Z
description: "Decision model API 不发散文，只回标签和校准过的概率，输出 token 计费为 0。OpenRouter 决策模型标签页显示 47 个模型，输入低至 $0.004/百万；TypeSafe 的 Jev 1.16 卖 $0.021/百万（五折标）；Google 的 gemini-decision-2 是 $0.10/百万。端点、请求格式、免费的那几个，以及 Poixe 这边实测有没有。"
tags: [decision-model, api-gateway, openrouter, gemini, api-pricing]
draft: false
ogImage: "../../../assets/images/blog/decision-model-api-openrouter-cover.png"
---

![OpenRouter 模型目录切到 Decisions 分类：47 个模型，Jev 1.16 每百万输入 $0.021，SubQ Snap 1.3 $0.02，LangChain raven-1 免费，Levanto Sage2 是唯一按 $1/百万收输出费的](../../../assets/images/blog/decision-model-api-openrouter-cover.png)

*截图：openrouter.ai/models?output_modalities=decisions，2026-12-28。*

你付钱给大模型，很多最后花在了解析上：问一句"这条工单是账单问题还是技术问题"，模型写一段客客气气的话，你的代码再拿正则去抠。Decision model API 把这一步删掉了——你发状态和带类型的问题，拿回标签和校准过的概率，**输出 token 是 0**，所以输出计费真的是 $0。

现在有两个地方能这么调：Google 的 Decisions API（`gemini-decision-1` / `gemini-decision-2`），以及 OpenRouter 的 Decisions API——它把 20 家厂商的 47 个决策模型摆在同一个端点上。下面写清价格、请求长什么样，以及 Poixe 这种中转实测支不支持（2026-12-28 测的）。

## 决策模型到底返回什么

它不返回文本，每个问题给你一个带类型的答案：

| 题型 | 问什么 | 返回什么 |
|---|---|---|
| `noul`（是非） | 这个条件成不成立 | 0 到 1 的概率，加 confidence |
| `choice` | 固定选项里选哪个 | 选中项、各选项概率、confidence |
| `score` | 按有序评分档打分 | 期望分、各档概率、confidence |
| `box`（仅 Jev） | 物体在图里什么位置 | 四条边占宽/高的比例，加 confidence |

没有推理过程，也没有解释。Google 文档的说法很直白：生成模型产出的是给人读的文字，而代码要做分支判断时，先生成再解析既慢又脆弱。

## 价格，逐个列

OpenRouter 模型目录现在显示 **Decisions 47**（站点自己的计数），输入价格从 **$0.004 到 $0.24 / 百万 token**。用 `output_modalities=decisions` 过滤模型 API，2026-12-28 返回 **56 条**——42 个不同模型、9 个 `~` 别名，加上 `:free` 同款。摘一段价格阶梯：

| 模型 | 输入 / 百万 | 输出 / 百万 | 上下文 |
|---|---|---|---|
| `celeris/celeris-1.1-decision` | $0.004 | $0 | 131K |
| `perplexity/pplx-decider-v1.2` | $0.02 | $0 | 262K |
| `liquid/d1.3` | $0.02 | $0 | 65K |
| `typesafe/jev-1.16` | **$0.021**（带五折标） | $0 | 262K |
| `nvidia/nemotron-3.5-decision-8b` | $0.042 | $0 | 131K |
| `upstage/solar-decide` | $0.05 | $0 | 524K |
| `google/gemini-decision-2` | $0.10 | $0 | 262K |
| `openai/gpt-6-luna-decisions` | $0.10 | $0 | 1.05M |
| `cloudflare/clef-2` | $0.24 | $0 | 65K |
| `levanto/sage2` | $0.10 | **$1.00** | 32K |

除 Levanto 的 Sage2 外，其余输出全按 $0 计费。Google 那边，[gemini-decision-2 和 gemini-decision-1](https://aistudio.google.com/docs/models/gemini-decision-2) 都标 **$0.10 / 百万输入**，免费层免费（但免费层的内容可能被用于改进产品），输入上限 262,144 token，一次请求最多 1,000 个问题。

**免费的那几个**（2026-12-28 目录里输入价为 0）：`langchain/raven-1:free`（500 万上下文）、`perplexity/pplx-decider-flash-v1.3:free`、`perplexity/pplx-decider-v1.3:free`、`antdigital/lingdt-decision-fast-1.0:free`、`parallel/decisions-fast`、`respan/span-01-lite`。算上别名一共 9 条零价记录，去掉重复是 6 个免费模型。

## 两个端点，以及为什么你的聊天客户端调不通

**Google** 只在 `v1beta` 上走自己的客户端调用：`client.decisions.create(model="gemini-decision-2", input=..., questions={...})`。文档写得很清楚：通用 Gemini 文本模型不支持这条路由，问题只能写文字，且没有上下文缓存、没有 Batch API、没有 Flex、也没有 Priority。安全拦截返回 HTTP 400，`code` 是 `safety`、`image_safety` 这类值。

**OpenRouter** 就是普通 HTTP：

```bash
curl https://openrouter.ai/api/v1/decisions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $OPENROUTER_API_KEY" \
  -d '{
    "model": "typesafe/jev-1.16",
    "state": "Customer: my invoice was charged twice.",
    "questions": {
      "is_billing": {"type": "noul", "instructions": "Is this a billing issue?"},
      "queue": {"type": "choice", "instructions": "Which queue?",
                "criteria": {"billing": "Payments", "technical": "Product bugs"}}
    }
  }'
```

请求体三个字段：`model`、`state`（字符串、对象或数组）、`questions`（至少一问）。同一个 key 也能打到 `/api/v1/systemone`，那是给 TypeSafe SDK 改 base URL 用的。它**不是** chat completion：这些模型不会出现在 OpenAI 风格 `chat/completions` 客户端找模型的地方，Jev 的文档直接写了"不是聊天模型的平替"——它替换的是"提问再解析"这一步，不是对话本身。

## 一千条要花多少钱

假设把 1,000 条客服工单分类，每条 400 输入 token（共 40 万输入，无输出计费）：

| 路线 | 算法 | 1,000 条成本 |
|---|---|---|
| `celeris/celeris-1.1-decision` | 0.4M × $0.004 | $0.0016 |
| `typesafe/jev-1.16` | 0.4M × $0.021（另加 5.5% 刷卡费） | $0.0084（约 $0.0089） |
| `gemini-decision-2` 付费层 | 0.4M × $0.10 | $0.04（免费层 $0） |
| 聊天模型，如 Poixe 8.0 折的 `gpt-6-luna`（$0.08/$0.40） | 0.4M 输入 + 20K 输出 | $0.04 |

这个量级上决策模型比便宜聊天模型还省 4–5 倍，而且拿回来的是概率不是一句话。一次请求里问 50 个问题，Google 的共享输入只计一次费——但每个问题自己的 instructions 和 criteria 都要算 token，评分档写得长就贵。

![OpenRouter 上的 TypeSafe: Jev 1.16：每百万输入 $0.021、输出 $0，50% off 标，262K 上下文，2026-12-16 发布](../../../assets/images/blog/decision-model-api-openrouter-2.png)

*2026-12-28 的 Jev 1.16 模型页。价格里的五折标才是关键——1.13 和 1.14 仍标 $0.042/百万。*

## Poixe 这边实测：一个都没有

2026-12-28 07:11 CST 打实时网关：

- `GET /v1/models` 返回 **188 个 ID**，其中没有任何决策模型——没有 `gemini-decision-*`，没有 `typesafe/*`，也没有 `*-decisions`。
- `POST /v1/decisions` → **404 page not found**。
- 把 `typesafe/jev-1.16`、`gemini-decision-1`、`gemini-decision-2` 发到 `POST /v1/chat/completions` → **400 "The model you requested is unknown"**。

所以决策模型只能找 OpenRouter 或 Google 直连买，Poixe 目前不提供。如果你主力用 Poixe，还能用普通方式拿结构化结果——聊天模型加 `response_format` 的 JSON schema——但要按输出 token 付费，也拿不到校准概率字段。Poixe 上在售的聊天模型价格看 [poixe.com/pricing](https://poixe.com/pricing)，$5 起充，牌价一律 8.0 折。

## 换过去之前要知道的坑

1. **`box` 题型是 Jev 专属。** TypeSafe 文档写 Jev 1.13 会拿 400 拒掉 `box`，至少要 `typesafe/jev-1.14` 以后；这种图像题型也只有它有文档。
2. **长上下文模式按 TypeSafe 自己的说法更慢、更不准。** 文本超过约 32KB，或者带图，都会走这个模式。
3. **不同模型的概率不一样。** 文档提醒阈值要按模型重新校准——A 模型 0.8 的阈值，换 B 模型不是同一套策略。
4. **Google Decision 2 有个批次打包的细节：** 多问题请求里增删兄弟问题，数字会有轻微漂移。模型看不到问题的 key，所以问题要完整写在 `instructions` 里。
5. **促销价要盯。** Jev 1.16 标 $0.021 带五折标，旧版本标 $0.042。折扣到期，每条成本一夜翻倍——看模型页，别信上个月的博客。
6. **OpenRouter 的刷卡费是另一笔。** 目录里模型价不加价，但刷卡充值另收 5.5%，所以上面 Jev 那行不是正好 $0.0084。

## 参考来源

- OpenRouter，Models 目录 Decisions 分类（2026-12-28 读）：https://openrouter.ai/models?output_modalities=decisions
- OpenRouter，Jev 文档与 Decisions API 字段（2026-12-28 读）：https://openrouter.ai/docs/guides/community/jev
- OpenRouter，TypeSafe: Jev 1.16 模型页——输入 $0.021/百万、输出 $0、262K 上下文、2026-12-16 发布（2026-12-28 读）：https://openrouter.ai/typesafe/jev-1.16
- OpenRouter 模型 API，output_modalities=decisions——2026-12-28 拉取 56 条：https://openrouter.ai/api/v1/models?output_modalities=decisions
- Google AI Studio，Decisions API（v1beta、0 输出 token、题型与限制）：https://aistudio.google.com/docs/decisions
- Google AI Studio，Gemini Decision 2 模型页与定价——$0.10/百万输入、262,144 输入、单次最多 1,000 问（2026-12-28 读）：https://aistudio.google.com/docs/models/gemini-decision-2
- Poixe AI 实时模型列表（188 个 ID，2026-12-28）与价格表：https://api.poixe.com/v1/models · https://poixe.com/pricing
