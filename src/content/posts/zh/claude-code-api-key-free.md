---
title: "Claude Code API Key 免费吗？2026 年 12 月免费额度、可用模型与 3 个坑"
pubDatetime: 2026-12-18T12:00:00Z
modDatetime: 2026-12-18T12:00:00Z
description: "Claude Code 的 API Key 可以免费用：Poixe CLI2API 免费桶每天 200 次请求，模型是 claude-sonnet-4-6 和 claude-haiku-4-5。四步配置、额度边界，以及 3 个最常见的「免费 Key 用不了」原因。"
tags: [claude-code, free-models, api-key, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-api-key-free-cover.png"
---

![Poixe 文档 Claude Code 页面](../../../assets/images/blog/claude-code-api-key-free-cover.png)

*Poixe 的 Claude Code 文档：一个支持 Anthropic Messages 协议的 API 令牌就够跑起来。来源：docs.poixe.com/en/use-cases/code/claude-code，2026-12-18 截图。*

Claude Code 本身不免费——Anthropic 官方订阅从 Pro 档开始（月付 $20，年付折合 $17/月），claude.ai 免费版并不包含这个编程代理。但接在它后面的 API Key 可以一分钱不花：Poixe AI 的 CLI2API 免费桶专门给编程代理留了额度，**`claude-sonnet-4-6` 和 `claude-haiku-4-5-20251001` 每天 200 次请求**，不用先充值。

下面说清楚这个免费 Key 实际覆盖什么、怎么写配置，以及它在哪一步就不够用了。数据于 2026-12-18 从 poixe.com/products/free 背后的免费额度接口和实时模型列表核对。

## 免费额度到底有哪些

平台上有两类免费资源：给编程代理的 CLI2API 桶，以及聊天模型打 `:free` 后缀用的聊天桶，两者额度互相独立。

| 免费资源 | 额度 | 模型 / 协议 |
|---|---|---|
| CLI2API — Claude Code | 10 次/分钟，**200 次/天**，10 万 token/分钟，200 万 token/天 | `claude-sonnet-4-6`、`claude-haiku-4-5-20251001` · Anthropic Messages |
| CLI2API — Codex | 20 次/分钟，**1,000 次/天**，20 万 token/分钟，1,000 万 token/天 | `gpt-5.4`、`gpt-5.4-mini` · OpenAI Responses |
| 免费聊天（大杯） | 2 次/分钟，5 次/天（充过值变 20 次）；单次 4k 输入 / 2k 输出 | Chat Completions |
| 免费聊天（小杯） | 20 次/分钟，50 次/天（充过值变 1,000 次）；单次 4k / 4k | Chat Completions |

两个细节要注意。第一，CLI2API 的免费档和付费档列的是**同一套额度**——它是免费资源，不是「绑了卡就取消」的试用。第二，Poixe 的统计接口在 2026-12-18 显示全站 **185 个模型、其中 106 个免费**，但给编程代理的免费名单是刻意收窄的，只有上面那两个 Claude 模型和两个 GPT 模型。

## 配置：四步拿到免费的 Claude Code API Key

1. **建令牌。**在 poixe.com 注册，打开 poixe.com/token，点「Create New Token」，填名字、有效期，也可以给令牌设一个不到 1 美元的预算。建好立刻复制，平台之后不会再完整显示。
2. **装 Claude Code**，用官方推荐的安装脚本（npm 方式已标记为 deprecated）：

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

3. **把环境变量指向 Poixe。**Anthropic 协议的客户端，Base URL 不带 `/v1`：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
export ANTHROPIC_MODEL=claude-sonnet-4-6
```

![Claude Code 免费 API Key 环境变量配置](../../../assets/images/blog/claude-code-api-key-free-2.png)

*Poixe Claude Code 文档里的环境变量代码块。模型换成免费名单里的即可。来源：docs.poixe.com/en/use-cases/code/claude-code，2026-12-18 截图。*

4. **运行 `claude`，再看 `/status`。**应该能看到 Poixe 的 base URL、一行 "API key"，并且没有 claude.ai 登录信息。如果 `Login method` 还是你的 Claude 账号，说明 export 没生效。

## 200 次/天在实际使用中是什么概念

Claude Code 是代理：一次「请求」是一轮对话，不是一条消息。一轮里读两个文件、改一个文件、跑一次测试，就是 3 次以上请求，而且每次请求都可能带上几千个提示词 token。所以免费桶比较现实的用处是：

- 订阅之前，在小仓库上试一下 Claude Code 值不值；
- 解释代码、小重构、写提交信息、改单个文件；
- 每天只碰几个文件的个人项目。

长时间自动跑就不够用了：多文件重构一个下午就能把 200 次用完；就算没到次数上限，也会先撞上**每分钟 10 万 token** 和**每天 200 万 token**。Codex 桶宽裕得多（每天 1,000 次、1,000 万 token），实际用法是 Claude Code 改代码、Codex CLI 干大活。

## 免费 Key 用不了的 3 个常见原因

- **Base URL 多了 `/v1`。**Claude Code 走 Anthropic Messages 协议，地址是 `https://api.poixe.com`，不带 `/v1`。OpenAI 兼容的客户端（Codex、Cline、各种 SDK）才要加 `/v1`。
- **凭据变量选错。**Poixe 文档用的是 `ANTHROPIC_API_KEY`（作为 `X-Api-Key` 发送）。如果第一次请求回 `401`，换成 `ANTHROPIC_AUTH_TOKEN`（作为 `Authorization: Bearer` 发送）试试——这也是 Anthropic 官方文档给的排查顺序。`/status` 能看出 Claude Code 实际读到了哪个。
- **写了个付费模型。**免费桶只覆盖上面四个模型。零余额的号写 `claude-opus-5-5` 不会自动退回免费额度——把 `ANTHROPIC_MODEL` 写死成免费名单里的模型，并记住 settings 文件里的 `env` 块会盖过 shell 的 export。

## 什么时候免费不够用

平台免费页自己写了，免费额度用于测试和接入验证。两个限制会把你推向充值：

- **120 秒超时。**主接口在 Cloudflare CDN 后面，有 120 秒硬超时。长时间跑的代理任务换副接口（`api-eu-central-1-dc8.poixe.com` 或 `api-eu-central-1-dc15.poixe.com`，裸机直连，约 600 秒）。
- **上下文和并发。**充值后 185 个模型全部按**官方价 8.0 折**计费，**$5 起充**——同一个令牌、同一组接口，只是没有 4k 输入的聊天上限和每日断流。想固定月费的话 Claude Code Pro 是 $20/月，月用量折算下来超过 $20 就差不多到平衡点了。

## TL;DR

- 免费的 Claude Code API Key = Poixe CLI2API 桶：**200 次/天、10 次/分钟、10 万 tpm、200 万 tpd**，模型 `claude-sonnet-4-6` / `claude-haiku-4-5-20251001`。
- 免费档和付费档额度相同；Codex 桶是每天 1,000 次，模型 `gpt-5.4` / `gpt-5.4-mini`。
- Base URL `https://api.poixe.com` 不带 `/v1`；先用 `ANTHROPIC_API_KEY`，401 再换 `ANTHROPIC_AUTH_TOKEN`。
- 付费模型按官方价 × 0.8 计费、$5 起充；185 个模型中 106 个免费（2026-12-18）。

## 参考来源

- Poixe AI 聊天与 CLI2API 免费额度（poixe.com/products/free 背后的接口，2026-12-18 核对）：https://backend.poixe.com/api/tool/cli2api_free_model_summaries 、https://backend.poixe.com/api/tool/free_model_summaries
- Poixe AI 模型统计（106 免费 / 185 总数，2026-12-18）：https://backend.poixe.com/api/tool/model_statistics
- Poixe AI 免费模型页：https://poixe.com/products/free
- Poixe AI 文档，Claude Code 配置（不带 `/v1` 的 Base URL、环境变量、安装命令）：https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe AI 文档，创建令牌：https://docs.poixe.com/cn/docs/dashboard/create-tokens
- Poixe AI 文档，Base URL 与 120 秒超时：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI 价格页（官方价与 8.0 折）：https://poixe.com/pricing
- Poixe AI 模型列表：https://api.poixe.com/v1/models
- Claude Code 文档，凭据优先级（`ANTHROPIC_API_KEY` vs `ANTHROPIC_AUTH_TOKEN`）：https://code.claude.com/docs/en/authentication
- Claude 订阅与价格：https://claude.com/pricing
