---
title: "Antigravity 一键导入 Claude Code 配置：/migrate-agent-settings 能搬什么、搬不走什么（2026 年 12 月）"
pubDatetime: 2026-12-23T05:12:00Z
modDatetime: 2026-12-23T05:12:00Z
description: "Google Antigravity 内置 /migrate-agent-settings：把 Claude Code 的 MCP 服务器、skills、斜杠命令、子代理和全局 CLAUDE.md 搬进 ~/.gemini/config/plugins/ 下的一个插件，原位 ~/.claude/ 一个文件不改。附完整映射表、agy plugin import claude 用法，以及五种搬不走的东西：项目级 CLAUDE.md、auto memory、hooks/权限、旧版 SSE MCP 和超过 24KB 的规则文件。"
tags: [antigravity, claude-code, migration, ai-coding-agents]
draft: false
ogImage: "../../../assets/images/blog/antigravity-import-claude-code-setup-cover.png"
---

![Google Antigravity 文档「Migrate from Claude Code」页面，含三种导入入口与「可逆、非破坏」提示](../../../assets/images/blog/antigravity-import-claude-code-setup-cover.png)

*Google Antigravity 的 Claude Code 迁移文档页，2026 年 12 月 23 日截图。导入内容全部写进一个插件目录，`~/.claude/` 原样不动。*

在 Claude Code 里攒了半年的 MCP 服务器、skills、斜杠命令、子代理和一大篇 `CLAUDE.md`，换去 Google Antigravity 时这些怎么搬？Antigravity 内置了一个 `/migrate-agent-settings` 技能，专门读这些文件并把它们复制成一个属于你的插件。功能随 Antigravity App v2.30.0（2026 年 11 月 9 日）上线，下文全部依据官方迁移文档 `antigravity.google/docs/migration/claude-code`。

## 三种启动方式，都在 App 里点

内置迁移只在桌面版 **Antigravity App** 里跑，不用敲命令、不用手工拷文件：

1. **首页按钮**：首次引导时选了 **Software Engineering** 的话，输入框上方有 **Bring over my setup from other Agentic Developer Tools**。
2. **斜杠命令**：任意对话里输入 `/migrate-agent-settings`。
3. **直接说自然语言**：「Import my setup from Claude Code into Antigravity.」

写文件之前，agent 会先扫一遍 Claude Code 的路径（以及当前工作区的 `.mcp.json`），按类别给出摘要——包括要跳过什么、为什么跳过，并声称不会在对话里打印 API key、token 或 `Authorization` 头这类敏感值。然后由你确认导入范围和新插件名（默认 `migrated-settings`）。

结果是一个目录：`~/.gemini/config/plugins/<插件名>/`，里面有 `plugin.json`、`mcp_config.json`、`skills/`、`agents/` 和 `rules/`。官方强调这次导入是**可逆、非破坏性**的：`~/.claude/` 下的文件不会被修改或删除，把插件关掉就等于撤销。有个小坑：如果某个 MCP 服务器在 `variables` 里声明了 `${VAR}` 占位符，插件会以**禁用状态**创建——去插件页把变量值填上，再手动打开。

## 实际搬过去的东西

![Antigravity 迁移文档里的映射表：Claude Code 源路径与插件内目标路径逐行对应](../../../assets/images/blog/antigravity-import-claude-code-setup-2.png)

*官方迁移文档的映射表，2026 年 12 月 23 日截图。*

| Claude Code 来源 | 插件内位置 | 由谁导入 |
|---|---|---|
| `~/.claude.json`（`mcpServers`） | `mcp_config.json` | Antigravity App |
| `<workspace>/.mcp.json` | `mcp_config.json` | Antigravity App |
| `~/.claude/skills/*/SKILL.md` | `skills/<skill>/SKILL.md` | Antigravity App |
| `~/.claude/commands/*.md` | `skills/<cmd>/SKILL.md` | Antigravity App |
| `~/.claude/agents/*.md` | `agents/<agent>.md` | Antigravity App |
| `~/.claude/CLAUDE.md` | `rules/claude.md` | Antigravity App |
| `~/.claude/plugins/`（可选） | `~/.gemini/config/plugins/<名字>/` | Antigravity CLI |

