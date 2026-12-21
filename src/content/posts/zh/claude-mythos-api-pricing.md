---
title: "Claude Mythos API 多少钱？Poixe 8 折后 $8/$40，Anthropic 官方要验证，5.2 还没上（2026 年 12 月）"
pubDatetime: 2026-12-21T18:10:00Z
modDatetime: 2026-12-21T18:10:00Z
description: "Claude Mythos 是 Anthropic 的受限安全模型线：权重和 Claude Fable 相同，但只对通过官方验证计划（如 Cyber Verification Program）的组织开放。Poixe 按官方价 8 折列出 claude-mythos-5 和 claude-mythos-5-1（$8/$40 每百万 Token），11 月 9 日发布的 Mythos 5.2 还没上。附官方价、模型 ID、curl 示例和「拒绝也返回 HTTP 200」的坑。"
tags: [claude, mythos, api-pricing, poixe-ai, anthropic]
draft: false
ogImage: "../../../assets/images/blog/claude-mythos-api-pricing-cover.jpg"
---

![Anthropic 官方 Claude Mythos 封面图](../../../assets/images/blog/claude-mythos-api-pricing-cover.jpg)

*Anthropic 官网 anthropic.com/claude/mythos 的 og:image 官方图（2026-12-22 下载）。*

如果你在搜「Claude Mythos API 多少钱」，先弄清一件事：Anthropic 并不像卖普通模型那样卖 Mythos。官方文档写得很直白：**Claude Mythos 5.1 和 Claude Fable 5.1 是同一个模型，只对通过 Anthropic 验证计划（例如 Cyber Verification Program）的组织开放**。Mythos 是双用途安全场景的那份配置，Fable 是面向所有人的常规版本，两者权重相同。

所以价格要分两层看：官方标价是多少，中转平台（比如 [Poixe AI](https://poixe.com/pricing)）今天实际列了什么、收多少。

## 三代 Mythos 的官方价

Anthropic 模型文档目前列出三个在售的 Mythos 模型，状态都是 **Active（verification required）**，上下文都是 1M Token、最大输出 128K、自适应思考常开、默认 effort 为 `high`：

| 模型 | 发布日期 | Anthropic 官方价（输入 / 输出，每百万 Token） | 缓存读 | Poixe 是否列出（2026-12-22） | Poixe 8 折后 |
|---|---|---|---|---|---|
| Claude Mythos 5 | 2026-06-09 | $10 / $50 | $1 | 有（`claude-mythos-5`） | $8 / $40，缓存 $0.80 |
| Claude Mythos 5.1 | 2026-09-01 | $10 / $50 | $0.25 | 有（`claude-mythos-5-1`） | $8 / $40，缓存 $0.20 |
| Claude Mythos 5.2 | 2026-11-09 | $8 / $40 | $0.20 | 无 | —（只有 Fable 5.2：$6.40 / $32） |
| Claude Fable 5.2（对比用） | 2026-11-09 | $8 / $40 | $0.20 | 有（`claude-fable-5-2`） | $6.40 / $32，缓存 $0.16 |

有两个细节容易被标题价盖过去：**Mythos 5.1 和 5.2 的缓存读是输入价的 2.5%**（分别 $0.25 和 $0.20 每百万），Mythos 5 则是普通的 10%（$1）。另外 Batch API 输入输出都打 5 折；5 分钟缓存写入 5.1 是 $12.50/百万、5.2 是 $10/百万。知识截止日期：Mythos 5 是 2026 年 1 月，5.1 和 5.2 是 2026 年 6 月。三个模型最早的退役时间都不会早于发布一周年。

![Claude Platform Docs 的 Claude Mythos 5.2 页面，显示 Verification required 与 $8/$40 价格](../../../assets/images/blog/claude-mythos-api-pricing-2.png)

*Anthropic 官方 Claude Mythos 5.2 页面截图（2026-12-22）：Verification required，2026-11-09 发布，$8 输入 / $40 输出每百万 Token。*

## Poixe 今天列了什么

**2026 年 12 月 22 日**实测 `GET https://api.poixe.com/v1/models`：共 **186 个模型 ID**，其中有 `claude-mythos-5`、`claude-mythos-5-1`、`claude-fable-5`、`claude-fable-5-1`、`claude-fable-5-2`。列表里**没有 `claude-mythos-5-2`**。

Poixe 的计费是先按厂商官方价算，再乘平台折扣。价格表的档位是 `2000: 0.8`，所以 Mythos 两行都是 8 折：$10/$50 变成 **$8/$40 每百万 Token**，缓存读也同步打折（Mythos 5：$1 → $0.80；Mythos 5.1：$0.25 → $0.20）。作为对比，`claude-fable-5-2` 折后是 **$6.40/$32**，比两个 Mythos ID 都便宜——因为 Anthropic 11 月把 5.2 这一代整体降到了 $8/$40。

也就是说：想要最新一代的数字，现在货架上是 Fable 5.2；非要 Mythos 这个名字，就只有 5 和 5.1，价格等于官方价减 20%。

## 验证这道坎要单独算

平台上架不等于过了 Anthropic 的门。官方文档把 Mythos 5、5.1、5.2 都挂在验证计划下面，写明只向「verified through Anthropic's verification programs」的组织提供。Poixe 公布的是 ID 和折后价，能不能正常返回取决于背后上游渠道；如果你的业务需要厂商书面认可（比如走 Cyber Verification Program 的漏洞研究），该去 Anthropic 的验证计划申请，别把「中转站能列出来」当成合规豁免。普通测试、跑基准的话，走中转是最省事的路。

## 怎么调

OpenAI 兼容接口（`https://api.poixe.com/v1/chat/completions`）：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "model": "claude-mythos-5-1",
    "messages": [{"role": "user", "content": "Review this C function for an off-by-one bug."}],
    "max_tokens": 1024
  }'
