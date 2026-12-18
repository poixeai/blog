---
title: "GitHub Copilot 和 Claude Code 哪个更划算？2026 年 AI Credits、订阅与按量计费算一笔账"
pubDatetime: 2026-12-18T10:05:00Z
modDatetime: 2026-12-18T10:05:00Z
description: "GitHub Copilot 现在按 Token 计费，用 AI Credits 结算：Pro $10 含 $15 用量，Max $100 含 $200。和 Claude Code 的 Pro/Max/Ultra 订阅、以及打 8 折的按量 API Key 放一起比，每百万 Token 实际多少钱、每月用多少该选哪条路，一张表说清。"
tags: [github-copilot, claude-code, pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/github-copilot-vs-claude-code-cost-cover.png"
---

![GitHub Copilot 套餐页：Free、Pro、Pro+、Max 四档价格](../../../assets/images/blog/github-copilot-vs-claude-code-cost-cover.png)

*GitHub Copilot 套餐页，2026-12-18 截图：Free、Pro $10、Pro+ $39、Max $100，每档都带每月的 GitHub AI Credits 额度。来源：github.com/features/copilot/plans。*

GitHub Copilot 和 Claude Code 现在不是两家「包月订阅」的对比了。Copilot 改成按 Token 用 **GitHub AI Credits** 结算，单价就是各家模型厂商公布的官方价；Claude Code 则一边是包月订阅，一边是纯按量的 API 客户端。把三种计费放在同一页上算，「哪个更便宜」就变成了算术题——而且答案会随你每月用量翻好几次。

## Copilot 现在怎么收费

核对自 GitHub 的[套餐页](https://github.com/features/copilot/plans)和[按量计费文档](https://docs.github.com/en/copilot/concepts/billing-and-usage/individuals/billing)（2026-12-18）：

| 套餐 | 月费 | 基础额度 | Flex 额度 | 总 Credits | 对应官方价用量 |
|---|---|---|---|---|---|
| Free | $0 | 仅有限额度 | — | 有限对话/Agent | 仅入门模型 |
| Pro | $10 | 1,000 | 500 | 1,500 | $15 |
| Pro+ | $39 | 3,900 | 3,100 | 7,000 | $70 |
| Max | $100 | 10,000 | 10,000 | 20,000 | $200 |
| Business | $19 / 席 | 1,900 / 人（共享池） | — | 1,900 / 人 | $19 |
| Enterprise | $39 / 席 | 3,900 / 人（共享池） | — | 3,900 / 人 | $39 |

1 Credit = $0.01，Token 按模型官方单价折成 Credit。Copilot 的[模型价格表](https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing)里，Claude Sonnet 5.5 是 $2 输入 / $10 输出（每百万 Token），Claude Fable 5.2 是 $8 / $40，GPT-6.3 Astra 是 $8 / $40，和 Anthropic、OpenAI 自己公布的数字一样。所以 Copilot 本质是个「带赠送的预付费 API 钱包」：花 $1 按官方价能买到 $1.50 的 Token（Pro）、$1.79（Pro+）、$2.00（Max），Business、Enterprise 和超出额度的部分则正好是 $1.00。

这个赠送能不能拿到手，取决于三条规则：

- **额度按月清零。** 没用完的 Credit 每月 1 日 00:00 UTC 作废；先扣基础额度，再扣 Flex 额度。
- **Flex 额度不是合同承诺。** GitHub 写明它可变、「可能随时间调整」；基础额度才等于套餐价。
- **超额按官方价计费。** 超出部分 $0.01/Credit，等于官方价原价，比打 8 折的按量 API 贵 25%。

代码补全和 next edit 不扣 Credit，付费套餐无限用；对话、Copilot CLI、云端 Agent、Spaces、Spark、第三方编程 Agent 和代码审查都要扣。代码审查每单平均 $0.25（Lite）、$1.50（Balanced）、$10（Max），还要另算 GitHub Actions 分钟数。另有两个折扣：自动选模型打 9 折，Copilot Fusion 用到 2026-12-31 打 7 折。

## Claude Code 怎么收费

Claude Code 有两条付款通道：

- **订阅**：Claude Pro $20/月、Max $100/月、Ultra $200/月（Pro 年付 $17/月）。免费版 Claude 不含 Claude Code。给的是用量窗口，不是 Token 账单。
- **API Key**：按 Anthropic 官方价逐 Token 付费，或者走中转（以 Poixe AI 为例）**官方价 × 0.8（8.0 折）**，$5 起充。Claude Code 读 `ANTHROPIC_BASE_URL` 和 `ANTHROPIC_API_KEY`（或 `ANTHROPIC_AUTH_TOKEN`），把 base URL 设成 `https://api.poixe.com` 就能用下面这些模型。不花钱之前，CLI2API 免费桶还兜着 Claude Code：10 次/分钟、200 次/天、200 万 Token/天。

| 模型 | 官方价（输入 / 输出，每百万 Token） | Poixe 8 折 |
|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |
| `claude-opus-5-5` | $4.00 / $20.00 | $3.20 / $16.00 |
| `claude-fable-5-2` | $8.00 / $40.00 | $6.40 / $32.00 |

## 每百万 Token 实际多少钱

以 Claude Sonnet 5.5（官方价 $2 / $10）为标尺，假设套餐内额度全部用完：

| 路径 | 折算输入 / 输出（每百万 Token） | 每 $1 买到官方价 Token |
|---|---|---|
| Anthropic 官方价，按量 | $2.00 / $10.00 | $1.00 |
| Copilot Pro | $1.33 / $6.67 | $1.50 |
| Copilot Pro+ | $1.11 / $5.57 | $1.79 |
| Copilot Max | $1.00 / $5.00 | $2.00 |
| Poixe API 打 8 折 | $1.60 / $8.00 | $1.25 |

账面上，Copilot 的大套餐是买 Sonnet Token 最便宜的方式，比 8 折中转还低。问题在于 Credit 只能在 Copilot 的地盘里花——这是工作流问题，不是价格问题。

## 按每月用量找盈亏平衡点

设每月用量按官方价折算为 *L*，同样用掉 *L*：

| 每月用量（官方价） | 最便宜的方式 | 实际月支出 |
|---|---|---|
| $12.50 以下 | 按量 API，8 折 | 0.8 × L |
| $12.50 – $25 | Copilot Pro | $10 – $20 |
| $25 – $48.75 | 按量 API，8 折 | $20 – $39 |
| $48.75 – $131 | Copilot Pro+ | $39 – $100 |
| $131 – $500 | Copilot Max | $100 – $400 |
| $500 以上 | 按量 API，8 折 | 0.8 × L |

举两个数：每月 $100 的官方价用量，Copilot Pro+ 花 $69（$70 额度刚好够），Max $100，8 折 API $80；每月 $200，Max $100，Pro+ $169，API $160。低于 $12.50 时 API 胜出，纯粹因为 Copilot 最便宜的付费套餐也是 $10 起步。

## 这笔账没算进去的东西

Copilot 的 Credit 只能在 Copilot 界面里花：VS Code、Visual Studio、JetBrains、Eclipse、Xcode 里的对话和 Agent 模式，GitHub.com、Copilot CLI、云端 Agent 和第三方编程 Agent。你没法让 Claude Code CLI、Codex CLI 或自己的脚本去刷 Copilot 的 Credit 余额——它们要的是 API Key。所以 Claude Code CLI 的用量，无论 Copilot 里囤了多少额度，都不覆盖。

Copilot 确实可以在 GitHub 上跑 Anthropic 的 Claude 编程 Agent（Claude Agent SDK，公开预览；Sonnet 4.6、Sonnet 5、Opus 4.8、Fable 5.1/5.2）和 OpenAI 的 Codex Agent（GPT-5.3-Codex、GPT-5.4 nano），挂在你的 Copilot 订阅上异步干活、提 PR，消耗 AI Credit 和 Actions 分钟数——但那是云端 Agent，不是本地电脑上的 Claude Code。

![GitHub Docs 的 GitHub AI Credits allowance by plan 表格](../../../assets/images/blog/github-copilot-vs-claude-code-cost-2.png)

*GitHub 按量计费文档里的额度表：Pro $10 → 1,500 Credits，Pro+ $39 → 7,000，Max $100 → 20,000。来源：docs.github.com，2026-12-18。*

## 到底该买哪个

- **主要在 VS Code 里用补全、偶尔聊聊**——先用 Copilot Free（每月 2,000 次补全、入门模型），不够再升 Pro。补全不扣 Credit，正是这个计费模式里最便宜的一块。
- **每天跑 Claude Code 或 Codex CLI，想两把工具共用一个 Key**——走中转。8 折、$5 起充，Claude Code 免费桶（200 次/天）够覆盖轻量日子。可参考[不订阅也能用 Claude Code](https://poixeai.github.io/blog/posts/zh/claude-code-without-subscription/)和[一个 API Key 同时给 Claude Code 和 Codex CLI](https://poixeai.github.io/blog/posts/zh/using-one-api-key-for-claude-code-and-codex-cli/)。
- **团队**——Copilot Business $19/席，含 1,900 共享 Credit，等于官方价原值没有赠送，超额也是原价。
- **在 Copilot 里做重度 Agent、每月官方价用量超过约 $130**——Max 是本页每 Token 最便宜的。但如果同样的活是在 Claude Code CLI 里干的，Max 跟你没关系。

## 参考来源

- GitHub Copilot 套餐与价格（Free / Pro $10 / Pro+ $39 / Max $100）：https://github.com/features/copilot/plans
- 个人按量计费文档（Credits 表、1 Credit = $0.01、基础/Flex 额度、每月清零）：https://docs.github.com/en/copilot/concepts/billing-and-usage/individuals/billing
- GitHub Copilot 模型与价格（逐 Token 价目、代码审查估算、30% / 10% 折扣）：https://docs.github.com/en/copilot/reference/copilot-billing/models-and-pricing
- Plans for GitHub Copilot（Business $19、Enterprise $39、共享 Credit 池）：https://docs.github.com/en/copilot/get-started/plans-for-github-copilot
- 第三方编程 Agent（Claude、Codex；公开预览）：https://docs.github.com/en/copilot/concepts/agent-capabilities/about-agents/about-third-party-coding-agents
- Claude 套餐与价格（Pro $20 / 年付 $17、Max $100、Ultra $200）：https://claude.com/pricing
- Poixe AI 价格与 8.0 折规则：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe AI Claude Code 接入文档与 CLI2API 免费额度：https://docs.poixe.com/cn/use-cases/code/claude-code · https://poixe.com/products/free
- Poixe AI 价格核对（2026-12-18 价格数据）：https://poixe.com/pricing
