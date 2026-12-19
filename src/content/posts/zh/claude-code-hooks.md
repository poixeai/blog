---
title: "Claude Code Hooks 怎么用：PreToolUse / PostToolUse 事件、settings.json 配置与排错（2026）"
pubDatetime: 2026-12-19T06:15:00Z
modDatetime: 2026-12-19T06:15:00Z
description: "Claude Code Hooks 是什么、35 个生命周期事件怎么选、settings.json 三层写法、PreToolUse 拦截与 PostToolUse 自动格式化的完整示例、退出码与 JSON 决策、超时以及 hook 不触发的排查清单。"
tags: [claude-code, hooks, workflow, settings]
draft: false
ogImage: "../../../assets/images/blog/claude-code-hooks-cover.png"
---

![Claude Code 文档：Automate actions with hooks](../../../assets/images/blog/claude-code-hooks-cover.png)

*Claude Code 官方 hooks 指南（code.claude.com/docs/en/hooks-guide，2026-12-19 截图）。*

写在 `CLAUDE.md` 里的规则只是一个请求：Claude 大多数时候会听，但你不在旁边盯着的长任务里，「大多数时候」不够。**Hooks** 就是 Claude Code 给出的确定性方案——在 Agent 循环的固定节点跑一段你自己的代码，Claude 跳不过去。下面把官方文档压成一页：事件、`settings.json` 的写法、最常用的两个 hook，以及 hook 悄悄没生效时的排查清单。

## Hook 到底是什么

Hook 是挂在生命周期事件上的处理器。事件触发且 matcher 命中时，Claude Code 会把事件的 JSON 上下文交给处理器。处理器有五种：`command`（shell 命令，从 stdin 读 JSON）、`http`（把 JSON POST 到某个地址）、`mcp_tool`（调 MCP 服务器上的工具）、`prompt`（单轮 Claude 判定）、`agent`（能调用 Read/Grep/Glob 的子 agent，实验性）。同一事件的多个 hook 并行执行，结果按最严格的那个生效：`deny` > `defer` > `ask` > `allow`。

Hooks 在终端、IDE 插件、桌面端和云端会话里都能跑。

## 常用的事件

官方文档截至 2026 年 12 月列了 35 个事件，日常真正会碰到的就这些：

| 事件 | 触发时机 | 能否拦截 |
|---|---|---|
| `PreToolUse` | 工具调用执行之前 | 可以 |
| `PostToolUse` | 工具调用成功之后 | 不能（只能给反馈） |
| `PostToolUseFailure` | 工具调用失败之后 | 不能 |
| `UserPromptSubmit` | 用户提交提示词时 | 可以 |
| `Stop` | Claude 结束回答时 | 可以（把 Claude 赶回去继续干） |
| `SubagentStop` | 子 agent 结束时 | 可以 |
| `SessionStart` | 会话开始、恢复或压缩后 | 不能（只能注入上下文） |
| `Notification` | 需要你输入或授权时 | 不能 |
| `PreCompact` / `PostCompact` | 上下文压缩前后 | PreCompact 的 stdout 会变成摘要指令 |

`PreToolUse` 是唯一能在副作用发生前拦住它的关卡：它拿到 `tool_name`、`tool_input`、`tool_use_id`，可以返回 `allow`、`deny`、`ask`、`defer`，也能用 `updatedInput` 直接改写参数。

![Hooks reference — Claude Code 文档](../../../assets/images/blog/claude-code-hooks-2.png)

*参考页（code.claude.com/docs/en/hooks）：每个事件的输入结构和决策字段都在这，写复杂 hook 时对照用。*

## Hook 写在哪

配置是 JSON，三层嵌套：事件 → matcher 组 → 处理器。

| 位置 | 作用域 | 能否共享 |
|---|---|---|
| `~/.claude/settings.json` | 你的所有项目 | 不能 |
| `.claude/settings.json` | 单个项目 | 能，随仓库提交 |
| `.claude/settings.local.json` | 单个项目 | 不能，自动 gitignore |
| Managed policy 设置 | 整个组织 | 管理员控制 |
| 插件 `hooks/hooks.json` | 插件启用期间 | 随插件分发 |
| Skill / Subagent frontmatter | 加载/运行期间 | 写在文件里 |

不同层级的 hook 是合并而不是覆盖。在 Claude Code 里输入 `/hooks` 可以查看已注册的 hook。想临时全关，设 `"disableAllHooks": true`（或单次运行加 `--settings '{"disableAllHooks": true}'`）；没有单个 hook 的开关，不想用就删条目。

## 例 1：每次改文件后自动格式化

最经典的 `PostToolUse` 写法，用 `jq` 取文件路径后跑 Prettier：

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          {
            "type": "command",
            "command": "f=$(jq -r '.tool_input.file_path') && npx prettier --write --ignore-unknown \"$f\""
          }
        ]
      }
    ]
  }
}
```

官方专门提醒：这个 hook 只在 `Edit` 和 `Write` 工具上触发。Claude 如果用 Bash 里的 `sed` 改文件，它不会跑。要捕获任何进程对磁盘的写入，改用按文件名监听的 `FileChanged`。

## 例 2：拦截对敏感文件的修改

`PreToolUse` + 一个退出码为 2 的脚本。存到 `.claude/hooks/protect-files.sh` 并 `chmod +x`：

```bash
#!/bin/bash
INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -er '.tool_input.file_path // ""') || { echo "Blocked: can't read hook input" >&2; exit 2; }
FILE_PATH="${FILE_PATH//\\//}"
for pattern in ".env" "package-lock.json" ".git/"; do
  if [[ "$FILE_PATH" == *"$pattern"* ]]; then
    echo "Blocked: $FILE_PATH matches protected pattern '$pattern'" >&2
    exit 2
  fi
