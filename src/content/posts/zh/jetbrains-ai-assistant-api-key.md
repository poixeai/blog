---
title: "JetBrains AI Assistant API Key 配置：IntelliJ / PyCharm 用 OpenAI-compatible 接 Poixe AI（2026）"
pubDatetime: 2026-12-19T22:10:00Z
modDatetime: 2026-12-19T22:10:00Z
description: "JetBrains AI Assistant 自带 Key（BYOK）配置教程：Settings → Tools → AI Assistant → Providers & API keys → OpenAI-compatible，URL 填 https://api.poixe.com/v1，开 Tool calling、Test Connection，以及 OpenAI 兼容端点必须手动分配模型、代码补全要单独配 FIM 提供商的坑。2026-12-20 核对。"
tags: [jetbrains, intellij, ai-assistant, byok, api-key, tutorial]
draft: false
ogImage: "../../../assets/images/blog/jetbrains-ai-assistant-api-key-cover.png"
---

![JetBrains AI in IDEs 官方横幅，展示 Agent Sessions 面板](../../../assets/images/blog/jetbrains-ai-assistant-api-key-cover.png)

*JetBrains 官方「AI in IDEs」横幅：Agent Sessions 面板按任务列出改动行数、花费和耗时。*

写 Java、Kotlin 或 Go 的人，IDE 里装的 AI 插件基本就是 **JetBrains AI Assistant**。它从 2025 年 12 月起支持自带 Key（BYOK），聊天、Agent 和各功能都能走第三方模型，其中一种提供商类型就叫 **OpenAI-compatible**——中转站的 Key 正是从这个口子进去的：URL 填 `https://api.poixe.com/v1`，粘一把 Key，模型选择器里就有了。

下面这版是 2026 年 12 月 20 日对着 AI Assistant 2026.3 文档核过的，重点说三个最容易卡的地方：OpenAI 兼容端点的模型**不会**自动分配到功能上，代码补全是另一个独立配置框，还有本地模型 Agent 用不了。

## 不订 JetBrains AI，BYOK 能用到什么

文档里 **Third-party AI providers** 支持的提供商有：Anthropic、Google（Gemini API 或 Vertex AI）、OpenAI、任何兼容 OpenAI API 的端点（官方举例是 LiteLLM），以及本地的 Ollama 和 LM Studio。配上之后，AI Chat 和内置 Agent（Junie、Claude Agent）都能跑你自己选的模型，不需要 JetBrains AI 订阅。

官方托管版照样在卖，价格摆出来对比一下：

| JetBrains AI 套餐 | 价格 | 含 AI credits |
|---|---|---|
| AI Free | $0 | 每 30 天 3 个 |
| AI Pro | $10 | 每 30 天 10 个 |
| AI Ultimate | $30 | 每 30 天 35 个 |

1 个 AI credit = 1 美元，只用于调用 JetBrains 自家云模型的功能。两个细节要注意：企业报价不同（AI Pro $20 / 20 credits，AI Ultimate $60 / 70 credits）；另外文档明确写着 **「Purchased AI credits are not available for use in China」**——买的 credits 在中国用不了。换成自己的 Key，计费就跟着服务商走；JetBrains 的公告也写明 Key 只保存在本机、不上传。

## 把 Poixe AI 加成 OpenAI-compatible 提供商

![JetBrains AI Assistant 设置：Provider 选 OpenAI-compatible，填 URL、API key 和 Tool calling](../../../assets/images/blog/jetbrains-ai-assistant-api-key-2.png)

*JetBrains 文档截图：Third-party AI providers 设置框，Provider、URL、API key、Test Connection 和 Tool calling 复选框。*

1. 打开 **Settings → Tools → AI Assistant → Providers & API keys**。
2. 在 **Third-party AI providers** 里把 **Provider** 选成 **OpenAI-compatible**。
3. 按下表填：

| 字段 | 填什么 |
|---|---|
| URL | `https://api.poixe.com/v1` |
| API Key | 你的 Poixe Key（`sk-...`） |
| Tool calling | 用 MCP 且模型支持工具调用就勾上 |

4. 点 **Test Connection**，再点 **Apply**。

如果从 AI Chat 工具窗口进去，选 **Bring your own API key**，向导流程一样：Provider → Base URL → Key → Model → Continue。

URL 到 `/v1` 就停，路径是插件自己拼的，写成 `https://api.poixe.com/v1/chat/completions` 就错了。一把 Key 覆盖 Poixe 的 186 个模型 ID（12 月 20 日查 `/v1/models`），官方价 8 折，$5 起充，约 106 个模型可以免费跑。

## 模型能选到，但功能还在用 JetBrains 模型

第一个坑。点完 **Apply**，打开 AI Chat 点模型选择器，会多出一个服务商分区，兼容的 Agent 里也能看到这些模型。但**不会**发生的是自动分配：

