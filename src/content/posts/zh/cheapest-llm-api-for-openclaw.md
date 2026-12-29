---
title: "OpenClaw 用什么 API 最便宜：心跳账单 30 天实算，打 8 折后省多少（2027）"
pubDatetime: 2026-12-29T20:10:00Z
modDatetime: 2026-12-29T20:10:00Z
description: "被到处引用的「OpenClaw 心跳每月 705 美元」是 Opus 满上下文一天跑 48 次算出来的。官方文档现在默认把这项任务关掉，Poixe AI 又是官方价 8 折：同一份日程 Opus 564 美元、Sonnet 282 美元、Haiku 14 美元。附三条改账的命令，和两个价格表看不出来的坑。"
tags: [openclaw, llm-api-pricing, api-gateway, cost, api-tips]
draft: false
ogImage: "../../../assets/images/blog/cheapest-llm-api-for-openclaw-cover.png"
---

![Poixe AI 定价页 Claude 标签：每行都是划掉的原价和 8.0 折后的价格](../../../assets/images/blog/cheapest-llm-api-for-openclaw-cover.png)

*Poixe AI 价目表 Claude 标签（2026-12-30 截）：`claude-opus-5-5` 输入 $4 → $3.20、输出 $20 → $16，每行都带 8.0 折徽章。*

OpenClaw 本身免费（MIT，GitHub 约 39.6 万星），所以「养一个 OpenClaw 要多少钱」永远只剩一个问题：你让它调哪个模型、调多少。传得最广的数字是**每月 705.60 美元**——一次心跳、每 30 分钟跑一次、每次带 12 万 token 上下文、模型用 Claude Opus。

