---
title: "Claude Code statusLine 怎么配：自定义底部状态栏显示模型、上下文和花费，中转站下 cost 为什么会虚高（2026）"
pubDatetime: 2026-12-25T10:10:00Z
modDatetime: 2026-12-25T10:10:00Z
description: "Claude Code 的 statusline 就是一段你自己的脚本：/statusline 一句话生成，或在 settings.json 写 statusLine；脚本从 stdin 收到 JSON（模型、上下文用量、花费、prompt cache 命中率、rate_limits），15 行 bash 就够。附中转/API Key 场景下两个会「说谎」的字段和 Poixe 配置示例。"
tags: [claude-code, configuration, statusline, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-statusline-cover.png"
---

![Claude Code 官方文档：Customize your status line](../../../assets/images/blog/claude-code-statusline-cover.png)

*截图：code.claude.com/docs/en/statusline，2026-12-25 抓取。*

Claude Code 底部那条常驻信息栏（status line）其实是一段你自己写的脚本。官方设置项叫 `statusLine`，订阅账号和「API Key 指向中转」的用法完全一样。配它只要一分钟，但解决的是干活时最常问的两件事：上下文还剩多少、这个会话烧了多少钱。

## 两种配法

最省事：直接在输入框里说人话。

```text
/statusline 显示模型名、上下文百分比，带一个进度条
```

Claude Code 会生成脚本放到 `~/.claude/`，并把 `statusLine` 写进你的设置。想删掉就执行 `/statusline delete`。

手动配：在 `~/.claude/settings.json` 里自己加。

```json
{
  "statusLine": {
    "type": "command",
    "command": "~/.claude/statusline.sh",
    "padding": 2,
    "refreshInterval": 5
  }
}
```

`command` 走 shell 执行，所以直接写一条 `jq` 一行流也行。`padding` 是左右空格的字符数，`refreshInterval`（最小 1 秒）让你的脚本按定时器额外跑一次，`hideVimModeIndicator` 用来关掉界面自带的 `-- INSERT --`。保存即生效，不用重启。

## 脚本能从 stdin 拿到什么

Claude Code 会把一坨 JSON 喂给你的脚本。日常最值得显示的字段：

| 字段 | 含义 |
|---|---|
| `model.display_name` | 当前模型（如 Opus、Sonnet） |
| `workspace.current_dir` / `workspace.repo.name` | 目录名、仓库名 |
| `context_window.used_percentage` | 上下文已用百分比（官方预计算好） |
| `cost.total_cost_usd` / `cost.total_duration_ms` | 会话花费估算、运行时长 |
| `effort.level` | `low` / `medium` / `high` / `xhigh` / `max` |
| `prompt_cache.hit_ratio` / `prompt_cache.warm` | 提示缓存命中率、缓存是否还热 |
| `rate_limits.five_hour.used_percentage` | 订阅号的 5 小时窗口用量 |

15 行 bash 版本（官方示例的写法）：

```bash
#!/bin/bash
input=$(cat)
MODEL=$(echo "$input" | jq -r '.model.display_name')
DIR=$(echo "$input" | jq -r '.workspace.current_dir')
PCT=$(echo "$input" | jq -r '.context_window.used_percentage // 0' | cut -d. -f1)
CACHE=$(echo "$input" | jq -r '.prompt_cache.hit_ratio // empty' | cut -c1-4)
echo "[$MODEL] ${DIR##*/} | ${PCT}% context${CACHE:+ | cache $CACHE}"
```

`chmod +x` 之后把 `statusLine.command` 指过去就完事。脚本里多次 `echo` 就是多行；ANSI 颜色能用；iTerm2、Kitty、WezTerm 里还能用 OSC 8 转义序列做可点击链接。脚本在本地跑，不消耗 API token。

![官方多行 status line 示例：模型、目录、分支、上下文进度条和花费](../../../assets/images/blog/claude-code-statusline-2.png)

*官方文档里的双行状态栏：第一行模型、目录、git 分支，第二行上下文进度条、花费和耗时。来源：code.claude.com/docs/en/statusline。*

## 接中转/API Key 时，这两个字段会「说谎」

文档里有两条容易被略过的说明。

**`cost.total_cost_usd` 是客户端按官方原价算的估算值。** 原文写的是「computed client-side at list price unless a `modelPricing` table is in effect」，并且「may differ from your actual bill」。Poixe AI 上 Claude 系列是官方价 8 折（例如 Opus 5.6 是 $3.20/$16.00 每百万 Token，原价 $4/$20），状态栏会按原价显示，等于把花费高估 25%。想让数字对得上账单，可以在设置里声明 `modelPricing` 表；否则就把它当相对进度看，别当发票。另外 `/clear` 会把花费归零，`/cost` 也不是账单——真实扣费看中转后台。

**`rate_limits` 只有订阅号才有。** 5 小时 / 7 天窗口只对 claude.ai Pro/Max/Ultra 订阅会话出现，或者出现在带消费限额的 Claude apps 网关上。API Key 接中转时这个对象根本不存在，所以 `jq` 一定要写 `// empty`，不然会打印出 `null%`。`spend_limit` 这组美元字段需要 Claude Code 和网关两端都到 v2.1.251（百分比）或 v2.1.284（美元）。

还有一个反直觉的点：本地会话里 `used_percentage` 的分母是**自动压缩窗口**，不是模型完整上下文窗口（v2.1.336 之前才是按 `context_window_size` 算）。所以进度条走到 100% 意思是「该压缩了」，不是「模型装不下了」。反过来，`prompt_cache` 所有 provider 都有，是判断中转质量最实在的指标：`warm` 变 false、`hit_ratio` 掉下来，多半是上游把前缀缓存打断了。

## 刷新时机与中转配置

脚本会在会话开始/恢复、每条助手消息之后、`/compact` 结束、权限模式或 vim 模式切换、`command` 改动、限额或缓存窗口到期时重跑；更新有 300ms 防抖，新触发会取消正在跑的旧脚本，不会卡界面。输出宽度用 `COLUMNS`、`LINES` 两个环境变量，别用 `stty size`。

中转场景一个文件搞定：

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.poixe.com",
    "ANTHROPIC_MODEL": "claude-sonnet-5-6"
  },
  "statusLine": { "type": "command", "command": "~/.claude/statusline.sh" }
}
```

Anthropic 协议客户端填 `https://api.poixe.com`，不带 `/v1`；模型 ID 是连字符写法（`claude-opus-5-6`、`claude-sonnet-5-6`）；`/v1/models` 在 2026-12-25 实测有 188 个模型，$5 起充。

## 参考来源

- Claude Code 文档，Customize your status line：https://code.claude.com/docs/en/statusline
- Claude Code 设置参考（`modelPricing`、`statusLine`）：https://code.claude.com/docs/en/settings-reference
- Claude Code costs 与提示缓存统计：https://code.claude.com/docs/en/costs
- Anthropic 定价文档：https://platform.claude.com/docs/en/about-claude/pricing（Opus 5.6 $4/$20、Sonnet 5.6 $2/$10，2026-12-25 核对）
- Poixe AI 定价：https://poixe.com/pricing · 模型列表 `https://api.poixe.com/v1/models`（188 个，2026-12-25 查询）
