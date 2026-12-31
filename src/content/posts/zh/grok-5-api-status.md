---
title: "Grok 5 API 还没上线：Musk 只放了邀请 beta，能调的最新 ID 还是 grok-4.7（12 月 31 日实测 + 8 折价表）"
pubDatetime: 2026-12-31T03:10:00Z
modDatetime: 2026-12-31T03:10:00Z
description: "北京时间 12 月 31 日 09:01，Musk 在 X 上说 Grok 5 beta 已开放给「少数用户」。但 xAI 开发者文档里排第一的还是 grok-4.7，12 月 release note 只有一条 429 限速说明，Poixe 的 /v1/models 里 17 个 grok ID 也没有 grok-5。这篇把今天真能调的 Grok 价格、坑和自查命令列清楚。"
tags: [grok, xai, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/grok-5-api-status-cover.png"
---

![Poixe AI 定价页 Grok 标签：17 行模型全部 8.0 折，最后一行 grok-4.7 输入 $2.00 → $1.60、输出 $6.00 → $4.80 / 1M tokens](../../../assets/images/blog/grok-5-api-status-cover.png)

*2026 年 12 月 31 日查的 Poixe AI 定价页 Grok 标签。17 行；`grok-4.7` 排最后，前面有 5 个旧 ID 带粉色 `free` 徽章。*

「Grok 5」今天在刷屏，但网上那些「Grok 5 API 怎么接入」的文章基本靠猜。12 月 31 日能核实的事实只有两条：Musk 说有一个小范围 beta，开发者 API 一点没动。

## Musk 到底说了什么

北京时间 12 月 31 日 09:01（美东 12 月 30 日晚 8:01），Musk 在 X 上发帖：

> "The new Grok model is now exceeding all publicly released frontier models on some real-world Tesla/SpaceX engineering benchmarks and keeps getting better. Makes sense to call it Grok 5. We have opened up usage of Grok 5 beta to a select number of users for feedback on what rough edges still need to be addressed."

我们 12 月 31 日 11:00 查这条帖子：29,488 赞、2,278 转发、约 153 万浏览。

帖子里**没有**的东西：benchmark 名字、任何分数、对比了哪些公开模型、价格、上下文长度、API 上线日期、申请入口，以及「select number of users」到底指谁。跑分是 Tesla/SpaceX 内部工程任务，外部没法复现，目前只有 Musk 本人的说法。

## 为什么名字从 4.8 跳到了 5

12 月 24 日 Musk 还写着「决定用 1.8T looped 模型做 Grok 4.8」；12 月 29 日据媒体转述，他说 4.8 beta 只在 SpaceX、Tesla 和可信合作伙伴内部测试。三天后同一个项目改叫 Grok 5。Teslanorth 和 Crypto Briefing 都指出，xAI 没说 Grok 5 就是 4.8 改名，还是另一个 checkpoint。

如果你在按发布日排期，这点很关键：改名不是发布。

## 12 月 31 日 API 实际在卖什么

| 12 月 31 日实测 | 结果 |
|---|---|
| `docs.grok.com/developers/models.md` 价格表第一行 | `grok-4.7`（<200k prompt），500k 上下文，$2.00 输入 / $0.50 缓存 / $6.00 输出 |
| 这份 markdown 里 `grok-5` 出现次数 | 0 |
| release notes 最新一条 | 12 月：「Ramp limits」，突然放量会返回 429 和 `slow_down` |
| Poixe `/v1/models` | 共 188 个 ID，grok 17 个，最新 `grok-4.7`，没有 `grok-5` |

文档里对写代码和聊天的推荐仍然是 Grok 4.7。API 这边什么都还没变。

![xAI 文档 Models 页的 Grok 4.7 主卡片：500k 上下文、输入 $2.00、输出 $6.00 / 1M tokens](../../../assets/images/blog/grok-5-api-status-2.png)

*2026 年 12 月 31 日的 `docs.grok.com/developers/models`：主推卡片还是 Grok 4.7，左侧栏标着 Latest，没有 Grok 5 的卡片。*

## Grok API 价格：官方 vs Poixe

每百万 token，短上下文档。Poixe 每行标的是 **8.0 折**，右列就是官方价 × 0.8。

| 模型 | 上下文 | 官方（输入 / 缓存 / 输出） | Poixe 8.0 折 |
|---|---|---|---|
| `grok-4.7` | 500k | $2.00 / $0.50 / $6.00 | $1.60 / $0.40 / $4.80 |
| `grok-4.6` | 500k | $2.00 / $0.50 / $6.00 | $1.60 / $0.40 / $4.80 |
| `grok-4.5` | 500k | $2.00 / $0.30 / $6.00 | $1.60 / $0.24 / $4.80 |
| `grok-4.3` | 1M | $1.25 / $0.20 / $2.50 | $1.00 / $0.16 / $2.00 |

长 prompt 在 xAI 官方那边是另一套算法：请求一旦碰到阈值（4.7 是 200k token），**整条请求的所有 token** 都按高价档计费——`grok-4.7` 是 $4.00 / $1.00 / $12.00，`grok-4.3` 是 $2.50 / $0.40 / $5.00。Poixe 价目表每个模型只列一行，所以长上下文请求建议先自己跑一条看账单，再决定要不要按 8 折做预算。

## 想先免费试两句

同一个定价页上，`grok-3`、`grok-3-beta`、`grok-3-mini`、`grok-3-mini-beta`、`grok-4` 都挂着 `free` 徽章。只是验证 prompt 格式的话，先用免费 ID 跑，确定要用再切 `grok-4.7`。

## 文档写了但没人提的三个坑

1. **`logprobs` 会被静默忽略。** 模型页写明 `grok-4.20` 及之后的模型不支持 `logprobs` 和 `top_logprobs`，传了也直接丢掉。如果你的评测脚本要读 token 概率，Grok 4.x 不合适。
2. **加密推理总在返回。** Responses API 上，Grok 推理模型即使 `include` 没列 `reasoning.encrypted_content` 也会返回该字段，存 response 时要算进去。
3. **Ramp limit 长得像额度用完。** 12 月 release note 说用量突然飙升会返回 `429` + `slow_down`。这是限速不是欠费，退避重试即可。

## 自己查 Grok 5 有没有上线

两条命令，一分钟的事，比任何「Grok 5 已发布」的帖子都靠谱：

```bash
curl -s https://docs.grok.com/developers/models.md | head -12
curl -s https://api.poixe.com/v1/models | grep -o '"id":"[^"]*grok[^"]*"' | sort
```

真上线时，价格表第一行会多出 Grok 5，`/v1/models` 会多一个新 ID。在那之前，通过 Poixe 调 `grok-4.7` 和直连 xAI 发的是同一条请求，将来只需改一个 `model` 字段：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"grok-4.7","messages":[{"role":"user","content":"hello"}]}'
```

OpenAI 兼容接口 base 是 `https://api.poixe.com/v1`（Anthropic Messages 用 `https://api.poixe.com`，不带 `/v1`），最低 $5 起充，价目表上的模型全部 8.0 折。今天的 Grok 5 只是一个名字加一份邀请名单；真开放时会是一行 `model` 的改动。

## 参考来源

- [@elonmusk 在 X，2026-12-31 01:01 UTC：「Makes sense to call it Grok 5…」](https://x.com/elonmusk/status/2138440381725319215)（正文与互动数经 fxtwitter API 核实，2026-12-31）
- [xAI 开发者文档：Models and pricing（markdown 原文，2026-12-31 查）](https://docs.grok.com/developers/models.md)
- [xAI 开发者文档：Release notes（2026-12-31 查）](https://docs.grok.com/developers/release-notes.md)
- [@elonmusk 在 X，2026-12-24：「We decided to go with the 1.8T looped model for Grok 4.8…」](https://x.com/elonmusk/status/2136222634945790377)
- [Teslanorth：Grok 5 Beta Is Here, but Only a Few People Can Try It（2026-12-30）](https://teslanorth.com/2026/12/30/grok-5-beta-select-users-musk)
- [Crypto Briefing：Musk says Grok 5 beta beats public frontier models on some benchmarks](https://cryptobriefing.com/musk-grok-5-beta-select-users)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [定价页](https://poixe.com/pricing)（均为 2026-12-31 查）
