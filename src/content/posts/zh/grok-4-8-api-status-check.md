---
title: "Grok 4.8 API 还没上线：12 月 29 日文档仍只列 grok-4.7，附三种自查方法"
pubDatetime: 2026-12-29T14:15:00Z
modDatetime: 2026-12-29T14:15:00Z
description: "马斯克说要「圣诞后尽快」放 Grok 4.8 beta。12 月 29 日再查：xAI 开发者文档最新模型还是 grok-4.7（50 万上下文，$2/$6 每百万 token），最新发布说明只讲 429 ramp limit，Poixe AI 的 /v1/models 里 17 个 grok ID 也没有 grok-4.8。以及怎么自己查文档和模型列表。"
tags: [grok, xai, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/grok-4-8-api-status-check-cover.png"
---

![Grok 开发者文档 Models 页：Grok 4.7 是旗舰模型，50 万上下文，输入 $2.00 / 输出 $6.00 每百万 token](../../../assets/images/blog/grok-4-8-api-status-check-cover.png)

*2026 年 12 月 29 日的 Grok API 文档 Models 页：第一行是 grok-4.7，50 万上下文，输入 $2.00 / 输出 $6.00 每百万 token。没有 grok-4.8 的卡片，也没有 4.8 的价格。*

12 月 24 日，马斯克在 X 上说 1.8T 循环架构的 Grok 4.8 会「在圣诞后尽快放出至少一个 beta」。今天 12 月 29 日，圣诞节过了五天，开发者文档一动没动。

我们在 **2026 年 12 月 29 日**直接查了两个页面：

| 查了什么 | 结果 |
|---|---|
| Models 页最新的模型 | `grok-4.7`（侧栏标 Latest） |
| grok-4.7 上下文 | 500K token |
| grok-4.7 价格（prompt < 200K） | 输入 $2.00 / 缓存 $0.50 / 输出 $6.00 每百万 token |
| grok-4.7 价格（prompt ≥ 200K） | $4.00 / $1.00 / $12.00 |
| 有没有提到 `grok-4.8` 或 `grok-4.9` | 没有 |
| 最新发布说明 | 12 月条目只有「Ramp limits」（429 + `slow_down`） |
| Poixe AI `/v1/models`（12-29） | 17 个 grok ID，最新 `grok-4.7`，没有 `grok-4.8` |

## 这周文档里到底写了什么

12 月唯一的发布说明不是发模型，是限流：某个模型的用量突然飙升时会返回 `429`，错误码 `slow_down`。对写重试逻辑的人有用，但和 Grok 4.8 无关。

再往上的条目也一样平静：`grok-build-0.1` 11 月 19 日停服；`grok-imagine-image-quality` 和 `grok-imagine-image-pro` 现在都路由到 `grok-imagine-image-2.0-low`；10 月是 Grok Voice 3.0 取代 2.0，`grok-voice-latest` 跟着指过去。承诺 beta 五天后，发布日志就是这么安静。

## 上线前自己查的三招

1. **把 Models 页当 markdown 读**。文档给 LLM 爬虫留了 `.md` 版本，不用开浏览器就能比价：
   ```bash
   curl -s https://docs.grok.com/developers/models.md | head -20
   curl -s https://docs.grok.com/developers/release-notes.md | head -20
   ```
   如果 Grok 4.8 的卡片存在，它会出现在 Text API Pricing 表的第一行。
2. **grep 你的网关模型列表**。Poixe AI 上：
   ```bash
   curl -s https://api.poixe.com/v1/models | grep -o '"id":"[^"]*grok[^"]*"' | sort
   ```
   12 月 29 日返回 17 个 ID：`grok-4.7`、`grok-4.6`、`grok-4.5`、`grok-4.3`、`grok-4`、`grok-4-latest`、带日期的 `grok-4-0709`，以及旧的 `grok-3` 系列。没有 `grok-4.8`。
3. **盯别名，别盯传言**。文档写明了别名规则：`<modelname>` 和 `<modelname>-latest` 跟最新稳定版走，`<modelname>-<date>` 钉死某个版本。将来 4.8 真要上线，大概率是新增一个明确 ID，而不是悄悄替换——看到 ID 后钉带日期的那个。

## 现在不要拿「Grok 4.8」做什么

上下文、价格、限流档位、上线日期，一个都没有公开。目前有据可查的只有马斯克 12 月 24 日说的 1.8T 循环架构，以及围绕它的一批 Artificial Analysis 跑分。今天任何「Grok 4.8 API 价格」都是推的，不是报的。反过来也不代表 4.8 取消或无限期推迟：beta 可以先发给测试者，消费端 App 可以比 API 早上。

## 今天能安全落地的选择

现在就要用 Grok，按文档最新的就是 `grok-4.7`。在 Poixe AI 上按平台 **8.0 折**：输入 $1.60 / 缓存输入 $0.40 / 输出 $4.80 每百万 token，长上下文（200K+）为 $3.20 / $0.80 / $9.60。Base URL `https://api.poixe.com/v1`（OpenAI 兼容），最低充值 $5。

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"grok-4.7","messages":[{"role":"user","content":"hi"}]}'
```

等 4.8 出现在 `/v1/models`，切换就是改一行 `model` 字段。在那之前，以文档为准，而文档写的还是 4.7。

## 参考来源

- [Grok 开发者文档：Models（2026-12-29 查询）](https://docs.grok.com/developers/models)及其 [markdown 版](https://docs.grok.com/developers/models.md)
- [Grok 开发者文档：Release notes（2026-12-29 查询）](https://docs.grok.com/developers/release-notes)
- [@elonmusk 在 X，2026-12-24：「We decided to go with the 1.8T looped model for Grok 4.8…」](https://x.com/elonmusk/status/2136222634945790377)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)（2026-12-29 查询，17 个 grok ID）
- [Poixe AI 定价](https://poixe.com/pricing)
