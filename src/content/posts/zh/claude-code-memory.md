---
title: "Claude Code 记忆系统怎么用：CLAUDE.md、.claude/rules 与自动记忆（2026）"
pubDatetime: 2026-12-19T04:30:00Z
modDatetime: 2026-12-19T04:30:00Z
description: "Claude Code 记忆文件放在哪、CLAUDE.md 怎么加载、自动记忆把什么写进 MEMORY.md、AGENTS.md 与 .claude/rules 怎么配合，以及「Claude 不听 CLAUDE.md」的排查步骤。"
tags: [claude-code, memory, claude-md, workflow]
draft: false
ogImage: "../../../assets/images/blog/claude-code-memory-cover.jpg"
---

![Claude Code 文档：How Claude remembers your project](../../../assets/images/blog/claude-code-memory-cover.jpg)

*Claude Code 官方记忆文档（code.claude.com/docs/en/memory，2026-12-19 截图）：CLAUDE.md 文件与自动记忆的分工。*

Claude Code 每次开会话，上下文都是空的。能跨会话留下来的只有**记忆系统**：你写的文件，以及 Claude 自己记的笔记。有了它，你才不用每天早上重新解释一遍项目规矩。

官方那一页很长，把四套机制（CLAUDE.md、AGENTS.md、`.claude/rules/`、自动记忆）混在一起讲。下面是一份压缩版，路径、大小上限和设置项都是核对过原文的。

## CLAUDE.md 与自动记忆的分工

| | CLAUDE.md 文件 | 自动记忆（auto memory） |
|---|---|---|
| 谁写 | 你 | Claude |
| 内容 | 指令和规则 | 经验与规律 |
| 作用域 | 项目 / 用户 / 组织 | 按仓库，同一仓库的 worktree 共享 |
| 何时加载 | 每个会话 | 开启自动记忆的会话：`MEMORY.md` 前 200 行或 25KB |
| 适合放 | 编码规范、工作流、架构 | 你的偏好、纠正、代码里看不出来的背景 |

两者都只是「上下文」，不是强制配置：写得含糊就可能被忽略；某件事绝不能发生，应该用 PreToolUse hook 去拦。

## Claude Code 记忆文件放在哪

CLAUDE.md 按作用域从宽到窄加载：

| 作用域 | 位置 | 谁能看到 |
|---|---|---|
| 组织策略 | macOS `/Library/Application Support/ClaudeCode/CLAUDE.md`；Linux/WSL `/etc/claude-code/CLAUDE.md`；Windows `C:\Program Files\ClaudeCode\CLAUDE.md` | 机器上所有用户 |
| 用户 | `~/.claude/CLAUDE.md`（或 `$CLAUDE_CONFIG_DIR/CLAUDE.md`） | 只有你，所有项目 |
| 项目 | `./CLAUDE.md` 或 `./.claude/CLAUDE.md` | 团队共享，随 git 走 |
| 本地 | `./CLAUDE.local.md`（记得加 `.gitignore`） | 只有你，当前项目 |

工作目录及其上层目录的文件在启动时加载；子目录里的 CLAUDE.md 是**按需加载**——Claude 第一次读、写、改那个子目录里的文件时才加载。所有文件是拼接进上下文而不是互相覆盖：上层目录在前，同一层里 `CLAUDE.local.md` 排在 `CLAUDE.md` 后面。

![CLAUDE.md 嵌套加载顺序](../../../assets/images/blog/claude-code-memory-2.jpg)

*嵌套 CLAUDE.md 的加载时机：在 `shop/api/` 启动时加载绿色三个文件；虚线框里的 `tests/CLAUDE.md` 要等 Claude 动到 `tests/` 里的文件才加载（来源：Claude Code 官方文档）。*

## CLAUDE.md 怎么写才真的会被遵守

- **控制在 200 行以内**。越长越吃上下文、遵守度越差；超过 4 MiB 的文件会被直接跳过。
- **写可验证的话**：「用 2 空格缩进」「提交前跑 `npm test`」比「注意代码格式」有效得多。
- **import 是整理用的，不省上下文**。`@docs/git-instructions.md` 会展开内联，最多 4 层，相对路径按所在文件解析；路径含空格用反斜杠转义；代码块和反引号里的 `@` 不触发导入；块级 HTML 注释在注入前会被剥掉。
- **定期查冲突**。跑 `/doctor prompt-audit`（需 v2.1.283+），它会指出写给旧模型的规则、不存在的路径和互相矛盾的条目。
- **确认加载了哪些**。`/context all` 在 **Memory files** 下列出文件；`/memory` 可以直接在编辑器里打开（包括还不存在的文件）。

团队仓库里还有一条实用写法：如果大家都通过同一个中转跑 Claude Code，就把网关和模型选择写进项目的 CLAUDE.md。比如 Poixe AI 官方价 8 折、提供 185 个模型，Anthropic 协议地址是 `ANTHROPIC_BASE_URL=https://api.poixe.com`，写一行就能省掉每个同事各自配置的麻烦。

