---
title: "Claude Code 配置 DeepSeek：API Key、ANTHROPIC_BASE_URL 与模型名怎么写（2026）"
pubDatetime: 2026-12-17T06:00:00Z
modDatetime: 2026-12-25T08:35:00Z
description: "Claude Code 接 DeepSeek 不用装路由器：DeepSeek 官方自带 Anthropic 格式接口。环境变量怎么配、deepseek-flash 和 deepseek-v4-pro 选哪个、错峰价格，以及常见报错怎么修。"
tags: [claude-code, deepseek, api-gateway, configuration]
draft: false
ogImage: "../../../assets/images/blog/claude-code-deepseek-setup-cover.png"
---

![DeepSeek API 文档「Integrate with Claude Code」页面的环境变量配置](../../../assets/images/blog/claude-code-deepseek-setup-cover.png)

*DeepSeek 官方的 Claude Code 接入文档，2026-12-17 截图。来源：api-docs.deepseek.com。*

想把 Claude Code 的终端界面跑在 DeepSeek 上，不需要装协议转换器，也不用本地再起一个代理进程。DeepSeek 自己就提供了 Anthropic 兼容接口，所以要改的只是几个环境变量，再加上一个选择题：模型名填哪个。

下面就是 DeepSeek 文档里的配置写法、两个模型现在的报价，以及「配了却用不了」通常出在哪。

## 你改的到底是什么

Claude Code 永远把 Anthropic Messages 请求发到 `ANTHROPIC_BASE_URL` 指向的地址。DeepSeek 的 Anthropic 格式接口在 `https://api.deepseek.com/anthropic`，直接吃这个协议——DeepSeek 的「Models & Pricing」页上，`deepseek-flash` 和 `deepseek-v4-pro` 两行的「Anthropic API」都打了勾。中间没有任何格式转换：工具调用、思考块、流式事件都按 Claude Code 期望的形状返回。

同一份文档的左侧「Agent Integrations」里列着 Claude Code、Codex、OpenCode、OpenClaw、Hermes 等一堆 agent——Claude Code 是被官方正式支持的接法，不是什么野路子。

## 环境变量怎么配

macOS、Linux、WSL 用 DeepSeek 文档给的这一段：

```bash
export ANTHROPIC_BASE_URL=https://api.deepseek.com/anthropic
export ANTHROPIC_AUTH_TOKEN=<你的 DeepSeek API Key>
export ANTHROPIC_MODEL=deepseek-flash[1m]
export ANTHROPIC_DEFAULT_OPUS_MODEL=deepseek-flash[1m]
export ANTHROPIC_DEFAULT_SONNET_MODEL=deepseek-flash[1m]
export ANTHROPIC_DEFAULT_HAIKU_MODEL=deepseek-flash
export CLAUDE_CODE_SUBAGENT_MODEL=deepseek-flash
export CLAUDE_CODE_EFFORT_LEVEL=max
export CLAUDE_CODE_AUTO_COMPACT_WINDOW=786432
```

Windows PowerShell 把 `export` 换成 `$env:` 即可，然后 `cd` 进项目跑 `claude`。

### 用 ANTHROPIC_AUTH_TOKEN 还是 ANTHROPIC_API_KEY

两个 Claude Code 都认：DeepSeek 的 Claude Code 页面用 `ANTHROPIC_AUTH_TOKEN`，它的 Anthropic API 通用指南用 `ANTHROPIC_API_KEY`。选一个，且在**当前终端**里生效。最常见的坑是 `~/.bashrc` 里还留着以前别家服务的 `ANTHROPIC_API_KEY`，结果配置明明没错却报 `Invalid API Key`——两个变量同时存在时，把不用的那个 `unset` 掉。

### 为什么要写模型覆盖

Claude Code 内部会按 Opus、Sonnet、Haiku 三档发请求，还有单独的 subagent 模型。换成非 Claude 后端，这几档得自己映射：主力档用 `deepseek-flash[1m]`，Haiku 档和 subagent 用不带后缀的 `deepseek-flash`。DeepSeek 服务端也会兜底映射未知的 `claude-*` 名字（`claude-opus*` → `deepseek-v4-pro`，`claude-sonnet*` / `claude-haiku*` → `deepseek-flash`），但写明白更好排查。

## 两个模型名分别是什么

| 模型 ID | 实际版本 | 上下文 | 最大输出 | 视觉 |
|---|---|---|---|---|
| `deepseek-flash` | DeepSeek-V4.1-Flash-1214 | 1M | 384K | 支持 |
| `deepseek-v4-pro` | DeepSeek-V4-Pro-0813 | 1M | 384K | 不支持 |

两个都支持思考 / 非思考模式（默认开思考），最大输出 384K。并发上限 `deepseek-flash` 是 2,500、`deepseek-v4-pro` 是 500。

两个命名细节：`[1m]` 后缀是 DeepSeek **自家接口**的 1M 上下文简写；旧名 `deepseek-v4-flash`、`deepseek-v4-flash-vision-exp` 仍被接受，但请求已经转到 V4.1-Flash-1214、按 Flash 价计费。跑编程 agent 时 DeepSeek 文档自己把各档都指向 `deepseek-flash`——Pro 贵 3–4 倍，而且没有视觉。