| 模型来源 | 怎么进到 AI Assistant 各功能 |
|---|---|
| Anthropic、Google、OpenAI | 自动，按每个功能的 assigned / fallback 名单匹配 |
| OpenAI 兼容端点、Ollama、LM Studio | 手动，在 **Models Assignment** 里指定 |

没分配之前，你的 Poixe 模型只能在聊天里用。回到 Providers & API keys，找到 **Models Assignment**，把 **Core features**（编辑器内代码生成、commit message、聊天默认模型）和 **Instant helpers**（聊天标题、命名建议）设好。本地模型那里还有一个上下文窗口字段，默认 64,000 tokens。

两个限制：本地模型不能给 Agent 用；公司如果上了 JetBrains IDE Services 或 JetBrains Central，管理员可以禁用或限制 BYOK——下拉框是灰的，就是这个原因。

## 代码补全是第二个独立提供商

内联补全和 next edit suggestions 完全不吃上面那套配置，它们在同一个设置页的 **AI Completion** 区，选 **OpenAI Compatible**，填 API key、Base URL、Model、Model context、Max output tokens、Prompt schema。

模型得是专门做补全的。官方原话是通用聊天模型通常不合适：代码补全模型要支持 Fill-in-the-Middle（FIM），next edit prediction 还要能预测改动而不只是插入。识别得出的模型会自动选模板，识别不出就自己挑对应家族，比如 `(fim) DeepSeek`。注意补全会在你打字停顿时就触发，按量计费的 Key 烧得很快，建议当实验项，别一上来就设成默认。

## 常见报错对照

| 现象 | 多半是 |
|---|---|
| **Test Connection** 失败 | URL 少了 `/v1`，或者带上了完整方法路径；Key 粘漏了 |
| 连接成功，聊天里没有第三方模型 | 看模型选择器里有没有单独的服务商分区；Apply 之后重开一下 AI Chat 工具窗口 |
| 聊天能用，代码生成还在像 JetBrains 模型 | OpenAI 兼容端点要手动做 **Models Assignment** |
| 代码补全没反应 | 聊天模型不支持 FIM，或者 Prompt schema 和模型家族对不上 |
| Ollama 聊天能用，Agent 不用它 | 本地模型本来就不能给 Agent 用 |
| Provider 下拉框点不动 | 管理员通过 JetBrains IDE Services / JetBrains Central 下了策略 |

## 用 Poixe Key 每轮任务多少钱

下表是官方价打 8 折后、每百万 Token 的单价（12 月 20 日价格接口核过）：

| 模型 | 输入 | 输出 | 10 万入 + 1 万出 |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| deepseek-v4-flash | $0.24 | $0.96 | $0.034 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

IDE 里的常见搭配：`claude-sonnet-5-5` 做聊天和重构，`gemini-3.8-flash` 或 `deepseek-v4-flash` 跑便宜的背景任务，`gpt-6.3-astra` 留给值钱的活。因为是同一个端点，换模型就是换个下拉项；同一把 Key 也能给 Claude Code（Anthropic Messages 用 `https://api.poixe.com`，不带 `/v1`）和 Codex CLI（`https://api.poixe.com/v1`）用。

## 参考来源

- [JetBrains AI Assistant — Use third-party and local models](https://www.jetbrains.com/help/ai-assistant/use-custom-models.html)（提供商列表、OpenAI-compatible 步骤、Models Assignment、AI Completion 的 FIM 要求；2026-12-07 修改，2026-12-20 查）
- [JetBrains AI Assistant — Bring your own key (BYOK)](https://www.jetbrains.com/help/ai-assistant/bring-your-own-key-byok.html)（聊天入口向导：Base URL、Key、Model；2026.3 帮助，2026-12-20 查）
- [JetBrains AI Assistant — Providers & API keys 字段说明](https://www.jetbrains.com/help/ai-assistant/settings-reference-providers-and-api-keys.html)（含 Tool calling、AI Completion 字段；2026-12-20 查）
- [JetBrains AI plans and usage](https://www.jetbrains.com/help/ai-assistant/licensing-and-subscriptions.html)（AI Free / Pro / Ultimate 价格与 credits，「purchased AI credits are not available for use in China」；2026-10-14，2026-12-20 查）
- [JetBrains 博客 — Bring Your Own Key (BYOK) Is Now Live in JetBrains IDEs](https://blog.jetbrains.com/ai/2025/12/bring-your-own-key-byok-is-now-live-in-jetbrains-ides/)（2025 年 12 月；Key 存本机、Junie 与 Claude Agent 支持）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)（186 个模型、8 折、$5 起充，2026-12-20 查）；[免费模型](https://poixe.com/products/free)（约 106 个，2026-12-17 查）
- 本站相关：[Warp 自定义推理端点](/blog/posts/zh/warp-custom-inference-endpoint/)、[Obsidian Copilot API Key](/blog/posts/zh/obsidian-copilot-api-key/)、[Poixe Base URL 指南](/blog/posts/zh/poixe-base-url-guide/)
