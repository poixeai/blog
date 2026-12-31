---
title: "Claude Code 图形界面怎么接中转 API Key：Vibe Kanban、CloudCLI、Happy、opcode 实测（2026 年 12 月）"
pubDatetime: 2026-12-31T02:20:00Z
modDatetime: 2026-12-31T02:20:00Z
description: "四个开源 Claude Code GUI 各自把中转 Key 放在哪：Vibe Kanban 的 Agent 配置环境变量、CloudCLI 继承服务器环境、Happy 的 --claude-env 参数、opcode 还没发安装包；再给一份所有客户端都认的 ~/.claude/settings.json env 写法。星数和许可证均核于 2026-12-31。"
tags: [claude-code, api-key, api-gateway, 中转, 工具]
draft: false
ogImage: "../../../assets/images/blog/claude-code-gui-relay-key-cover.png"
---

![GitHub 上 siteboon/claudecodeui（CloudCLI）仓库页，15.2k 星，AGPL-3.0](../../../assets/images/blog/claude-code-gui-relay-key-cover.png)

Claude Code 本身是个终端工具，所以社区一直在给它套壳：看板、手机能开的网页版、桌面 App。这些壳子自己没有模型、也没有 Key，它们只是在启动 `claude` 命令行（或随附的 Claude Agent SDK），认证全部交给命令行。也正因为如此，它们都能直接用中转站的 API Key——唯一要紧的问题是：**Key 到底填在哪**。

四个工具的答案各不相同，而且经常不是你以为的那个地方：从 macOS 启动台点开的桌面 App，读不到 `~/.zshrc` 里的 `export`。下面是 2026 年 12 月 31 日逐个核对文档和源码后的结论。

## 四个工具一张表

| 工具 | 星数（12-31） | 许可证 | 安装 | 中转 Key 填哪 |
|---|---|---|---|---|
| Vibe Kanban | 29.1k | Apache-2.0 | `npx vibe-kanban` | 设置 → Agents → 每个配置的 **Environment variables**（官方文档写明） |
| CloudCLI（Claude Code UI） | 15.2k | AGPL-3.0 | `npx @cloudcli-ai/cloudcli` | 启动服务器那个 shell 的环境变量，SDK 会继承 |
| Happy | 25.2k | MIT | `npm install -g happy` | `--claude-env ANTHROPIC_BASE_URL=...` |
| opcode | 22.5k | AGPL-3.0 | 目前只能源码编译（未发安装包） | 走 Claude Code CLI 自己的配置 |

星数取自 GitHub API（2026-12-31）。这四个都是壳：提供界面、会话记录、worktree 或手机端查看，计费方式不会因为换壳而改变。

## Vibe Kanban：一个配置对应一个地址

Vibe Kanban 写得最明白。官方文档有一页《Agent Profiles & Configuration》，Environment Variables 一节说每个 agent 配置可以在启动时注入变量，这就是官方支持的「把 Claude Code 指向第三方」的做法。下图那个被红框标出的字段就叫 **Environment variables**，右边是 `KEY` 和 `value` 两个输入框：

![Vibe Kanban 设置 → Agents 表单，Environment variables 一节被高亮](../../../assets/images/blog/claude-code-gui-relay-key-2.png)

文档里自带 Z.ai 和 OpenRouter 的示例表，套到中转站就是三行：

| 变量 | 值 |
|---|---|
| `ANTHROPIC_BASE_URL` | `https://api.poixe.com` |
| `ANTHROPIC_AUTH_TOKEN` | 你的 Poixe 令牌 |
| `ANTHROPIC_API_KEY` | `""`（空字符串） |

最后一行别省。Vibe Kanban 文档原话是：用 `ANTHROPIC_AUTH_TOKEN` 时把 `ANTHROPIC_API_KEY` 设成空字符串，可以「防止 Claude Code 回落到 Anthropic 官方服务器」。Poixe 的 Claude Code 文档用的是 `ANTHROPIC_API_KEY`，两种都行，但不要两个都填不同值。

同一页还有两个细节：配置里的变量会**覆盖**你在 shell 里已经 export 的值；配置之间互相隔离，所以你可以留一个 DEFAULT 配置走 Claude 订阅登录，建任务时在下拉里切到 RELAY 配置。除了 Claude Code，Vibe Kanban 还列了 Codex、Gemini、Amp、Cursor、OpenCode、Qwen Code、Droid 各自的参数页。

## CloudCLI：先在启动服务器的 shell 里 export

CloudCLI 也就是大家熟的 Claude Code UI，主打网页和手机访问：`npx @cloudcli-ai/cloudcli`（要求 Node 22+），监听 `http://localhost:3001`，会自动发现你已有的会话。它驱动五种 agent：Claude Code、Cursor CLI、Codex、OpenCode、Antigravity。

