---
title: "不订阅也能用 Claude Code：中转 API Key、免费额度与真实费用（2026）"
pubDatetime: 2026-12-16T17:05:00Z
modDatetime: 2026-12-16T17:05:00Z
description: "不买 claude.ai 订阅怎么跑 Claude Code：把 ANTHROPIC_BASE_URL 指向 Anthropic 兼容中转，先用 CLI2API 免费额度，再按 8 折算清真实 token 成本。"
tags: [claude-code, api-gateway, pricing, free-models]
draft: false
ogImage: "../../../assets/images/blog/claude-code-without-subscription-cover.png"
---

![Poixe AI 免费模型页展示 Claude Code 与 Codex 的 CLI2API 免费资源](../../../assets/images/blog/claude-code-without-subscription-cover.png)

*截图：Poixe AI 免费模型页（2026-12-16 抓取）。Claude Code 有独立的 CLI2API 免费额度。*

用 claude.ai 账号登录 Claude Code 需要付费订阅：免费版不包含 Claude Code，Pro、Max、Ultra 分别是 **$20、$100、$200 每月**（Pro 按年付折合 $17/月）。但 Claude Code 同时也是一个标准的 API 客户端：只要设置 `ANTHROPIC_API_KEY` 和 `ANTHROPIC_BASE_URL`，它就能连上任何实现 Anthropic Messages 协议的端点。这就是「不订阅」的路线——按 token 付费，而不是按月付费。

下面把这条路的配置、免费额度和真实开销一次说清。

## 不订阅怎么跑 Claude Code

Poixe AI 的 Anthropic 兼容端点是 `https://api.poixe.com`。配置只有三个环境变量——注意 Anthropic 协议的 Base URL **不带 `/v1`**：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-5-5
claude
```

全程没有浏览器登录。Claude Code 检测到 `ANTHROPIC_API_KEY` 后会询问一次是否使用，确认后直接进入会话。终端界面、改文件、斜杠命令、`/resume` 都和订阅版一致，变的只是后端地址。

模型名要选对。这个平台上 Claude 系列用的是连字符 ID，例如 `claude-sonnet-5-5`、`claude-sonnet-5`、`claude-sonnet-4-6`；完整清单以实时 `/v1/models` 为准（写稿时为 186 个模型）。

## 花钱之前：先把免费额度用起来

Poixe AI 给编程代理单独开了 **CLI2API** 免费资源。其中 Claude Code 这一桶走 Anthropic Messages，Level 0 和已充值账号的额度相同：

| 限制项 | Claude Code（CLI2API） |
|---|---|
| 每分钟请求 | 10 rpm |
| 每天请求 | 200 rpd |
| 每分钟 Token | 100,000 tpm |
| 每天 Token | 2,000,000 tpd |

跑通配置、小规模重构、在真实仓库上试模型质量，这个额度够用；觉得合适再充值。作为对照，Codex 那一桶是 20 rpm / 1,000 rpd / 10M tpd。

两个提醒：平台明确说明免费资源仅用于测试与接入验证，不是有保障的生产服务，规则也可能调整；另外 106 个免费对话模型用的 `:free` 后缀**只能走 OpenAI Chat Completions**，不是 Claude Code 的路径——Claude Code 的免费入口是 CLI2API。

## 真实费用怎么算

所有上架模型都在官方 token 单价算出官方费用后，再打 **8.0 折**（即官方价 × 0.8）。以 2026 年 12 月价格表中的 Claude 模型为例（美元 / 1M tokens）：

| 模型 | 官方 输入 / 输出 | Poixe AI 输入 / 输出 |
|---|---|---|
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |
| claude-sonnet-5 | $3.00 / $15.00 | $2.40 / $12.00 |
| claude-sonnet-4-6 | $3.00 / $15.00 | $2.40 / $12.00 |

Claude Code 在后台非常吃 token：每一轮都会重发对话历史和系统提示词，官方接入须知也专门提醒过「只发一个 hi，实际计费可能上万 token」。按 `claude-sonnet-5-5` 单价粗算三档工作量：

| 工作量 | 输入 Token | 输出 Token | Poixe AI 费用 |
|---|---|---|---|
| 轻度（问几个问题） | 1M | 100k | $2.40 |
| 中度（小仓库改几处） | 3M | 300k | $7.20 |
| 重度（长时间 agent 会话） | 10M | 1M | $24.00 |

提示词缓存会显著改变结果。Poixe 会做缓存亲和性路由，Anthropic 响应里仍带 `cache_read_input_tokens` 和 `cache_creation_input_tokens`，命中缓存的输入按不同价格计费。真实开销请以控制台日志里的 `usage` 为准，别只信这张估算表。

## 订阅还是 API Key

| | claude.ai 订阅 | 用 API Key 走 Poixe AI |
|---|---|---|
| 入口成本 | Pro $20/月、Max $100/月、Ultra $200/月 | $5 起充 |
| 计费方式 | 5 小时滚动 + 每周限额，Claude 各端共用 | 按 token 计费，官方价 8 折 |
| 可用模型 | Claude 系列 | Claude 等 186 个模型，一个 Key 通用 |
| 限额 | 用量软上限 | 按账号等级限速，默认无消费上限 |
| 付款 | 信用卡 | 信用卡、支付宝、加密货币（Stripe） |

想账单固定、有明确额度上限，订阅更省心；想按量付费、按任务换模型（Claude 做规划、便宜模型做批量改写），或者把同一个 Key 同时给 Codex CLI 用，API 路线更灵活。注意默认没有消费上限，记得在控制台看用量和日志。

## 配置清单与常见报错

1. **`Invalid API Key · Please run /login`**：Claude Code 没读到环境变量。确认当前 shell 里 `ANTHROPIC_API_KEY` 和 `ANTHROPIC_BASE_URL` 已导出；改了 `~/.bashrc` 要重开终端。
2. **400 `context_management: Extra inputs are not permitted`**：新版 Claude Code（2.1.22/2.1.23）与网关 schema 不一致。升级到 2.1.27 及以上，或设置 `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1`。
3. **长时间请求卡在 120 秒**：主接口在 Cloudflare 后面，有 120 秒超时，超时可能返回 HTML 页而不是 JSON。长会话请用流式，或改用文档里的直连/备用接口。
4. **模型名不对**：Claude Code 要选 Anthropic 格式的模型，例如 `claude-sonnet-5-5`，别写成 OpenAI 风格的 ID。

## TL;DR

| 想要什么 | 怎么做 |
|---|---|
| 零花费先试 Claude Code | CLI2API 的 Claude Code 免费桶（200 次/天，2M token/天） |
| 按 token 付费、不交月费 | `ANTHROPIC_BASE_URL=https://api.poixe.com` + Key，$5 起充 |
| 固定月费 | Pro $20 / Max $100 / Ultra $200 订阅 |

## 参考来源

- Claude 订阅与价格（Pro $20、年付 $17，Max $100，Ultra $200；Claude Code 仅付费计划包含）：https://claude.com/pricing
- Claude Code 官方安装与鉴权文档：https://code.claude.com/docs/en/setup
- Poixe AI Claude Code 接入文档：https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI 免费模型与 CLI2API 配额：https://poixe.com/products/free
- Poixe AI 计费与 8 折说明：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe AI 价格页（2026-12-16 快照）：https://poixe.com/pricing
- Poixe AI 模型命名与 `:free` 规则：https://docs.poixe.com/cn/api-reference/introduction/model-naming
- Poixe AI Base URL 与 120 秒超时：https://docs.poixe.com/cn/api-reference/introduction/base-url
