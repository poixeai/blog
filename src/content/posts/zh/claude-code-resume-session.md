---
title: "Claude Code 恢复会话怎么用：--resume、--continue，以及会话列表里找不到的原因"
pubDatetime: 2026-12-28T14:11:00Z
modDatetime: 2026-12-28T14:11:00Z
description: "Claude Code resume session 完整说明：7 个入口命令、恢复后哪些状态会回来哪些不会、-p 会话为什么不进选择器、transcript 存在哪、什么时候该用 --fork-session，以及换到中转后恢复会话要注意的 --allow-account-switch。"
tags: [claude-code, sessions, cli, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-resume-session-cover.png"
---

![Claude Code 文档《Resume a session》：七个恢复入口](../../../assets/images/blog/claude-code-resume-session-cover.png)

*回到旧对话的所有方式。截图：code.claude.com/docs/en/sessions，2026-12-28。*

Claude Code 边聊边把会话写到本地磁盘，所以关掉终端、敲了 `/clear`，对话都还在。大家搜的「Claude Code resume session」，其实对应七个不同的入口；选错了，就是「我明明有那个会话，列表里怎么没有」的由来。下面按官方 sessions 文档把机制讲清楚。

## 七个入口

| 命令 | 作用 |
| --- | --- |
| `claude --continue` | 重开当前目录最近的一次会话 |
| `claude --resume` | 打开交互式会话选择器 |
| `claude --resume <name>` | 直接按名字恢复 |
| `claude --resume <session-id>` | 按 session ID 恢复，在任何目录都能用 |
| `claude --resume <transcript-path>` | 按 `.jsonl` transcript 的绝对路径恢复 |
| `claude --from-pr <number>` | 打开关联某个 PR 的会话选择器 |
| `/resume` | 在会话内部切换到另一个会话 |

短参数也一样：`-c` 等于 continue，`-r` 等于 resume。没起过名字的会话，Claude Code 会用一个小模型根据你的第一条提示生成标题，这个标题同样能当恢复用的「名字」传给 `--resume` 或 `/resume`。

## 恢复之后，哪些状态会回来

从 transcript 加载会话时，会带回对话历史（消息、工具调用、结果）、当时用的模型、还在生效的 goal，以及会话级的定时任务。如果中途 compact 过，就从最后一次压缩摘要接着聊。进程结束时还在跑的后台 subagent、后台 Bash 命令和工作流不会复活，只会在恢复后的 transcript 里留一条「没跑完」的提示。

有两类东西是故意不恢复的。一是启动参数：`--mcp-config`、`--plugin-dir`、`--add-dir`、`--settings`、`--fallback-model` 和工具权限类参数（`--tools`、`--allowedTools`、`--disallowedTools`）都得在 `claude --continue` 或 `claude --resume` 时重新传一遍；忘了 `--add-dir`，恢复出来的会话就当那个目录从没加过。二是权限模式，规则有条件：在终端里恢复，会还原会话结束时的模式，但以 `bypassPermissions` 结束的会话会回到新会话的默认模式，想再跳过权限得在启动时重新打开或写 `permissions.defaultMode`。`-p` 模式下恢复运行，则按一次新的 `claude -p` 的默认模式起跑，plan 模式只有在同时满足几个条件（有 permission prompt tool、没传 `--permission-mode`、没传 `--fork-session` 等）才会保留。

![Claude Code 文档《Flags to pass again when you resume》](../../../assets/images/blog/claude-code-resume-session-2.png)

*这些参数 Claude Code 不会替你记住。截图：code.claude.com/docs/en/sessions，2026-12-28。*

## 会话列表里为什么找不到

会话是按项目目录存的。选择器默认只列当前 worktree 加上用 `/add-dir` 加过当前目录的会话；`Ctrl+W` 扩大到仓库所有 worktree，`Ctrl+A` 扩大到本机所有项目。剩下的「找不到」大多是这四条：

- 用 `claude -p` 或 Agent SDK 起的会话不进选择器，`claude --continue` 也会跳过；要按 ID 用 `claude --resume <session-id>`，或者用 `claude -p --continue`（它会把这类会话算进来）。
- 第一条提示是 `/loop` 的会话同样不出现在选择器里。
- 归档过的会话，`claude --continue` 会跳过，要在选择器里按 `Ctrl+S` 恢复显示。
- transcript 会过期。`cleanupPeriodDays` 默认 30 天，会话启动后的后台清理会静默删除，超过期限的会话直接从 `/resume` 里消失。要长期保留就设个大值，比如 `3650`。

如果都不是，可能是那个会话是 Claude 自己开在另一个终端里的嵌套会话——它不会出现在你自己开的终端的选择器里，这时直接用 transcript 文件名里的 session ID 恢复。

## 别让两个进程写同一份 transcript

同一个会话在两个终端、或两个 `claude -p` 运行里同时恢复，两个进程会写同一份 transcript，之后再恢复时其中一边的消息可能就丢了。用 `--fork-session` 配 `--resume`/`--continue`，或者在会话里敲 `/branch`，拿到一个带独立 session ID 的副本。区别是：`/branch` 还在同一个进程里，当前「本会话允许」的授权继续生效；`--fork-session` 是新进程，授权要重新点。

## 文件到底在哪

transcript 存在 `~/.claude/projects/<project>/<session-id>.jsonl`，`<project>` 是工作目录路径把非字母数字字符换成 `-`。每行是一个 JSON 对象，但格式是内部格式、版本间会变，写脚本优先用 `--output-format json`、`/export`，或者 hook 拿到的 `transcript_path` 字段。`CLAUDE_CONFIG_DIR` 可以把存储挪出 `~/.claude`；`--no-session-persistence`（print 模式）让这次运行不写 transcript，代价是它以后没法 resume。

## 换到中转之后怎么恢复

transcript 里存的是对话，不是凭据。把 `ANTHROPIC_BASE_URL` 和 `ANTHROPIC_API_KEY` 指向网关，`--resume` 照常工作：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com   # 不带 /v1
export ANTHROPIC_API_KEY=sk-...
claude -p --resume <session-id> --output-format json "summarize what we changed"
```

从订阅登录换成 API key 的人有一个参数值得记：`claude -p` 配 `--resume`/`--continue` 时如果停下并报 `This session was started with`，加上 `--allow-account-switch`（v2.1.341+）就能用当前登录继续。另外，恢复后的第一条消息可能要把整段历史重新读一遍，订阅计划下 Claude Code 会弹「Resume this conversation?」估算这要吃掉 5 小时额度的多少——按 token 计费的中转没有这个限制。

Poixe 的 Anthropic 入口是不带 `/v1` 的裸域名，充值按官方价 8 折、$5 起充，`GET https://api.poixe.com/v1/models` 在 2026-12-28 返回 188 个模型 ID。

## 参考来源

- Claude Code 文档《Manage sessions》 — https://code.claude.com/docs/en/sessions
- Claude Code 文档《CLI reference》（`--resume`、`--continue`、`--fork-session`、`--allow-account-switch`） — https://code.claude.com/docs/en/cli-reference
- Claude Code 文档《Settings reference》（`cleanupPeriodDays`，默认 30 天） — https://code.claude.com/docs/en/settings-reference
- Poixe AI：https://poixe.com/pricing · 文档 https://docs.poixe.com · 模型列表 `GET https://api.poixe.com/v1/models`（2026-12-28 查询，188 个 ID）
