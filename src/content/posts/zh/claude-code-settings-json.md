---
title: "Claude Code settings.json 配置全解：4 个文件、5 级优先级与「不生效」的 6 个原因（2026 年 12 月）"
pubDatetime: 2026-12-24T15:10:00Z
modDatetime: 2026-12-24T15:10:00Z
description: "Claude Code 从 4 个 JSON 文件读配置，优先级是 managed → --settings → 项目本地 → 共享项目 → 用户。env 块为什么会盖掉 shell 导出、提交进 git 的配置为什么要等信任、JSON 报错（Settings Error）和「写了没反应」分别怎么查。"
tags: [claude-code, configuration, troubleshooting, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-settings-json-cover.png"
---

![Claude Code 文档：4 个设置文件与各自作用范围](../../../assets/images/blog/claude-code-settings-json-cover.png)

*截图：code.claude.com/docs/en/settings，2026-12-24 抓取。4 个文件，4 种作用域。*

「我的 Claude Code 配置为什么不生效」这类问题，九成是两件事：这个键写在了不能设置它的文件里，或者优先级更高的来源已经设了同一个键。官方文档把规则拆在设置页、设置参考和环境变量三页里，这里按 2026-12-24 的文档整理成一份速查。

## 4 个文件（外加管理员下发）

| 作用域 | 文件 | 影响谁 |
|---|---|---|
| 用户 | `~/.claude/settings.json` | 你，本机所有项目 |
| 共享项目 | `.claude/settings.json` | 项目内所有人；提交进 git 给同事 |
| 项目本地 | `.claude/settings.local.json` | 你，仅这个项目；Claude Code 不把它放进 git |
| 管理员（Managed） | `managed-settings.json`、MDM、控制台 | 组织内所有被下发的机器 |

刚装好 Claude Code 时这 4 个文件都不存在。用户文件在第一次用 `/config` 保存选项时生成；本地文件在第一次对权限弹窗回答「Yes, and don't ask again」时生成。Windows 下 `~/.claude` 指 `%USERPROFILE%\.claude`，设置 `CLAUDE_CONFIG_DIR` 可以整体搬家。

`~/.claude.json` 是 Claude Code 自己维护的第 5 个文件（账号信息、MCP 配置、各项目信任状态、全局配置键），改偏好不要手改它。

## 优先级：高的赢，列表合并

由高到低：**managed → `--settings`（命令行）→ 项目本地 → 共享项目 → 用户**。你自己文件里写的任何东西、`--settings` 传的任何 JSON，都盖不掉 managed 的键。少数安全键反着来：比如 `disableClaudeAiConnectors`、`permissions.blockReadsOutsideWorkingDirectories` 在任何作用域里设成 `true` 都会被采纳，即使 managed 写的是 `false`。

列表类键（如 `permissions.allow`）是**合并**而不是覆盖。两个例外：`fallbackModel` 取最优先定义了它的那个文件的整份值；`modelPicker` 完全忽略项目和本地文件（要求 v2.1.242+）。

![Claude Code 文档：设置优先级 5 层堆栈](../../../assets/images/blog/claude-code-settings-json-2.png)

*截图：同一页的优先级堆栈。managed 在最上，其次是 `--settings`，再往下才是文件。*

## 环境变量不是一层

设置文件里的 `env` 块是一个普通键，遵守上面的堆栈；但环境变量和对应配置键是**逐对**决定谁优先：

- shell 里导出的 `ANTHROPIC_MODEL` 压过任何文件里的 `model` 键；
- `ANTHROPIC_DEFAULT_MODEL` 只在没有任何文件设 `model` 时才生效；
- `env` 里的值在大多数会话里会覆盖 shell 里的同名导出（Claude Code 把 `env` 写进进程环境），只有桌面 App 和自托管 runner 启动的会话例外；
- 想取消一个删不掉的 shell 导出（比如别处导出的 `CLAUDE_CODE_USE_VERTEX`），在 `env` 里设成 `""`，Claude Code 在做供应商选择时把空值当未设置；
- 值按字面拷贝，`~`、`$HOME` 不会展开，路径写绝对路径；
- 项目和本地设置里的 `env` 要等**工作区被信任**后才生效（`-p` 模式跳过信任弹窗、立即生效）；`CLAUDE_CONFIG_DIR`、`OTEL_*` 导出器/内容变量、`CLAUDE_CODE_OAUTH_*` 等变量在项目和本地设置里会被直接丢弃，`claude --debug` 能看到警告；
- 文档明确说：凭证放 `apiKeyHelper`（之类的外部命令），不要放明文 `env`，因为 `env` 的值会被所有子进程继承。

## 「写了没反应」的 6 个原因

1. **优先级更高的地方设了同一个键。** 先在会话里跑 `/status` 看 `Setting sources` 这一行，再排查项目和本地文件。
2. **这个文件不能设这个值。** `permissions.defaultMode` 的 `auto` 和 `bypassPermissions` 在项目与本地设置里不生效（v2.1.257 起；更早版本 `bypassPermissions` 从任何文件都生效），要写在用户或 managed 设置里，或启动时加 `--permission-mode`。
3. **提交进仓库的键在等信任。** `.claude/settings.json` 里的 `permissions.allow`、`permissions.additionalDirectories`、`extraKnownMarketplaces` 和大部分 `env` 值，要等每个同事信任该目录后才生效；`deny` 和 `ask` 规则立即生效。
4. **本地文件被 git 跟踪了。** 未被跟踪的 `.claude/settings.local.json` 的 allow 规则不需要信任步骤；一旦被提交，就也要走信任流程。
5. **JSON 写坏了。** 设置文件是严格 JSON，`//` 注释和尾逗号都会报错。交互会话启动时会弹 **Settings Error**；单个条目写错是 **Settings Warning**，其余内容照常生效；`-p` 运行不弹窗，只在 stderr 打印被跳过的项然后继续。
6. **这个键只在启动时读一次。** `model`、`effortLevel` 不跟热更新，要用 `/model`、`/effort` 改；其余大多（`permissions`、`hooks`、`apiKeyHelper`）保存即生效。

想看 Claude Code 到底丢了什么，跑 `claude doctor`。另外注意：`/model` 会把你的选择存成新会话的默认值，在模型选择器里按 `s` 只切换当前会话、不写回默认。

## 把 settings.json 指向中转

Poixe AI 的 Anthropic 兼容端点地址是 `https://api.poixe.com`，Anthropic 协议的客户端**不带 `/v1`**；2026-12-24 实测 `GET /v1/models` 返回 188 个模型 ID，按官方价 8 折计费（Poixe 自己的定价文档里举例就是这个折扣）。一个可用的用户配置：

```json
{
  "$schema": "https://json.schemastore.org/claude-code-settings.json",
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.poixe.com",
    "ANTHROPIC_MODEL": "claude-sonnet-5-5"
  },
  "permissions": {
    "allow": ["Bash(npm run lint)"],
    "deny": ["Read(./.env)"]
  }
}
```

API Key 不要写进会提交的 `.claude/settings.json`：放自己的用户文件里（`ANTHROPIC_AUTH_TOKEN` 或 `ANTHROPIC_API_KEY`），或者用 `apiKeyHelper` 生成。如果是凭证问题而不是配置文件问题，可以看 [Claude Code 403 / Please run /login](https://poixeai.github.io/blog/posts/zh/claude-code-403-please-run-login/) 和 [apiKeyHelper](https://poixeai.github.io/blog/posts/zh/claude-code-apikeyhelper/) 两篇。

还有一个作用域坑：cloud 会话完全不读你的 `~/.claude/settings.json` 和 `.claude/settings.local.json`；多仓库的 cloud 会话从每个仓库共享文件里只读 `enabledPlugins` 和 `extraKnownMarketplaces` 两个键。

## 参考来源

- Claude Code 文档，配置文件和优先级：https://code.claude.com/docs/en/settings.md（2026-12-24 访问）
- Claude Code 文档，环境变量：https://code.claude.com/docs/en/env-vars.md（2026-12-24 访问）
- Claude Code 文档，全部设置（`env` 键）：https://code.claude.com/docs/en/settings-reference.md（2026-12-24 访问）
- Poixe AI 文档，模型价格（8 折示例）：https://docs.poixe.com/cn/docs/models-pricing/pricing.md（2026-12-24 访问）
- Poixe AI `GET https://api.poixe.com/v1/models` → 188 个 ID（2026-12-24）
