---
title: "OpenClaw 配置自定义模型：用 models.providers 接入 API 中转站（Poixe AI）与常见报错（2026）"
pubDatetime: 2026-12-20T06:20:00Z
modDatetime: 2026-12-20T06:20:00Z
description: "OpenClaw 没有 Poixe 插件也能接：在 ~/.openclaw/openclaw.json 里加一段 models.providers，baseUrl 带 /v1、api 选 openai-completions、Key 放认证存储，再用 CLI 测通，附 401/404/model_not_found 排查。"
tags: [openclaw, openai-compatible, custom-provider, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/openclaw-custom-provider-poixe-cover.png"
---

![OpenClaw GitHub 仓库 openclaw/openclaw，396.5k Star，MIT 协议](../../../assets/images/blog/openclaw-custom-provider-poixe-cover.png)

*OpenClaw 的 GitHub 仓库（2026-12-20 截图）：396.5k Star、MIT 协议，最新版本号 2026.12.16。任何 OpenAI 兼容端点都能通过 `models.providers` 接进来。*

OpenClaw 是最近半年最火的开源个人 Agent：跑在 macOS、Linux、WSL2 或 Windows 上，通过 Telegram、Slack、Discord、iMessage 等渠道跟你对话，模型用谁家的都行。官方内置了一大批 provider 插件（Anthropic、Google、DeepSeek、Moonshot、Groq 等），小一点的中转站不在名单里——这没关系，OpenClaw 留了自定义 provider 这个口子，十几行 JSON5 就能接上。

下面以 Poixe AI 为例走一遍（OpenAI 兼容地址 `https://api.poixe.com/v1`，186 个模型 ID，官方价 8 折，$5 起充，主端点 120 秒硬超时）。OpenClaw 这一侧的每个字段都对照官方文档核对过（2026-12-20）。

## 自定义 provider 放在哪

OpenClaw 读的是 `~/.openclaw/openclaw.json`（JSON5 格式，允许注释和尾逗号）。自定义 provider 写在 `models.providers` 下，键名就是你起的 provider ID：

- 主配置：`models.providers.<id>`
- 或者单 Agent 目录：`~/.openclaw/agents/<agentId>/agent/models.json`

`api` 字段决定用哪种请求适配器。只要对方说的是 `/v1/chat/completions`，就填 `openai-completions`；只写 `baseUrl` 不写 `api` 时默认也是它。配了自定义 `baseUrl` 就等于把这个 `scheme://host:port` 加进网络信任范围，不用再改别的白名单。

## 配置块长这样

```json5
// ~/.openclaw/openclaw.json
{
  models: {
    mode: "merge", // merge（默认）| replace
    providers: {
      poixe: {
        name: "Poixe AI",
        baseUrl: "https://api.poixe.com/v1", // 保留 /v1，客户端自己拼 chat/completions
        api: "openai-completions",
        apiKey: "${POIXE_API_KEY}", // 也可以存进认证存储，见下文
        models: [
          { id: "claude-sonnet-5-5", name: "Claude Sonnet 5.5", input: ["text"] },
          { id: "gemini-helium", name: "Gemini Helium", input: ["text"] },
          { id: "gpt-6.3-astra", name: "GPT-6.3 Astra", input: ["text"], reasoning: true },
          { id: "deepseek-v4-flash", name: "DeepSeek V4 Flash", input: ["text"] },
        ],
      },
    },
  },
}
```

三个最容易踩的点：

- **`baseUrl` 结尾必须带 `/v1`**。OpenClaw 会自己拼 `chat/completions`，少写 `/v1` 就是每次 404 / `model_not_found`，哪怕同一个 Key 用 curl 是通的。
- **`id` 写厂商原始的模型 ID**，跟 `/v1/models` 返回的一字不差（`claude-sonnet-5-5` 用连字符，不是点号）。选中时加上 provider 前缀，写成 `poixe/claude-sonnet-5-5`。
- **`cost` 可以不填**。它只影响 OpenClaw 本地费用显示，真正扣费在中转站。`contextWindow` 和 `maxTokens` 也是可选的，但建议填：OpenClaw 用上下文窗口判断什么时候压缩对话，而且自定义 provider 只认你 `models[]` 里写的元数据。

![OpenClaw 文档 Configuration — custom providers and base URLs 页面，含 models.providers 的 JSON5 示例](../../../assets/images/blog/openclaw-custom-provider-poixe-2.png)

*OpenClaw 文档「Configuration — custom providers and base URLs」（2026-12-20 截图）：上面那段配置对应的字段说明都在这页。*

## 安装，然后把 Key 存起来

还没装的话，官方安装脚本会在缺 Node 时顺手装好并进入引导：

```bash
# macOS / Linux / WSL2
curl -fsSL https://openclaw.ai/install.sh | bash
```

OpenClaw 要求 Node 24.16.0+（24.x）或 26.1.0+；Windows 有原生 Hub 客户端、PowerShell 安装脚本，也可以用 WSL2 跑 Gateway。中转站的 Key 有两种放法：在 Gateway 环境里 export `POIXE_API_KEY`（上面的 `${VAR}` 引用会读到），或者一次性写进共享认证存储：

```bash
printf '%s\n' "$POIXE_API_KEY" | openclaw models auth paste-api-key --provider poixe --agent main
```

Control UI 的 **Settings → Models → Add account** 背后是同一个存储，**Test access** 会发一次真实请求做检查。如果 Gateway 提示配置还没生效，`openclaw gateway restart` 重启一下。

## 选模型并验证

```bash
openclaw models list --provider poixe --refresh   # 拉取/刷新模型目录
openclaw models set poixe/claude-sonnet-5-5       # 设为主模型
openclaw agent exec --cwd . --model poixe/claude-sonnet-5-5 "Reply with the word ready"
```

`--refresh` 会重新读 `/v1/models`，行里带了参数量的会顺手补上，不会改你配的上下文窗口。同一个模型 ID 换了权重之后，记得再 refresh 一次。

## 在 Poixe 上要花多少钱

每百万 Token 的实价（官方价 × 0.8，2026-12-20 快照）：

| 模型 ID | 输入 | 输出 |
|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 |
| deepseek-v4-flash | $0.24 | $0.96 |
| gemini-3.8-flash | $0.60 | $3.00 |
| gemini-helium | $1.20 | $6.00 |
| claude-sonnet-5-5 | $1.60 | $8.00 |
| claude-opus-5-5 | $3.20 | $16.00 |
| gpt-6.3-astra | $6.40 | $32.00 |

186 个模型里大约 106 个免费，适合先把 Gateway 的链路跑通再花钱。Agent 一轮对话会拆成很多次请求，常见做法是默认模型用便宜的、fallback 再放一个旗舰模型。

## 报错对照表

| 现象 | 先查什么 |
|---|---|
| `401` | Key 没解析到：环境变量没 export，或 `poixe` 存了一份过期的认证配置 |
| `404` / `model_not_found` | `baseUrl` 漏了 `/v1`；或模型 `id` 跟 `/v1/models` 对不上 |
| `messages[...].content: invalid type: sequence, expected a string` | 端点不接受结构化 content → 在模型行加 `compat.requiresStringContent: true` |
| `validation.keys` 或提示只允许 `["role","content"]` | 回放元数据被拒 → `compat.strictMessageKeys: true` |
| curl 能通、OpenClaw 不行 | 忘了 provider 前缀，要写 `poixe/<id>` 而不是 `<id>` |
| 请求两分钟左右被掐断 | Poixe 主端点 120 秒硬超时；把 `baseUrl` 换成副端点 `https://api-eu-central-1-dc8.poixe.com/v1`（不走 CDN），并调大 `models.providers.poixe.timeoutSeconds` |

新版 OpenClaw 对标记了 `reasoning: true` 的自定义 `openai-completions` 模型会发 `reasoning_effort`；上游不认这个字段时，报错里会直接写修法——`compat.supportsReasoningEffort: false`。`402` 和限流走正常的模型 failover，fallback 到别家 provider 就会在别家扣费，想只用一张账单就把 fallback 都留在 `poixe/*` 里。

## 参考来源

- [OpenClaw 文档 — Configuration: custom providers and base URLs](https://docs.openclaw.ai/gateway/config-tools/custom-providers)：`models.providers`、`api` 适配器、`baseUrl` 信任、字段表（2026-12-20 核）
- [OpenClaw 文档 — Custom providers and local runtimes](https://docs.openclaw.ai/concepts/model-providers/custom-providers)：默认 `openai-completions`、模型引用写法、`openclaw models list --refresh`（2026-12-20 核）
- [OpenClaw 文档 — Control UI and API keys](https://docs.openclaw.ai/concepts/model-providers/control-ui-and-keys)：Settings → Models、`openclaw models auth paste-api-key`、Test access（2026-12-20 核）
- [OpenClaw 文档 — Install](https://docs.openclaw.ai/install)：安装脚本、Node 版本要求（2026-12-20 核）
- [OpenClaw 文档 — Architect Inference（自定义 OpenAI 兼容 provider 示例）](https://docs.openclaw.ai/providers/architect-inference)：文中测试命令的出处
- [OpenClaw 文档 — Config reference](https://docs.openclaw.ai/gateway/configuration)：`~/.openclaw/openclaw.json` 是 JSON5
- [github.com/openclaw/openclaw](https://github.com/openclaw/openclaw)：396,473 Star、MIT 协议（2026-12-20 经 GitHub API 核对）
- [Poixe AI 文档 — Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url) · [模型列表](https://api.poixe.com/v1/models)（186 个 ID）· [价格](https://poixe.com/pricing)（8 折、$5 起充）· [免费模型](https://poixe.com/products/free)（约 106 个）（2026-12-20 核）
- 站内相关：[AI API gateway 和 API 中转站的区别](/blog/posts/zh/ai-api-gateway-vs-relay/)、[Vercel AI SDK 接 OpenAI 兼容端](/blog/posts/zh/vercel-ai-sdk-openai-compatible-provider/)、[Poixe API 报错与超时排查](/blog/posts/zh/poixe-api-errors-timeout-troubleshooting/)