![DeepSeek 模型与价格页，deepseek-flash 与 deepseek-v4-pro 的错峰/高峰价](../../../assets/images/blog/claude-code-deepseek-setup-2.png)

*DeepSeek「Models & Pricing」截图，2026-12-17：缓存命中、未命中与输出价，分错峰和高峰。来源：api-docs.deepseek.com。*

## 多少钱

DeepSeek 按每百万 token 美元计价，**高峰时段是错峰的 2 倍**。高峰为 UTC 周一至周五 01:00–04:00、06:00–10:00（中国法定节假日除外），其余时间都算错峰。

| 每百万 token（官方） | `deepseek-flash` 错峰 | `deepseek-flash` 高峰 | `deepseek-v4-pro` 错峰 | `deepseek-v4-pro` 高峰 |
|---|---|---|---|---|
| 输入 · 缓存命中 | $0.003 | $0.006 | $0.022 | $0.044 |
| 输入 · 缓存未命中 | $0.15 | $0.30 | $0.66 | $1.32 |
| 输出 | $0.60 | $1.20 | $1.98 | $3.96 |

算一次真实任务：20 万输入 token（80% 缓存命中）+ 1 万输出，`deepseek-flash` **错峰约 $0.0125、高峰约 $0.025**；同样 token 量在 Claude Sonnet 5.5 上按官价是 $0.50（Poixe 8 折后 $0.40）。差距主要在缓存命中价：$0.003/百万，比 Sonnet 官价低两个数量级。

## 走中转站也一样能配

Poixe AI 的 Anthropic Messages 地址是 `https://api.poixe.com`（**不带 `/v1`**），计费是**官方价 × 0.8**。2026-12-17 实测它的 `/v1/models` 有 **186 个模型**（2026-12-25 为 188 个），其中就有 `deepseek-flash`、`deepseek-v4-flash`、`deepseek-v4-pro`。写法一样，但**模型名要带厂商前缀**：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=deepseek/deepseek-flash
claude
```

走中转时模型名不能直接用 `/v1/models` 里的裸 ID——裸 ID 在 Anthropic Messages 端点会报 `400 Model deepseek-flash is not allowed for provider default under relay format anthropic_messages`，要写 `厂商/模型名`（`deepseek/deepseek-flash`），详见[《Claude Code 接 DeepSeek 报 400》](https://poixeai.github.io/blog/posts/zh/claude-code-deepseek-model-prefix/)。`[1m]` 是 DeepSeek 官方接口的简写，别抄过来。Poixe 按「用户 + 模型」做提示缓存亲和，重复上下文照样按缓存命中价计费；一个余额可以同时调 Claude、GPT、Gemini，$5 起充，主接口单请求 120 秒超时。

## 配了用不了的几种情况

| 现象 | 多半是 | 怎么修 |
|---|---|---|
| `Invalid API Key · Please run /login` | 变量没在当前 shell 导出，或残留了别家的 `ANTHROPIC_API_KEY` | 在当前终端重新 export，`unset` 冲突变量 |
| `model not found` / 404 | 抄了 `[1m]` 后缀，或模型名不在该接口列表里 | 用 `deepseek-flash` / `deepseek-v4-pro`；走中转去 `/v1/models` 抄 ID |
| 每个请求都 404 | Base URL 少了路径 | DeepSeek 要 `https://api.deepseek.com/anthropic`，Poixe 只写域名 |
| `400 context_management: Extra inputs are not permitted` | Claude Code 版本比网关 schema 新 | 升级 Claude Code，或设 `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1` |
| 长请求 120 秒断 | Poixe 主接口的超时 | 开流式；详见中转站超时文档 |

## TL;DR

| 需求 | 配置 |
|---|---|
| DeepSeek 直连、1M 上下文 | `ANTHROPIC_BASE_URL=https://api.deepseek.com/anthropic`，`ANTHROPIC_MODEL=deepseek-flash[1m]` |
| 官方价 8 折 + 一个 Key 通吃 | `ANTHROPIC_BASE_URL=https://api.poixe.com`，`ANTHROPIC_MODEL=deepseek/deepseek-flash` |
| 最省的一档 | `deepseek-flash` 错峰，$0.15 / $0.60 每百万 |

## 参考来源

- DeepSeek：Integrate with Claude Code（环境变量、模型覆盖）：https://api-docs.deepseek.com/quick_start/agent_integrations/claude_code/
- DeepSeek：Using the Anthropic API（base URL、模型映射）：https://api-docs.deepseek.com/guides/anthropic_api/
- DeepSeek：Models & Pricing（版本、上下文、最大输出、错峰/高峰价、并发）：https://api-docs.deepseek.com/quick_start/pricing/
- DeepSeek V4 Preview 发布说明（V4-Pro / V4-Flash、1M 上下文、Anthropic 接口）：https://api-docs.deepseek.com/news/news260424/
- Claude Code 文档（环境变量、配置）：https://code.claude.com/docs/en/settings
- Poixe AI 模型列表（186 个，2026-12-17 实测）：https://api.poixe.com/v1/models
- Poixe AI 计费规则（官方价 × 0.8、美元充值）：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe AI Claude Code 配置（Anthropic Messages 地址不带 `/v1`）：https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI 价格页（2026-12-16 快照）：https://poixe.com/pricing
