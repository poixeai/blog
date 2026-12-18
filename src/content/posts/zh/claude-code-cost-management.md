---
title: "Claude Code 费用 2026：平均每个活跃日 13 美元，/usage 怎么看、哪最费钱、怎么省"
pubDatetime: 2026-12-18T03:10:00Z
modDatetime: 2026-12-18T03:10:00Z
description: "Anthropic 官方成本文档给的平均数是每开发人员每个活跃日约 13 美元。读 /usage 和缓存统计、找出偷 token 的地方，以及最有效的省钱设置。"
tags: [claude-code, pricing, api-tips, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-cost-management-cover.png"
---

![Claude Code 文档：Manage costs effectively，写着每个活跃日平均 13 美元](../../../assets/images/blog/claude-code-cost-management-cover.png)

*Anthropic 的 Claude Code 成本文档页（2026-12-18 截图）。来源：code.claude.com。*

Claude Code 按 token 计费。Anthropic 自己在成本文档里给了唯一一个公开基准：企业部署里，平均每个开发人员每个活跃日约 **13 美元**，每月 **150–250 美元**，90% 的用户每个活跃日低于 30 美元。讨论“Claude Code 贵不贵”，这句就是锚点；想省钱，也从这里开始。

## 13 美元一天是什么概念

| 指标 | Anthropic 公布的平均值 | 同等用量按 Poixe 8.0 折算 |
|---|---|---|
| 每个活跃日 | $13 | $10.40 |
| 每月 | $150–250 | $120–200 |
| 90% 用户低于 | $30/天 | $24/天 |

官方没公布 token 数，那就自己建模：一天输入 150 万 token（90% 走缓存）、输出 10 万，走按官方价 8 折计费的中转：

| 模型 | 官方价 | Poixe（8.0 折） |
|---|---|---|
| Claude Opus 5.5 | $2.87 | $2.30 |
| Claude Sonnet 5.5 | $1.44 | $1.15 |
| Claude Haiku 5.5（单请求 prompt ≤ 10 万） | $0.08 | $0.06 |

按 Sonnet 算，这种一天离 13 美元还差得远——要达到官方平均值，大约得一天 1,400 万输入 token（8 折下 1,700 万），并且缓存命中 90%、输出是输入的十五分之一。换句话说，平均值背后是长时间开着的大上下文会话，下面这些开关正是对着它来的。

## 先读 /usage，再谈优化

在 Claude Code 提示符里运行 `/usage`。**Session** 区块显示本次会话的 token 用量，以及按列表价在本地算出的美元估算——除非管理员配置了带合同价的 `modelPricing` 表。它是估算不是账单，`/clear` 会清零（v2.1.211 起）。如果某次响应按 Anthropic 的 1.1 倍数据驻留价计费，这里也会乘上 1.1，而且同样计入 `--max-budget-usd` 的预算。

![Claude Code 文档：/usage 的 Session 区块，Estimated cost 与 Usage by model](../../../assets/images/blog/claude-code-cost-management-2.png)

*/usage 的 Session 区块示例：按模型的 token 数、缓存读取和本地算出的费用。来源：code.claude.com。*

主对话第一次响应之后，Claude Code 还会加一行 **Prompt cache (main)**（v2.1.251 起）：请求数、输入 token 中来自缓存的比例、未命中次数、compaction 导致的预期重建，以及缓存现在是热是冷。它读的是 API 响应里的缓存 token 字段，所以任何 provider 或网关（包括中转）下都能用，但只统计主对话，不含 subagent。付费套餐下 `/usage` 还会把近期用量归因到 MCP server、skill、subagent 和插件，并给出类似 `25% Trim ~/code/api/CLAUDE.md · 49k tokens per request` 的建议。这个百分比表示该行覆盖了多少用量，不是能省多少，几行还会重叠。按 `f` 可以让 Claude Code 自动执行它能处理的建议（v2.1.305 起）。

## 缓存命中在 Opus 5.5 / Sonnet 5.5 上只要输入价的 5%

Anthropic 价目表里，Opus 5.5 和 Sonnet 5.5 的缓存命中价是基础输入价的 0.05 倍，多数其他模型是 0.1 倍。缓存写入按 5 分钟档 1.25 倍、1 小时档 2 倍计。

| 模型（美元 / 百万 token） | 输入 | 5 分钟缓存写入 | 缓存命中 | 输出 |
|---|---|---|---|---|
| Claude Opus 5.5 | $4 / $3.20 | $5 / $4 | $0.20 / $0.16 | $20 / $16 |
| Claude Sonnet 5.5 | $2 / $1.60 | $2.50 / $2 | $0.10 / $0.08 | $10 / $8 |
| Claude Haiku 5.5（prompt ≤ 10 万） | $0.10 / $0.08 | $0.125 / $0.10 | $0.01 / $0.008 | $0.50 / $0.40 |
| Claude Haiku 5.5（prompt > 10 万） | $0.50 / $0.40 | $0.625 / $0.50 | $0.05 / $0.04 | $2.50 / $2 |

格式为“官方 / Poixe 8 折”，2026-12-18 核对。拿一个 Sonnet 5.5 请求举例：prompt 8 万 token，其中 6 万命中缓存，输出 2,000：列表价 $0.066，Poixe 上 $0.053；同样请求如果缓存未命中要 $0.18，贵 2.7 倍。Haiku 的门槛按单次请求算，缓存读取也计入 prompt 长度，会话把上下文推过 10 万就跳到高价那行。

## 七个真正降低账单的改动

1. **不相关任务之间 `/clear`。** 过期的上下文每发一条消息都要重发一遍，而清空不要钱。想保留重点就用 `/compact Focus on code samples and API usage`，告诉 Claude 压缩时留什么。
2. **CLAUDE.md 控制在 200 行以内。** 它每次会话开始都会进上下文，不管你这次用不用得上。只在特定流程用的说明挪到 skill 里，按需加载。
3. **模型按任务配。** Anthropic 建议复杂多步工作用 Opus，轻量、边界清楚的任务换 Sonnet；简单 subagent 可以直接 `model: haiku`。
4. **少想一点。** 思考 token 按输出计费。用 `/effort`（或 `/model`）降低档位；固定思考预算的模型可以设 `MAX_THINKING_TOKENS=8000`，自适应推理模型会忽略非零预算，只能用档位控制。
5. **精简 MCP、上手 hooks。** MCP 工具定义默认延迟加载，但像 `gh`、`aws` 这类 CLI 工具不占逐工具列表，`/mcp` 可以关掉不用的 server。一个 `PreToolUse` hook 能把一万行日志 grep 成命中行——几万 token 缩到几百。
6. **把啰嗦的活交给 subagent。** 跑测试、查文档、处理日志的原始输出留在 subagent 上下文里，只回传摘要。反过来，agent team 每个成员都有独立上下文，Anthropic 说大约是一个标准会话的 7 倍 token。
7. **提示词写具体，多用 plan 模式。** “改进一下这个代码库”会触发大范围扫描。先用 plan 模式确认方案、方向错了立刻按 Esc、提前给出验收标准，都能避免为走错路付两次钱。

## 没人打字时 token 也会跑

Anthropic 列的常见漏点：到点就发的定时任务、后台命令的 check-in、跨会话消息（把 `crossSessionInbound` 设为 `hold` 可以暂存）、目标 check-in（`CLAUDE_CODE_GOAL_CHECKIN_MINUTES=0` 关掉；v2.1.246 起每个目标最多 3 次空闲 check-in）。提示建议会复用缓存，基本只是缓存读取。还有：间隔超过缓存有效期的第一条消息会重算整段上下文——所以开了一整天的会话，你问一句话也要为整段对话付钱。

## 放到中转上

把 `ANTHROPIC_BASE_URL` 指向网关，Claude Code 用法不变：Poixe AI 上所有上架模型都按官方价 8.0 折，$5 起充，一个 Key 对应 185 个模型（2026-12-18 实测）。因为 `/usage` 和 `Prompt cache (main)` 读的是 API 响应里的 token 字段，走中转照样显示。长会话记得开流式：主接口有 Cloudflare 的 120 秒超时，超了会返回 HTML 而不是 JSON。

## TL;DR

| 你想… | 怎么做 |
|---|---|
| 看一轮会话花了多少 | `/usage` → Session 区块，顺便看 Prompt cache 那一行 |
| 砍最大的一项 | 任务间 `/clear`，压缩 CLAUDE.md，说明搬进 skill |
| 砍输出 token | 压低 `/effort`，轻活交给 Sonnet 或 Haiku subagent |
| 止住静默消耗 | 关掉定时任务和目标 check-in，停掉后台命令 |
| 单价更低 | Poixe 8.0 折、$5 起充，配置同一套 `ANTHROPIC_BASE_URL` |

## 参考来源

- Claude Code 成本管理文档：https://code.claude.com/docs/en/costs
- Claude 定价、缓存倍率与 Haiku 长上下文价：https://platform.claude.com/docs/en/about-claude/pricing
- Claude Code 提示缓存：https://code.claude.com/docs/en/prompt-caching
- Poixe AI 协议与计费：https://docs.poixe.com 、https://poixe.com/pricing
- Poixe AI 模型列表：https://api.poixe.com/v1/models（2026-12-18 实测 185 个）
- Poixe AI 价格快照：https://backend.poixe.com/api/tool/price_v2（2026-12-18）
