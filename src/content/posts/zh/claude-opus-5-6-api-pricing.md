---
title: "Claude Opus 5.6 API 价格：$4/$20、100 万上下文，还有 30 天数据保留门槛和 $8/$40 的 fast mode（2026 年 12 月）"
pubDatetime: 2026-12-22T05:00:00Z
modDatetime: 2026-12-22T05:00:00Z
description: "Claude Opus 5.6 于 2026 年 12 月 21 日发布，官方价与 Opus 5.5 相同：每百万输入 $4、输出 $20、缓存读取 $0.20，1M 上下文、128K 最大输出。fast mode 翻倍到 $8/$40（仅 Google Cloud Anthropic 托管）、Batch 5 折 $2/$10；新增的 30 天数据保留要求会让部分 ZDR 组织直接吃 400。附价格表、8 个破坏性变更，以及 Poixe AI（186 个模型、8.0 折）的现状——截至 12 月 22 日 5.6 尚未上架。"
tags: [claude, claude-opus-5-6, api-pricing, anthropic, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-opus-5-6-api-pricing-cover.png"
---

![Claude Opus 5.6 官方文档模型页：1M 上下文、$4/$20 价格与 30 天数据保留说明](../../../assets/images/blog/claude-opus-5-6-api-pricing-cover.png)

*platform.claude.com 上的 Claude Opus 5.6 模型页（2026-12-22 截图）：1M 上下文、128K 最大输出、$4 输入 / $20 输出，介绍段直接写明 30 天数据保留要求。*

Anthropic 在 **2026 年 12 月 21 日**发布了 **Claude Opus 5.6** 和 Claude Sonnet 5.6。如果你在搜「Claude Opus 5.6 API 多少钱」，结论：**和 Opus 5.5 同价，每百万输入 $4、每百万输出 $20**，上下文 1M Token，最大输出 128K，模型 ID 是 `claude-opus-5-6`，官方写明不早于 2027 年 12 月 21 日退役。

真正容易踩坑的不是 token 单价，而是一条会让部分组织直接吃 400 的保留要求、翻倍的 fast mode，以及 8 个会弄坏 Opus 5.5 代码的行为变化。

## Claude Opus 5.6 官方价格表（2026-12-22 核对）

数字来自 Claude Opus 5.6 模型页和 Claude Platform 价格页，2026-12-22 抓取。

| 项目 | 每百万 Token 价格 |
|---|---|
| 输入 | **$4.00** |
| 输出 | **$20.00** |
| 5 分钟缓存写入 | $5.00 |
| 1 小时缓存写入 | $8.00 |
| 缓存读取 | $0.20（输入的 5%） |
| Batch API（5 折） | $2.00 / $10.00 |
| fast mode（输出速度最高 2.5x） | $8.00 / $40.00 |

官方文档里有两个好用的算术参照：100 万输入 + 100 万输出 = **$24**；官方给的示例——一次 1 小时编码会话，5 万输入 + 1.5 万输出——在 Opus 5.6 上是 **$0.50**。

## fast mode 和 Batch：$4/$20 的两个例外

- **fast mode** 是原价的 2 倍：每百万输入 $8、输出 $40，整个上下文窗口统一适用（超过 200k 的请求也一样）。在 Opus 5.6 上，这个价格只在 **Claude Models on Google Cloud（Anthropic 托管）** 生效，而且不能与 Batch API 同用；提示缓存倍率和数据驻留倍率还会叠在上面。
- **Batch** 是 5 折：每百万 $2/$10，异步跑。
- 两者都建在 1M 上下文之上；长时间跑的编码 Agent 大量消耗的是输入侧，不是输出侧。

## Poixe AI 现在的 Claude 价格

Poixe AI 的定价规则是厂商官方美元价 × **0.8**（价格表里的 `level_config` `2000: 0.8`），**$5 起充**，Anthropic 兼容端点在 `https://api.poixe.com`（**不带** `/v1`）。

截至 **2026-12-22**，`GET https://api.poixe.com/v1/models` 返回 **186 个模型 ID**，`claude-opus-5-6` 和 `claude-sonnet-5-6` 都还不在列表里，也不在价格表里。现在能直接调的一代，按 8.0 折算完是这样：

| Poixe 上的模型 ID | 官方价（入 / 出） | Poixe 8.0 折 | 缓存读取（Poixe） |
|---|---|---|---|
| `claude-opus-5-5` | $4 / $20 | **$3.20 / $16.00** | $0.16 |
| `claude-sonnet-5-5` | $2 / $10 | **$1.60 / $8.00** | $0.16 |
| `claude-fable-5-2` | $8 / $40 | **$6.40 / $32.00** | $0.16 |
| `claude-haiku-5-5` | $0.10 / $0.50 | **$0.08 / $0.40** | $0.008 |

如果 Opus 5.6 按同样的 8.0 折上架，价格会是 **$3.20 / $16.00** 每百万，换模型 ID 就行。上架时间各家中转都比官方慢，指过去之前先查一遍 `/v1/models`。

## Opus 5.6 会让 Opus 5.5 代码报错的 8 个改动

「What's new in Claude Opus 5.6」页列了 8 条破坏性变更。走中转时这些坑更常踩到，因为客户端和网关仍然按 5.5 的行为写的。

![Claude Opus 5.6 What's new 页面的 8 条破坏性变更，第一条是 30 天数据保留](../../../assets/images/blog/claude-opus-5-6-api-pricing-2.png)

*「What's new in Claude Opus 5.6」页面（2026-12-22 截图）：8 条破坏性变更，第一条就是 30 天数据保留要求。*

1. **要求 30 天数据保留**，除非你的组织符合零数据保留（ZDR）资格。在 Claude API 上不满足要求直接返回 **400**；Google Cloud（Google 托管）在打开数据共享前返回 **403**。Opus 5.5 没有这条——ZDR 组织迁移前先确认。
2. **默认情况下改历史轮次就报错。** 带了 thinking block 回来，只要 system prompt、tools 或前面的消息改过，就会吃「bound to a different conversation」400；漏掉空的 thinking block 或 MCP 工具列表变了也会触发。
3. **结构化输出可能不匹配 schema 就停下**，响应以 `schema_enforcement_failed` 停止原因结尾（Bedrock 上直接报错）。解析 JSON 前先看这个字段。
4. **多数非标准 schema 关键字返回 400**，包括 Opus 5.5 还接受的 `nullable`。
5. **Bedrock 上的 computer use 要换新 toolset**：`computer_20251124` 报 400，改用 `computer_toolset_20260801`。
6. **部分 MCP server 名字被拒**，比如带冒号的 `localhost:8080`；短 ASCII 名（字母、数字、连字符、下划线）没事。
7. **fast mode 不可用时请求会报错**，切之前先查可用性。
8. **扩展批量输出没了。** `output-300k-2026-03-24` beta 头在 Opus 5.6 上无效，Batch 请求超过标准上限就报错。

## 不报错但会悄悄改账单的行为变化

- **effort 档位名字一样，含义不一样。** 两代都是五档，默认都是 `medium`，但同一档在两代模型上代表的思考量不同；把 `effort` 写死，再按自己的任务重测。
- **思考摘要改成推理结束后才到**，不是边想边流。前端不做进度提示会像卡死；API 每秒发一次空的 `thinking_delta`，客户端 idle timeout 应按任意事件重置。
- **thinking block 不再跨模型带。** Opus 5.6 的块发给别的模型会被丢掉，而且只在产生它的账号里有效；Opus 5.5 的块原来能带到好几个模型。
- **它可能读得更多、写得更短。** 带搜索工具时官方提醒它读的比任务需要的多（注意输入费用），行文更简洁，还可能还没说计划就开始调工具；压缩摘要更长，context editing 清理旧工具结果前也不再给预警。
- **API 会往 system prompt 里塞一段速度说明。** 这段文字不收费，但占上下文窗口，且没有参数能关。

拒答范围也变了：生物、前沿 LLM 开发、密码学分析（`cryptanalysis`）这几类更容易被拒。服务端 fallback（beta）可以把被拒请求转给 `claude-opus-5-5` 重试。

## 现在怎么在 Poixe 上调 Claude

OpenAI 兼容：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-opus-5-5","messages":[{"role":"user","content":"Planning an API migration."}]}'
```

Anthropic Messages / Claude Code（base URL **不带** `/v1`）：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model claude-opus-5-5
```

30 天保留要求值得读两遍：这是合同约束不是 bug，任何中转都绕不过去。做 ZDR 业务的话，在 Anthropic 明确你的组织适用于 Opus 5.6 之前，先留在 `claude-opus-5-5`。

## 参考来源

- [Anthropic 公告：Introducing Claude Opus 5.6 and Claude Sonnet 5.6](https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6)
- [Claude Opus 5.6 模型页（价格、规格、数据保留要求）](https://platform.claude.com/docs/en/models/opus-5-6/overview)
- [What's new in Claude Opus 5.6（破坏性变更）](https://platform.claude.com/docs/en/models/opus-5-6/whats-new-opus-5-6)
- [Claude Platform 价格页：fast mode 与 Batch 费率](https://platform.claude.com/docs/en/about-claude/pricing)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 `https://backend.poixe.com/api/tool/price_v2`（均于 2026-12-22 查询）、[Poixe 价格页](https://poixe.com/pricing)