它没有「自定义地址」表单，但源码直接给了答案：构造子进程环境的函数注释写着「Forwards all host env vars (e.g. ANTHROPIC_BASE_URL)」，SDK 调用会把 `process.env` 整个展开传进去。所以在启动 CloudCLI 的那个 shell 里 export 就行（用 systemd 跑就写进 unit）：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=sk-poixe-...
cloudcli
```

注意它是服务器：谁能访问 3001 端口，谁就能用这个 Key。机器在公网的话记得套隧道或加鉴权。

## Happy：手机端 + `--claude-env` 参数

Happy（`npm install -g happy`，然后 `happy claude`）在终端里包住 Claude Code 和 Codex，把会话通过端到端加密的中继同步到 iOS/Android App。它内置 help 里就有一行为这类场景写的：

```text
happy --claude-env ANTHROPIC_BASE_URL=http://127.0.0.1:3456
                     Use a custom API endpoint (e.g., claude-code-router)
```

这个参数接收 `KEY=VALUE`，追加到被拉起的 CLI 环境里，换成 Poixe 的地址和令牌同理。Happy 是 MIT，四个里更新最勤（最近一次 push 是 2026-12-31），除了 Claude Code 还支持 Codex、Gemini 和通用 ACP agent。

## opcode：22.5k 星，但还没发安装包

opcode 是原 Claudia 改名后的 Tauri 桌面 App：自定义 agent、后台 agent、MCP 管理。README 的安装一节写着发布版可执行文件「will be published soon」——现在只能自己用 Rust、Bun、Node 源码编译；仓库最后一次 push 是 2026 年 11 月 6 日。它要求本机装好 Claude Code CLI，因此会继承 CLI 的配置，但没有文档化的自定义端点入口。冲着星数选它之前先知道这一点。

## 一处配置，所有壳都认

不想在四个 App 里各配一遍，就写进 Claude Code 自己的设置文件。官方文档定义了 `env` 键：「为每个会话、以及 Claude Code 启动的子进程设置环境变量」。只要壳子最终启动 CLI，就会读到它：

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.poixe.com",
    "ANTHROPIC_API_KEY": "sk-poixe-...",
    "ANTHROPIC_MODEL": "claude-sonnet-5-6"
  }
}
```

两个优先级细节：成对变量（例如 `ANTHROPIC_MODEL`）在 shell 里 export 的值仍然压过文件；如果某个 App 设了 `CLAUDE_CODE_PROVIDER_MANAGED_BY_HOST`，它有权盖掉模型相关键。进会话后敲 `/status`，能看到当前实际生效的地址和模型。

## 在 Poixe 上这把 Key 多少钱

Poixe 的 Anthropic Messages 协议按官方价 8.0 折计费，$5 起充，Anthropic 格式地址是 `https://api.poixe.com`（不带 `/v1`）。GUI 会话常用的三个模型：

| 模型（ID） | 官方价 输入 / 输出 | Poixe 8.0 折 输入 / 输出 | 缓存读（8.0 折） |
|---|---|---|---|
| `claude-opus-5-6` | $4 / $20 | $3.20 / $16.00 | $0.16 |
| `claude-sonnet-5-6` | $2 / $10 | $1.60 / $8.00 | $0.08 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |

单位是每百万 token，数字来自 2026-12-31 的 Poixe 价格接口；同一天 `/v1/models` 列出 188 个模型 ID。

## 几个坑

- **GUI 不读 shell 配置。** macOS 从启动台打开的 App 只有最小环境变量。要么用 App 自己的输入框，要么写 `~/.claude/settings.json`，要么从终端启动 App。
- **两个 Key 变量，必须空一个。** 选 `ANTHROPIC_API_KEY` 或 `ANTHROPIC_AUTH_TOKEN`，选后者就把前者置空。
- **登录态可能优先。** CLI 如果已登录订阅，环境变量不一定生效，敲 `/status` 确认。
- **壳的更新滞后于 CLI。** Vibe Kanban 上次提交是一个月前，opcode 两个月前。新模型、权限模式这类功能由 CLI 决定，Claude Code 升级后壳可能要等。
- **许可证不同。** Vibe Kanban 是 Apache-2.0，Happy 是 MIT，CloudCLI 和 opcode 是 AGPL-3.0，要 fork 或二次分发得看清楚。

只是想用手机看会话，Happy 或 CloudCLI 一条命令就能起；想让多个任务并行、每个任务走不同配置，Vibe Kanban 的 Environment variables 配置是最直接的接中转方式。

## 参考来源

- Vibe Kanban 文档《Agent Profiles & Configuration》：https://github.com/BloopAI/vibe-kanban/blob/main/docs/settings/agent-configurations.mdx （文档站 https://vibekanban.com/docs）
- CloudCLI README 与 `claude-runtime.provider.ts`（`buildClaudeSdkEnv`）：https://github.com/siteboon/claudecodeui
- Happy README 与 `packages/happy-cli/src/index.ts` 的 help 文案：https://github.com/slopus/happy
- opcode README：https://github.com/winfunc/opcode
- Claude Code 设置参考 `env`：https://code.claude.com/docs/en/settings-reference#env
- Poixe 文档 Claude Code 一节：https://docs.poixe.com/cn/use-cases/code/claude-code
- Poixe 价格接口（2026-12-31）：https://backend.poixe.com/api/tool/price_v2 、https://poixe.com/pricing
- GitHub REST API 仓库元数据，2026-12-31