## 用 .claude/rules/ 做按路径规则

大仓库可以把指令拆成 `.claude/rules/*.md`（支持子目录）。没写 frontmatter 的规则和 `.claude/CLAUDE.md` 一样在启动时加载；加上 `paths` 就只在 Claude 处理匹配文件时才加载：

```markdown
---
paths:
  - "src/api/**/*.ts"
  - "tests/**/*.test.ts"
---

# API rules
- 所有接口都校验入参
```

支持花括号展开，单条规则的预算是 1,000 条展开后的模式 / 4 MiB。个人规则放 `~/.claude/rules/`，比项目规则先加载。按需加载的文件另有更小的上限：200K 上下文是 40,000 字符；1M 上下文的 Opus 4.6 / Sonnet 4.6 是 200,000 字符，之后的模型是 150,000 字符。

## AGENTS.md 什么时候会被读

仓库里已有 `AGENTS.md` 时，Claude Code 可以直接读（v2.1.277+），但默认**只有**工作目录及上层目录都没有 `CLAUDE.md` / `CLAUDE.local.md` 时才读。想改，在 `/config` 的 **Project instructions** 里选：

- `claude-md-or-agents-md`：默认，有 CLAUDE.md 用 CLAUDE.md，否则读 AGENTS.md
- `claude-md-and-agents-md`：两个都读
- `claude-md`：只读 CLAUDE.md
- `managed-only`：只读组织策略 CLAUDE.md 和自动记忆

想多个工具共用一份文件，就在 `CLAUDE.md` 顶部写 `@AGENTS.md`（比符号链接稳，Windows 也能用）；也可以跑 `/init` 或 `/import`，把 `.cursor/rules`、`.github/copilot-instructions.md` 以及（设了 `CLAUDE_CODE_NEW_INIT=1` 时的）`.clinerules`、`.windsurf/rules`、`.devin/rules` 搬过来。

## 自动记忆：Claude 自己记了什么

自动记忆在本地会话里默认开启。Claude 会记四类：`user`（你的角色和偏好）、`feedback`（你的纠正）、`project`（项目进度和决定）、`reference`（外部资料在哪）；能从代码推导出来的、CLAUDE.md 已经写了的内容，它不会再记。

- **位置**：`~/.claude/projects/<project>/memory/`，同一仓库的 worktree 共用；可用 `autoMemoryDirectory` 改。
- **结构**：`MEMORY.md` 索引 + 每条记忆一个 markdown 文件。启动只加载 `MEMORY.md` 前 200 行或 25KB，主题文件按需读取。
- **开关**：`/memory` 里的开关会写 `autoMemoryEnabled` 到 `~/.claude/settings.json`；环境变量 `CLAUDE_CODE_DISABLE_AUTO_MEMORY=1` 也能关。
- **保留**：记忆文件不会被 `cleanupPeriodDays` 的会话清理扫掉。

## 排查「Claude 不听我的 CLAUDE.md」

1. 跑 `/context all`：文件没出现在 **Memory files** 下就是没加载，回头查位置和加载规则。
2. 子目录的 CLAUDE.md 本来就不在这个列表里，加载时终端会打印一行 `Loaded`。
3. 用了 `CLAUDE_CONFIG_DIR`（v2.1.347+）的话，在 `$CLAUDE_CONFIG_DIR/CLAUDE.md` 里加 `@~/.claude/CLAUDE.md`。
4. 检查用户、项目、rules 之间有没有互相矛盾的指令——冲突时 Claude 可能随便挑一条。
5. Claude Code 自带的提交规则可能和你的冲突，可调设置里的 `includeGitInstructions` 或 `attribution`。
6. monorepo 里不想加载别的团队的文件，用 `claudeMdExcludes` 排除。

还有一个容易忽略的点：项目根目录的 CLAUDE.md 在 `/compact` 之后会重新从磁盘读回来，但嵌套 CLAUDE.md 和按路径规则要等再次命中才加载。如果一条指令在压缩后消失了，多半它只是你在对话里说过——写进 CLAUDE.md 才会长久。

## 参考来源

- [Claude Code 文档 — How Claude remembers your project](https://code.claude.com/docs/en/memory)
- [Claude Code 文档 — Context window and compaction](https://code.claude.com/docs/en/context-window)
- [Claude Code 文档 — Errors reference](https://code.claude.com/docs/en/errors)
- [Claude Code 文档 — Settings reference](https://code.claude.com/docs/en/settings-reference)
- [Poixe AI 模型列表接口](https://api.poixe.com/v1/models) 与 [docs.poixe.com](https://docs.poixe.com)
- [Poixe AI 价格页](https://poixe.com/pricing)