转换不止是复制：skills 连同 `scripts/`、`references/` 整目录拷走，缺 `name`/`description` frontmatter 会自动补；斜杠命令变成同名 skill，所以 `/my-cmd` 照样能敲，`$ARGUMENTS`、`$1` 会被改写成自然语言指令；子代理保留系统提示词、加上 `subagent: true`，工具授权做映射——`Read`/`Glob`/`Grep` → `read_file`，`Edit`/`MultiEdit` → `edit_file`，`Bash` → `run_command` + `manage_task`，`WebSearch`/`WebFetch` → `search_web`。和 Antigravity 自带的 server 或内置 agent（`self`、`browser`、`research`）撞名时，会加 `claude-` 前缀。

已安装的插件是例外，得走命令行：`agy plugin import claude` 导用户级（user-scope）已启用的插件和 `~/.claude/plugins/` 顶层目录，会转换 `plugin.json`、`commands/*.md`、`.mcp.json`，展开 `${CLAUDE_PLUGIN_ROOT}`，并把受支持的 hook 事件转成 `hooks.json`。项目级（project-scope）和本地级安装会被跳过，因为导入的插件对所有工作区生效。

## 搬不走的五样东西

1. **工作区的 `CLAUDE.md` 和项目级 `.claude/` 目录**：Antigravity 原生只认 `AGENTS.md` 和 `GEMINI.md`，工作区的 `CLAUDE.md` 它直接忽略。要改名，skills 挪到 `.agents/skills/`、子代理挪到 `.agents/agents/`，`.claude/rules/*.md`（`paths:`）改写成 `.agents/rules/*.md`（`trigger: glob`）。
2. **Auto memory**：`~/.claude/projects/*/memory/MEMORY.md` 不导入，稳定的团队约定请写进 `AGENTS.md` 或 `.agents/rules/`。
3. **`~/.claude/settings.json` 里的 hooks 与权限**：工具名和 allow-list 语法都不一样，要在 Antigravity 的 `hooks.json` 和 `allow`/`ask`/`deny` 权限规则里重配。
4. **旧版 SSE MCP 服务器**：用 `"type": "sse"` 或老的 `/sse` 端点的会被标记而不原样复制，改用 Streamable HTTP 地址，或用 `npx -y mcp-remote <url>` 桥接。
5. **超过 24KB 的规则文件**：Antigravity 单个规则文件上限 24KB，超大的 `CLAUDE.md` 会被如实报告而不是悄悄截断，得自己拆。

另外子代理的 `model` 和 `color` 字段在转换时会被丢掉，原本锁定某个 Claude 模型的子代理要重新想一层。习惯也要换名：`/loop` → `/schedule` 或 `/automation`，`/batch` + `--worktree` → `/swarm` 或 `/run-workflow`，「一直跑到完」的循环用 `/goal`。

## 配置能搬走，账单搬不走

文件搬过去了，模型授权不会跟着搬。Antigravity App 和 IDE 扩展走 Google 账号与 Antigravity 套餐；`agy` CLI 可以改用 Gemini API key——在 `~/.gemini/antigravity-cli/settings.json` 里把 `modelProvider` 设为 `gemini`，导出 `GEMINI_API_KEY`，还能用 `GOOGLE_GEMINI_BASE_URL` 指到 Gemini 兼容端点（[具体步骤](/blog/posts/zh/antigravity-cli-api-key/)）。这个模式只支持 Gemini 模型；想在 Antigravity 里用 Claude，只能走 App 的合作模型，不能靠换 base URL。

顺带一提：2026 年 12 月 23 日实测 `GET https://api.poixe.com/v1/models` 共 188 个模型，支持 OpenAI、Gemini 原生、Anthropic 三种协议入口，按官方价 8 折计费、$5 起充；如果你准备 Claude Code 和 Antigravity 两边并用，用一个 key 管两边会省事些。想反悔也很简单：**Plugins → Installed** 关掉开关，或 `agy plugin disable migrated-settings`。

## 参考来源

- Google Antigravity Docs，[Migrate from Claude Code](https://antigravity.google/docs/migration/claude-code)（2026-12-23 读取）
- Google Antigravity，[Changelog — App v2.30.0，2026-11-09](https://antigravity.google/changelog)（导入功能条目；2026-12-23 读取）
- Google Antigravity Docs，[Migration — Antigravity CLI](https://antigravity.google/docs/cli/gcli-migration)（2026-12-23 读取）
- Poixe AI，`GET https://api.poixe.com/v1/models` 与 [价格页](https://poixe.com/pricing)（2026-12-23 核对）
- 本站相关：[Antigravity CLI API key](/blog/posts/zh/antigravity-cli-api-key/)、[Antigravity 手机版](/blog/posts/zh/antigravity-mobile-app/)
