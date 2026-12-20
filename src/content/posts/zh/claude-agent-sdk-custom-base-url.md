---
title: "Claude Agent SDK 接入第三方 API：ANTHROPIC_BASE_URL、env 传参与内置 CLI 的坑（2026）"
pubDatetime: 2026-12-20T13:20:00Z
modDatetime: 2026-12-20T13:20:00Z
description: "把 Claude Agent SDK（Python 0.2.200 / TypeScript 0.3.353）指向第三方 Anthropic 兼容网关：ClaudeAgentOptions 的 env 写法、ANTHROPIC_API_KEY 与 ANTHROPIC_AUTH_TOKEN 的区别、模型别名变量，以及内置 CLI 会忽略 base URL 的原因。Poixe AI：https://api.poixe.com，186 个模型，官方价 8 折。"
tags: [claude-agent-sdk, claude-code, python, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-agent-sdk-custom-base-url-cover.png"
---

![Claude Agent SDK Quickstart 文档](../../../assets/images/blog/claude-agent-sdk-custom-base-url-cover.png)

*Agent SDK Quickstart 文档页（2026-12-20 截图）：Python 3.10+ 或 Node.js 18.14+，Key 必须存在于 shell 环境里。*

`claude-agent-sdk` 0.2.200 于 2026-12-18 登上 PyPI（GitHub 8.8k star，MIT），TypeScript 包为 0.3.353。这个 SDK 本质是"把 Claude Code 当库用"：你调 `query()`，它在后台把 Claude Code CLI（一个内置的原生二进制）作为子进程拉起来。这个架构解释了接中转网关（比如 Poixe AI：186 个模型、官方价 8 折、$5 起充）时最常见的困惑——**`query()` 和 `ClaudeAgentOptions` 都没有 `base_url` 参数**，端点、Key 和模型全靠那个子进程读环境变量。

## 每个变量管什么

| 变量 | 作用 | 备注 |
|---|---|---|
| `ANTHROPIC_BASE_URL` | 覆盖 API 端点 | 要填 API 根地址，CLI 自己拼 `/v1/messages` |
| `ANTHROPIC_API_KEY` | 作为 `X-Api-Key` 头发送 | 优先于 Pro/Max 订阅；`-p` 模式下必用 |
| `ANTHROPIC_AUTH_TOKEN` | 作为 `Authorization: Bearer <值>` 发送 | 网关要 Bearer 而不是 x-api-key 时用 |
| `ANTHROPIC_MODEL` | 默认模型名 | `--model` 或 SDK 的 `model` 选项会覆盖它 |
| `ANTHROPIC_DEFAULT_SONNET_MODEL` / `_OPUS_MODEL` / `_HAIKU_MODEL` / `_FABLE_MODEL` | `sonnet`/`opus`/`haiku`/`fable` 别名解析到哪个 ID | 后台任务走 Haiku 别名 |
| `ANTHROPIC_DEFAULT_MODEL` | 新会话默认模型 | Claude Code v2.1.236+ |
| `ANTHROPIC_SMALL_FAST_MODEL` | 已弃用的 Haiku 级别名 | 改用 `ANTHROPIC_DEFAULT_HAIKU_MODEL` |

Poixe 的 Anthropic Messages 端点是 `POST https://api.poixe.com/v1/messages`，认证头 `X-Api-Key`，所以它的 Claude Code 文档导出的是 `ANTHROPIC_BASE_URL=https://api.poixe.com`，末尾不带 `/v1`。

## Python：通过 ClaudeAgentOptions 传 env

```python
import os
from claude_agent_sdk import query, ClaudeAgentOptions

options = ClaudeAgentOptions(
    env={
        "ANTHROPIC_BASE_URL": "https://api.poixe.com",
        "ANTHROPIC_API_KEY": os.environ["POIXE_API_KEY"],
        "ANTHROPIC_MODEL": "claude-sonnet-5-5",
        "ANTHROPIC_DEFAULT_HAIKU_MODEL": "claude-haiku-5-5",
    },
    setting_sources=[],   # 防止 ~/.claude/settings.json 的 env 块反过来覆盖
)

async for message in query(prompt="列出这个仓库里的 Python 文件。", options=options):
    print(message)
```

Python 的 `env` 是**在继承的进程环境之上合并**；TypeScript 不是——`env` 会**整体替换**子进程环境，所以必须先展开 `process.env`，否则 `PATH` 和你别的变量全丢。

```ts
import { query } from "@anthropic-ai/claude-agent-sdk";

for await (const message of query({
  prompt: "列出这个仓库里的 Python 文件。",
  options: {
    env: {
      ...process.env,
      ANTHROPIC_BASE_URL: "https://api.poixe.com",
      ANTHROPIC_AUTH_TOKEN: process.env.POIXE_API_KEY,
      ANTHROPIC_MODEL: "claude-sonnet-5-5",
    },
  },
})) {
  // handle message
}
```

还有一个会反杀你的点：文件系统设置默认是加载的（user、project、local 三处），官方选项表写明设置文件的 `env` 块"可以覆盖你传的值"。如果 `~/.claude/settings.json` 里留着旧的 `ANTHROPIC_BASE_URL`，你的 `env` 可能不生效。传 `setting_sources=[]`（TS 是 `settingSources: []`）彻底不加载，或只传 `["project"]` 读项目里的 `.claude/settings.json`。

## base URL 为什么会被忽略

![Claude Code 环境变量表：ANTHROPIC_API_KEY、ANTHROPIC_AUTH_TOKEN、ANTHROPIC_BASE_URL](../../../assets/images/blog/claude-agent-sdk-custom-base-url-2.png)

*Claude Code 环境变量文档（2026-12-20 截图）：决定 Agent SDK 子进程把请求发去哪的三个变量。*

Quickstart 明确写了 SDK"不会自动加载 `.env` 文件"——要么先加载 `dotenv`，要么在 shell 里 export。否则即使同一个 Key 用 `curl` 能通，SDK 也会报 `Not logged in` 或 `Invalid API key`。

内置 CLI 是第二个坑。npm 版 SDK 按平台把原生二进制作为可选依赖带上（`@anthropic-ai/claude-agent-sdk-<platform>`），SDK 版本和内置的 Claude Code 版本对齐（v0.3.191 对应 Claude Code v2.1.191）。可选依赖被跳过时会报 `Native CLI binary for <platform>-<arch> not found`，这时用 Python 的 `cli_path` / TS 的 `pathToClaudeCodeExecutable` 指向单独安装的 `claude`；文档要求设 `cli_path` 时用 Claude Code v2.1.317 以上。GitHub 上挂在开状态的 [anthropics/claude-agent-sdk-python#677](https://github.com/anthropics/claude-agent-sdk-python/issues/677)（2026-03-12 提）就报告内置二进制在 LiteLLM + SAP AI Core 场景下无视 `ANTHROPIC_BASE_URL`、绕过代理；提 issue 的人最后用 `cli_path=shutil.which("claude")` 换成系统 CLI 才让变量生效。

## 网关场景值得打开的几个开关

Claude Code 环境变量文档里有三个和中转相关的变量：

- `CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY=1`：从网关的 `/v1/models` 填充 `/model` 选择列表。
- `CLAUDE_CODE_ENABLE_FINE_GRAINED_TOOL_STREAMING=1`：走代理时强制逐字流式返回工具调用参数；网关连接默认是关的。
- 字节级流式看门狗（`CLAUDE_ENABLE_BYTE_WATCHDOG`）：经 `ANTHROPIC_BASE_URL` 的网关连接默认开启。

协议边界是硬限制：Poixe 明确不做 Chat Completions / Responses / Anthropic Messages / Gemini Content 之间的转换，而 Agent SDK 只会说 Anthropic Messages。所以这个 SDK 只能调用网关上支持 Messages 的模型——在 Poixe 上就是 `claude-*` 系列（`claude-sonnet-5-5`、`claude-opus-5-5`、`claude-haiku-5-5`、`claude-fable-5-2`），`gpt-6.3-astra` 用它跑不了。Poixe 的 Claude Code 文档还提到老版本 CLI 会遇到 HTTP 400 `context_management: Extra inputs are not permitted`，解法是升级 Claude Code 2.1.27+ 或设 `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS=1`。Agent 单次运行可能超过主接口 120 秒 Cloudflare 超时的话，把 `ANTHROPIC_BASE_URL` 换成 `https://api-eu-central-1-dc8.poixe.com`（约 600 秒）。

## Poixe 上的价格（2026-12-20）

| 模型 ID | 官方价 $/百万 in · out | Poixe 8 折 |
|---|---|---|
| `claude-haiku-5-5` | 0.10 · 0.50 | 0.08 · 0.40 |
| `claude-sonnet-5-5` | 2 · 10 | 1.60 · 8 |
| `claude-opus-5-5` | 4 · 20 | 3.20 · 16 |
| `claude-fable-5-2` | 8 · 40 | 6.40 · 32 |

2026-12-20 实测 `/v1/models` 返回 186 个 ID，约 106 个免费，$5 起充，2000 档 `level_config` 为 `0.8`。

## 参考来源

- Claude Agent SDK 文档：[Quickstart](https://platform.claude.com/docs/en/agent-sdk/quickstart)、[Python 参考](https://platform.claude.com/docs/en/agent-sdk/python)、[Hosting the Agent SDK](https://platform.claude.com/docs/en/agent-sdk/hosting)、[Secure deployment](https://platform.claude.com/docs/en/agent-sdk/secure-deployment)
- Claude Code 文档：[环境变量](https://code.claude.com/docs/en/env-vars)、[LLM gateway](https://code.claude.com/docs/en/llm-gateway)
- [anthropics/claude-agent-sdk-python](https://github.com/anthropics/claude-agent-sdk-python) 与 issue [#677](https://github.com/anthropics/claude-agent-sdk-python/issues/677)；[claude-agent-sdk on PyPI](https://pypi.org/project/claude-agent-sdk/)；npm `@anthropic-ai/claude-agent-sdk`（2026-12-20 查询）
- Poixe AI：[Claude Code](https://docs.poixe.com/en/use-cases/code/claude-code)、[Anthropic Messages 协议](https://docs.poixe.com/en/api-reference/text-api/anthropic-messages/overview)、[文本接口协议兼容性](https://docs.poixe.com/cn/api-reference/introduction/protocols)、[Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url)、[定价](https://poixe.com/pricing)