这个数字出自 [clawdocs 的成本指南](https://clawdocs.github.io/docs/guides/cost-management)（2026-10-18 更新）里的算例，算术没错。变的是它周围的东西：心跳现在就是普通 automation 任务，新装的版本默认**关着**；而像 Poixe AI 这样的中转，按官方价 8 折计费。下面用今天的文档和今天的价格重算一遍。

## 那个吓人的默认值，其实是关的

OpenClaw 官方 [Heartbeat migration](https://docs.openclaw.ai/gateway/heartbeat) 页（2026-12-30 查阅）写得很直白：定时检查现在是普通 automation 任务，*「A new install has one Proactive check job, turned off.」* 新装带一条 Proactive check 任务，默认关闭；开了之后每 30 分钟在 agent 主会话里跑一次——这才是每天 48 次的出处。老的 `HEARTBEAT.md` 已退役，`openclaw doctor --fix` 会把旧心跳监控转成可编辑的任务，历史记录保留。

![OpenClaw 官方文档 Heartbeat migration：新安装的 Proactive check 任务默认关闭，开启后默认每 30 分钟运行](../../../assets/images/blog/cheapest-llm-api-for-openclaw-2.png)

*OpenClaw 官方文档「First setup」（2026-12-30 截）：新安装的 Proactive check 任务默认关闭，开启后默认每 30 分钟在主会话跑一次。*

钱都花在哪，官方 [API usage and costs](https://docs.openclaw.ai/reference/api-usage-costs) 列得清楚：核心对话、automations、utility 任务（标题、摘要）、媒体理解、图像/视频生成、记忆向量、联网搜索、压缩总结、Talk 语音。大头是聊天，凌晨替你把钱花掉的是定时任务。

## 六个模型，官方价 vs 8 折

Poixe AI 按官方价 ×0.8 计费（2026-12-30 价格页与 `price_v2` 同日快照），$5 起充、主端点 120 秒超时；Anthropic Messages 走 `https://api.poixe.com`（不带 `/v1`），OpenAI 兼容走 `https://api.poixe.com/v1`。

| 模型 ID | 官方价 /1M | Poixe /1M | 缓存读取 |
|---|---|---|---|
| claude-opus-5-5 | $4.00 / $20.00 | $3.20 / $16.00 | $0.16 |
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 | $0.08 |
| gemini-helium | $1.50 / $7.50 | $1.20 / $6.00 | $0.06 |
| deepseek-v4-flash | $0.2985 / $1.1940 | $0.2388 / $0.9552 | $0.0048 |
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |
| gpt-6-luna | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |

这 6 个 ID 在 2026-12-30 的 `/v1/models`（共 188 个）里都能查到；按免费模型页的口径，其中约 106 个可免费调用。

## 心跳账单重算

假设沿用 clawdocs 的算法，方便你拿 `/usage full` 对自己的数：**满上下文**一次心跳 = 12 万输入 + 500 输出；**精简**一次 = 1 万输入 + 500 输出（独立会话、不注入工作区引导文件）。一天 48 次（30 分钟一次），乘 30 天。

| 模型 | 满上下文每次 | 满 48 次/天 | 满 24 次/天 | 精简 48 次/天 | 精简 24 次/天 |
|---|---|---|---|---|---|
| claude-opus-5-5 | $0.3920 | $564.48 | $282.24 | $57.60 | $28.80 |
| claude-sonnet-5-5 | $0.1960 | $282.24 | $141.12 | $28.80 | $14.40 |
| gemini-helium | $0.1470 | $211.68 | $105.84 | $21.60 | $10.80 |
| deepseek-v4-flash | $0.0291 | $41.95 | $20.98 | $4.13 | $2.06 |
| claude-haiku-5-5 | $0.0098 | $14.11 | $7.06 | $1.44 | $0.72 |
| gpt-6-luna | $0.0098 | $14.11 | $7.06 | $1.44 | $0.72 |

同一份日程、同一个 agent，**564 美元和 14 美元**的差别就在模型和上下文。把频率改成 1 小时直接腰斩；`activeHours` 限制到 14 小时再去掉约 42% 的次数（Opus 精简版降到 $16.80）。

## 价格表看不出来的两个坑

**Haiku 有长上下文档。** Anthropic 对 `claude-haiku-5-5` 分两档：提示 10 万 token 以内 $0.10/$0.50，超过就是 $0.50/$2.50（[Claude 定价](https://platform.claude.com/docs/en/about-claude/pricing)）。12 万上下文的满配心跳正好过线，所以 clawdocs 那张表里 Haiku 是**每月 $88.20**，而我上面写 $14.11，是因为 Poixe 价目表只列了一档（$0.10/$0.50，折后 $0.08/$0.40）。中转会不会继承上游的档位，价目表上看不出来——要么把定时请求压在 10 万 token 以内，要么直接跑精简模式，别把预算建立在一行标价上。

**缓存命中救不了 12 万的心跳。** 就算 90% 输入命中缓存（Opus 缓存价 $0.16），Opus 还是每月 $511.95：剩下 10% 是 1.2 万个全价 token，而 Anthropic 默认缓存 TTL 只有 5 分钟，一小时一次的定时任务醒来时缓存早冷了。这里先换模型、缩小上下文，比折腾缓存有用。

另外 OpenClaw 没有内置花费上限：clawdocs 指南提醒没有 `daily_budget_usd` 这种键、配置 schema 还很严，所以限额要去服务商那边设。实际花了多少，用 `openclaw gateway usage-cost --days 7` 或聊天里的 `/usage cost` 看（[usage tracking](https://docs.openclaw.ai/concepts/usage-tracking)）。

## 改账的三条命令

心跳现在是 automation，钱就在每个任务的模型开关上（[payloads](https://docs.openclaw.ai/automation/cron-jobs/payloads)）：

```bash
openclaw automations list --all
openclaw automations edit <job-id> --model "poixe/claude-haiku-5-5" \
  --thinking low --light-context --session isolated
openclaw automations edit <job-id> --message "Check for blocked work; reply NO_REPLY if nothing changed."
```

`--light-context` 跳过工作区引导文件注入，`--thinking low` 不让推理 token（按输出计费）滚雪球，独立会话则丢掉把上下文撑到 12 万的历史。想留后路就加 `--fallbacks "poixe/deepseek-v4-flash"`：只给了 `--model` 不给回退列表的任务，不会自动回退。模型没被解析或不在允许列表里，任务会直接校验失败，所以先看 agent 的 `modelPolicy.allow`；纯 shell 能干的检查用 `--command`，一个模型 token 都不花。

**Poixe 上的稳妥分工：** 主力 `claude-sonnet-5-5`，automation 和 utility 用 `claude-haiku-5-5` 或 `gpt-6-luna`（$0.08/$0.40），回退 `deepseek-v4-flash`。接入只需要 `~/.openclaw/openclaw.json` 里一段 15 行的 JSON5，具体写法和模型引用规则（`poixe/claude-haiku-5-5`）见[自定义 provider 教程](https://poixeai.github.io/blog/posts/zh/openclaw-custom-provider-poixe/)。

## 参考来源

- OpenClaw 官方文档：[Heartbeat migration](https://docs.openclaw.ai/gateway/heartbeat)、[API usage and costs](https://docs.openclaw.ai/reference/api-usage-costs)、[Automation payloads](https://docs.openclaw.ai/automation/cron-jobs/payloads)、[Token use and costs](https://docs.openclaw.ai/reference/token-use)、[Usage tracking](https://docs.openclaw.ai/concepts/usage-tracking)（均 2026-12-30 查阅）
- clawdocs：[Cost Management](https://clawdocs.github.io/docs/guides/cost-management)（2026-10-18 更新）——心跳 token 假设与 $705.60 / $352.80 / $88.20 那张表
- Anthropic：[Claude 定价](https://platform.claude.com/docs/en/about-claude/pricing)（Haiku 5.5 超 10 万 token 档）
- Poixe AI：[poixe.com/pricing](https://poixe.com/pricing) 与 `https://backend.poixe.com/api/tool/price_v2`，模型列表 `https://api.poixe.com/v1/models`（2026-12-30 快照）
