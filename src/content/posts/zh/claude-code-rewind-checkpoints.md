---
title: "Claude Code /rewind 与检查点：六种回退、100 个上限，以及退不回来的几类改动"
pubDatetime: 2026-12-28T15:09:00Z
modDatetime: 2026-12-28T15:09:00Z
description: "Claude Code 检查点怎么工作：每个 prompt 一个检查点、单会话保留 100 个、约 30 天保留清理。/rewind（别名 /undo、/checkpoint）和按两次 Esc 到底恢复哪些、为什么不恢复 Bash 改动/子代理改动/符号链接，以及报错怎么读。"
tags: [claude-code, checkpointing, rewind, cli, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-rewind-checkpoints-cover.png"
---

![Claude Code 文档《Checkpointing》：rewind 菜单的六种操作](../../../assets/images/blog/claude-code-rewind-checkpoints-cover.png)

*`/rewind` 打开的是六个选项的菜单，不是一个选项。截图：code.claude.com/docs/en/checkpointing，2026-12-28。*

Claude Code 内置了一个不是 Git 的撤销功能：检查点（checkpoint）。它给 Claude 编辑过的文件拍快照，挂在你的 prompt 上，之后可以把代码、对话或两者一起退回到会话里的任意时间点。多数人知道有 `/rewind` 就停了——所以才会遇到「Bash 里 sed 改的内容怎么回滚还在」或者「上个月的检查点怎么退不回去」。

## 什么算一个检查点

Claude Code 追踪它自己的文件编辑工具做的改动。你发出的每个**开始新回合**的 prompt 都会生成一个检查点。单个会话只保留**最近 100 个检查点**的文件快照，丢掉更旧的时，会删除不再被引用的快照文件（每个文件的第一个快照除外）。快照和对话存在一起，所以 `--resume` 之后 `/rewind` 照样能用。它是本地状态而不是版本历史：保留清理会在会话最后一次保存约 30 天后删掉快照（由 `cleanupPeriodDays` 控制），退到快照已消失的检查点会报 `No files were restored`。

## rewind 菜单

运行 `/rewind`（别名 `/checkpoint`、`/undo`），或者在输入框为空时按两次 `Esc`。vim 模式下是在 NORMAL 模式连按两次 `Esc`。非 vim 模式里如果你已经打了字，双击 `Esc` 是清空输入——文字会进输入历史，关掉菜单后按 `Up` 能找回来。

| 选项 | 做什么 |
| --- | --- |
| Restore code and conversation | 代码和对话都退回该点 |
| Restore conversation | 只退对话，保留当前文件 |
| Restore code | 只退文件改动，保留对话 |
| Summarize from here | 把这一点之后的内容压缩成摘要 |
| Summarize up to here | 压缩这一点之前的内容，保留后面的消息 |
| Never mind | 不改动，回到列表 |

两个退回代码的选项只在所选检查点有可回退的受追踪改动时才出现。Summarize 不改磁盘上的文件，原始消息也留在 transcript 里，相当于一次定点的 `/compact`；选中选项后可以在 **add context (optional)** 处输入你的要求再回车，控制摘要重点。选了恢复对话或 Summarize from here 之后，那条原始 prompt 会回到输入框，方便改写后重发；Summarize up to here 则停在对话末尾、输入框为空。两种摘要都会在原位置留一个 **Summarized conversation** 标记。想保留当前会话、另外试一条路，用 `/branch` 或 `claude --continue --fork-session`。

## 三个常被吐槽的行为

退掉的消息没有被删除。它们仍留在会话 transcript 里，直到保留清理；你的 prompt 也还在输入历史里。要真删掉某个项目的本地数据，跑 `claude purge`。

退掉的消息可能自己回来。如果你 rewind 之后在下一条 prompt 之前就退出了 Claude Code，再 resume 时那些消息可能会重现。处理办法：进会话再跑一次 `/rewind`，选同一个 prompt，点 **Restore conversation**，然后**退出前先发一条 prompt**。已恢复的文件保持 rewind 后的样子。

跨 `/clear` 回退靠菜单。如果同一个进程里前面跑过 `/clear`，rewind 列表顶部会多一条 `/resume <session-id> (previous session)`，用来回到 clear 之前的对话；它只在你退出或恢复别的会话之前有效。

## VS Code 里是另一套按钮

在 VS Code 聊天面板把鼠标悬停在某条消息上，点 rewind 按钮，选项是 **Rewind code to here**、**Fork session from here**、**Fork session and rewind code**、**Rewind session to here**。最后一项把当前会话替换成截止到这条消息之前的副本、保留代码改动，需要 Claude Code v2.1.339 及以上并打开 **New Look** 设置。

## 退不回来的几种情况

这部分最值得先看再依赖它：

![Claude Code 文档《Checkpointing》：Limitations 一节](../../../assets/images/blog/claude-code-rewind-checkpoints-2.png)

*只经过 Bash 的改动、子代理的改动、外部改动：三类还得回去找 Git 的情况。截图：code.claude.com/docs/en/checkpointing，2026-12-28。*

- **只经过 Bash 的改动**：只被 shell 命令改过的文件不被追踪，保持原样。如果 Claude 先用文件工具编辑过这个文件，之后再被 Bash 改动，那部分会被回退。
- **子代理的改动**：只有前台运行的 forked skill（`context: fork` 且 `background: false`）的改动会被恢复。其他子代理——包括默认的后台 fork 和后台 `/code-review --fix`——只在文件本身也在你这段对话里被 Claude 编辑过时才恢复，其余保持不动。
- **外部改动**：检查点之后你或另一个会话改过受追踪的文件，恢复代码会把这些改动冲掉。先 commit。
- **回合中途发的消息**：Claude 还在干活时你插进去的消息会标成 **No code restore**，只能退到开启那个回合的 prompt。
- **符号链接和硬链接**：受追踪路径如果是、或变成了链接，会被跳过并提示 `Restored the code, but skipped N files`。恢复前先跑 `/debug`，日志 `~/.claude/debug/<session-id>.txt` 会列出每个被跳过的路径。

另外两条报错也值得认识：`No files were restored: N files failed (backup missing, or the file could not be updated)` 表示备份没了或写不进去——修权限，或者老老实实用 Git；再跑一次 `/rewind` 结果一样。`The file backups are still being copied. Nothing was changed.` 出现在刚 `/branch` 完就回退的时候，等几秒再选同一个点即可。

## 放在中转场景里看

检查点本身是纯本地快照和 transcript 状态，rewind 这个动作不发 API 请求。真正花钱的是 rewind 之后你发的那条 prompt：恢复的对话会原样发到 `ANTHROPIC_BASE_URL` 指向的端点，每换一种方案重试一次，就按 token 再计一次费——这恰好是检查点鼓励的「多试几条路」最费钱的地方。Poixe 的 Anthropic 兼容入口是不带 `/v1` 的 `https://api.poixe.com`，按官方价 8 折、$5 起充，`GET https://api.poixe.com/v1/models` 在 2026-12-28 返回 188 个模型 ID。

## 参考来源

- Claude Code 文档：Checkpointing — https://code.claude.com/docs/en/checkpointing
- Claude Code 文档：Commands（`/rewind` 别名）— https://code.claude.com/docs/en/commands
- Claude Code 文档：Errors（rewind 相关报错）— https://code.claude.com/docs/en/errors
- Claude Code 文档：Sessions — https://code.claude.com/docs/en/sessions
- Poixe AI：https://poixe.com/pricing · 文档 https://docs.poixe.com · 模型列表 `GET https://api.poixe.com/v1/models`（2026-12-28 查询，188 个 ID）
