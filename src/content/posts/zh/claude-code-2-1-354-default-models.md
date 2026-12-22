---
title: "Claude Code 2.1.354 升级：Opus 5.6 / Sonnet 5.6 成默认模型，6 个必查项与中转站锁定模型的方法（2026 年 12 月）"
pubDatetime: 2026-12-22T22:15:00Z
modDatetime: 2026-12-22T22:15:00Z
description: "Claude Code 2.1.354（2026 年 12 月 21 日）把 opus 别名指向 claude-opus-5-6、sonnet 指向 claude-sonnet-5-6，effort 重置为 medium，默认 Opus 变成需要数据保留的模型，几大云平台的默认模型也跟着变。附 6 个变更、ANTHROPIC_DEFAULT_OPUS_MODEL / SONNET / HAIKU 锁定变量，以及 Poixe AI 8 折的中转配置。"
tags: [claude-code, claude-opus-5-6, claude-sonnet-5-6, model-config, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-2-1-354-default-models-cover.png"
---

![Claude Code changelog 页面截图：2.1.354 把 Opus 5.6 / Sonnet 5.6 设为默认](../../../assets/images/blog/claude-code-2-1-354-default-models-cover.png)

*Claude Code 官方 changelog 页面（2026 年 12 月 23 日截取）：2.1.354（12 月 21 日）把 Opus 5.6 和 Sonnet 5.6 加成默认的 Opus、Sonnet 模型。*

**Claude Code 2.1.354（2026 年 12 月 21 日）改掉了两个主要别名的指向**：在大多数套餐和供应商上，`opus` 现在解析到 `claude-opus-5-6`，`sonnet` 解析到 `claude-sonnet-5-6`，都是 1M 上下文，价格维持 Anthropic 原价 $4/$20 和 $2/$10（每百万 Token）。之后的 2.1.355、2.1.356 只有 bug 修复。

这次不只是换了个默认模型，一共六处行为变了，真正容易踩的恰是那些不吭声的。

## 1. 别名换了，默认也换了

| 别名 | 2.1.354 之前 | 现在 |
|---|---|---|
| `opus` | Opus 5.5 | `claude-opus-5-6` |
| `sonnet` | Sonnet 5.5 | `claude-sonnet-5-6` |
| `default` | 原来是 Sonnet 的地方是 Sonnet 5.5 | Sonnet 5.6；非企业版里，Opus 默认在 `opus` 指向 5.6 的供应商上变 5.6 |
| `haiku` | Haiku 5.5 | Haiku 5.5（未变） |

Claude Code 的模型文档专门维护了一张别名版本历史表：从 v2.1.354 起 `opus` / `sonnet` 才解析到 5.6，之前的版本分别指向 4.8、5 或 5.5。

## 2. 账号里保存的选择会迁移，写死在 settings 里的 ID 不会

你账号里保存的 Opus 5.5 / Sonnet 5.5 选择会自动挪到 5.6（企业版要管理员先放开）。但 **settings 文件里写死的完整模型 ID 不会迁移**：配置里写着 `claude-opus-5-5` 就还是在 5.5。想临时退回旧模型：`/model claude-opus-5-5`。企业版上 5.6 默认是关的，管理员启用后 `opus`、`sonnet` 和保存的 5.5 选择才会用上 5.6，而默认值目前仍留在 Opus 5.5。

## 3. effort 重置为 medium，之前存的 auto-compact 窗口不保留

两个 5.6 模型默认 `medium` effort。你给 Opus 5.5 / Sonnet 5.5 存过的 effort 等级或 auto-compact 窗口**不会跟着迁移**，要用 `/effort` 和 `/autocompact` 重新设。这个版本还加了 Shift+Up/Down 调 effort（Apple Terminal 是 Ctrl+X 再按 `=` 或 `-`），但 Claude apps gateway 和关了 telemetry 的 Claude API 不支持。如果你之前在 5.5 + `high` effort 下调过质量或成本基线，现在测的已经是另一套参数了。

## 4. 默认 Opus 变成「需要数据保留」的模型

changelog 里最要紧的一句：默认 Opus 换成了需要数据保留的模型，除非你的组织被确认对该模型适用零数据保留（ZDR）；想留在 Opus 5.5，就设 `ANTHROPIC_DEFAULT_OPUS_MODEL`。如果你的 ZDR 流程没确认覆盖 Opus 5.6，就锁别名。Claude apps gateway 走的是另一条路：`auto_include_builtin_models` 干脆不带 Opus 5.6 和 Sonnet 5.6，管理员不把模型列进 `models` 就一直被拒。

## 5. 云平台：配额不足会失败或卡住，还有区域和 Mantle

![Claude Code changelog 2.1.354 的 Changed 条目截图，2026 年 12 月 23 日](../../../assets/images/blog/claude-code-2-1-354-default-models-2.png)

*2.1.354 的「Changed」列表，2026 年 12 月 23 日截取。*

- **Google Cloud 的 Agent Platform 和大多数 Bedrock 区域**一起切到了 5.6。没有新模型的配额时请求会失败或挂住——changelog 直接让你设 `ANTHROPIC_DEFAULT_OPUS_MODEL` 和 `ANTHROPIC_DEFAULT_SONNET_MODEL`。
- **Amazon Bedrock 的欧洲、日本、澳洲区域**没有 5.6 profile，暂时留在旧版 Opus 和 Sonnet；`ANTHROPIC_BEDROCK_REGION_PREFIX=global` 可以把所有模型切到 global profile。
- **Bedrock Mantle** 目前还没有 Opus 5.6 / Sonnet 5.6。
- **Microsoft Foundry** 默认模型改成 Sonnet 5.6：要么部署 `claude-sonnet-5-6`，要么设 `ANTHROPIC_DEFAULT_SONNET_MODEL`。
- 大多数 Bedrock 区域里 `sonnet` 和 `opusplan` 变成 Sonnet 5.6（原 4.5），Claude Platform on AWS 也变 5.6（原 4.6），这会**把 to-do list 关掉**，要留就设 `CLAUDE_CODE_ENABLE_TODO_TOOLS=1`。Bedrock 上终端和 VS Code 会话在没设模式时会以 auto 模式启动（`disableAutoMode: "disable"` 可关）。

## 6. 想把模型锁死，用这几条环境变量

这些就是 Claude Code 在第三方部署上锁模型的变量，走 LLM 网关同样生效，只要值是该网关提供的模型 ID：

| 变量 | 作用 |
|---|---|
| `ANTHROPIC_MODEL` | 本次会话的模型，优先级高于任何 settings 文件里的 `model` |
| `ANTHROPIC_DEFAULT_MODEL` | 新会话默认模型（v2.1.236+），只在没有任何文件设置 `model` 时生效 |
| `ANTHROPIC_DEFAULT_OPUS_MODEL` | `opus` 别名解析到哪个模型（Plan Mode 下的 `opusplan` 也用它） |
| `ANTHROPIC_DEFAULT_SONNET_MODEL` | `sonnet` 解析到哪个模型（非 Plan Mode 的 `opusplan` 也用它） |
| `ANTHROPIC_DEFAULT_HAIKU_MODEL` | `haiku` 和后台任务 |
| `CLAUDE_CODE_SUBAGENT_MODEL` | 子 agent、agent team 成员和工作流 agent 的默认模型 |
| `CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY=1` | 用网关的 `/v1/models` 填充 `/model` 选择器 |

`--model` 会同时覆盖环境变量和 settings 文件。`[1m]` 后缀只在模型支持 1M 窗口、而 Claude Code 认不出那个 ID 时才加——发送前后缀会被去掉。`ANTHROPIC_DEFAULT_OPUS_MODEL_NAME` / `..._DESCRIPTION` 在 `ANTHROPIC_BASE_URL` 指向网关时改变选择器里的显示；`..._SUPPORTED_CAPABILITIES` 只对 Bedrock、Vertex、Foundry 生效。

## Poixe AI 的中转配置

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_DEFAULT_OPUS_MODEL=claude-opus-5-6
export ANTHROPIC_DEFAULT_SONNET_MODEL=claude-sonnet-5-6
export ANTHROPIC_DEFAULT_HAIKU_MODEL=claude-haiku-5-5
```

base URL 不带 `/v1`（SDK 自己补 `/v1/messages`）。Poixe 的价格接口里 `claude-opus-5-6` 是 $4/$0.20/$5/$20，`claude-sonnet-5-6` 是 $2/$0.10/$2.50/$10，带一个 `0.8` 乘数，所以实际计费是：

| 模型 | 官方价（输入 / 缓存读 / 缓存写 5m / 输出） | Poixe AI 8 折 |
|---|---|---|
| Claude Opus 5.6 | $4.00 / $0.20 / $5.00 / $20.00 | **$3.20 / $0.16 / $4.00 / $16.00** |
| Claude Sonnet 5.6 | $2.00 / $0.10 / $2.50 / $10.00 | **$1.60 / $0.08 / $2.00 / $8.00** |

单位美元 / 百万 Token，2026 年 12 月 22 日核价；当天 `/v1/models` 返回 188 个 ID，`claude-opus-5-6`、`claude-sonnet-5-6` 都在，想留在旧 Opus 的话 `claude-opus-5-5` 也在。把 `ANTHROPIC_DEFAULT_OPUS_MODEL` 设成 `claude-opus-5-5`，正是 changelog 对数据保留问题给出的同一个把手。

## 该怎么看这次升级

没有哪里坏了，但第一周有三件事会让人愣一下：之前调好的 thinking effort 没了；`opus` 现在意味着更贵、自检更多（所以即使单价没变，Token 账单也会变）；数据保留要求跟着模型走、不跟着客户端走，中转没法替零保留组织变没。要跑无人值守的 agent，就别靠默认值，把别名显式锁好，另外先 `claude --version` 确认你当前装的到底是哪一版。

## 参考来源

- Claude Code changelog（2.1.354，2026-12-21）：https://code.claude.com/docs/en/changelog
- Claude Code 文档，Model configuration（别名、环境变量、版本历史）：https://code.claude.com/docs/en/model-config
- Claude Code 文档，Settings files and precedence：https://code.claude.com/docs/en/settings
- Claude Code GitHub 上的 CHANGELOG.md：https://github.com/anthropics/claude-code/blob/main/CHANGELOG.md
- Anthropic, Claude Opus 5.6 and Claude Sonnet 5.6 发布页：https://www.anthropic.com/claude-opus-5-6-and-sonnet-5-6
- Poixe AI 模型列表（2026-12-22 查，188 个 ID）：https://api.poixe.com/v1/models
- Poixe AI 价格页：https://poixe.com/pricing
- Poixe 文档，Claude Code 配置：https://docs.poixe.com/cn/use-cases/code/claude-code
