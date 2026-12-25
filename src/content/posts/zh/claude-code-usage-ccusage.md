---
title: "Claude Code 用量怎么看：/usage、/insights 与 ccusage 查每天花了多少钱（2026）"
pubDatetime: 2026-12-25T00:10:00Z
modDatetime: 2026-12-25T00:10:00Z
description: "Claude Code 的 /usage 只显示当前会话、而且按官方原价估算；/insights 给工作方式报告；ccusage 能读 ~/.claude/projects 里的本地日志，按天、按月、按 5 小时计费窗口出报表。再教你把 0.8 折中转的真实账单对上去。"
tags: [claude-code, cost-tracking, api-tips, cli-tools]
draft: false
ogImage: "../../../assets/images/blog/claude-code-usage-ccusage-cover.png"
---

![ccusage 首页：一个读本地日志的 CLI，把各家编程 Agent 的 token 和花费变成报表](../../../assets/images/blog/claude-code-usage-ccusage-cover.png)

*ccusage.com，2026-12-25 截图：本地 CLI，覆盖 Claude Code、Codex、OpenCode、Gemini CLI、Qwen 等 20 家编程 Agent。*

每天开着 Claude Code 写代码的人，最后都会问一句：钱花哪了？答案其实就在你自己的硬盘里。读法分两层——Claude Code 自带的 `/usage` 看眼前这一个会话，[ccusage](https://ccusage.com/) 则把 `~/.claude/projects` 里所有历史日志汇总成按天、按月、按 5 小时计费窗口的报表。

下面讲清：两边各能看到什么、ccusage 怎么装、为什么两个数字都可能比你的真实账单贵 25%，以及怎么改回来。

## `/usage` 能看到什么

在 Claude Code 里输入 `/usage`。**Session** 区块给出当前会话的 token，并按模型拆分：

```text
Estimated cost:        $0.55
Usage by model:
   claude-sonnet-4-6:  1.2k input, 5.3k output, 940.0k cache read, 50.0k cache write ($0.55)
```

关于这个美元数字，有三点要知道：

- 它是在**本地按官方原价**算的。除非管理员在 managed settings 里配了 `modelPricing` 价格表（需要 Claude Code v2.1.242+），否则这个数不等于你走网关的实际支出。
- 它会在 `/clear` 开新会话时清零。v2.1.211 之前这些数字会一直累加到进程结束——所以老截图里会出现离谱的会话总价。
- 命中 1.1× 数据驻留费率（data residency）的请求，会在这个数字里乘 1.1；同一数字也出现在状态栏的 cost 字段，并计入 `--max-budget-usd`。

新版本（v2.1.251+）还会多出一行 `Prompt cache (main)`：请求数、输入 token 里命中缓存的比例、几次 miss、缓存现在是热是冷。Agent 的账本基本由缓存命中率决定，这一行比那个估算金额更值得看。

如果你是 Pro / Max / Ultra / Team / Enterprise 订阅，`/usage` 还有套餐用量条、按 skill / subagent / MCP server 的归因，以及可以直接按 `f` 应用的优化建议。这些套餐下的 "Estimated cost" 不是你的账单，用量额度（usage credits）那一行才是。

## `/insights` 和转圈旁边的 token 数

`/insights` 会分析最近最多 200 个本地会话，把 HTML 报告写到 `~/.claude/usage-data/report.html`——讲的是你在做什么、哪些环节卡住了，不关心你烧了多少 token。转圈旁边的计数（`Deciphering… (10m 27s · ↓ 5.5k tokens)`）只是当前这一轮**输出**的实时估算，和 `/usage` 里按模型的汇总对不上，正常。

## ccusage：`/usage` 记不住的历史

![GitHub 上的 ccusage/ccusage 仓库，20.0k 星、最新版 v20.1.4（2026-12）](../../../assets/images/blog/claude-code-usage-ccusage-2.png)

*`ccusage/ccusage` 已从 personal 仓库迁到独立组织，2026-12-25 查询：20,041 星，最新 release v20.1.4。*

Claude Code 每个会话在 `~/.claude/projects/`（以及 `~/.config/claude/projects/`）留一份 JSONL 记录。ccusage 只读这些文件——不上传、不要账号——把结果打成表。现在支持 20 家 Agent CLI，Claude Code、Codex 都在里面。

```bash
bunx ccusage                    # 所有检测到的来源，按天（MIT，约 2 万星）
bunx ccusage claude monthly     # 只看 Claude Code，按月
bunx ccusage claude session     # 按会话分组
bunx ccusage blocks             # Claude Code 的 5 小时计费窗口
bunx ccusage blocks --active    # 只看当前窗口 + 燃烧速率
bunx ccusage daily --json       # 机器可读，方便自己写脚本
```

推荐 Bun 1.3+ 运行，`npx ccusage@latest`、`pnpm dlx` 也能跑。常用参数：`--since` / `--until` 筛日期、`--last 1` 看今天、`--compact` 出适合截图的紧凑表、`--breakdown` 按模型拆成本、`--mode calculate` 忽略日志里存的成本、`--offline` 跳过联网刷新价格。

`blocks` 是大家最爱挂着的那张表。它按时间戳还原 Claude 的 5 小时窗口：第一条消息触发，起点向下取整到整点；`ACTIVE` 显示已用与剩余时间，`REMAINING` / `PROJECTED` 按上限（`--token-limit 500000` 或 `-t max`）算还剩多少 token、照现在速度会烧到多少。注意没有 `blocks --live`；想实时看一行，就把它挂到 Claude Code 的状态栏：

```json
{ "statusLine": { "type": "command", "command": "bun x ccusage statusline", "padding": 0 } }
```

## 为什么它不等于你的账单（以及怎么对上）

两个工具默认都按官方原价算：Claude Code 用内置价目表，ccusage 用自带的 LiteLLM 与 models.dev 价格库。如果你把 Claude Code 指向 [Poixe AI](https://poixe.com/pricing) 这类中转——所有模型按官方价 **0.8 折**计费——真实支出会比两个屏幕上的数字低 20%。

ccusage 可以改成真实费率：写一份配置，用 `pricingOverrides`（单位是每 token，把每百万 token 价格除以 1000000）：

```json
{
  "$schema": "https://ccusage.com/config-schema.json",
  "defaults": {
    "pricingOverrides": {
      "claude-sonnet-5-6": {
        "inputCostPerToken": 0.0000016,
        "outputCostPerToken": 0.000008,
        "cacheReadInputTokenCost": 0.00000008
      }
    }
  }
}
```

先跑一次 `ccusage claude daily --json`，把 `modelBreakdowns` 里的 `modelName` 抄过来——key 必须和日志里的标签完全一致。这一组是 2026-12-25 从 Poixe `price_v2` 核到的数：

| 模型 ID | 官方 输入 / 输出 | Poixe 输入 / 输出 | 缓存输入 |
|---|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |
| `claude-sonnet-5-6` | $2 / $10 | $1.60 / $8 | $0.08 |
| `claude-opus-5-6` | $4 / $20 | $3.20 / $16 | $0.16 |

Claude Code 自己也能配：在 managed settings 里设 `modelPricing`，`/usage` 的估算行就会带上 "at your organization's configured rates" 的注脚。

## 几个容易踩的坑

- **日志默认只留 30 天。** Claude Code 启动时按 `cleanupPeriodDays` 清理旧会话文件；要查上季度的数就得提前把它调大。
- **日志是本机的。** claude.ai 上的用量、另一台笔记本上的会话，两个工具都不会算进去。
- **"存的成本"和"重算的成本"会不一样。** ccusage 默认 `--mode auto` 优先用日志里的 `costUSD`（包括存成 0 的）；`--mode calculate` 才自己按 token 算价。
- **遥测默认开着。** ccusage 每个 UTC 日最多发一次匿名 ping（版本、系统、CPU 架构、第一个命令名、随机安装 ID），不含任何日志内容；`ccusage telemetry disable` 或 `DO_NOT_TRACK=1` 可关。
- **先看量级再接锅。** Anthropic 官方文档给的企业口径是：每个开发者的活跃日约 $13，每月 $150–250，90% 的用户日花费低于 $30。如果 ccusage 说你一个月 $400，先查缓存命中率，再怀疑网关。

要把 Claude Code 接到 Poixe：设 `ANTHROPIC_BASE_URL=https://api.poixe.com`（Anthropic 端点**不带 `/v1`**），配上 poixe.com 的 Key；$5 起充，同一个 Key 也能走 OpenAI 兼容端点 `https://api.poixe.com/v1`。

## 参考来源

- Anthropic，Manage costs effectively（`/usage`、`modelPricing`、`/insights`、企业均值）：https://code.claude.com/docs/en/costs
- ccusage 文档（安装、数据源、成本模式、价格覆盖、blocks、状态栏）：https://ccusage.com/guide/getting-started · https://ccusage.com/guide/claude · https://ccusage.com/guide/blocks-reports · https://ccusage.com/guide/config-files
- ccusage GitHub 仓库（星数、release、许可证），2026-12-25 查询：https://github.com/ccusage/ccusage
- Poixe AI 价格数据（`price_v2`，0.8 折）与文档，2026-12-25 查询：https://poixe.com/pricing · https://docs.poixe.com
