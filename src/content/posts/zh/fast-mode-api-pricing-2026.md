---
title: "Fast mode API 价格 2026：Claude Opus 5.5 与 GPT-6.3 Astra 的 2 倍价、缓存坑和 8 折实价"
pubDatetime: 2026-12-22T00:17:00Z
modDatetime: 2026-12-22T00:17:00Z
description: "Fast mode 是同一个模型跑更快的推理：输出速度最多 2.5 倍，价格是标准价的 2 倍——Claude Opus 5.5/5.6 与 Fable 5.2 是 $8/$40 和 $16/$80，GPT-6.3 Astra 是 $16/$80（每百万 Token）。这里有一手价表、Poixe AI 8 折实价、fast 与标准分开的提示缓存陷阱、中转网关下 /fast 悄悄不可用的原因，以及什么时候才值得付双倍。"
tags: [fast-mode, api-pricing, claude-opus-5-5, gpt-6-3-astra, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/fast-mode-api-pricing-2026-cover.png"
---

![OpenAI 定价页把 Speed 切到 Fast：gpt-6.3-astra $16.00/$80.00，gpt-6.2-sol $4.00/$20.00（每百万 Token）](../../../assets/images/blog/fast-mode-api-pricing-2026-cover.png)

*OpenAI 定价页，Speed = Fast、短上下文，2026-12-22 截取。*

如果你在搜「fast mode API 价格」，结论很简单：fast mode 是同一个模型跑更快的推理，价格是标准价的 **2 倍**，换来的输出速度最高 **2.5 倍**。Claude 这边 Opus 5.6 / Opus 5.5 是 `$8/$40` 每百万 Token，Fable 5.2 与 Mythos 5.2 是 `$16/$80`；OpenAI 这边是 `service_tier: "fast"`，GPT-6.3 Astra 短上下文 `$16/$80`。价格本身好记，坑都在计费细节里。下面所有数字来自 `platform.claude.com`、`code.claude.com` 和 `developers.openai.com`（2026-12-22 截取），以及同一天的 Poixe AI 价表。

## fast mode 到底是什么

两家的名字不同，本质一样：权重不变，只是推理配置把吞吐优先。

- **Anthropic：** Messages API 请求里加 `speed: "fast"`（Managed Agents 是 `{"id": "claude-opus-5-5", "speed": "fast"}`）。文档明确说收益在**输出 Token/秒，而不是首 Token 延迟（TTFT）**，流式输出时最明显。Claude Code 里用 `/fast` 切换，或在设置里写 `"fastMode": true`，或非交互模式 `claude -p "..." --model claude-opus-5-5 --settings '{"fastMode": true}'`。
- **OpenAI：** Responses 或 Chat Completions 请求里加 `service_tier: "fast"`（Priority processing 于 2026-07-30 改名 Fast mode，支持的模型上 `priority` 等效）。也可以把项目默认档位设成 Fast。响应里的 `service_tier` 字段会告诉你这条请求实际走的是哪一档。

![Claude Code 文档「Speed up responses with fast mode」：/fast 开关与 Opus 5.6 的可用性说明](../../../assets/images/blog/fast-mode-api-pricing-2026-2.png)

*Claude Code 文档，2026-12-22 截取：在 Anthropic API 上，Opus 5.6 的 fast mode 尚未正式可用。*

## 官方价表（每百万 Token，输入 / 输出）

| 模型 | 标准价 | Fast 价 | 什么条件下能用 |
|---|---|---|---|
| Claude Opus 5.6 | $4 / $20 | **$8 / $40** | Claude API 未 GA，仅 Google Cloud |
| Claude Opus 5.5 | $4 / $20 | **$8 / $40** | Claude API、Claude Code、Google Cloud |
| Claude Fable 5.2 | $8 / $40 | **$16 / $80** | Claude API、Google Cloud |
| Claude Mythos 5.2 | $8 / $40 | **$16 / $80** | Claude API、Google Cloud |
| Claude Opus 5 | $5 / $25 | **$10 / $50** | 研究预览，需 beta 头 `fast-mode-2026-02-01` |
| GPT-6.3 Astra（短上下文） | $8 / $40 | **$16 / $80** | `service_tier: fast` |
| GPT-6.3 Astra（>272K 上下文） | $16 / $60 | **$32 / $120** | 超 272K 后整个请求都按 Long 价 |
| GPT-6.2 Sol（短上下文） | $2 / $10 | **$4 / $20** | `service_tier: fast` |
| GPT-5.6 Sol | $5 / $30 | **$10 / $60** | `service_tier: fast` |

Anthropic 说 fast mode 在**整个上下文窗口（包括超过 200K 输入的请求）按固定倍数计价**，提示缓存倍率和数据驻留倍率在 fast 价上继续叠加。OpenAI 在 fast 模式下仍有缓存折扣（GPT-6.3 Astra fast 缓存输入 $0.80/百万），而 Batch 是反方向：半价，但只有标准速度。

## 算账：每月 1000 万输入 + 200 万输出

| 用量 | 标准价 | Fast 价 | 多付 |
|---|---|---|---|
| Claude Opus 5.5 | $80 | $160 | +$80 |
| Claude Fable 5.2 | $160 | $320 | +$160 |
| GPT-6.3 Astra | $160 | $320 | +$160 |
| GPT-6.3 Astra 走 Poixe AI（8 折） | $128 | $256 | +$128 |

单次 100 万输入 / 20 万输出的 GPT-6.3 Astra 请求，标准价 $16，fast 要 $32。只有「人在等」的时候这笔溢价才划算：交互式调试、赶截止时间、实时流式界面。

## Poixe AI 上的价格（8 折）

Poixe 截至 2026-12-22 列出 186 个模型，按官方价 80% 计费，$5 起充。它的价表有个可利用的细节：GPT 系列直接单列了 **Fast（×2.00）** 条件和长上下文档。

| Poixe 上的模型 | 标准价 | Fast 价 | Fast，>272K 上下文 |
|---|---|---|---|
| `gpt-6.3-astra` | $6.40 / $32.00 | **$12.80 / $64.00** | $25.60 / $96.00 |
| `gpt-6.2-sol` | $1.60 / $8.00 | **$3.20 / $16.00** | $6.40 / $24.00 |
| `claude-opus-5-5` | $3.20 / $16.00 | 未单列 | — |
| `claude-fable-5-2` | $6.40 / $32.00 | 未单列 | — |

`claude-opus-5-6` 到 2026-12-22 还没进 `/v1/models`，Claude 各行的计费条件里也只有标准价——想在中转上跑 Claude fast，先自己测一下 `speed` 参数是否透传，再做预算。

## 坑：缓存分开、会被降级、悄悄关掉

**1. fast 和标准各用一套提示缓存。** Claude Code 文档写得很直白：在一段对话里第一次开 fast mode，之前的对话会按 **fast 价的缓存写入**重算一遍，之后每次切换又会重算一部分或全部；fast 撞限流后用标准速度重试，还会吃一次缓存未命中。所以要在会话开始时决定，别聊到一半再开。

**2. OpenAI 可能把你降级，并按标准价收费。** fast 与标准共享速率限制，突发流量会触发 ramp rate 限制被降回 `default`，响应里 `service_tier: "default"`，按标准价计费。OpenAI 给的经验值：输入超过每分钟 100 万 Token 后，每 15 分钟增幅别超过 50%。别拿 fast mode 跑 ETL 或批量任务。

**3. 和其它模式叠不上。** Anthropic：fast 不支持 Batch API，也不支持 Priority Tier；Claude Code 在 Amazon Bedrock、Microsoft Foundry、Claude Platform on AWS 上会直接报 "Fast mode is not available on this provider"。OpenAI：微调模型和 embedding 不支持 fast。

**4. Claude 的 fast 可用性看平台，不看模型名。** Claude API 上正式可用的是 Fable 5.2、Mythos 5.2、Opus 5.5，Opus 5 是研究预览；**Opus 5.6 的 fast 到 2026-12-22 只在 Google Cloud 的 Claude Models 上提供**（Anthropic 托管和 Google 托管两种），Claude API 没有；Claude Code 在 Opus 5.6 上开 fast 会尽量回落到 Opus 5.5。Opus 4.8 的 fast 已于 2026-11-30 下线，现在会直接报错。

**5. 接中转网关时，`/fast` 可能提示网络原因不可用。** 文档写明：Claude Code 在提供 fast mode 前，会**直接向 `api.anthropic.com`** 查组织的可用性，这个检查不跟随 `ANTHROPIC_BASE_URL`。如果你把 `ANTHROPIC_BASE_URL` 指向网关、用网关发的 key（不是 Anthropic API key 格式），或设置了 `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC`，检查会被跳过并退回标准速度。解决办法是设 `CLAUDE_CODE_SKIP_FAST_MODE_NETWORK_ERRORS=1`。

## 12 月 21 日的新闻：GPT-6.3 Astra Fast 快了 48%

2026-12-21，@OpenAIDevs 公布 GPT-6.3 Astra 在 Fast mode 下的输出中位速度**从 124 Token/秒升到 183 Token/秒（+48%）**，数据是 Vercel AI Gateway 在 12 月 16 日和 18 日实测的线上流量；已有的 fast 请求不用改代码自动生效。两点注意：这是输出速度不是端到端延迟，而且 X 上不少开发当场吐槽自己在编码环境里只看到 30 多 Token/秒。付双倍之前，拿自己的 prompt 在两档各跑一遍。

## 什么时候该付双倍

- **值得：** 交互式写代码、实时调试、有真人在等的流式界面、应急排障。
- **不值得：** 后台 Agent、CI、能排队的批处理——用标准价、OpenAI Batch（半价）或换便宜模型。
- **先试这个：** 标准速度下调低 reasoning effort，往往比上 fast 更划算；Anthropic 文档也建议两者可以叠加，用在简单任务上换极限速度。
- 在 Poixe 上，GPT-6.3 Astra fast 是 $12.80/$64（官方 $16/$80 的 8 折），记得看响应里的 `service_tier` 确认真的进了 fast 档。

## 参考来源

- Anthropic 文档 Fast mode（Messages API）：https://platform.claude.com/docs/en/build-with-claude/fast-mode
- Anthropic 文档 Fast mode 定价：https://platform.claude.com/docs/en/build-with-claude/fast-mode#pricing
- Anthropic Claude 定价参考：https://platform.claude.com/docs/en/about-claude/pricing
- Claude Code 文档：Speed up responses with fast mode：https://code.claude.com/docs/en/fast-mode
- OpenAI 文档 Fast mode：https://developers.openai.com/api/docs/guides/fast-mode
- OpenAI API 定价（Speed = Fast）：https://developers.openai.com/api/docs/pricing?latest-pricing=fast
- OpenAI Developers 在 X 的 GPT-6.3 Astra Fast 提速公告（2026-12-21）：https://x.com/OpenAIDevs/status/2135080508904329337
- Poixe AI 模型列表（186 个，2026-12-22）：https://api.poixe.com/v1/models
- Poixe AI 价表（2026-12-22）：https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing
