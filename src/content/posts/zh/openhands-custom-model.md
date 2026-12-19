---
title: "OpenHands 自定义模型接入 Poixe AI：Advanced 里填 openai/模型 + Base URL，一把 Key 跑编码 Agent（2026）"
pubDatetime: 2026-12-19T17:05:00Z
modDatetime: 2026-12-19T17:05:00Z
description: "OpenHands 接 Poixe AI 中转教程：2026 版 Agent Canvas 路径是 设置 > LLM > Advanced，模型填 openai/模型ID，Base URL 填 https://api.poixe.com/v1，用 Provider Connection 复用一把 Key；含 SDK 环境变量、每轮真实花费表和常见报错。"
tags: [openhands, coding-agents, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/openhands-custom-model-cover.png"
---

![OpenHands GitHub 仓库：95.9k star，MIT 许可，2026-12-18 发布 v1.57.0](../../../assets/images/blog/openhands-custom-model-cover.png)

*OpenHands 的 GitHub 仓库（2026-12-20 截图）。Agent Canvas 桌面版和 SDK 是同一个 MIT 开源项目。*

OpenHands 是一个开源的 AI 软件工程师：给它一个仓库和一个任务，它会自己规划、改文件、跑命令、汇报结果。它也是这个方向上体量靠前的项目——GitHub 约 95.9k star，2026-12-18 刚发布 v1.57.0。

对按 Token 付钱的人来说，有个细节很关键：OpenHands 把所有 LLM 编排都交给自家 Agent SDK，SDK 通过 LiteLLM 调模型。也就是说，任何讲 OpenAI Chat Completions 协议的端点都能当它的大脑。下面按 2026 年 Agent Canvas 的官方文档，走一遍用一把 Key 把 Poixe AI 接进来的流程。

## 需要准备的东西

| 项目 | 值 |
|---|---|
| 客户端 | OpenHands Agent Canvas（桌面版）或 OpenHands Cloud |
| 设置路径 | **设置 → LLM → Advanced** 标签页 |
| 模型 | `openai/<Poixe 模型 ID>`，例如 `openai/claude-sonnet-5-5` |
| Base URL | `https://api.poixe.com/v1` |
| API Key | 你的 Poixe Key（`sk-...`） |
| Poixe 口径（2026-12-20 核对） | `/v1/models` 186 个模型，约 106 个免费，官方价 8 折，$5 起充 |

## 第一步：先用 Provider Connection 存一次 Key

打开 **设置 → LLM**，看 **Provider Connections**。一条 Connection 把服务商、API Key 和可选的 Base URL 存在同一个地方，挂到它下面的 LLM 配置都借用这份凭据。打算多试几个模型的，这五分钟值得花。

1. 设置 → LLM，在 Provider Connections 下面点 **Add provider connection**。
2. 起个好认的名字，比如 `Poixe AI`。
3. 在可搜索的列表里选服务商，粘上 Poixe Key，有 Base URL 输入框就填 `https://api.poixe.com/v1`。
4. 保存。以后换 Key 改一处就行，不用一个个配置改。

官方文档里有个前提：Provider Connections 只在本地 agent-server 后端可用，用 OpenHands Cloud 后端时这个面板是隐藏的。

## 第二步：在 Advanced 标签页建 LLM 配置

1. **设置 → LLM**，切到 **Advanced**。
2. 模型填 `openai/claude-sonnet-5-5`。`openai/` 这个前缀不是装饰：它是 LiteLLM 的服务商前缀，少了它 LiteLLM 会把字符串当成 OpenAI 的模型名，直接去连 api.openai.com。
3. 选中第一步的 Provider Connection；也可以直接在这里填 Key 和 `https://api.poixe.com/v1`。
4. 保存配置，开一个新对话发句短消息。确认通了再把仓库交给它。

文档里所有 OpenAI 兼容端点都是同一个套路：本地服务填 `openai/<服务上的模型 ID>`，LiteLLM 代理填 `litellm_proxy/<模型名>`。Poixe 属于 OpenAI 兼容这一类，所以用 `openai/`。

![OpenHands 文档 Configure a Model：OpenAI 兼容端点走 Advanced 这一条路](../../../assets/images/blog/openhands-custom-model-2.png)

*OpenHands 官方的 Configure a Model 页面：本地或 OpenAI 兼容端点属于 **Advanced** 配置（2026-12-20 截图）。*

Poixe 的模型 ID 用连字符，不带点也不带斜杠：`claude-sonnet-5-5`、`claude-opus-5-5`、`claude-haiku-5-5`、`gpt-6.3-astra`、`gpt-6.1-terra`、`gemini-3.8-flash`、`gemini-helium`、`deepseek-v4-flash`、`kimi-k3`。以 `GET https://api.poixe.com/v1/models` 返回的原始字符串为准，别直接抄文档示例——OpenHands 自己的推荐表里写的是 `openai/gpt-5.5` 这种串，中转站上未必有。

## 第三步：挑一个真能跑完 Agent 任务的模型

官方文档说得很直白：它能接任何 LiteLLM 支持的模型，但“需要一个足够强的模型才能工作”。按当前 OpenHands Index 平均分，`claude-opus-4-8` 是 71.9，GPT-5.5 是 65.9，Gemini-3.5-Flash 是 62.6；开源权重里 GLM-5.1（58.2）、MiniMax-M3（57.2）、Kimi-K2.6（57.1）略低一档。

对应到 Poixe，Claude 和 GPT 系能选的有 `claude-opus-5-5`、`claude-sonnet-5-5`、`gpt-6.3-astra`，以及便宜些的 `gpt-6.1-terra`，再配上 `gemini-helium` 和 `gemini-3.8-flash`。实用分法：规划和调试用强模型，机械修改用便宜模型。

文档里还有一句容易搞混的：ACP agents——Claude Code、Codex、Gemini CLI——在 Agent Canvas 里是另一条路，模型访问由它们自己管。这类不要建 LLM 配置，让它们自己登录。

## 第四步：SDK 和无界面运行

界面里填的东西，最终都会序列化成 SDK 的 `LLM.load_from_env()` schema。SDK 的环境变量规则是固定的：前缀 `LLM_`，`LLM_FIELD` 映射到小写的字段名。文档点名的是 `LLM_MODEL`、`LLM_API_KEY`、`LLM_USAGE_ID`、`LLM_TIMEOUT`、`LLM_NUM_RETRIES`；按同一规则，`base_url` 就对应 `LLM_BASE_URL`。

限流不用自己处理：遇到 429 它会自动重试。默认重试 4 次、最小等待 5 秒、最大等待 30 秒、倍率 2，分别由 `LLM_NUM_RETRIES`、`LLM_RETRY_MIN_WAIT`、`LLM_RETRY_MAX_WAIT`、`LLM_RETRY_MULTIPLIER` 控制。开发模式下，文档给出的写法是把这几项写进 `config.toml` 的 `[llm]` 段。

## 花费

Agent 是输入大户：每一步都要把整段对话、工具输出和文件内容重新发回去。在 Poixe 上（官方价 × 0.8，2026-12-20 核对）：

| 模型 ID | Poixe 每百万（输入 / 输出） | 10 万输入 + 1 万输出 |
|---|---|---|
| `claude-haiku-5-5` | $0.08 / $0.40 | $0.012 |
| `gemini-3.8-flash` | $0.60 / $3.00 | $0.090 |
| `gemini-helium` | $1.20 / $6.00 | $0.180 |
| `claude-sonnet-5-5` | $1.60 / $8.00 | $0.240 |
| `claude-opus-5-5` | $3.20 / $16.00 | $0.480 |
| `gpt-6.1-terra` | $0.80 / $4.00 | $0.120 |
| `gpt-6.3-astra` | $6.40 / $32.00 | $0.960 |

186 个模型里约 106 个免费，所以最省的验证方式就是先用一个免费模型，确认端点、Key 和 `openai/` 前缀都对了，再换付费模型。缓存读取也有折扣：`claude-sonnet-5-5` 的缓存读取是每百万 $0.16，新输入是 $1.60。

## 常见问题

| 现象 | 多半是什么 | 怎么办 |
|---|---|---|
| 提示 Provider is not recognized | 标签页选错，或者少了前缀 | OpenAI 兼容端点放 **Advanced**，模型写 `openai/<id>` |
| 模型 ID 或格式报错 | 抄了文档或别的平台的模型名 | 以 `/v1/models` 的原始 ID 为准 |
| 鉴权失败 | Key 没存进配置或 Connection | 检查 Provider Connection，或直接在配置里填 Key |
| 本地端点连不上 | 后端看不到这台主机 | Base URL 要能从 agent server 访问；Docker 后端里 127.0.0.1 不是你的宿主机 |
| Agent 打转、工具 JSON 格式错、卡住 | 模型太弱撑不起工具调用 | 换更强的模型，或加大上下文 |

## 参考来源

- [OpenHands 文档 — Configure a Model](https://docs.openhands.dev/openhands/usage/agent-canvas/model-configuration)（配置路径、Provider Connections、本地 OpenAI 兼容服务、LiteLLM 代理、失败排查表；2026-12-20 核对）
- [OpenHands 文档 — LLM Configuration](https://docs.openhands.dev/openhands/usage/llms/llms)（LiteLLM 依赖、模型推荐与 OpenHands Index 平均分、重试默认值、429 处理）
- [OpenHands 文档 — OpenAI](https://docs.openhands.dev/openhands/usage/llms/openai-llms)、[LiteLLM Proxy](https://docs.openhands.dev/openhands/usage/llms/litellm-proxy)（`openai/` 与 `litellm_proxy/` 前缀）
- [OpenHands 文档 — Agent SDK 的 LLM 配置](https://docs.openhands.dev/sdk/arch/llm)（`LLM_` 环境变量规则）
- [OpenHands GitHub 仓库](https://github.com/OpenHands/OpenHands)（95.9k star、MIT、2026-12-18 发布 v1.57.0；2026-12-20 查询）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [Poixe 价格页](https://poixe.com/pricing)（186 个模型、约 106 个免费、8 折、$5 起充；2026-12-20 核对）
- 本站相关：[Claude Code 国内使用教程](/blog/posts/zh/claude-code-china-usage/)、[Poixe Base URL 指南](/blog/posts/zh/poixe-base-url-guide/)、[Cline 接入 OpenAI 兼容端点](/blog/posts/zh/cline-openai-compatible/)