```

Claude Code 或其他走 Anthropic Messages 协议的工具，base URL **不要带 `/v1`**，请求会打到 `https://api.poixe.com/v1/messages`：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model claude-mythos-5-1
```

`ANTHROPIC_AUTH_TOKEN`（Bearer 头）和 `ANTHROPIC_API_KEY`（x-api-key 头）二选一，别同时填。一个 Poixe 令牌覆盖全部 186 个模型，最低充值 $5。

## 一个很少人写的坑：拒绝请求也返回 HTTP 200

安全类模型的请求会过安全分类器，网络、生命科学、数学语境下的正常请求也可能被拒。Anthropic 的「Refusals and fallback」文档给了返回结构：**HTTP 状态码依然是 200**，`stop_reason` 是 `refusal`，`stop_details` 里有 `category`（例如 `"cyber"`）和 `explanation`；`content` 可能是空的，或者说到一半断掉。

如果你的脚本只看状态码是不是 200，就会把「拒绝」当成一次成功的空回复。正确做法是先读 `stop_reason` 再读 content，遇到拒绝丢掉半截输出；业务允许的话换一个模型兜底（Anthropic 说各模型防护不同，换一个通常能答）。兜底模型建议提前拿便宜的 ID（`claude-sonnet-5-5`、`claude-haiku-5-5`）测好，毕竟 Mythos 的 Token 单价是整张价目表最上面那一档。

**结论**：Mythos API 官方价 5 和 5.1 是 $10/$50，5.2 是 $8/$40；Poixe 上 `claude-mythos-5` 和 `claude-mythos-5-1` 打 8 折 = $8/$40。最新的 5.2 还没列，但同权重的 Fable 5.2 已经能用，$6.40/$32。预算里给拒绝留余量，代码里检查 `stop_reason`，验证走验证流程，别和计费混在一起。

## 参考来源

- Anthropic Claude Platform Docs「Claude Mythos 5.2」（规格、价格、Verification required、2026-11-09 发布）：https://platform.claude.com/docs/en/models/mythos-5-2/overview
- Anthropic Claude Platform Docs「Claude Mythos 5.1」（验证计划、缓存价、2026-09-01 发布）：https://platform.claude.com/docs/en/models/mythos-5-1/overview
- Anthropic Claude Platform Docs「Claude Mythos 5」（2026-06-09 发布，缓存读 $1）：https://platform.claude.com/docs/en/models/mythos-5/overview
- Anthropic Claude Platform Docs「Refusals and fallback」（HTTP 200、`stop_reason: refusal`、`stop_details`）：https://platform.claude.com/docs/en/build-with-claude/refusals-and-fallback
- Anthropic「Introducing Claude Fable 5.1 and Claude Mythos 5.1」：https://www.anthropic.com/claude-fable-and-mythos-5-1
- Poixe AI 模型列表与价格数据（186 个 ID；有 `claude-mythos-5`/`claude-mythos-5-1`，无 `claude-mythos-5-2`；0.8 档位折扣），2026-12-22 查：https://api.poixe.com/v1/models 、https://poixe.com/pricing
- Poixe 文档 Claude Code 配置（base URL 不带 `/v1`）：https://docs.poixe.com/cn/use-cases/code/claude-code