done
exit 0
```

在 `.claude/settings.json` 注册：

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [
          { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/protect-files.sh" }
        ]
      }
    ]
  }
}
```

stderr 会变成 Claude 看到的理由，它能据此换个做法。注意 Claude 仍可能通过 shell 命令改 `.env`——要真正封死，再配 `permissions.deny` 里的 `Edit(/.env)` 规则和沙箱。

## 退出码与 JSON 决策

| 结果 | 含义 |
|---|---|
| 退出 0 | 成功，stdout 上的 JSON 生效 |
| 退出 2 | 阻塞错误，Claude Code 停下动作，stderr 传给 Claude |
| 其他退出码 | 非阻塞错误，动作照常执行 |

想要精细控制，就退出 0 并只往 stdout 打一个 JSON 对象。通用字段有 `continue: false` + `stopReason`、`systemMessage`、`terminalSequence`（hook 没有 `/dev/tty`，桌面通知要走这个字段）。事件专属字段放在 `hookSpecificOutput` 里，带 `hookEventName`：`permissionDecision` 与 `permissionDecisionReason`、`updatedInput`、`additionalContext`。`Stop` 和 `PostToolUse` 用顶层的 `decision: "block"` 加 `reason`。退出 2 时即使 JSON 里写了 `allow`，工具调用依然被拦。

## 超时与失败处理

默认超时：`command`、`http`、`mcp_tool` 是 600 秒，`prompt` 30 秒，`agent` 60 秒，`UserPromptSubmit` 30 秒，`SessionEnd` 所有 hook 共享 1.5 秒。可以用 `timeout` 单独改。多数事件里 hook 超时等于「没表态」——所以卡死的 `PreToolUse` 拦截脚本会放行工具调用，要加 `"onFailure": "block"`（v2.1.295+）才会在崩溃或超时时阻塞。耗时的格式化可以加 `"async": true` 后台跑，`asyncRewake: true` 则会在退出码 2 时把 Claude 叫醒。prompt 和 agent 类型最多 12 个并行。

## Matcher 与 `if` 字段

- `"*"`、`""` 或省略：全部匹配。
- 只含字母、数字、`_`、`-`、空格、`,`、`|`：精确匹配或列表，如 `Bash`、`Edit|Write`、`Edit, Write`。
- 含其他字符：当作未锚定的 JS 正则，`Edit.*` 会连 `NotebookEdit` 一起匹配，需要整串匹配就写 `^Edit$`。
- 工具事件可用 `if`（权限规则语法），如 `"Bash(git *)"`、`"Edit(*.ts)"`；一个 handler 只能一条规则，没有 `&&`。
- MCP 工具名是 `mcp__<server>__<tool>`，匹配整个服务器要写 `mcp__memory__.*`，末尾的 `.*` 不能省。

## Hook 不触发？按这个顺序查

1. `/hooks` 里有没有注册上。
2. 核对 matcher——给不支持 matcher 的事件写 matcher 会被静默忽略。
3. 用绝对路径或 `"$CLAUDE_PROJECT_DIR"`；脚本要有可执行权限。
4. JSON 输出没生效：检查 shell profile 是否在 JSON 前 echo 了别的字——stdout 必须只有一个 JSON 对象，否则会被当纯文本。开 debug 日志能看到解析报错。
5. 退出 1 不是拦截，要用退出 2。
6. `Stop` hook 连续阻塞 8 次后会被强制放行：读输入里的 `stop_hook_active`，为 true 就提前退出。

Hooks 都是本地跑的，Claude Code 接官方 API 还是接中转都一样用。走 Poixe AI 只需在环境里把 `ANTHROPIC_BASE_URL` 设成 `https://api.poixe.com` 并填 Poixe 的 key，Claude 模型按官方价 8 折计费（2026-12-19 快照）：

| 模型 | 官方价（输入/输出，每百万 Token） | Poixe 8 折 |
|---|---|---|
| claude-haiku-5-5 | $0.10 / $0.50 | $0.08 / $0.40 |
| claude-sonnet-5-5 | $2.00 / $10.00 | $1.60 / $8.00 |
| claude-opus-5-5 | $4.00 / $20.00 | $3.20 / $16.00 |

2026-12-19 实测 Poixe `/v1/models` 共 185 个模型（约 106 个免费），$5 起充。hooks 本身不改变计费，每一轮对话照常按 Token 计费。

## 参考来源

- [Claude Code 文档 — Hooks reference](https://code.claude.com/docs/en/hooks)
- [Claude Code 文档 — Automate actions with hooks](https://code.claude.com/docs/en/hooks-guide)
- [Claude Code 文档 — Permissions](https://code.claude.com/docs/en/permissions)
- [Poixe AI 价格页](https://poixe.com/pricing) 与 [模型列表接口](https://api.poixe.com/v1/models)
- [Poixe AI 文档](https://docs.poixe.com)
