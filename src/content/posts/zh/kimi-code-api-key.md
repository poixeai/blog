---
title: "Kimi Code API Key 怎么获取：套餐价格、Base URL 与 Claude Code / Codex CLI / OpenCode 配置（2026）"
pubDatetime: 2026-12-18T22:10:00Z
modDatetime: 2026-12-18T22:10:00Z
description: "Kimi Code 的 API Key 不是按量付费：它随 Kimi 会员套餐提供（Plus 起 ¥79/月）。本文整理 2026 年 12 月的套餐价格、与 Claude Code 订阅的对比、api.kimi.com/coding 的 Base URL、Claude Code / Codex CLI / OpenCode 三套配置，以及 401、model not found、子 Agent 报错的排查表。"
tags: [kimi, kimi-code, claude-code, codex-cli, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/kimi-code-api-key-cover.png"
---

![Kimi Code 套餐页：Plus ¥79、Pro ¥159、Max ¥559、Ultra ¥1,119 每月，当前为年付切换状态](../../../assets/images/blog/kimi-code-api-key-cover.png)

*Kimi Code 套餐页，2026-12-19 截图：四个档位，年付开关已选中，卡片上显示的是折后月均价。*

搜「Kimi Code API Key」出来的页面，默认你已经知道自己在买什么。但 Kimi Code 并不是月之暗面的按量付费 API：你在 Kimi Code 控制台创建的 Key，只有会员在有效期内才能用，额度与 Kimi App 共用，自己的 Base URL 是 `api.kimi.com/coding`，而不是大多数教程里还在写的 `api.moonshot.cn`。

下面把这份 Key 到底能干什么、2026 年 12 月的套餐多少钱、Claude Code / Codex CLI / OpenCode 怎么填，以及填完就会遇到的几个报错一次说清。

## Kimi Code API Key 到底是什么

月之暗面有三条产品线，官方文档专门提醒要分清：

| 产品 | 计费方式 | Key / 入口 |
|---|---|---|
| Kimi 会员 + Kimi Code | 订阅（月付 / 年付） | Kimi Code 控制台创建 API Key，与会员共用额度 |
| Kimi 开放平台（API） | 按 Token 用量计费 | 在 platform.kimi.ai 单独创建 Key |
| Kimi App / 网页版 | 包含在会员里 | 不涉及 Key |

Kimi Code API Key 在 [Kimi Code 控制台](https://www.kimi.com/code/console) 创建。文档写明：最多可建 **5 个** Key，Key **只在创建时完整显示一次**；所有登录设备和 API Key 共用同一套额度，超过 30 天不活跃的设备会自动解绑，重新 `/login` 即可恢复。

新套餐取消了每周额度限制。按[会员权益文档](https://www.kimi.com/code/docs/kimi-code/membership.html)，新会员保留**每 5 小时的滚动频率窗口**和**月总额度**，月额度用完后 Kimi Code 会冻结，等重置或升级。Go 档没有 Kimi Code 额度，写代码要从 Plus 起。

## Kimi Code 套餐与价格（2026 年 12 月）

价格取自 [kimi.com/code](https://www.kimi.com/code/)，2026-12-19 抓取，页面以人民币计价：

| 套餐 | 月付 | 年付（折合每月） | 年付总价 |
|---|---|---|---|
| Plus | ¥79 | ¥99 | ¥948 |
| Pro | ¥159 | ¥199 | ¥1,908 |
| Max | ¥559 | ¥699 | ¥6,708 |
| Ultra | ¥1,119 | ¥1,399 | ¥13,428 |

比价格更重要的是档位解锁的模型。按[模型配置文档](https://www.kimi.com/code/docs/kimi-code/models.html)：

| 模型 ID | 上下文 | 最低档位（新套餐） |
|---|---|---|
| `k3.1-pro` | Plus 为 262,144；Pro 及以上 1,048,576 | Plus |
| `k3.1-pro-highspeed` | 1,048,576 | Pro |
| `kimi-for-coding`（K2.8 Preview） | 1,048,576 | Plus |
| `kimi-for-coding-highspeed`（K2.7 Code Highspeed） | 262,144 | Pro |
| `k3`、`k3-256k` | 2026-12-18 20:00（北京时间）起从 Kimi Code 下线 | — |

两个坑：`k3.1-pro` 只支持思考模式，关掉思考的请求直接回 HTTP 400；模型 ID 拼错不会报错，会静默兜底到无思考的 K2.8 Preview。想要 1M 上下文，得在 Pro 及以上档位把模型写成 `k3.1-pro[1m]`。

## Kimi Code 和 Claude Code 订阅对比

对照 Anthropic 的 [claude.com/pricing](https://claude.com/pricing)（美元，2026-12-19 抓取）：

| 套餐 | 价格 | 包含 |
|---|---|---|
| Claude Free | $0 | 每 5 小时、每周有限额度 |
| Claude Pro | $20/月（年付折合 $17/月，预付 $200） | Claude Code，5 小时 + 每周限额 |
| Claude Max | $100/月 | 5 倍 Pro 用量，每月 $100 API 额度 |
| Claude Ultra | $200/月 | 10 倍 Pro 周用量，认证账号无 5 小时限制 |

Kimi Code 的 Plus 档 ¥79（约 $11）在标价上低于 Claude Pro，而且把 Claude 的「每周限额」换成了「月总额度」。够不够用取决于你一周有多少 Agent 活——Kimi 套餐扣的是「credits」，没有公开的 Token 数字，最实在的比法是在最低档跑一周常规任务，盯着控制台的剩余额度看。

订阅打满后可以买「加油包」：单次最低 ¥25，每日最多 10 次、累计 ¥3,000，余额上限 ¥10,000；单价近似开放平台 API 价，仅订阅会员可充。

![Kimi API 开放平台定价页的 K3 价格表：kimi-k3.1-pro 输入 $2、输出 $10 每百万 Token](../../../assets/images/blog/kimi-code-api-key-2.png)

*按量付费那一侧：Kimi 开放平台定价页，2026-12-19 截图，`kimi-k3.1-pro` 输入 $2 / 输出 $10 每百万 Token，`kimi-k3` 为 $3 / $15。*

## Base URL 一览

Kimi Code API 同时支持 OpenAI 和 Anthropic 两种协议，国内与海外账号域名不同：

| 协议 | 国内 | 海外 |
|---|---|---|
| OpenAI（Responses / Chat Completions） | `https://api.kimi.com/coding/v1` | `https://api.kimi.ai/coding/v1` |
| Anthropic 兼容 | `https://api.kimi.com/coding/` | `https://api.kimi.ai/coding/` |

注意 Anthropic 地址末尾带斜杠，OpenAI 地址带 `/v1`。支持 Responses API 的工具优先走原生 Responses，流式、reasoning 和 function calling 都支持，Codex CLI 不需要本地协议转换。

## Claude Code 配置

把下面内容写进 `~/.claude/settings.json`（Windows 为 `C:\Users\<用户名>\.claude\settings.json`），重启 Claude Code 后输入 `/status`，看到 Base URL 是 `https://api.kimi.com/coding/` 即生效：

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.kimi.com/coding/",
    "ANTHROPIC_API_KEY": "你的 Kimi Code Key",
    "ANTHROPIC_MODEL": "k3.1-pro",
    "ANTHROPIC_DEFAULT_FABLE_MODEL": "k3.1-pro",
    "ANTHROPIC_DEFAULT_OPUS_MODEL": "k3.1-pro",
    "ANTHROPIC_DEFAULT_SONNET_MODEL": "k3.1-pro",
    "ANTHROPIC_DEFAULT_HAIKU_MODEL": "k3.1-pro",
    "CLAUDE_CODE_SUBAGENT_MODEL": "k3.1-pro",
    "CLAUDE_CODE_EFFORT_LEVEL": "high",
    "CLAUDE_CODE_AUTO_COMPACT_WINDOW": "262144",
    "CLAUDE_CODE_MAX_CONTEXT_TOKENS": "262144"
  }
}
```

官方文档特别提醒三点。第一，`settings.json` 里的 `env` 会**覆盖**终端里 export 的同名变量，之前配过别家中转残留的 `ANTHROPIC_BASE_URL` 会悄悄生效，要清掉。第二，Claude Code 的标题生成、摘要、子 Agent 会调用不同档位，`ANTHROPIC_DEFAULT_*` 每个槽位和 `CLAUDE_CODE_SUBAGENT_MODEL` 都要填，否则后台任务静默失败。第三，`CLAUDE_CODE_AUTO_COMPACT_WINDOW` 和 `CLAUDE_CODE_MAX_CONTEXT_TOKENS` 要和你买的上下文一致：Plus 填 `262144`，Pro 及以上的 `k3.1-pro[1m]` 填 `1048576`。

会话里用 `/effort` 切思考档位：Claude Code 的 `medium` / `high` 都映射到 Kimi 的 `high`，`xhigh` / `max` 映射到 `max`。

## Codex CLI 与 OpenCode

**Codex CLI** 在 `~/.codex/config.toml` 里加 provider：

```toml
model = "k3.1-pro"
model_provider = "kimi"
web_search = "live"
model_catalog_json = "~/.codex/models.json"

[model_providers.kimi]
name = "Kimi"
base_url = "https://api.kimi.com/coding/v1"
env_key = "KIMI_API_KEY"
wire_api = "responses"
```

在 shell 里 export `KIMI_API_KEY`（`env_key` 填的是变量名，不是 Key），并在 `models.json` 里按文档声明 `k3.1-pro` 这个 slug、1,048,576 上下文和 `["text", "image"]` 输入；不写这个文件 Codex 会报 `Model metadata not found`。

**OpenCode** 不用改配置文件：运行 `opencode auth login`，选 **Kimi For Coding**，粘贴 Key，进入后 `/models` 选 `k3.1-pro`，`/variants` 切思考档位。

## 常见报错排查

| 现象 | 原因 | 解决 |
|---|---|---|
| 401 鉴权错误 | Key 不对，或者拿的是开放平台的 Key | 在 Kimi Code 控制台重新创建，Key 只显示一次 |
| 提示 `model not found` | 模型变量拼错或带了多余引号 | 用精确 ID：`k3.1-pro`、`k3.1-pro-highspeed`、`kimi-for-coding` |
| 改完配置后回答变笨 | 模型 ID 写错，静默兜底到无思考 K2.8 Preview | 重新核对模型名 |
| 后台任务 / 子 Agent 报错 | 少了 `ANTHROPIC_DEFAULT_HAIKU_MODEL`、`FABLE` 或 `CLAUDE_CODE_SUBAGENT_MODEL` | 补齐所有档位变量 |
| 关闭思考后 HTTP 400 | `k3.1-pro` 仅支持思考模式 | 保留思考，改用 `low` 档 |
| 报上下文超限 | 压缩窗口设得比套餐允许的大 | Plus 用 262144；Pro 及以上配合 `k3.1-pro[1m]` 用 1048576 |
| 12 月 18 日后模型消失 | `k3`、`k3-256k` 已从 Kimi Code 下线 | 换成 `k3.1-pro` |

## 不想订阅的话

[Kimi 开放平台](https://platform.kimi.ai/docs/pricing/chat)是按量付费、没有套餐的：`kimi-k3.1-pro` 输入 $2 / 输出 $10 每百万 Token（缓存输入 $0.20），`kimi-k3` 为 $3 / $15，批量任务按标价 60%。用的是 platform.kimi.ai 单独创建的平台 Key，不是 Kimi Code 控制台那把。

如果想一把 Key 跑多家模型，中转站如 [Poixe AI](https://poixe.com/pricing) 在 `https://api.poixe.com/v1`（OpenAI 格式）和 `https://api.poixe.com`（Anthropic Messages，不带 `/v1`）提供 185 个模型，官方价 8 折，$5 起充。截至 2026 年 12 月 19 日，它的模型列表里还有 `kimi-k3`，但没有 `kimi-k3.1-pro`——迁移前先查一次 `/v1/models`。

## 参考来源

- Kimi Code 会员权益：https://www.kimi.com/code/docs/kimi-code/membership.html（2026-12-19 访问）
- Kimi Code 模型配置：https://www.kimi.com/code/docs/kimi-code/models.html（2026-12-19 访问）
- Kimi Code 的 Claude Code 接入文档：https://www.kimi.com/code/docs/third-party-tools/claude-code.html（2026-12-19 访问）
- Kimi Code 的 Codex 接入文档：https://www.kimi.com/code/docs/third-party-tools/codex.html（2026-12-19 访问）
- Kimi Code 的 OpenCode 接入文档：https://www.kimi.com/code/docs/third-party-tools/opencode.html（2026-12-19 访问）
- Kimi Code 套餐页：https://www.kimi.com/code/（2026-12-19 截图）
- Kimi 开放平台定价：https://platform.kimi.ai/docs/pricing/chat（2026-12-19 截图）
- Kimi 开放平台产品对比：https://platform.kimi.ai/docs/guide/product-plans（2026-12-19 访问）
- Claude 套餐与定价：https://claude.com/pricing（2026-12-19 截图）
- Poixe AI 价格与模型列表：https://poixe.com/pricing、https://api.poixe.com/v1/models（2026-12-19 核对）
