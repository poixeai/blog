---
title: "Codex CLI 免费额度怎么用：ChatGPT Free 能干什么，免费 API 又能用多少（2026）"
pubDatetime: 2026-12-18T14:00:00Z
modDatetime: 2026-12-18T14:00:00Z
description: "Codex 已经包含在 ChatGPT Free 里，但免费账号登录用不了 CLI。两条免费路线的真实额度、两个免费模型，以及能直接用的 config.toml。"
tags: [codex-cli, free-tier, openai-responses, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-free-tier-cover.png"
---

![OpenAI Codex 定价文档里的 Free 和 Go 套餐](../../../assets/images/blog/codex-cli-free-tier-cover.png)

*OpenAI 定价文档给 Free（$0）和 Go（$8）各写了一行：桌面 App 里的 GPT-6 Luna，标准速度，逐步推送中。来源：learn.chatgpt.com/docs/pricing，2026-12-18 截图。*

「Codex CLI 免费」其实藏着两个问题，而大多数文章只答了一个。现在 **Codex** 已经包含在所有 ChatGPT 套餐里，包括 Free；但 **Codex CLI** 不在 Free 的登录范围内。好在 CLI 本身是开源的，拿一个中转发来的免费 API Key 照样能跑。下面把两条路线的额度和配置一次说清。

## Codex CLI 免费额度到底包含什么

OpenAI 帮助中心的 [Using Codex with your ChatGPT plan](https://help.openai.com/en/articles/11369540-using-codex-with-your-chatgpt-plan) 写得很直接：「Codex 包含在所有 ChatGPT 套餐中，包括 Free 和 Go。」同一页也说明：**Codex Cloud 不包含在 Free 和 Go 里**。

定价文档把 Free 的权益写成了具体一行：

| 套餐 | 价格 | 可用形态 | 模型 |
|---|---|---|---|
| Free | $0 | 仅桌面 App，「逐步推送」 | GPT-6 Luna（标准速度） |
| Go | $8/月 | 仅桌面 App，「逐步推送」 | GPT-6 Luna（标准速度） |
| Plus | $20/月 | 网页、CLI、IDE 插件、iOS | GPT-6.3 Astra、GPT-6.2 Sol、GPT-6 Luna |
| API Key | 按 Token 计费 | CLI、SDK、IDE 插件 | 取决于 Key 能调哪些模型 |

同一页的功能矩阵里，**Codex CLI** 在 Plus、Pro、Business、Enterprise、API Key 上都标「可用」，Free 和 Go 根本不在矩阵里。换句话说：Free 账号能在桌面 App 里用 Codex，但登录后解锁不了终端。

还有两个容易忽略的点：

- OpenAI 只给 Plus 和 Standard Business 公布了本地消息估算（比如 GPT-6.3 Astra 每 5 小时 18–150 条，GPT-6 Luna 350–3,000 条），**Free 没有公布数字**，用着用着碰到了就是上限。
- Free 套餐的 Codex 不含内置生图。

## 免费 API 路线：两个模型，每天 1,000 次

不想付 $20 订阅、又要在终端里用 CLI，可行的是接一个 OpenAI Responses 兼容、带免费桶的中转。Poixe AI 的[免费模型页](https://poixe.com/products/free)在「CLI2API 免费资源」里列了 Codex（OpenAI Responses）桶，Level 0（未充值）和付费等级的额度完全一样：

- 每分钟请求数：20 rpm
- 每天请求数：1,000 rpd
- 每分钟令牌数：200,000 tpm
- 每天令牌数：10,000,000 tpd

这个桶里实际开放的模型，按 Poixe 自己的免费模型接口 2026-12-18 的数据是 **`gpt-5.4`** 和 **`gpt-5.4-mini`**。这里有个坑：Poixe 的 Codex CLI 文档示例写的是 `model = "gpt-5.2-codex"`，它不在 CLI2API 免费名单里，不改 `model` 这一行就会按付费计费。

另外不要在模型名后手动加 `:free`。`:free` 后缀是给 OpenAI Chat Completions 协议用的；Codex 走 `/v1/responses`，免费名单里就是不带后缀的普通模型 ID。

## 能直接用的 config.toml

![Poixe 文档里的 Codex CLI 配置示例](../../../assets/images/blog/codex-cli-free-tier-2.png)

*Poixe 的 Codex CLI 文档给出了 config.toml 骨架。把 `model` 改成 `gpt-5.4-mini` 或 `gpt-5.4` 才会走 CLI2API 免费桶。来源：docs.poixe.com/en/use-cases/code/codex，2026-12-18 截图。*

先安装（`npm install -g @openai/codex`），新建 `~/.codex/config.toml`，写入：

```toml
model_provider = "codex"
model = "gpt-5.4-mini"          # 或 gpt-5.4，都在免费桶里
model_reasoning_effort = "high"
disable_response_storage = true

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"             # Key 放环境变量，不写进这个文件
```

然后 `export K_CODEX="你的令牌"`，在项目目录里运行 `codex` 即可。Responses 协议的 base URL 要保留 `/v1`。如果报环境变量缺失、401 或 404，排查步骤在 [Codex CLI API key 报错怎么修](/blog/posts/zh/codex-cli-api-key-not-working/)——404 基本都是协议或 base URL 写错，不是 Key 的问题。

## 免费额度实际会卡在哪

1,000 次/天听起来很多，但 agent 一边读文件一边调工具时，真正先撞上的通常是 200k tpm。两个实用做法：

- **任务拆小。** 一次只让它改一件事，别一上来就整个分支 review。读十个文件的一轮请求，几次就能把每分钟额度吃掉。
- **长任务换副接口。** 主域名 `api.poixe.com` 走 Cloudflare，有 120 秒强制超时。Poixe 的 [Base URL 文档](https://docs.poixe.com/en/api-reference/introduction/base-url)给出两个不走 CDN、无 120 秒限制的直连副接口（理论约 600 秒）：`https://api-eu-central-1-dc8.poixe.com` 和 `https://api-eu-central-1-dc15.poixe.com`，长任务卡超时时直接换进 `base_url`。

免费桶只覆盖这两个模型；平台上其他模型（`/v1/models` 实测 185 个，其中 106 个有免费形式）按官方价 8 折算，$5 起充。真要超额用这两个模型，付费价是：

| 模型 | 输入 / 百万 Token | 缓存输入 / 百万 Token | 输出 / 百万 Token |
|---|---|---|---|
| gpt-5.4（官方价 → 8 折） | $2.50 → $2.00 | $0.25 → $0.20 | $15.00 → $12.00 |
| gpt-5.4-mini（官方价 → 8 折） | $0.75 → $0.60 | $0.075 → $0.06 | $4.50 → $3.60 |

## 所以 Codex CLI 到底免费吗？

免费，但有前提：**ChatGPT Free 给的是桌面 App 里的 Codex（GPT-6 Luna），不是 CLI。** 想在终端里零成本跑 Codex CLI，就把它指到一个免费的 Responses 桶（Poixe 的 CLI2API Codex 桶：两个模型、每天 1,000 次请求和 1,000 万 Token），或者用自己的 API Key 按量付费。如果你同时用 Claude Code，思路一样，可以看 [Claude Code API Key 免费吗](/blog/posts/zh/claude-code-api-key-free/)里的免费桶和文档示例的坑。

## 参考来源

- OpenAI Help Center, [Using Codex with your ChatGPT plan](https://help.openai.com/en/articles/11369540-using-codex-with-your-chatgpt-plan)（2026-12-18 读取）
- ChatGPT Learn, [Pricing](https://learn.chatgpt.com/docs/pricing)、[Codex CLI](https://learn.chatgpt.com/docs/codex/cli)（2026-12-18 读取）
- Poixe AI，[免费模型页](https://poixe.com/products/free)、[Codex CLI 文档](https://docs.poixe.com/en/use-cases/code/codex)（2026-12-18 读取）
- Poixe AI，[Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url)、`api.poixe.com/v1/models`（185 个模型、106 个免费，2026-12-18 实测）
- Poixe 价格接口（`backend.poixe.com/api/tool/price_v2`）：gpt-5.4、gpt-5.4-mini 官方价与 Level 2000 = 8 折（2026-12-18 核对）
